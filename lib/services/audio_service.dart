import 'package:flutter/foundation.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:just_audio/just_audio.dart';

import '../data/audio_catalog.dart';
import '../data/content.dart';
import '../state/app_state.dart';

/// Ayet/dua okuması (seçili imamın sesiyle, internetten akış) ve
/// hadislerin cihazın Arapça sesiyle okunması.
class AudioService extends ChangeNotifier {
  AudioService._() {
    _player.playerStateStream.listen((s) {
      if (s.processingState == ProcessingState.completed) _setPlaying(null);
    });
    _tts.setCompletionHandler(() => _setPlaying(null));
    _tts.setCancelHandler(() => _setPlaying(null));
  }
  static final instance = AudioService._();

  final _player = AudioPlayer();
  final _tts = FlutterTts();

  /// Şu an çalan içeriğin anahtarı (kartlardaki oynat/durdur düğmesi için).
  String? playing;
  String? error;

  void _setPlaying(String? key) {
    playing = key;
    notifyListeners();
  }

  static String keyOfVerse(Verse v) => 'v:${v.surah}:${v.from}';
  static String keyOfHadith(Hadith h) => 'h:${h.source}';

  Future<void> stop() async {
    await _player.stop();
    await _tts.stop();
    _setPlaying(null);
  }

  Future<void> playVerse(Verse v) async {
    final key = keyOfVerse(v);
    if (playing == key) return stop();
    await stop();
    error = null;
    final r = reciterById(AppState.instance.reciter);
    try {
      _setPlaying(key);
      await _player.setAudioSources([
        for (var a = v.from; a <= v.to; a++) AudioSource.uri(Uri.parse(r.urlFor(v.surah, a))),
      ]);
      await _player.play();
    } catch (e) {
      debugPrint('Okuma başlatılamadı: $e');
      error = 'Ses yüklenemedi. İnternet bağlantınızı kontrol edin.';
      _setPlaying(null);
    }
  }

  Future<void> playHadith(Hadith h) async {
    final key = keyOfHadith(h);
    if (playing == key) return stop();
    await stop();
    error = null;
    final ok = await _tts.isLanguageAvailable('ar-SA') == true;
    if (!ok) {
      error = 'Cihazda Arapça ses paketi yok. Ayarlar › Metin okuma bölümünden indirebilirsiniz.';
      notifyListeners();
      return;
    }
    await _tts.setLanguage('ar-SA');
    await _tts.setSpeechRate(0.4);
    _setPlaying(key);
    await _tts.speak(h.arabic);
  }
}
