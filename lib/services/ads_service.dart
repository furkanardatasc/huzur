import 'dart:async';
import 'dart:io' show Platform;

import 'package:flutter/foundation.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

/// Google AdMob reklamları.
///
/// Kurallar (bilerek seçildi):
/// - Reklam yalnızca İçerik ve Ayarlar ekranlarının altında, küçük banner olarak.
/// - Vakitler, Kıble ve Zikir ekranlarında, bildirimlerde ve tam ekran reklam yok.
/// - İçerik derecesi "G" (genel izleyici). Kumar, alkol, flört vb. kategorileri
///   AdMob panelinden ayrıca engelleyin (README → Reklamlar).
class AdsService {
  AdsService._();
  static final instance = AdsService._();

  // ---- Reklam birimi kimlikleri --------------------------------------------
  // Şu an Google'ın resmî TEST kimlikleri kullanılıyor; test reklamı gösterir,
  // gelir getirmez. Yayından önce AdMob panelindeki kendi kimliklerinizle
  // değiştirin (uygulama kimliği de AndroidManifest.xml ve Info.plist'te).
  static const _androidBanner = 'ca-app-pub-3940256099942544/9214589741';
  static const _iosBanner = 'ca-app-pub-3940256099942544/2435281174';

  static String get bannerUnitId => Platform.isIOS ? _iosBanner : _androidBanner;

  /// Reklam gösterilebilir mi (SDK hazır ve kullanıcı izni uygun).
  final ready = ValueNotifier<bool>(false);

  bool get _supported => !kIsWeb && (Platform.isAndroid || Platform.isIOS);

  /// Açılışta bir kez çağrılır. Uygulamanın açılışını bekletmez.
  Future<void> init() async {
    if (!_supported) return;
    try {
      await _gatherConsent();
      if (!await ConsentInformation.instance.canRequestAds()) return;
      await MobileAds.instance.updateRequestConfiguration(
        RequestConfiguration(maxAdContentRating: MaxAdContentRating.g),
      );
      await MobileAds.instance.initialize();
      ready.value = true;
    } catch (e) {
      debugPrint('Reklam başlatılamadı: $e');
    }
  }

  /// AB/İngiltere gibi izin gereken bölgelerde Google'ın izin formunu gösterir.
  Future<void> _gatherConsent() {
    final done = Completer<void>();
    ConsentInformation.instance.requestConsentInfoUpdate(
      ConsentRequestParameters(),
      () => ConsentForm.loadAndShowConsentFormIfRequired((_) {
        if (!done.isCompleted) done.complete();
      }),
      (_) {
        if (!done.isCompleted) done.complete();
      },
    );
    return done.future;
  }

  /// Kullanıcının izin tercihlerini yeniden açabilmesi gerekiyor mu (Ayarlar'da gösterilir).
  Future<bool> privacyOptionsRequired() async {
    if (!_supported) return false;
    return await ConsentInformation.instance.getPrivacyOptionsRequirementStatus() ==
        PrivacyOptionsRequirementStatus.required;
  }

  void showPrivacyOptions() => ConsentForm.showPrivacyOptionsForm((_) {});
}
