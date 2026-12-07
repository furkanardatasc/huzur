import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../services/notification_service.dart';
import '../services/prayer_service.dart';
import '../services/widget_service.dart';

/// Uygulamanın tüm ayarlarını ve konumunu tutar, değişince
/// bildirimleri ve ana ekran widget'ını yeniler.
class AppState extends ChangeNotifier {
  AppState._();
  static final instance = AppState._();

  late SharedPreferences _prefs;

  // Bildirim ayarları
  bool notifyPrayers = true;
  bool notifyAyah = true;
  bool notifyFriday = true;
  bool notifyKerahat = false;
  bool quietHours = false;
  int quietStart = 23 * 60; // gece yarısından itibaren dakika
  int quietEnd = 6 * 60;
  bool sound = true;
  int minutesBefore = 15; // 0 = ön hatırlatma yok

  /// Anında sessiz mod: 0 = kapalı, -1 = ben açana kadar, aksi hâlde bitiş zamanı (epoch ms).
  int silentUntil = 0;

  // Sesler
  String reciter = 'sudais';
  String ezanSound = 'sistem';

  // Hesaplama ve widget
  String method = 'turkey';
  String widgetContent = 'ayet'; // ayet | hadis | karisik

  // Konum
  double? lat;
  double? lng;
  String? locationError;
  bool locating = false;

  bool get hasLocation => lat != null && lng != null;

  bool get isSilentNow =>
      silentUntil == -1 || (silentUntil > 0 && silentUntil > DateTime.now().millisecondsSinceEpoch);

  /// Verilen anda bildirim susturulmalı mı (anında sessiz mod veya sessiz saatler)?
  bool isMutedAt(DateTime t) {
    if (silentUntil == -1) return true;
    if (silentUntil > 0 && t.millisecondsSinceEpoch < silentUntil) return true;
    if (!quietHours) return false;
    final m = t.hour * 60 + t.minute;
    return quietStart <= quietEnd
        ? (m >= quietStart && m < quietEnd)
        : (m >= quietStart || m < quietEnd); // gece yarısını aşan aralık
  }

  /// [until] null ise "ben açana kadar".
  Future<void> silence(DateTime? until) =>
      update(() => silentUntil = until == null ? -1 : until.millisecondsSinceEpoch);

  Future<void> unsilence() => update(() => silentUntil = 0);

  Future<void> load() async {
    _prefs = await SharedPreferences.getInstance();
    notifyPrayers = _prefs.getBool('notifyPrayers') ?? notifyPrayers;
    notifyAyah = _prefs.getBool('notifyAyah') ?? notifyAyah;
    notifyFriday = _prefs.getBool('notifyFriday') ?? notifyFriday;
    notifyKerahat = _prefs.getBool('notifyKerahat') ?? notifyKerahat;
    quietHours = _prefs.getBool('quietHours') ?? quietHours;
    quietStart = _prefs.getInt('quietStart') ?? quietStart;
    quietEnd = _prefs.getInt('quietEnd') ?? quietEnd;
    silentUntil = _prefs.getInt('silentUntil') ?? silentUntil;
    reciter = _prefs.getString('reciter') ?? reciter;
    ezanSound = _prefs.getString('ezanSound') ?? ezanSound;
    sound = _prefs.getBool('sound') ?? sound;
    minutesBefore = _prefs.getInt('minutesBefore') ?? minutesBefore;
    method = _prefs.getString('method') ?? method;
    widgetContent = _prefs.getString('widgetContent') ?? widgetContent;
    lat = _prefs.getDouble('lat');
    lng = _prefs.getDouble('lng');
  }

  Future<void> _save() async {
    await _prefs.setBool('notifyPrayers', notifyPrayers);
    await _prefs.setBool('notifyAyah', notifyAyah);
    await _prefs.setBool('notifyFriday', notifyFriday);
    await _prefs.setBool('notifyKerahat', notifyKerahat);
    await _prefs.setBool('quietHours', quietHours);
    await _prefs.setInt('quietStart', quietStart);
    await _prefs.setInt('quietEnd', quietEnd);
    await _prefs.setInt('silentUntil', silentUntil);
    await _prefs.setString('reciter', reciter);
    await _prefs.setString('ezanSound', ezanSound);
    await _prefs.setBool('sound', sound);
    await _prefs.setInt('minutesBefore', minutesBefore);
    await _prefs.setString('method', method);
    await _prefs.setString('widgetContent', widgetContent);
    if (lat != null && lng != null) {
      await _prefs.setDouble('lat', lat!);
      await _prefs.setDouble('lng', lng!);
    }
  }

  /// Bir ayarı değiştirir, kaydeder ve bildirim/widget'ı yeniler.
  Future<void> update(void Function() change) async {
    change();
    notifyListeners();
    await _save();
    await refreshSideEffects();
  }

  List<VakitTime> timesFor(DateTime day) => PrayerService.forDate(lat!, lng!, day, method);

  Future<void> refreshSideEffects() async {
    if (!hasLocation) return;
    try {
      await NotificationService.instance.reschedule(this);
    } catch (e) {
      debugPrint('Bildirim planlanamadı: $e');
    }
    try {
      await WidgetService.update(this);
    } catch (e) {
      debugPrint('Widget güncellenemedi: $e');
    }
  }

  /// Konum izni ister ve güncel konumu alır.
  Future<void> refreshLocation() async {
    // Aynı anda iki istek, eski konumun yenisinin üzerine yazılmasına yol açar.
    if (locating) return;
    locating = true;
    locationError = null;
    notifyListeners();
    try {
      if (!await Geolocator.isLocationServiceEnabled()) {
        locationError = 'Konum servisi kapalı. Lütfen telefonunuzun konum ayarını açın.';
        return;
      }
      var perm = await Geolocator.checkPermission();
      if (perm == LocationPermission.denied) {
        perm = await Geolocator.requestPermission();
      }
      if (perm == LocationPermission.denied || perm == LocationPermission.deniedForever) {
        locationError = 'Namaz vakitleri için konum izni gerekiyor.';
        return;
      }
      final pos = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(accuracy: LocationAccuracy.low),
      );
      lat = pos.latitude;
      lng = pos.longitude;
      await _save();
      await refreshSideEffects();
    } catch (e) {
      locationError = 'Konum alınamadı. Tekrar deneyin.';
      debugPrint('Konum hatası: $e');
    } finally {
      locating = false;
      notifyListeners();
    }
  }
}
