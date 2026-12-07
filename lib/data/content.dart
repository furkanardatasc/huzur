// Uygulamadaki ayet, dua, hadis ve sure önerileri.
//
// ÖNEMLİ: Yayına çıkmadan önce tüm metinler, mealler ve kaynaklar
// yetkili bir din görevlisi / ilahiyatçı tarafından kontrol edilmelidir.

enum Mood { sikinti, kaygi, sukur, yorgun, yalniz }

extension MoodLabel on Mood {
  String get label => switch (this) {
        Mood.sikinti => 'Sıkıntılı',
        Mood.kaygi => 'Kaygılı',
        Mood.sukur => 'Şükür dolu',
        Mood.yorgun => 'Yorgun',
        Mood.yalniz => 'Yalnız',
      };
}

/// Kur'an'dan bir ayet (veya ayet grubu). [surah], [from], [to] sesli
/// okuma için kullanılır; okuma ayetin tamamını kapsar.
class Verse {
  final String arabic;
  final String meal;
  final String ref;
  final int surah;
  final int from;
  final int to;
  final List<Mood> moods;
  const Verse(this.arabic, this.meal, this.ref, this.surah, this.from, this.to, [this.moods = const []]);
}

class Hadith {
  final String arabic;
  final String text;
  final String source;
  const Hadith(this.arabic, this.text, this.source);
}

class Surah {
  final String name;
  final String reason;
  const Surah(this.name, this.reason);
}

const verses = <Verse>[
  Verse('أَلَا بِذِكْرِ اللَّهِ تَطْمَئِنُّ الْقُلُوبُ',
      'Bilesiniz ki kalpler ancak Allah\'ı anmakla huzur bulur.', 'Ra\'d 28', 13, 28, 28, [Mood.kaygi]),
  Verse('فَإِنَّ مَعَ الْعُسْرِ يُسْرًا ۝ إِنَّ مَعَ الْعُسْرِ يُسْرًا',
      'Muhakkak ki güçlükle beraber bir kolaylık vardır. Evet, güçlükle beraber bir kolaylık vardır.',
      'İnşirah 5-6', 94, 5, 6, [Mood.sikinti]),
  Verse('وَمَنْ يَتَوَكَّلْ عَلَى اللَّهِ فَهُوَ حَسْبُهُ',
      'Kim Allah\'a tevekkül ederse, O ona yeter.', 'Talâk 3', 65, 3, 3, [Mood.kaygi]),
  Verse('لَئِنْ شَكَرْتُمْ لَأَزِيدَنَّكُمْ',
      'Eğer şükrederseniz, elbette size nimetimi artırırım.', 'İbrâhîm 7', 14, 7, 7, [Mood.sukur]),
  Verse('لَا يُكَلِّفُ اللَّهُ نَفْسًا إِلَّا وُسْعَهَا',
      'Allah hiçbir kimseye gücünün yeteceğinden fazlasını yüklemez.', 'Bakara 286', 2, 286, 286, [Mood.yorgun]),
  Verse('فَاذْكُرُونِي أَذْكُرْكُمْ وَاشْكُرُوا لِي وَلَا تَكْفُرُونِ',
      'Öyleyse yalnız beni anın ki ben de sizi anayım. Bana şükredin, sakın nankörlük etmeyin.',
      'Bakara 152', 2, 152, 152, [Mood.sukur]),
  Verse('وَإِذَا سَأَلَكَ عِبَادِي عَنِّي فَإِنِّي قَرِيبٌ',
      'Kullarım sana beni sorduklarında (söyle onlara): Ben onlara çok yakınım.', 'Bakara 186', 2, 186, 186,
      [Mood.yalniz]),
  Verse('لَا تَقْنَطُوا مِنْ رَحْمَةِ اللَّهِ',
      'Allah\'ın rahmetinden ümidinizi kesmeyin.', 'Zümer 53', 39, 53, 53, [Mood.sikinti]),
  Verse('اسْتَعِينُوا بِالصَّبْرِ وَالصَّلَاةِ إِنَّ اللَّهَ مَعَ الصَّابِرِينَ',
      'Sabrederek ve namaz kılarak Allah\'tan yardım isteyin. Şüphesiz Allah sabredenlerle beraberdir.',
      'Bakara 153', 2, 153, 153, [Mood.yorgun, Mood.sikinti]),
  Verse('لَا تَحْزَنْ إِنَّ اللَّهَ مَعَنَا',
      'Üzülme, çünkü Allah bizimle beraberdir.', 'Tevbe 40', 9, 40, 40, [Mood.sikinti, Mood.yalniz]),
  Verse('مَا وَدَّعَكَ رَبُّكَ وَمَا قَلَى',
      'Rabbin seni terk etmedi, sana darılmadı da.', 'Duhâ 3', 93, 3, 3, [Mood.yalniz]),
  Verse('وَنَحْنُ أَقْرَبُ إِلَيْهِ مِنْ حَبْلِ الْوَرِيدِ',
      'Biz ona şah damarından daha yakınız.', 'Kâf 16', 50, 16, 16, [Mood.yalniz]),
  Verse('فَبِأَيِّ آلَاءِ رَبِّكُمَا تُكَذِّبَانِ',
      'O hâlde Rabbinizin hangi nimetlerini yalanlıyorsunuz?', 'Rahmân 13', 55, 13, 13, [Mood.sukur]),
  Verse('وَلَا تَهِنُوا وَلَا تَحْزَنُوا وَأَنْتُمُ الْأَعْلَوْنَ إِنْ كُنْتُمْ مُؤْمِنِينَ',
      'Gevşemeyin, hüzünlenmeyin. Eğer gerçekten inanmışsanız en üstün olan sizsiniz.',
      'Âl-i İmrân 139', 3, 139, 139, [Mood.yorgun, Mood.kaygi]),
];

const duas = <Verse>[
  Verse('رَبَّنَا آتِنَا فِي الدُّنْيَا حَسَنَةً وَفِي الْآخِرَةِ حَسَنَةً وَقِنَا عَذَابَ النَّارِ',
      'Rabbimiz! Bize dünyada da iyilik ver, ahirette de iyilik ver ve bizi ateş azabından koru.',
      'Bakara 201', 2, 201, 201),
  Verse('رَبِّ اشْرَحْ لِي صَدْرِي ۝ وَيَسِّرْ لِي أَمْرِي',
      'Rabbim! Göğsümü genişlet, işimi kolaylaştır.', 'Tâhâ 25-26', 20, 25, 26),
  Verse('رَبِّ زِدْنِي عِلْمًا', 'Rabbim! İlmimi artır.', 'Tâhâ 114', 20, 114, 114),
  Verse('لَا إِلَٰهَ إِلَّا أَنْتَ سُبْحَانَكَ إِنِّي كُنْتُ مِنَ الظَّالِمِينَ',
      'Senden başka ilah yoktur. Seni tüm eksikliklerden tenzih ederim. Gerçekten ben zalimlerden oldum.',
      'Enbiyâ 87', 21, 87, 87),
  Verse('رَبَّنَا اغْفِرْ لِي وَلِوَالِدَيَّ وَلِلْمُؤْمِنِينَ يَوْمَ يَقُومُ الْحِسَابُ',
      'Rabbimiz! Hesap gününde beni, anamı babamı ve müminleri bağışla.', 'İbrâhîm 41', 14, 41, 41),
  Verse('حَسْبُنَا اللَّهُ وَنِعْمَ الْوَكِيلُ',
      'Allah bize yeter. O ne güzel vekildir.', 'Âl-i İmrân 173', 3, 173, 173),
  Verse('رَبَّنَا هَبْ لَنَا مِنْ أَزْوَاجِنَا وَذُرِّيَّاتِنَا قُرَّةَ أَعْيُنٍ',
      'Rabbimiz! Bize gözümüzü aydınlatacak eşler ve nesiller bağışla.', 'Furkân 74', 25, 74, 74),
];

const hadiths = <Hadith>[
  Hadith('يَسِّرُوا وَلَا تُعَسِّرُوا، وَبَشِّرُوا وَلَا تُنَفِّرُوا',
      'Kolaylaştırınız, zorlaştırmayınız; müjdeleyiniz, nefret ettirmeyiniz.', 'Buhârî, İlim 11'),
  Hadith('إِنَّمَا الْأَعْمَالُ بِالنِّيَّاتِ', 'Ameller niyetlere göredir.', 'Buhârî, Bed\'ü\'l-vahy 1'),
  Hadith('خَيْرُكُمْ مَنْ تَعَلَّمَ الْقُرْآنَ وَعَلَّمَهُ',
      'Sizin en hayırlınız Kur\'an\'ı öğrenen ve öğretendir.', 'Buhârî, Fezâilü\'l-Kur\'ân 21'),
  Hadith('مَنْ كَانَ يُؤْمِنُ بِاللَّهِ وَالْيَوْمِ الْآخِرِ فَلْيَقُلْ خَيْرًا أَوْ لِيَصْمُتْ',
      'Allah\'a ve ahiret gününe iman eden ya hayır söylesin ya da sussun.', 'Buhârî, Edeb 31'),
  Hadith('لَا يُؤْمِنُ أَحَدُكُمْ حَتَّى يُحِبَّ لِأَخِيهِ مَا يُحِبُّ لِنَفْسِهِ',
      'Hiçbiriniz kendisi için istediğini kardeşi için de istemedikçe gerçek anlamda iman etmiş olmaz.',
      'Buhârî, Îmân 7'),
  Hadith('تَبَسُّمُكَ فِي وَجْهِ أَخِيكَ لَكَ صَدَقَةٌ',
      'Kardeşinin yüzüne gülümsemen sadakadır.', 'Tirmizî, Birr 36'),
  Hadith('أَحَبُّ الْأَعْمَالِ إِلَى اللَّهِ أَدْوَمُهَا وَإِنْ قَلَّ',
      'Allah katında amellerin en sevimlisi, az da olsa devamlı olanıdır.', 'Buhârî, Rikâk 18'),
  Hadith('لَيْسَ الشَّدِيدُ بِالصُّرَعَةِ، إِنَّمَا الشَّدِيدُ الَّذِي يَمْلِكُ نَفْسَهُ عِنْدَ الْغَضَبِ',
      'Güçlü kimse güreşte rakibini yenen değil, öfkelendiğinde kendine hâkim olandır.', 'Buhârî, Edeb 76'),
  Hadith('مَنْ لَا يَرْحَمُ لَا يُرْحَمُ', 'Merhamet etmeyene merhamet olunmaz.', 'Buhârî, Edeb 18'),
];

int _dayIndex(DateTime d) => d.difference(DateTime(d.year)).inDays + d.year;

Verse verseOfDay(DateTime d) => verses[_dayIndex(d) % verses.length];
Verse duaOfDay(DateTime d) => duas[_dayIndex(d) % duas.length];
Hadith hadithOfDay(DateTime d) => hadiths[_dayIndex(d) % hadiths.length];

List<Verse> versesFor(Mood m) => verses.where((v) => v.moods.contains(m)).toList();

/// Vakte ve güne göre okunması önerilen sure / zikir.
Surah suggestionFor(DateTime now, {required bool beforeDhuhr, required bool afterMaghrib, required bool afterIsha}) {
  final isThursdayNight = now.weekday == DateTime.thursday && afterMaghrib;
  final isFriday = now.weekday == DateTime.friday && !afterMaghrib;
  if (isThursdayNight || isFriday) {
    return const Surah('Kehf Suresi ve salavat', 'Cuma gecesi ve Cuma günü okunması tavsiye edilir.');
  }
  if (afterIsha) {
    return const Surah('Mülk Suresi ve Âyetü\'l-Kürsî', 'Yatmadan önce okunması tavsiye edilir.');
  }
  if (beforeDhuhr) {
    return const Surah('İhlâs, Felak ve Nâs', 'Sabah ve akşam üçer kez okunması tavsiye edilir.');
  }
  if (afterMaghrib) {
    return const Surah('İhlâs, Felak ve Nâs', 'Akşam üçer kez okunması tavsiye edilir.');
  }
  return const Surah('Yâsîn Suresi', 'Gün içinde vakit buldukça.');
}

/// Zikirmatikte hazır gelen zikirler.
class Zikr {
  final String id;
  final String name;
  final String arabic;
  final int target;
  const Zikr(this.id, this.name, this.arabic, this.target);
}

const presetZikrs = <Zikr>[
  Zikr('subhanallah', 'Sübhânallah', 'سُبْحَانَ اللَّهِ', 33),
  Zikr('elhamdulillah', 'Elhamdülillah', 'الْحَمْدُ لِلَّهِ', 33),
  Zikr('allahuekber', 'Allâhu ekber', 'اللَّهُ أَكْبَرُ', 34),
  Zikr('tevhid', 'Lâ ilâhe illallah', 'لَا إِلَٰهَ إِلَّا اللَّهُ', 100),
  Zikr('estagfirullah', 'Estağfirullah', 'أَسْتَغْفِرُ اللَّهَ', 100),
  Zikr('salavat', 'Salavât', 'اللَّهُمَّ صَلِّ عَلَى مُحَمَّدٍ', 100),
];
