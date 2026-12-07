import 'dart:async';

import 'package:flutter/material.dart';
import 'package:hijri/hijri_calendar.dart';
import 'package:intl/intl.dart' show DateFormat;

import '../data/content.dart';
import '../services/notification_service.dart';
import '../services/prayer_service.dart';
import '../state/app_state.dart';
import '../state/tracker_store.dart';
import '../theme.dart';
import 'tracker_screen.dart';

const _hijriMonths = [
  'Muharrem', 'Safer', 'Rebiülevvel', 'Rebiülahir', 'Cemaziyelevvel', 'Cemaziyelahir',
  'Recep', 'Şaban', 'Ramazan', 'Şevval', 'Zilkade', 'Zilhicce',
];

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, required this.onOpenContent});
  final VoidCallback onOpenContent;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final s = AppState.instance;
  late Timer _timer;
  DateTime _now = DateTime.now();

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      final prev = _now;
      setState(() => _now = DateTime.now());
      // Gün değiştiyse widget ve bildirimleri yenile.
      if (prev.day != _now.day) s.refreshSideEffects();
    });
    s.addListener(_onState);
    TrackerStore.instance.addListener(_onState);
  }

  void _onState() => setState(() {});

  @override
  void dispose() {
    _timer.cancel();
    s.removeListener(_onState);
    TrackerStore.instance.removeListener(_onState);
    super.dispose();
  }

  Future<void> _silenceSheet(DateTime nextPrayer) async {
    final choice = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      builder: (c) => SafeArea(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          const Padding(
            padding: EdgeInsets.fromLTRB(20, 0, 20, 8),
            child: Text('Bildirimleri sustur', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
          ),
          ListTile(leading: const Icon(Icons.timer_outlined), title: const Text('1 saat'), onTap: () => Navigator.pop(c, '1h')),
          ListTile(leading: const Icon(Icons.timer_outlined), title: const Text('3 saat'), onTap: () => Navigator.pop(c, '3h')),
          ListTile(
            leading: const Icon(Icons.schedule),
            title: Text('Sıradaki vakit sonrasına kadar (${DateFormat.Hm().format(nextPrayer)})'),
            onTap: () => Navigator.pop(c, 'next'),
          ),
          ListTile(leading: const Icon(Icons.notifications_off_outlined), title: const Text('Ben açana kadar'), onTap: () => Navigator.pop(c, 'off')),
        ]),
      ),
    );
    final now = DateTime.now();
    switch (choice) {
      case '1h':
        await s.silence(now.add(const Duration(hours: 1)));
      case '3h':
        await s.silence(now.add(const Duration(hours: 3)));
      case 'next':
        await s.silence(nextPrayer.add(const Duration(minutes: 1)));
      case 'off':
        await s.silence(null);
    }
  }

  Future<void> _setup() async {
    await NotificationService.instance.requestPermissions();
    await s.refreshLocation();
  }

  @override
  Widget build(BuildContext context) {
    if (!s.hasLocation) return _LocationPrompt(onTap: _setup, busy: s.locating, error: s.locationError);

    final today = DateTime(_now.year, _now.month, _now.day);
    final times = s.timesFor(today);
    final next = PrayerService.next(times, s.timesFor(today.add(const Duration(days: 1))), _now);
    final current = PrayerService.current(times, _now);
    final left = next.time.difference(_now);
    final prevTime = current == null
        ? today
        : times.firstWhere((v) => v.vakit == current).time;
    final progress = (1 - left.inSeconds / next.time.difference(prevTime).inSeconds).clamp(0.0, 1.0);

    final hijri = HijriCalendar.fromDate(_now);
    final dateLine =
        '${DateFormat('EEEE, d MMMM', 'tr_TR').format(_now)} · ${hijri.hDay} ${_hijriMonths[hijri.hMonth - 1]} ${hijri.hYear}';

    final suggestion = suggestionFor(
      _now,
      beforeDhuhr: current == Vakit.imsak || current == Vakit.gunes,
      afterMaghrib: current == Vakit.aksam || current == Vakit.yatsi,
      afterIsha: current == Vakit.yatsi,
    );
    final verse = verseOfDay(_now);
    final tracker = TrackerStore.instance;
    final silent = s.isSilentNow;

    return RefreshIndicator(
      onRefresh: s.refreshLocation,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
        children: [
          Row(
            children: [
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(dateLine, style: const TextStyle(fontSize: 13, color: HuzurColors.muted)),
                  const SizedBox(height: 2),
                  const Text('Bulunduğunuz konum', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700)),
                ]),
              ),
              IconButton.outlined(
                tooltip: silent ? 'Sessiz modu kapat' : 'Sessize al',
                onPressed: silent ? s.unsilence : () => _silenceSheet(next.time),
                icon: Icon(silent ? Icons.notifications_off : Icons.notifications_none),
              ),
            ],
          ),
          if (silent) ...[
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.fromLTRB(14, 6, 6, 6),
              decoration: BoxDecoration(color: const Color(0xFFF6ECD7), borderRadius: BorderRadius.circular(14)),
              child: Row(children: [
                const Icon(Icons.notifications_off_outlined, size: 20, color: Color(0xFF6E4F12)),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    s.silentUntil == -1
                        ? 'Sessiz mod açık'
                        : 'Sessiz mod ${DateFormat.Hm().format(DateTime.fromMillisecondsSinceEpoch(s.silentUntil))}\'e kadar',
                    style: const TextStyle(fontWeight: FontWeight.w600, color: Color(0xFF6E4F12)),
                  ),
                ),
                TextButton(onPressed: s.unsilence, child: const Text('Kapat')),
              ]),
            ),
          ],
          const SizedBox(height: 14),
          _NextCard(name: next.vakit.label, at: DateFormat.Hm().format(next.time), left: left, progress: progress),
          const SizedBox(height: 14),
          GridView.count(
            crossAxisCount: 3,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 8,
            crossAxisSpacing: 8,
            childAspectRatio: 1.7,
            children: [
              for (final v in times)
                _TimeTile(
                  v: v,
                  active: v.vakit == current,
                  done: tracker.isDone(today, v.vakit),
                  onTap: v.vakit == Vakit.gunes || v.time.isAfter(_now)
                      ? null
                      : () => tracker.toggle(today, v.vakit),
                ),
            ],
          ),
          const SizedBox(height: 10),
          Card(
            child: ListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
              leading: const Icon(Icons.checklist, color: HuzurColors.accent),
              title: Text('Bugün ${tracker.doneCount(today)}/5 namaz kılındı',
                  style: const TextStyle(fontWeight: FontWeight.w600)),
              subtitle: Text('${tracker.streak(_now)} gün seri · ${tracker.kazaTotal} kaza borcu'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const TrackerScreen())),
            ),
          ),
          const SizedBox(height: 14),
          Card(
            child: InkWell(
              borderRadius: BorderRadius.circular(20),
              onTap: widget.onOpenContent,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(children: [
                      const Text('GÜNÜN AYETİ', style: sectionLabel),
                      const Spacer(),
                      Text(verse.ref, style: const TextStyle(fontSize: 12, color: HuzurColors.muted)),
                    ]),
                    const SizedBox(height: 6),
                    Text(verse.arabic, textDirection: TextDirection.rtl, textAlign: TextAlign.right, style: arabicStyle(24)),
                    Text(verse.meal, style: const TextStyle(fontSize: 15, height: 1.45)),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 10),
          Card(
            child: ListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              leading: const Icon(Icons.auto_stories_outlined, color: HuzurColors.accent),
              title: Text(suggestion.name, style: const TextStyle(fontWeight: FontWeight.w600)),
              subtitle: Text(suggestion.reason),
            ),
          ),
        ],
      ),
    );
  }
}

class _NextCard extends StatelessWidget {
  const _NextCard({required this.name, required this.at, required this.left, required this.progress});
  final String name, at;
  final Duration left;
  final double progress;

  @override
  Widget build(BuildContext context) {
    String two(int n) => n.toString().padLeft(2, '0');
    final countdown = '${two(left.inHours)}:${two(left.inMinutes % 60)}:${two(left.inSeconds % 60)}';
    const white = TextStyle(color: Colors.white);
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(color: HuzurColors.accent, borderRadius: BorderRadius.circular(22)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('Sıradaki vakit', style: white.copyWith(fontSize: 13, color: Colors.white70)),
          const SizedBox(height: 6),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(name, style: white.copyWith(fontSize: 30, fontWeight: FontWeight.w700)),
                Text('$at\'de', style: white.copyWith(fontSize: 15)),
              ]),
              const Spacer(),
              Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                Text(countdown,
                    style: white.copyWith(fontSize: 34, fontWeight: FontWeight.w600, fontFeatures: const [FontFeature.tabularFigures()])),
                Text('kaldı', style: white.copyWith(fontSize: 12, color: Colors.white70)),
              ]),
            ],
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(3),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 6,
              color: HuzurColors.goldBar,
              backgroundColor: Colors.white24,
            ),
          ),
        ],
      ),
    );
  }
}

class _TimeTile extends StatelessWidget {
  const _TimeTile({required this.v, required this.active, required this.done, this.onTap});
  final VakitTime v;
  final bool active, done;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: active ? HuzurColors.accentSoft : Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: active ? HuzurColors.accent : HuzurColors.line),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          child: Row(children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(v.vakit.label, style: const TextStyle(fontSize: 12, color: HuzurColors.muted)),
                  Text(DateFormat.Hm().format(v.time), style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
                ],
              ),
            ),
            if (done)
              const Icon(Icons.check_circle, size: 20, color: HuzurColors.accent, semanticLabel: 'kılındı')
            else if (onTap != null)
              const Icon(Icons.radio_button_unchecked, size: 20, color: HuzurColors.line, semanticLabel: 'kılınmadı'),
          ]),
        ),
      ),
    );
  }
}

class _LocationPrompt extends StatelessWidget {
  const _LocationPrompt({required this.onTap, required this.busy, this.error});
  final VoidCallback onTap;
  final bool busy;
  final String? error;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(28),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Icon(Icons.nightlight_round, size: 56, color: HuzurColors.accent),
          const SizedBox(height: 16),
          const Text('Huzur\'a hoş geldin',
              textAlign: TextAlign.center, style: TextStyle(fontSize: 24, fontWeight: FontWeight.w700)),
          const SizedBox(height: 8),
          const Text(
            'Namaz vakitlerini ve kıbleyi doğru hesaplamak için konumuna, vakitleri hatırlatmak için bildirim iznine ihtiyacımız var. Konumun cihazından çıkmaz.',
            textAlign: TextAlign.center,
            style: TextStyle(color: HuzurColors.muted, height: 1.4),
          ),
          if (error != null) ...[
            const SizedBox(height: 12),
            Text(error!, textAlign: TextAlign.center, style: const TextStyle(color: Color(0xFFB3261E))),
          ],
          const SizedBox(height: 24),
          FilledButton(
            onPressed: busy ? null : onTap,
            style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(52)),
            child: Text(busy ? 'Konum alınıyor…' : 'Başlayalım'),
          ),
        ],
      ),
    );
  }
}
