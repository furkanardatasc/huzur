import 'package:flutter_test/flutter_test.dart';
import 'package:huzur/data/audio_catalog.dart';
import 'package:huzur/data/content.dart';
import 'package:huzur/state/app_state.dart';
import 'package:huzur/services/prayer_service.dart';

void main() {
  test('İstanbul için 6 vakit sıralı hesaplanır', () {
    final times = PrayerService.forDate(41.0082, 28.9784, DateTime(2026, 12, 3), 'turkey');
    expect(times.length, 6);
    for (var i = 1; i < times.length; i++) {
      expect(times[i].time.isAfter(times[i - 1].time), isTrue);
    }
  });

  test('İstanbul vakitleri Diyanet takvimine yakın (UTC)', () {
    // Diyanet 3 Aralık 2026 İstanbul: İmsak ~06:33, Öğle ~12:59 (TSİ = UTC+3)
    final t = PrayerService.forDate(41.0082, 28.9784, DateTime(2026, 12, 3), 'turkey');
    final fajr = t.first.time.toUtc(), dhuhr = t[2].time.toUtc();
    expect(fajr.hour * 60 + fajr.minute, closeTo(3 * 60 + 33, 3));
    expect(dhuhr.hour * 60 + dhuhr.minute, closeTo(9 * 60 + 59, 3));
  });

  test('İstanbul kıble açısı yaklaşık 151°', () {
    final q = PrayerService.qiblaDirection(41.0082, 28.9784);
    expect(q, closeTo(151, 2));
  });

  test('Sessiz saatler gece yarısını aşan aralıkta doğru çalışır', () {
    final s = AppState.instance
      ..quietHours = true
      ..quietStart = 23 * 60
      ..quietEnd = 6 * 60
      ..silentUntil = 0;
    expect(s.isMutedAt(DateTime(2026, 12, 3, 23, 30)), isTrue);
    expect(s.isMutedAt(DateTime(2026, 12, 4, 5, 59)), isTrue);
    expect(s.isMutedAt(DateTime(2026, 12, 4, 6, 0)), isFalse);
    expect(s.isMutedAt(DateTime(2026, 12, 3, 13, 0)), isFalse);
    s
      ..quietStart = 13 * 60
      ..quietEnd = 14 * 60;
    expect(s.isMutedAt(DateTime(2026, 12, 3, 13, 30)), isTrue);
    expect(s.isMutedAt(DateTime(2026, 12, 3, 23, 30)), isFalse);
  });

  test('Anında sessiz mod süresi bitince bildirimler geri gelir', () {
    final s = AppState.instance..quietHours = false;
    final until = DateTime(2026, 12, 3, 20, 0);
    s.silentUntil = until.millisecondsSinceEpoch;
    expect(s.isMutedAt(DateTime(2026, 12, 3, 19, 59)), isTrue);
    expect(s.isMutedAt(DateTime(2026, 12, 3, 20, 1)), isFalse);
    s.silentUntil = -1;
    expect(s.isMutedAt(DateTime(2027, 1, 1)), isTrue);
    s.silentUntil = 0;
  });

  test('İmam ses adresi doğru biçimde', () {
    expect(reciterById('sudais').urlFor(94, 5),
        'https://everyayah.com/data/Abdurrahmaan_As-Sudais_192kbps/094005.mp3');
  });

  test('Her ruh hâli için en az bir ayet var', () {
    for (final m in Mood.values) {
      expect(versesFor(m), isNotEmpty, reason: m.label);
    }
  });
}
