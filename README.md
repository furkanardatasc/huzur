# Huzur

Namaz vakitleri, kıble, günlük ayet/dua/hadis önerisi, bildirimler ve ana ekran widget'ları sunan Flutter uygulaması (v1).

## Çalıştırma

```powershell
flutter pub get
flutter run
```

Android telefonunuzu USB ile bağlayıp (Geliştirici seçenekleri → USB hata ayıklama) ya da Android Studio'daki bir emülatörle çalıştırabilirsiniz.

## Klasör yapısı

| Yol | İçerik |
| --- | --- |
| `lib/main.dart` | Uygulama girişi, alt menü (Vakitler, Kıble, İçerik, Ayarlar) |
| `lib/state/app_state.dart` | Ayarlar + konum; değişince bildirim ve widget'ı yeniler |
| `lib/services/prayer_service.dart` | Vakit ve kıble hesabı (`adhan` paketi, internetsiz) |
| `lib/services/notification_service.dart` | 7 günlük vakit, ön hatırlatma, günün ayeti, Cuma ve kerahat bildirimleri |
| `lib/services/widget_service.dart` | Ana ekran widget'larına veri yazar |
| `lib/data/content.dart` | Ayet, dua, hadis listeleri; ruh hâline ve vakte göre öneri |
| `lib/screens/` | Ekranlar: Vakitler, Kıble, İçerik, Zikir, Ayarlar, Namaz takibi |
| `android/app/src/main/kotlin/com/huzur/huzur/` | Android widget'ları (canlı geri sayım + ayet/hadis) |

## Reklamlar (Google AdMob)

Kod `lib/services/ads_service.dart` ve `lib/widgets/ad_banner.dart` içinde.

**Nerede görünür:** Yalnızca İçerik ve Ayarlar sekmelerinin altında, küçük bir banner olarak. Vakitler, Kıble ve Zikir ekranları reklamsızdır. Tam ekran reklam ve bildirimde reklam yoktur. İçerik derecesi "G" (genel izleyici) olarak sınırlandırılmıştır.

**Şu an TEST kimlikleri kullanılıyor.** Bunlar gelir getirmez. Yayından önce:

1. [admob.google.com](https://admob.google.com) adresinde hesap açın ve uygulamayı ekleyin (Android ve iOS ayrı ayrı).
2. Bir **Banner** reklam birimi oluşturun.
3. Kimlikleri değiştirin:
   - Uygulama kimliği (`~` içeren): `android/app/src/main/AndroidManifest.xml` ve `ios/Runner/Info.plist`
   - Reklam birimi kimliği (`/` içeren): `lib/services/ads_service.dart`
4. AdMob → **Engelleme denetimleri** bölümünde şu hassas kategorileri engelleyin: kumar, alkol, flört, cinsellik, astroloji/fal, faizli kredi ve kripto. Bunlar dini bir uygulamada görünürse ciddi şikâyet ve kötü yorum alırsınız.
5. AdMob → **Gizlilik ve mesajlar** bölümünde GDPR mesajını oluşturun. Uygulama izin formunu gerekli bölgelerde kendisi gösterir; Ayarlar'a da "Reklam gizlilik tercihleri" satırı otomatik eklenir.
6. Google Play Console'da "Reklam içeriyor" kutusunu işaretleyin. Gizlilik politikasında AdMob kullanıldığını yazın.

> Kendi reklamlarınıza asla kendiniz tıklamayın. Geliştirme sırasında test kimliklerini kullanın; aksi halde AdMob hesabı kapatılabilir.

## Bilinen sınırlar / sıradaki adımlar

- **İçerik denetimi:** Yayın öncesi tüm ayet, meal, dua ve hadis kaynaklarını bir ilahiyatçıya kontrol ettirin.
- **iOS widget'ı:** WidgetKit eklentisi gerektirir ve yalnızca Mac + Xcode ile eklenebilir. Android widget'ları hazır.
- **Ezan sesi:** Şu an sistemin bildirim sesi çalar. Özel ezan sesi için `android/app/src/main/res/raw/` altına ses dosyası eklenmeli.
- **Yazı tipleri:** `google_fonts` ilk açılışta internetten indirir. Tamamen çevrimdışı çalışma için yazı tiplerini `assets/` içine koyun.
- **Şehir adı:** Ana ekranda "Bulunduğunuz konum" yazar. Şehir adı için `geocoding` paketi eklenebilir.
