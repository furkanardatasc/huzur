import 'package:home_widget/home_widget.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/content.dart';
import '../state/app_state.dart';
import 'prayer_service.dart';

/// Ana ekran widget'larına veri yazar. Android tarafı:
/// android/app/src/main/kotlin/com/huzur/huzur/{PrayerWidgetProvider,VerseWidgetProvider}.kt
class WidgetService {
  static const prayerProvider = 'com.huzur.huzur.PrayerWidgetProvider';
  static const verseProvider = 'com.huzur.huzur.VerseWidgetProvider';

  static Future<void> update(AppState s) async {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final entries = [
      ...s.timesFor(today),
      ...s.timesFor(today.add(const Duration(days: 1))),
    ].map((v) => '${v.vakit.label}|${v.time.millisecondsSinceEpoch}').join(';');
    await HomeWidget.saveWidgetData<String>('prayer_times', entries);

    // Kullanıcı bugün bir içeriği kendisi seçtiyse onu koru.
    final prefs = await SharedPreferences.getInstance();
    final pinnedDay = prefs.getString('widget_pinned_day');
    if (pinnedDay != _key(today)) {
      await _writeDaily(s.widgetContent, today);
    }

    await HomeWidget.updateWidget(qualifiedAndroidName: prayerProvider, iOSName: 'HuzurWidget');
    await HomeWidget.updateWidget(qualifiedAndroidName: verseProvider, iOSName: 'HuzurWidget');
  }

  static String _key(DateTime d) => '${d.year}-${d.month}-${d.day}';

  static Future<void> _writeDaily(String type, DateTime day) async {
    final useHadith = type == 'hadis' || (type == 'karisik' && day.day.isOdd);
    if (useHadith) {
      final h = hadithOfDay(day);
      await _write('GÜNÜN HADİSİ', '', h.text, h.source);
    } else {
      final v = verseOfDay(day);
      await _write('GÜNÜN AYETİ', v.arabic, v.meal, v.ref);
    }
  }

  static Future<void> _write(String label, String arabic, String text, String ref) async {
    await HomeWidget.saveWidgetData<String>('verse_label', label);
    await HomeWidget.saveWidgetData<String>('verse_arabic', arabic);
    await HomeWidget.saveWidgetData<String>('verse_text', text);
    await HomeWidget.saveWidgetData<String>('verse_ref', ref);
  }

  /// İçerik ekranındaki "Widget'ta göster" butonu: bugün için bu ayeti sabitler.
  static Future<void> pinVerse(Verse v, {String label = 'SEÇTİĞİN AYET'}) async {
    final prefs = await SharedPreferences.getInstance();
    final now = DateTime.now();
    await prefs.setString('widget_pinned_day', _key(DateTime(now.year, now.month, now.day)));
    await _write(label, v.arabic, v.meal, v.ref);
    await HomeWidget.updateWidget(qualifiedAndroidName: verseProvider, iOSName: 'HuzurWidget');
  }

  /// Android 8+ destekleyen başlatıcılarda widget'ı doğrudan ana ekrana ekletir.
  static Future<bool> requestPin({required bool prayer}) async {
    if (await HomeWidget.isRequestPinWidgetSupported() != true) return false;
    await HomeWidget.requestPinWidget(qualifiedAndroidName: prayer ? prayerProvider : verseProvider);
    return true;
  }
}
