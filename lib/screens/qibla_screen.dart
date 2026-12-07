import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_compass/flutter_compass.dart';

import '../services/prayer_service.dart';
import '../state/app_state.dart';
import '../theme.dart';

class QiblaScreen extends StatelessWidget {
  const QiblaScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final s = AppState.instance;
    return ListenableBuilder(
      listenable: s,
      builder: (context, _) {
        if (!s.hasLocation) {
          return const Center(
            child: Padding(
              padding: EdgeInsets.all(28),
              child: Text('Kıble yönü için önce Vakitler sekmesinden konum izni verin.', textAlign: TextAlign.center),
            ),
          );
        }
        final qibla = PrayerService.qiblaDirection(s.lat!, s.lng!);
        final km = PrayerService.distanceToKaabaKm(s.lat!, s.lng!);
        final events = FlutterCompass.events;
        if (events == null) return const _NoSensor();
        return StreamBuilder<CompassEvent>(
          stream: events,
          builder: (context, snap) {
            final heading = snap.data?.heading;
            if (snap.hasError) return const _NoSensor();
            if (heading == null) {
              return const Center(child: CircularProgressIndicator());
            }
            // Kıbleye göre sapma: -180..180
            final diff = ((qibla - heading + 540) % 360) - 180;
            final aligned = diff.abs() < 5;
            return _Compass(heading: heading, qibla: qibla, diff: diff, aligned: aligned, km: km);
          },
        );
      },
    );
  }
}

class _Compass extends StatelessWidget {
  const _Compass({required this.heading, required this.qibla, required this.diff, required this.aligned, required this.km});
  final double heading, qibla, diff, km;
  final bool aligned;

  @override
  Widget build(BuildContext context) {
    double rad(double d) => d * math.pi / 180;
    final arrowColor = aligned ? const Color(0xFF1F7A57) : HuzurColors.gold;
    final status = aligned
        ? 'Kıbleye dönüksünüz'
        : '${diff > 0 ? 'Sağa' : 'Sola'} doğru ${diff.abs().round()}° dönün';

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        const Text('Kıble', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700)),
        const Text('Telefonu düz tutun. Ok yeşile dönünce kıbleye bakıyorsunuz.',
            style: TextStyle(fontSize: 13, color: HuzurColors.muted)),
        const SizedBox(height: 28),
        Center(
          child: SizedBox(
            width: 300,
            height: 300,
            child: Stack(
              alignment: Alignment.center,
              children: [
                // Kadran: kuzeyi göstermek için telefonun yönünün tersine döner.
                Transform.rotate(
                  angle: rad(-heading),
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                      border: Border.all(color: HuzurColors.line),
                    ),
                    child: const Stack(children: [
                      Align(alignment: Alignment(0, -0.85), child: Text('K', style: TextStyle(fontWeight: FontWeight.w700, color: Color(0xFFB3261E)))),
                      Align(alignment: Alignment(0.85, 0), child: Text('D', style: TextStyle(fontWeight: FontWeight.w700, color: HuzurColors.muted))),
                      Align(alignment: Alignment(0, 0.85), child: Text('G', style: TextStyle(fontWeight: FontWeight.w700, color: HuzurColors.muted))),
                      Align(alignment: Alignment(-0.85, 0), child: Text('B', style: TextStyle(fontWeight: FontWeight.w700, color: HuzurColors.muted))),
                    ]),
                  ),
                ),
                // Kıble oku
                Transform.rotate(
                  angle: rad(diff),
                  child: Icon(Icons.navigation, size: 170, color: arrowColor),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 24),
        Center(child: Text('${qibla.round()}°', style: const TextStyle(fontSize: 44, fontWeight: FontWeight.w700))),
        Center(
          child: Text('Kâbe\'ye uzaklık: ${km.round()} km', style: const TextStyle(color: HuzurColors.muted)),
        ),
        const SizedBox(height: 20),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          decoration: BoxDecoration(
            color: aligned ? HuzurColors.accentSoft : const Color(0xFFF6ECD7),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Row(children: [
            Icon(aligned ? Icons.check_circle_outline : Icons.rotate_right, color: aligned ? const Color(0xFF165C40) : const Color(0xFF6E4F12)),
            const SizedBox(width: 12),
            Text(status,
                style: TextStyle(fontWeight: FontWeight.w600, fontSize: 15, color: aligned ? const Color(0xFF165C40) : const Color(0xFF6E4F12))),
          ]),
        ),
        const SizedBox(height: 12),
        const Text(
          'Pusula sapıyorsa telefonu havada 8 çizerek kalibre edin; metal ve mıknatıslardan uzak durun.',
          style: TextStyle(fontSize: 12, color: HuzurColors.muted),
        ),
      ],
    );
  }
}

class _NoSensor extends StatelessWidget {
  const _NoSensor();

  @override
  Widget build(BuildContext context) => const Center(
        child: Padding(
          padding: EdgeInsets.all(28),
          child: Text('Bu cihazda pusula sensörü bulunamadı.', textAlign: TextAlign.center),
        ),
      );
}
