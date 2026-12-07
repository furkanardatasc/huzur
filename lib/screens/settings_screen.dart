import 'package:flutter/material.dart';

import '../data/audio_catalog.dart';
import '../data/content.dart';
import '../services/ads_service.dart';
import '../services/audio_service.dart';
import '../services/prayer_service.dart';
import '../services/widget_service.dart';
import '../state/app_state.dart';
import '../theme.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final s = AppState.instance;
    return ListenableBuilder(
      listenable: s,
      builder: (context, _) {
        Widget toggle(String title, String sub, bool value, void Function(bool) set) => SwitchListTile(
              title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
              subtitle: Text(sub),
              value: value,
              onChanged: (v) => s.update(() => set(v)),
            );

        String hm(int m) => '${(m ~/ 60).toString().padLeft(2, '0')}:${(m % 60).toString().padLeft(2, '0')}';
        String fmt(DateTime d) => hm(d.hour * 60 + d.minute);
        Future<int?> pickTime(int current) async {
          final t = await showTimePicker(
            context: context,
            initialTime: TimeOfDay(hour: current ~/ 60, minute: current % 60),
            builder: (c, child) => MediaQuery(
              data: MediaQuery.of(c).copyWith(alwaysUse24HourFormat: true),
              child: child!,
            ),
          );
          return t == null ? null : t.hour * 60 + t.minute;
        }

        Future<void> pickReciter() async {
          final id = await showModalBottomSheet<String>(
            context: context,
            showDragHandle: true,
            isScrollControlled: true,
            builder: (c) => SafeArea(
              child: ListView(shrinkWrap: true, children: [
                const Padding(
                  padding: EdgeInsets.fromLTRB(20, 0, 20, 8),
                  child: Text('Okuyan imam', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
                ),
                for (final r in reciters)
                  ListTile(
                    title: Text(r.name),
                    subtitle: Text(r.title),
                    trailing: r.id == s.reciter ? const Icon(Icons.check, color: HuzurColors.accent) : null,
                    onTap: () => Navigator.pop(c, r.id),
                  ),
              ]),
            ),
          );
          if (id != null) {
            await s.update(() => s.reciter = id);
            // Kısa bir örnek dinlet: Fâtiha 1
            await AudioService.instance.playVerse(const Verse('', '', 'Fâtiha 1', 1, 1, 1));
          }
        }

        Future<void> pin(bool prayer) async {
          final ok = await WidgetService.requestPin(prayer: prayer);
          if (!ok && context.mounted) {
            ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
              content: Text('Ana ekrana uzun basıp "Widget\'lar" menüsünden Huzur\'u ekleyebilirsiniz.'),
            ));
          }
        }

        return ListView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
          children: [
            const Text('Bildirimler', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700)),
            const SizedBox(height: 12),
            Card(
              child: Column(children: [
                toggle('Vakit bildirimleri', 'Her namaz vaktinde haber ver', s.notifyPrayers, (v) => s.notifyPrayers = v),
                toggle('Günün ayeti', 'Her sabah 08:00\'de', s.notifyAyah, (v) => s.notifyAyah = v),
                toggle('Cuma hatırlatması', 'Kehf Suresi ve salavat', s.notifyFriday, (v) => s.notifyFriday = v),
                toggle('Kerahat vakti uyarısı', 'Namaz kılınmayan vakitler', s.notifyKerahat, (v) => s.notifyKerahat = v),
                toggle('Bildirim sesi', 'Kapalıyken sadece titreşim', s.sound, (v) => s.sound = v),
              ]),
            ),
            const SizedBox(height: 12),
            Card(
              child: Column(children: [
                SwitchListTile(
                  title: const Text('Şimdi sessize al', style: TextStyle(fontWeight: FontWeight.w600)),
                  subtitle: Text(s.isSilentNow
                      ? (s.silentUntil == -1
                          ? 'Siz kapatana kadar sessiz'
                          : '${fmt(DateTime.fromMillisecondsSinceEpoch(s.silentUntil))}\'e kadar sessiz')
                      : 'Tüm bildirimleri hemen sustur'),
                  value: s.isSilentNow,
                  onChanged: (v) => v ? s.silence(null) : s.unsilence(),
                ),
                toggle('Sessiz saatler', 'Her gün bu aralıkta bildirim gönderme', s.quietHours, (v) => s.quietHours = v),
                if (s.quietHours)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                    child: Row(children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () async {
                            final t = await pickTime(s.quietStart);
                            if (t != null) await s.update(() => s.quietStart = t);
                          },
                          child: Text('Başlangıç  ${hm(s.quietStart)}'),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () async {
                            final t = await pickTime(s.quietEnd);
                            if (t != null) await s.update(() => s.quietEnd = t);
                          },
                          child: Text('Bitiş  ${hm(s.quietEnd)}'),
                        ),
                      ),
                    ]),
                  ),
              ]),
            ),
            const SizedBox(height: 12),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  const Text('Vakitten önce hatırlat', style: TextStyle(fontWeight: FontWeight.w600)),
                  const SizedBox(height: 10),
                  SegmentedButton<int>(
                    showSelectedIcon: false,
                    segments: const [
                      ButtonSegment(value: 0, label: Text('Yok')),
                      ButtonSegment(value: 10, label: Text('10 dk')),
                      ButtonSegment(value: 15, label: Text('15 dk')),
                      ButtonSegment(value: 30, label: Text('30 dk')),
                    ],
                    selected: {s.minutesBefore},
                    onSelectionChanged: (v) => s.update(() => s.minutesBefore = v.first),
                  ),
                ]),
              ),
            ),
            const SizedBox(height: 24),
            const Text('Sesler', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700)),
            const SizedBox(height: 12),
            Card(
              child: Column(children: [
                ListTile(
                  leading: const Icon(Icons.record_voice_over_outlined, color: HuzurColors.accent),
                  title: const Text('Okuyan imam', style: TextStyle(fontWeight: FontWeight.w600)),
                  subtitle: Text('${reciterById(s.reciter).name} · ${reciterById(s.reciter).title}'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: pickReciter,
                ),
                ListTile(
                  leading: const Icon(Icons.campaign_outlined, color: HuzurColors.accent),
                  title: const Text('Vakit bildirimi sesi', style: TextStyle(fontWeight: FontWeight.w600)),
                  subtitle: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    DropdownButton<String>(
                      value: ezanById(s.ezanSound).id,
                      isExpanded: true,
                      isDense: true,
                      underline: const SizedBox(),
                      items: [
                        for (final e in ezanSounds) DropdownMenuItem(value: e.id, child: Text(e.name)),
                      ],
                      onChanged: (v) => s.update(() => s.ezanSound = v!),
                    ),
                    if (ezanSounds.length == 1)
                      const Padding(
                        padding: EdgeInsets.only(top: 4),
                        child: Text('Ezan kayıtları eklenince burada seçilebilir', style: TextStyle(fontSize: 12)),
                      ),
                  ]),
                ),
              ]),
            ),
            const SizedBox(height: 24),
            const Text('Vakitler ve widget', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700)),
            const SizedBox(height: 12),
            Card(
              child: Column(children: [
                ListTile(
                  title: const Text('Hesaplama yöntemi', style: TextStyle(fontWeight: FontWeight.w600)),
                  trailing: DropdownButton<String>(
                    value: s.method,
                    underline: const SizedBox(),
                    items: [
                      for (final e in calculationMethods.entries) DropdownMenuItem(value: e.key, child: Text(e.value)),
                    ],
                    onChanged: (v) => s.update(() => s.method = v!),
                  ),
                ),
                ListTile(
                  title: const Text('Widget içeriği', style: TextStyle(fontWeight: FontWeight.w600)),
                  trailing: DropdownButton<String>(
                    value: s.widgetContent,
                    underline: const SizedBox(),
                    items: const [
                      DropdownMenuItem(value: 'ayet', child: Text('Ayet')),
                      DropdownMenuItem(value: 'hadis', child: Text('Hadis')),
                      DropdownMenuItem(value: 'karisik', child: Text('Karışık')),
                    ],
                    onChanged: (v) => s.update(() => s.widgetContent = v!),
                  ),
                ),
                ListTile(
                  leading: const Icon(Icons.timer_outlined, color: HuzurColors.accent),
                  title: const Text('Vakit widget\'ını ana ekrana ekle'),
                  onTap: () => pin(true),
                ),
                ListTile(
                  leading: const Icon(Icons.format_quote_outlined, color: HuzurColors.accent),
                  title: const Text('Ayet/hadis widget\'ını ana ekrana ekle'),
                  onTap: () => pin(false),
                ),
                ListTile(
                  leading: const Icon(Icons.my_location, color: HuzurColors.accent),
                  title: const Text('Konumu yenile'),
                  subtitle: s.hasLocation
                      ? Text('${s.lat!.toStringAsFixed(3)}, ${s.lng!.toStringAsFixed(3)}')
                      : const Text('Konum yok'),
                  trailing: s.locating ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2)) : null,
                  onTap: s.refreshLocation,
                ),
              ]),
            ),
            FutureBuilder<bool>(
              future: AdsService.instance.privacyOptionsRequired(),
              builder: (context, snap) => snap.data == true
                  ? Card(
                      margin: const EdgeInsets.only(top: 12),
                      child: ListTile(
                        leading: const Icon(Icons.privacy_tip_outlined, color: HuzurColors.accent),
                        title: const Text('Reklam gizlilik tercihleri'),
                        onTap: AdsService.instance.showPrivacyOptions,
                      ),
                    )
                  : const SizedBox.shrink(),
            ),
            const SizedBox(height: 16),
            const Text(
              'Vakitler cihazda astronomik olarak hesaplanır; resmi takvimle 1-2 dakika fark olabilir.',
              style: TextStyle(fontSize: 12, color: HuzurColors.muted),
            ),
          ],
        );
      },
    );
  }
}
