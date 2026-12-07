import 'dart:math' as math;

import 'package:adhan/adhan.dart';

enum Vakit { imsak, gunes, ogle, ikindi, aksam, yatsi }

extension VakitName on Vakit {
  String get label => const ['İmsak', 'Güneş', 'Öğle', 'İkindi', 'Akşam', 'Yatsı'][index];
}

class VakitTime {
  final Vakit vakit;
  final DateTime time;
  const VakitTime(this.vakit, this.time);
}

/// Hesaplama yöntemleri (ayarlarda seçilebilir).
const calculationMethods = <String, String>{
  'turkey': 'Diyanet (Türkiye)',
  'muslim_world_league': 'Dünya İslam Birliği',
  'umm_al_qura': 'Ümmü\'l-Kurâ (Mekke)',
  'egyptian': 'Mısır',
  'karachi': 'Karaçi',
  'north_america': 'ISNA (Kuzey Amerika)',
  'dubai': 'Körfez',
};

class PrayerService {
  static CalculationParameters _params(String method) {
    final m = CalculationMethod.values.firstWhere(
      (e) => e.name == method,
      orElse: () => CalculationMethod.turkey,
    );
    return m.getParameters();
  }

  /// Verilen gün için 6 vakti yerel saatle döndürür.
  static List<VakitTime> forDate(double lat, double lng, DateTime date, String method) {
    final pt = PrayerTimes(Coordinates(lat, lng), DateComponents.from(date), _params(method));
    return [
      VakitTime(Vakit.imsak, pt.fajr.toLocal()),
      VakitTime(Vakit.gunes, pt.sunrise.toLocal()),
      VakitTime(Vakit.ogle, pt.dhuhr.toLocal()),
      VakitTime(Vakit.ikindi, pt.asr.toLocal()),
      VakitTime(Vakit.aksam, pt.maghrib.toLocal()),
      VakitTime(Vakit.yatsi, pt.isha.toLocal()),
    ];
  }

  /// Şu andan sonraki ilk vakit (bugün bittiyse yarının imsakı).
  static VakitTime next(List<VakitTime> today, List<VakitTime> tomorrow, DateTime now) {
    return [...today, ...tomorrow].firstWhere((v) => v.time.isAfter(now));
  }

  /// İçinde bulunulan vakit (imsaktan önceyse null).
  static Vakit? current(List<VakitTime> today, DateTime now) {
    Vakit? cur;
    for (final v in today) {
      if (!v.time.isAfter(now)) cur = v.vakit;
    }
    return cur;
  }

  static double qiblaDirection(double lat, double lng) => Qibla(Coordinates(lat, lng)).direction;

  /// Kâbe'ye kuş uçuşu uzaklık (km).
  static double distanceToKaabaKm(double lat, double lng) {
    const kLat = 21.4225241, kLng = 39.8261818, r = 6371.0;
    double rad(double d) => d * math.pi / 180;
    final dLat = rad(kLat - lat), dLng = rad(kLng - lng);
    final a = math.pow(math.sin(dLat / 2), 2) +
        math.cos(rad(lat)) * math.cos(rad(kLat)) * math.pow(math.sin(dLng / 2), 2);
    return 2 * r * math.asin(math.sqrt(a));
  }
}
