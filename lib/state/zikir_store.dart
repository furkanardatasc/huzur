import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/content.dart';
import 'tracker_store.dart';

/// Zikirmatik: hazır ve kullanıcının eklediği zikirler, günlük ve toplam sayılar.
class ZikirStore extends ChangeNotifier {
  ZikirStore._();
  static final instance = ZikirStore._();

  late SharedPreferences _p;
  List<Zikr> custom = [];
  String selectedId = presetZikrs.first.id;

  Future<void> load() async {
    _p = await SharedPreferences.getInstance();
    selectedId = _p.getString('zikir_secili') ?? selectedId;
    final raw = _p.getString('zikir_ozel');
    if (raw != null) {
      custom = [
        for (final m in (jsonDecode(raw) as List).cast<Map<String, dynamic>>())
          Zikr(m['id'] as String, m['name'] as String, m['arabic'] as String? ?? '', m['target'] as int),
      ];
    }
  }

  List<Zikr> get all => [...presetZikrs, ...custom];

  Zikr get selected => all.firstWhere((z) => z.id == selectedId, orElse: () => presetZikrs.first);

  String _todayKey(String id) => 'zikir_${TrackerStore.dayKey(DateTime.now())}_$id';

  int today(String id) => _p.getInt(_todayKey(id)) ?? 0;
  int total(String id) => _p.getInt('zikir_toplam_$id') ?? 0;
  int get todayAll => all.fold(0, (a, z) => a + today(z.id));

  Future<void> select(String id) async {
    selectedId = id;
    await _p.setString('zikir_secili', id);
    notifyListeners();
  }

  /// Sayaca [n] ekler (dokunma = 1, elle giriş = istenen sayı). Negatif değer düzeltme içindir.
  Future<void> add(String id, int n) async {
    final t = (today(id) + n).clamp(0, 1 << 31);
    final delta = t - today(id);
    await _p.setInt(_todayKey(id), t);
    await _p.setInt('zikir_toplam_$id', (total(id) + delta).clamp(0, 1 << 31));
    notifyListeners();
  }

  Future<void> resetToday(String id) => add(id, -today(id));

  Future<Zikr> addCustom(String name, int target, {String arabic = ''}) async {
    final z = Zikr('ozel_${DateTime.now().millisecondsSinceEpoch}', name, arabic, target);
    custom = [...custom, z];
    await _saveCustom();
    await select(z.id);
    return z;
  }

  Future<void> removeCustom(String id) async {
    custom = custom.where((z) => z.id != id).toList();
    await _saveCustom();
    if (selectedId == id) await select(presetZikrs.first.id);
    notifyListeners();
  }

  Future<void> _saveCustom() => _p.setString(
      'zikir_ozel',
      jsonEncode([
        for (final z in custom) {'id': z.id, 'name': z.name, 'arabic': z.arabic, 'target': z.target},
      ]));
}
