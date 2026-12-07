// Ses kaynakları.

class Reciter {
  final String id;
  final String name;
  final String title;

  /// everyayah.com'daki klasör adı (https://everyayah.com/data/recitations.js).
  final String folder;
  const Reciter(this.id, this.name, this.title, this.folder);

  /// Bir ayetin MP3 adresi, ör. .../094005.mp3
  String urlFor(int surah, int ayah) =>
      'https://everyayah.com/data/$folder/${surah.toString().padLeft(3, '0')}${ayah.toString().padLeft(3, '0')}.mp3';
}

const reciters = <Reciter>[
  Reciter('sudais', 'Abdurrahman es-Sudais', 'Kâbe imamı', 'Abdurrahmaan_As-Sudais_192kbps'),
  Reciter('shuraim', 'Suud eş-Şureym', 'Kâbe imamı', 'Saood_ash-Shuraym_128kbps'),
  Reciter('muaiqly', 'Maher el-Muaykılî', 'Kâbe imamı', 'MaherAlMuaiqly128kbps'),
  Reciter('dossari', 'Yasir ed-Devserî', 'Kâbe imamı', 'Yasser_Ad-Dussary_128kbps'),
  Reciter('juhany', 'Abdullah el-Cuhenî', 'Kâbe imamı', 'Abdullaah_3awwaad_Al-Juhaynee_128kbps'),
  Reciter('budair', 'Salah el-Büdeyr', 'Mescid-i Nebevî imamı', 'Salah_Al_Budair_128kbps'),
];

Reciter reciterById(String id) => reciters.firstWhere((r) => r.id == id, orElse: () => reciters.first);

class EzanSound {
  final String id;
  final String name;

  /// android/app/src/main/res/raw/ altındaki dosya adı (uzantısız). null = sistem sesi.
  final String? raw;
  const EzanSound(this.id, this.name, this.raw);
}

/// Bildirimde çalacak ezan sesleri.
///
/// Yeni ses eklemek için: lisanslı bir ezan kaydını (mp3/ogg, küçük harf,
/// ör. ezan_mekke.mp3) android/app/src/main/res/raw/ klasörüne koyun ve
/// buraya bir satır ekleyin. Dosyası olmayan ses listelenmemelidir.
const ezanSounds = <EzanSound>[
  EzanSound('sistem', 'Telefonun bildirim sesi', null),
];

EzanSound ezanById(String id) => ezanSounds.firstWhere((e) => e.id == id, orElse: () => ezanSounds.first);
