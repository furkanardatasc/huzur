import 'package:flutter/material.dart';
import 'package:intl/intl.dart' show DateFormat;

import '../services/prayer_service.dart';
import '../state/tracker_store.dart';
import '../theme.dart';

class TrackerScreen extends StatelessWidget {
  const TrackerScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final t = TrackerStore.instance;
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final week = [for (var i = 6; i >= 0; i--) today.subtract(Duration(days: i))];

    return Scaffold(
      appBar: AppBar(title: const Text('Namaz takibi'), backgroundColor: HuzurColors.ground),
      body: ListenableBuilder(
        listenable: t,
        builder: (context, _) => ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Row(children: [
                    const Text('BUGÜN', style: sectionLabel),
                    const Spacer(),
                    Text('${t.doneCount(today)} / 5', style: const TextStyle(fontWeight: FontWeight.w600)),
                  ]),
                  for (final v in TrackerStore.farz)
                    CheckboxListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(v == Vakit.imsak ? 'Sabah' : v.label),
                      value: t.isDone(today, v),
                      onChanged: (_) => t.toggle(today, v),
                    ),
                ]),
              ),
            ),
            const SizedBox(height: 12),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Row(children: [
                    const Text('SON 7 GÜN', style: sectionLabel),
                    const Spacer(),
                    const Icon(Icons.local_fire_department_outlined, size: 18, color: HuzurColors.gold),
                    const SizedBox(width: 4),
                    Text('${t.streak(now)} gün seri', style: const TextStyle(fontWeight: FontWeight.w600)),
                  ]),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      for (final d in week)
                        Column(children: [
                          Text(DateFormat('E', 'tr_TR').format(d), style: const TextStyle(fontSize: 12, color: HuzurColors.muted)),
                          const SizedBox(height: 6),
                          Container(
                            width: 36,
                            height: 36,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: Color.lerp(Colors.white, HuzurColors.accent, t.doneCount(d) / 5),
                              border: Border.all(color: HuzurColors.line),
                            ),
                            child: Text('${t.doneCount(d)}',
                                style: TextStyle(
                                    fontWeight: FontWeight.w600,
                                    color: t.doneCount(d) >= 3 ? Colors.white : HuzurColors.ink)),
                          ),
                        ]),
                    ],
                  ),
                ]),
              ),
            ),
            const SizedBox(height: 12),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Row(children: [
                    const Text('KAZA BORÇLARI', style: sectionLabel),
                    const Spacer(),
                    Text('Toplam ${t.kazaTotal}', style: const TextStyle(fontWeight: FontWeight.w600)),
                  ]),
                  const SizedBox(height: 4),
                  const Text('Kıldıkça eksiltin. Sayıya dokunarak doğrudan yazabilirsiniz.',
                      style: TextStyle(fontSize: 12, color: HuzurColors.muted)),
                  for (var i = 0; i < TrackerStore.kazaNames.length; i++)
                    Row(children: [
                      Expanded(child: Text(TrackerStore.kazaNames[i], style: const TextStyle(fontSize: 15))),
                      IconButton(
                        tooltip: '${TrackerStore.kazaNames[i]} kazası kıldım',
                        onPressed: t.kaza(i) > 0 ? () => t.setKaza(i, t.kaza(i) - 1) : null,
                        icon: const Icon(Icons.remove_circle_outline),
                      ),
                      TextButton(
                        onPressed: () => _editKaza(context, i),
                        child: Text('${t.kaza(i)}', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
                      ),
                      IconButton(
                        tooltip: '${TrackerStore.kazaNames[i]} kazası ekle',
                        onPressed: () => t.setKaza(i, t.kaza(i) + 1),
                        icon: const Icon(Icons.add_circle_outline),
                      ),
                    ]),
                ]),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _editKaza(BuildContext context, int i) async {
    final t = TrackerStore.instance;
    final ctrl = TextEditingController(text: '${t.kaza(i)}');
    final n = await showDialog<int>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text('${TrackerStore.kazaNames[i]} kazası'),
        content: TextField(
          controller: ctrl,
          autofocus: true,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(labelText: 'Borç sayısı'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c), child: const Text('Vazgeç')),
          FilledButton(onPressed: () => Navigator.pop(c, int.tryParse(ctrl.text)), child: const Text('Kaydet')),
        ],
      ),
    );
    if (n != null) await t.setKaza(i, n);
  }
}
