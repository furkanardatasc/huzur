import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest_all.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

import '../data/audio_catalog.dart';
import '../data/content.dart';
import '../state/app_state.dart';
import 'prayer_service.dart';

class NotificationService {
  NotificationService._();
  static final instance = NotificationService._();

  final _plugin = FlutterLocalNotificationsPlugin();

  /// Kaç günlük bildirim önceden planlansın. Uygulama her açıldığında yenilenir.
  static const _daysAhead = 7;

  Future<void> init() async {
    tzdata.initializeTimeZones();
    try {
      tz.setLocalLocation(tz.getLocation(await FlutterTimezone.getLocalTimezone()));
    } catch (e) {
      debugPrint('Saat dilimi alınamadı, UTC kullanılıyor: $e');
    }
    const settings = InitializationSettings(
      android: AndroidInitializationSettings('@mipmap/ic_launcher'),
      iOS: DarwinInitializationSettings(
        requestAlertPermission: false,
        requestBadgePermission: false,
        requestSoundPermission: false,
      ),
    );
    await _plugin.initialize(settings);
  }

  Future<void> requestPermissions() async {
    final android = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    await android?.requestNotificationsPermission();
    if (await android?.canScheduleExactNotifications() == false) {
      await android?.requestExactAlarmsPermission();
    }
    final ios = _plugin.resolvePlatformSpecificImplementation<
        IOSFlutterLocalNotificationsPlugin>();
    await ios?.requestPermissions(alert: true, badge: true, sound: true);
  }

  /// Android'de bir kanalın sesi sonradan değiştirilemez; bu yüzden her ezan sesi
  /// kendi kanalını kullanır.
  NotificationDetails _details(bool sound, {bool important = true, EzanSound? ezan}) {
    final raw = sound ? ezan?.raw : null;
    final channelId = !sound ? 'vakit_sessiz' : (raw == null ? 'vakit_sesli' : 'vakit_$raw');
    return NotificationDetails(
      android: AndroidNotificationDetails(
        channelId,
        !sound ? 'Hatırlatmalar (sessiz)' : (ezan == null || raw == null ? 'Namaz vakitleri' : 'Namaz vakitleri · ${ezan.name}'),
        channelDescription: 'Namaz vakti ve hatırlatma bildirimleri',
        importance: important ? Importance.high : Importance.defaultImportance,
        priority: important ? Priority.high : Priority.defaultPriority,
        playSound: sound,
        sound: raw == null ? null : RawResourceAndroidNotificationSound(raw),
        enableVibration: true,
      ),
      iOS: DarwinNotificationDetails(presentSound: sound),
    );
  }

  /// Tüm bildirimleri iptal edip ayarlara göre önümüzdeki günleri yeniden planlar.
  Future<void> reschedule(AppState s) async {
    await _plugin.cancelAll();
    if (!s.hasLocation) return;

    final android = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    final exact = await android?.canScheduleExactNotifications() ?? true;
    final mode = exact
        ? AndroidScheduleMode.exactAllowWhileIdle
        : AndroidScheduleMode.inexactAllowWhileIdle;

    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final details = _details(s.sound, ezan: ezanById(s.ezanSound));
    final quiet = _details(false, important: false);

    Future<void> add(int id, DateTime when, String title, String body, {bool soft = false}) async {
      if (!when.isAfter(now)) return;
      if (s.isMutedAt(when)) return;
      await _plugin.zonedSchedule(
        id,
        title,
        body,
        tz.TZDateTime.from(when, tz.local),
        soft ? quiet : details,
        androidScheduleMode: mode,
      );
    }

    for (var d = 0; d < _daysAhead; d++) {
      final day = today.add(Duration(days: d));
      final times = s.timesFor(day);
      final base = d * 100;

      for (final v in times) {
        if (v.vakit == Vakit.gunes) continue;
        if (s.notifyPrayers) {
          await add(base + v.vakit.index, v.time, '${v.vakit.label} vakti',
              '${v.vakit.label} vakti girdi. Allah kabul etsin.');
          if (s.minutesBefore > 0) {
            await add(base + 10 + v.vakit.index, v.time.subtract(Duration(minutes: s.minutesBefore)),
                '${v.vakit.label} yaklaşıyor', '${s.minutesBefore} dakika sonra ${v.vakit.label} vakti.',
                soft: true);
          }
        }
      }

      if (s.notifyKerahat) {
        final sunrise = times.firstWhere((v) => v.vakit == Vakit.gunes).time;
        final maghrib = times.firstWhere((v) => v.vakit == Vakit.aksam).time;
        await add(base + 20, sunrise, 'Kerahat vakti',
            'Güneş doğdu. Yaklaşık 45 dakika namaz kılınmaz.', soft: true);
        await add(base + 21, maghrib.subtract(const Duration(minutes: 45)), 'Kerahat vakti',
            'Akşama yaklaşık 45 dakika kaldı. Bu vakitte namaz kılınmaz.', soft: true);
      }

      if (s.notifyAyah) {
        final v = verseOfDay(day);
        await add(base + 30, day.add(const Duration(hours: 8)), 'Günün ayeti (${v.ref})', v.meal,
            soft: true);
      }

      if (s.notifyFriday && day.weekday == DateTime.friday) {
        await add(base + 40, day.add(const Duration(hours: 10)), 'Hayırlı Cumalar',
            'Bugün Kehf Suresi okumayı ve bol salavat getirmeyi unutma.', soft: true);
      }
    }
  }
}
