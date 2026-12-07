import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../data/audio_catalog.dart';
import '../data/content.dart';
import '../services/audio_service.dart';
import '../services/widget_service.dart';
import '../state/app_state.dart';
import '../theme.dart';

class ContentScreen extends StatefulWidget {
  const ContentScreen({super.key});

  @override
  State<ContentScreen> createState() => _ContentScreenState();
}

class _ContentScreenState extends State<ContentScreen> {
  Mood? _mood;
  int _i = 0;

  void _snack(String msg) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));

  final audio = AudioService.instance;
  String? _shownError;

  @override
  void initState() {
    super.initState();
    audio.addListener(_onAudio);
  }

  @override
  void dispose() {
    audio.removeListener(_onAudio);
    super.dispose();
  }

  void _onAudio() {
    if (!mounted) return;
    setState(() {});
    if (audio.error != null && audio.error != _shownError) {
      _shownError = audio.error;
      _snack(audio.error!);
    }
  }

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final reciter = reciterById(AppState.instance.reciter);
    final list = _mood == null ? [verseOfDay(now)] : versesFor(_mood!);
    final verse = list[_i % list.length];
    final dua = duaOfDay(now);
    final hadith = hadithOfDay(now);

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
      children: [
        const Text('Bugün nasıl hissediyorsun?', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700)),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final m in Mood.values)
              ChoiceChip(
                label: Text(m.label),
                selected: _mood == m,
                onSelected: (on) => setState(() {
                  _mood = on ? m : null;
                  _i = 0;
                }),
              ),
          ],
        ),
        const SizedBox(height: 14),
        _VerseCard(
          label: _mood == null ? 'GÜNÜN AYETİ' : 'SANA ÖZEL AYET',
          verse: verse,
          actions: [
            _PlayButton(
              playing: audio.playing == AudioService.keyOfVerse(verse),
              onPressed: () => audio.playVerse(verse),
            ),
            if (list.length > 1)
              IconButton(
                tooltip: 'Başka bir ayet',
                onPressed: () => setState(() => _i++),
                icon: const Icon(Icons.refresh),
              ),
            IconButton(
              tooltip: 'Kopyala',
              onPressed: () async {
                await Clipboard.setData(ClipboardData(text: '${verse.arabic}\n\n${verse.meal}\n(${verse.ref})'));
                _snack('Ayet kopyalandı');
              },
              icon: const Icon(Icons.copy_outlined),
            ),
            FilledButton.tonalIcon(
              onPressed: () async {
                await WidgetService.pinVerse(verse);
                _snack('Ana ekran widget\'ında bugün bu ayet gösterilecek');
              },
              icon: const Icon(Icons.widgets_outlined),
              label: const Text('Widget\'ta göster'),
            ),
          ],
        ),
        Padding(
          padding: const EdgeInsets.only(top: 6, left: 4),
          child: Text('Okuyan: ${reciter.name} (${reciter.title}) · Ayarlar\'dan değiştirebilirsiniz',
              style: const TextStyle(fontSize: 12, color: HuzurColors.muted)),
        ),
        const SizedBox(height: 12),
        _VerseCard(
          label: 'GÜNÜN DUASI',
          verse: dua,
          arabicSize: 20,
          actions: [
            _PlayButton(
              playing: audio.playing == AudioService.keyOfVerse(dua),
              onPressed: () => audio.playVerse(dua),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(children: [
                  const Text('GÜNÜN HADİSİ', style: sectionLabel),
                  const Spacer(),
                  Text(hadith.source, style: const TextStyle(fontSize: 12, color: HuzurColors.muted)),
                ]),
                const SizedBox(height: 6),
                Text(hadith.arabic,
                    textDirection: TextDirection.rtl, textAlign: TextAlign.right, style: arabicStyle(20)),
                Text(hadith.text, style: const TextStyle(fontSize: 15, height: 1.45)),
                const SizedBox(height: 4),
                Row(children: [
                  const Expanded(
                    child: Text('Cihazın Arapça sesiyle okunur',
                        style: TextStyle(fontSize: 12, color: HuzurColors.muted)),
                  ),
                  _PlayButton(
                    playing: audio.playing == AudioService.keyOfHadith(hadith),
                    onPressed: () => audio.playHadith(hadith),
                  ),
                ]),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _PlayButton extends StatelessWidget {
  const _PlayButton({required this.playing, required this.onPressed});
  final bool playing;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => IconButton.filledTonal(
        tooltip: playing ? 'Durdur' : 'Dinle',
        onPressed: onPressed,
        icon: Icon(playing ? Icons.stop : Icons.play_arrow),
      );
}

class _VerseCard extends StatelessWidget {
  const _VerseCard({required this.label, required this.verse, this.actions = const [], this.arabicSize = 26});
  final String label;
  final Verse verse;
  final List<Widget> actions;
  final double arabicSize;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(children: [
              Text(label, style: sectionLabel),
              const Spacer(),
              Text(verse.ref, style: const TextStyle(fontSize: 12, color: HuzurColors.muted)),
            ]),
            const SizedBox(height: 6),
            Text(verse.arabic,
                textDirection: TextDirection.rtl, textAlign: TextAlign.right, style: arabicStyle(arabicSize)),
            const SizedBox(height: 4),
            Text(verse.meal, style: const TextStyle(fontSize: 16, height: 1.45)),
            if (actions.isNotEmpty) ...[
              const SizedBox(height: 8),
              Row(mainAxisAlignment: MainAxisAlignment.end, children: actions),
            ],
          ],
        ),
      ),
    );
  }
}
