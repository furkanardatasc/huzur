import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../data/content.dart';
import '../state/zikir_store.dart';
import '../theme.dart';

class ZikirScreen extends StatelessWidget {
  const ZikirScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final z = ZikirStore.instance;
    return ListenableBuilder(
      listenable: z,
      builder: (context, _) {
        final cur = z.selected;
        final count = z.today(cur.id);
        final round = cur.target > 0 ? count % cur.target : count;
        final rounds = cur.target > 0 ? count ~/ cur.target : 0;
        final progress = cur.target > 0 ? round / cur.target : 0.0;

        Future<void> tap() async {
          await z.add(cur.id, 1);
          final now = z.today(cur.id);
          if (cur.target > 0 && now % cur.target == 0) {
            HapticFeedback.heavyImpact();
            if (context.mounted) {
              ScaffoldMessenger.of(context)
                ..hideCurrentSnackBar()
                ..showSnackBar(SnackBar(content: Text('${cur.name}: ${cur.target} tamamlandı')));
            }
          } else {
            HapticFeedback.selectionClick();
          }
        }

        return ListView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
          children: [
            Row(children: [
              const Expanded(child: Text('Zikirmatik', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700))),
              TextButton.icon(
                onPressed: () => _addCustomDialog(context),
                icon: const Icon(Icons.add),
                label: const Text('Zikir ekle'),
              ),
            ]),
            const SizedBox(height: 8),
            SizedBox(
              height: 44,
              child: ListView(
                scrollDirection: Axis.horizontal,
                children: [
                  for (final item in z.all)
                    Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: GestureDetector(
                        onLongPress: item.id.startsWith('ozel_') ? () => _confirmRemove(context, item) : null,
                        child: ChoiceChip(
                          label: Text(item.name),
                          selected: item.id == cur.id,
                          onSelected: (_) => z.select(item.id),
                        ),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            Center(
              child: Semantics(
                button: true,
                label: '${cur.name} say, şu an $count',
                child: GestureDetector(
                  onTap: tap,
                  child: SizedBox(
                    width: 280,
                    height: 280,
                    child: Stack(alignment: Alignment.center, children: [
                      SizedBox.expand(
                        child: CircularProgressIndicator(
                          value: cur.target > 0 ? progress : null,
                          strokeWidth: 10,
                          color: HuzurColors.accent,
                          backgroundColor: HuzurColors.line,
                        ),
                      ),
                      Container(
                        width: 250,
                        height: 250,
                        decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
                        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                          if (cur.arabic.isNotEmpty)
                            Text(cur.arabic, textDirection: TextDirection.rtl, style: arabicStyle(22)),
                          Text('$round',
                              style: const TextStyle(fontSize: 64, fontWeight: FontWeight.w700, height: 1.1,
                                  fontFeatures: [FontFeature.tabularFigures()])),
                          Text(cur.target > 0 ? '/ ${cur.target}${rounds > 0 ? '  ·  $rounds tur' : ''}' : 'hedefsiz',
                              style: const TextStyle(color: HuzurColors.muted)),
                          const SizedBox(height: 6),
                          const Text('Dokun ve say', style: TextStyle(fontSize: 12, color: HuzurColors.muted)),
                        ]),
                      ),
                    ]),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 20),
            Row(children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: count > 0 ? () => z.add(cur.id, -1) : null,
                  icon: const Icon(Icons.undo),
                  label: const Text('Geri al'),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: FilledButton.icon(
                  onPressed: () => _manualDialog(context, cur),
                  icon: const Icon(Icons.edit_outlined),
                  label: const Text('Elle gir'),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: count > 0 ? () => _confirmReset(context, cur) : null,
                  icon: const Icon(Icons.restart_alt),
                  label: const Text('Sıfırla'),
                ),
              ),
            ]),
            const SizedBox(height: 20),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(children: [
                  _Stat('Bugün', '$count'),
                  _Stat('Toplam', '${z.total(cur.id)}'),
                  _Stat('Bugün tüm zikirler', '${z.todayAll}'),
                ]),
              ),
            ),
          ],
        );
      },
    );
  }

  Future<void> _manualDialog(BuildContext context, Zikr cur) async {
    final ctrl = TextEditingController();
    final n = await showDialog<int>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text('${cur.name} — elle ekle'),
        content: TextField(
          controller: ctrl,
          autofocus: true,
          keyboardType: TextInputType.number,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          decoration: const InputDecoration(labelText: 'Çektiğin sayı', hintText: 'ör. 100'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c), child: const Text('Vazgeç')),
          FilledButton(onPressed: () => Navigator.pop(c, int.tryParse(ctrl.text)), child: const Text('Ekle')),
        ],
      ),
    );
    if (n != null && n > 0) await ZikirStore.instance.add(cur.id, n);
  }

  Future<void> _addCustomDialog(BuildContext context) async {
    final name = TextEditingController();
    final target = TextEditingController(text: '33');
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('Yeni zikir'),
        content: Column(mainAxisSize: MainAxisSize.min, children: [
          TextField(
            controller: name,
            autofocus: true,
            textCapitalization: TextCapitalization.sentences,
            decoration: const InputDecoration(labelText: 'Zikir adı', hintText: 'ör. Hasbünallah'),
          ),
          const SizedBox(height: 8),
          TextField(
            controller: target,
            keyboardType: TextInputType.number,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            decoration: const InputDecoration(labelText: 'Hedef sayı (0 = hedefsiz)'),
          ),
        ]),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('Vazgeç')),
          FilledButton(onPressed: () => Navigator.pop(c, true), child: const Text('Ekle')),
        ],
      ),
    );
    if (ok == true && name.text.trim().isNotEmpty) {
      await ZikirStore.instance.addCustom(name.text.trim(), int.tryParse(target.text) ?? 0);
    }
  }

  Future<void> _confirmReset(BuildContext context, Zikr cur) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('Bugünkü sayı sıfırlansın mı?'),
        content: Text('${cur.name} için bugünkü ${ZikirStore.instance.today(cur.id)} sayısı silinir.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('Vazgeç')),
          FilledButton(onPressed: () => Navigator.pop(c, true), child: const Text('Sıfırla')),
        ],
      ),
    );
    if (ok == true) await ZikirStore.instance.resetToday(cur.id);
  }

  Future<void> _confirmRemove(BuildContext context, Zikr z) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text('"${z.name}" silinsin mi?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('Vazgeç')),
          FilledButton(onPressed: () => Navigator.pop(c, true), child: const Text('Sil')),
        ],
      ),
    );
    if (ok == true) await ZikirStore.instance.removeCustom(z.id);
  }
}

class _Stat extends StatelessWidget {
  const _Stat(this.label, this.value);
  final String label, value;

  @override
  Widget build(BuildContext context) => Expanded(
        child: Column(children: [
          Text(value, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700)),
          Text(label, textAlign: TextAlign.center, style: const TextStyle(fontSize: 12, color: HuzurColors.muted)),
        ]),
      );
}
