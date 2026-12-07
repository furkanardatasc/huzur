import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../services/prayer_service.dart';

/// Kılınan namazların ve kaza borçlarının takibi.
class TrackerStore extends ChangeNotifier {
  TrackerStore._();
  static final instance = TrackerStore._();

  static const farz = [Vakit.imsak, Vakit.ogle, Vakit.ikindi, Vakit.aksam, Vakit.yatsi];
  static const kazaNames = ['Sabah', 'Öğle', 'İkindi', 'Akşam', 'Yatsı', 'Vitir'];

  late SharedPreferences _p;

  Future<void> load() async => _p = await SharedPreferences.getInstance();

  static String dayKey(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  Set<int> _done(DateTime d) =>
      (_p.getStringList('kilinan_${dayKey(d)}') ?? const []).map(int.parse).toSet();

  bool isDone(DateTime d, Vakit v) => _done(d).contains(v.index);

  int doneCount(DateTime d) => _done(d).length;

  Future<void> toggle(DateTime d, Vakit v) async {
    final s = _done(d);
    s.contains(v.index) ? s.remove(v.index) : s.add(v.index);
    await _p.setStringList('kilinan_${dayKey(d)}', s.map((e) => '$e').toList());
    notifyListeners();
  }

  /// 5 vaktin de kılındığı ardışık gün sayısı (bugün henüz bitmediyse dünden geriye sayar).
  int streak(DateTime today) {
    var d = DateTime(today.year, today.month, today.day);
    if (doneCount(d) < 5) d = d.subtract(const Duration(days: 1));
    var n = 0;
    while (doneCount(d) >= 5) {
      n++;
      d = d.subtract(const Duration(days: 1));
    }
    return n;
  }

  int kaza(int i) => _p.getInt('kaza_$i') ?? 0;

  int get kazaTotal => List.generate(kazaNames.length, kaza).fold(0, (a, b) => a + b);

  Future<void> setKaza(int i, int value) async {
    await _p.setInt('kaza_$i', value < 0 ? 0 : value);
    notifyListeners();
  }
}
