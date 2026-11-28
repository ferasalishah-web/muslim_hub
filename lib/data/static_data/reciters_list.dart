const List<int> _kSurahAyahCounts = [
  7, 286, 200, 176, 120, 165, 206, 75, 129, 109,
  123, 111, 43, 52, 99, 128, 111, 110, 98, 135,
  112, 78, 118, 64, 77, 227, 93, 88, 69, 60,
  34, 30, 73, 54, 45, 83, 182, 88, 75, 85,
  54, 53, 89, 59, 37, 35, 38, 29, 18, 45,
  60, 49, 62, 55, 78, 96, 29, 22, 24, 13,
  14, 11, 11, 18, 12, 12, 30, 52, 52, 44,
  28, 28, 20, 56, 40, 31, 50, 40, 46, 42,
  29, 19, 36, 25, 22, 17, 19, 26, 30, 20,
  15, 21, 11, 8, 8, 19, 5, 8, 8, 11,
  11, 8, 3, 9, 5, 4, 7, 3, 6, 3,
  5, 4, 5, 6,
];

(int surah, int ayahInSurah) _resolveSurahAndAyah(
  int globalAyahNumber, {
  int? surahNumber,
  int? ayahInSurah,
}) {
  if (surahNumber != null &&
      ayahInSurah != null &&
      surahNumber >= 1 &&
      ayahInSurah >= 1) {
    return (surahNumber, ayahInSurah);
  }
  var remaining = globalAyahNumber;
  if (remaining < 1) remaining = 1;
  for (var i = 0; i < _kSurahAyahCounts.length; i++) {
    final count = _kSurahAyahCounts[i];
    if (remaining <= count) {
      return (i + 1, remaining);
    }
    remaining -= count;
  }
  return (114, 6);
}

int _resolveGlobalAyahNumber(int surahNumber, int ayahInSurah) {
  var global = 0;
  final s = surahNumber.clamp(1, 114);
  for (var i = 0; i < s - 1; i++) {
    global += _kSurahAyahCounts[i];
  }
  return global + ayahInSurah;
}

enum Reciter {
  abdulsamad(
    "ar.abdulsamad",
    "عبدالباسط عبدالصمد",
    "Abdul Samad",
    "https://static.qurancdn.com/images/reciters/1/abdelbasset-profile.jpeg",
    bitrate: 64,
  ),
  abdullahbasfar(
    "ar.abdullahbasfar",
    "عبد الله بصفر",
    "Abdullah Basfar",
    "https://artwork.qurancentral.com/abdullah-basfar.jpg",
    bitrate: 64,
  ),
  abdurrahmaansudais(
    "ar.abdurrahmaansudais",
    "عبدالرحمن السديس",
    "Abdurrahmaan As-Sudais",
    "https://www.assabile.com/media/person/280x219/abdul-rahman-al-sudais.png",
    bitrate: 64,
  ),
  shaatree(
    "ar.shaatree",
    "أبو بكر الشاطري",
    "Abu Bakr Ash-Shaatree",
    "https://artwork.qurancentral.com/abu-bakr-al-shatri.jpg",
    bitrate: 64,
  ),
  ahmedajamy(
    "ar.ahmedajamy",
    "أحمد بن علي العجمي",
    "Ahmed ibn Ali al-Ajamy",
    "https://artwork.qurancentral.com/ahmed-al-ajmi.jpg",
    bitrate: 64,
  ),
  alafasy(
    "ar.alafasy",
    "مشاري العفاسي",
    "Alafasy",
    "https://static.qurancdn.com/images/reciters/6/mishary-rashid-alafasy-profile.jpeg?v=1",
    bitrate: 64,
  ),
  aymanswoaid(
    "ar.aymanswoaid",
    "أيمن سويد",
    "Ayman Sowaid",
    "https://artwork.qurancentral.com/ayman-swed.jpg",
    bitrate: 64,
  ),
  hanirifai(
    "ar.hanirifai",
    "هاني الرفاعي",
    "Hani Rifai",
    "https://artwork.qurancentral.com/hani-ar-rifai.jpg",
    bitrate: 64,
  ),
  hudhaify(
    "ar.hudhaify",
    "علي بن عبدالرحمن الحذيفي",
    "Hudhaify",
    "https://artwork.qurancentral.com/ali-abdur-rahman-al-huthaify.jpg",
    bitrate: 64,
  ),
  husary(
    "ar.husary",
    "محمود خليل الحصري",
    "Husary",
    "https://artwork.qurancentral.com/mahmoud-khalil-al-husary.jpg",
    bitrate: 64,
  ),
  husarymujawwad(
    "ar.husarymujawwad",
    "محمود خليل الحصري (المجود)",
    "Husary (Mujawwad)",
    "https://artwork.qurancentral.com/mahmoud-khalil-al-husary.jpg",
    bitrate: 64,
  ),
  ibrahimakhbar(
    "ar.ibrahimakhbar",
    "إبراهيم الأخضر",
    "Ibrahim Akhdar",
    "https://artwork.qurancentral.com/ibrahim-al-akhdar.jpg",
    bitrate: 32,
  ),
  mahermuaiqly(
    "ar.mahermuaiqly",
    "ماهر المعيقلي",
    "Maher Al Muaiqly",
    "https://upload.wikimedia.org/wikipedia/commons/9/90/Maher_Al_Mueaqly.png",
    bitrate: 64,
  ),
  minshawi(
    "ar.minshawi",
    "محمد صديق المنشاوي",
    "Mohamed Siddiq El-Minshawi",
    "https://artwork.qurancentral.com/muhammad-siddiq-al-minshawi.jpg",
    bitrate: 128,
  ),
  muhammadayyoub(
    "ar.muhammadayyoub",
    "محمد أيوب",
    "Muhammad Ayyoub",
    "https://artwork.qurancentral.com/muhammad-ayyub.jpg",
    bitrate: 128,
  ),
  muhammadjibreel(
    "ar.muhammadjibreel",
    "محمد جبريل",
    "Muhammad Jibreel",
    "https://artwork.qurancentral.com/muhammad-jibreel.jpg",
    bitrate: 128,
  ),
  nasserqatami(
    "ar.nasserqatami",
    "ناصر القطامي",
    "Nasser Al-Qatami",
    "https://artwork.qurancentral.com/nasser-al-qatami.jpg",
    bitrate: 128,
  ),
  parhizgar(
    "ar.parhizgar",
    "شهریار پرهیزگار",
    "Parhizgar",
    "https://artwork.qurancentral.com/shahriar-parhizgar.jpg",
    bitrate: 48,
  ),
  saadalghamdi(
    "ar.saadalghamdi",
    "سعد الغامدي",
    "Saad Al-Ghamdi",
    "https://artwork.qurancentral.com/saad-al-ghamdi.jpg",
    bitrate: 40,
  ),
  saoodshuraym(
    "ar.saoodshuraym",
    "سعود الشريم",
    "Saood bin Ibraaheem Ash-Shuraym",
    "https://artwork.qurancentral.com/saud-al-shuraim.jpg",
    bitrate: 64,
  ),
  yasseraldousary(
    "ar.yasseraldousary",
    "ياسر الدوسري",
    "Yasser Al Dousary",
    "https://artwork.qurancentral.com/yasser-al-dossari.jpg",
    bitrate: 128,
  );

  const Reciter(
    this.identifier,
    this.name,
    this.englishName,
    this.imageUrl, {
    required this.bitrate,
  });

  final String identifier;
  final String name;
  final String englishName;
  final String imageUrl;
  final int bitrate;

  /// Previously bundled asset path; now downloaded dynamically to permanent storage.
  String? get assetPath => null;

  /// Returns the exact Ayah-by-Ayah MP3 audio stream URL in the selected
  /// Sheikh's 100% authentic voice.
  ///
  /// Guarantees that the highlighted Ayah card on screen matches the exact
  /// audio verse recited by the selected Sheikh.
  String getAyahLink(int ayahNumber, {int? surahNumber, int? ayahInSurah}) {
    final (surah, ayah) = _resolveSurahAndAyah(
      ayahNumber,
      surahNumber: surahNumber,
      ayahInSurah: ayahInSurah,
    );
    final sPad = surah.toString().padLeft(3, '0');
    final aPad = ayah.toString().padLeft(3, '0');
    final globalAyah = (ayahNumber >= 1 && ayahNumber <= 6236)
        ? ayahNumber
        : _resolveGlobalAyahNumber(surah, ayah);

    switch (this) {
      case Reciter.saadalghamdi:
        return 'https://everyayah.com/data/Ghamadi_40kbps/$sPad$aPad.mp3';
      case Reciter.nasserqatami:
        return 'https://everyayah.com/data/Nasser_Alqatami_128kbps/$sPad$aPad.mp3';
      case Reciter.yasseraldousary:
        return 'https://everyayah.com/data/Yasser_Ad-Dussary_128kbps/$sPad$aPad.mp3';
      case Reciter.minshawi:
        return 'https://cdn.islamic.network/quran/audio/128/ar.minshawi/$globalAyah.mp3';
      case Reciter.mahermuaiqly:
        return 'https://cdn.islamic.network/quran/audio/64/ar.mahermuaiqly/$globalAyah.mp3';
      default:
        return 'https://cdn.islamic.network/quran/audio/$bitrate/$identifier/$globalAyah.mp3';
    }
  }
}

const kAllRecitersList = Reciter.values;

enum SurahReciter {
  abdulbasit(
    "ar.abdulbasitmujawwad",
    "Abdul Basit",
    arabicName: "عبد الباسط عبد الصمد",
    image:
        "https://i1.sndcdn.com/artworks-uxNTGLCV3g9UzJto-lBaJkw-t500x500.jpg",
  ),
  abdulwaliarkani(
    "ar.abdulwaliarkani",
    "Abdul Wali Al-Arkani",
    arabicName: "عبد الولي الأركاني",
    image: "https://artwork.qurancentral.com/abdul-wali-al-arkani.jpg",
  ),
  mahermuaiqly(
    "ar.mahermuaiqly",
    "Maher Al Muaiqly",
    arabicName: "ماهر المعيقلي",
    image: "https://upload.wikimedia.org/wikipedia/commons/9/90/Maher_Al_Mueaqly.png",
  ),
  misharyrashidalafasy(
    "ar.misharyrashidalafasy",
    "Mishary Rashid Alafasy",
    arabicName: "مشاري راشد العفاسي",
    image:
        "https://static.qurancdn.com/images/reciters/6/mishary-rashid-alafasy-profile.jpeg?v=1",
  ),
  minshawi(
    "ar.minshawi",
    "Mohamed Siddiq El-Minshawi",
    arabicName: "محمد صديق المنشاوي",
    image: "https://artwork.qurancentral.com/muhammad-siddiq-al-minshawi.jpg",
  ),
  nasserqatami(
    "ar.nasserqatami",
    "Nasser Al-Qatami",
    arabicName: "ناصر القطامي",
    image: "https://artwork.qurancentral.com/nasser-al-qatami.jpg",
  ),
  sadaqatali(
    "ar.sadaqatali",
    "Qari Syed Sadaqat Ali",
    arabicName: "قاري سيد صداقت علي",
    image:
        "https://yt3.googleusercontent.com/ytc/AIf8zZS_XGJte6U5_jES4rfUmn5jsUdppKqcoh6VDEPu=s900-c-k-c0x00ffffff-no-rj",
  ),
  raadalkurdi(
    "ar.raadalkurdi",
    "Raad Mohammad Al-Kurdi",
    arabicName: "رعد محمد الكردي",
    image: "https://artwork.qurancentral.com/raad-mohammad-al-kurdi.jpg",
  ),
  saadalghamdi(
    "ar.saadalghamdi",
    "Saad Al-Ghamdi",
    arabicName: "سعد الغامدي",
    image: "https://artwork.qurancentral.com/saad-al-ghamdi.jpg",
  ),
  saudalshuraim(
    "ar.saudalshuraim",
    "Saud Ash-Shuraim",
    arabicName: "سعود الشريم",
    image: "https://artwork.qurancentral.com/saud-al-shuraim.jpg",
  ),
  yasseraldousary(
    "ar.yasseraldousary",
    "Yasser Al Dousary",
    arabicName: "ياسر الدوسري",
    image: "https://artwork.qurancentral.com/yasser-al-dossari.jpg",
  ),
  yousufbinnoahahmad(
    "ar.yousufbinnoahahmad",
    "Yusuf Bin Noah Ahmad",
    arabicName: "يوسف بن نوح أحمد",
    image: "https://www.assabile.com/media/person/280x219/akram-al-aalakmi.png",
  );

  final String identifier;
  final String name;
  final String arabicName;
  final String image;

  const SurahReciter(
    this.identifier,
    this.name, {
    required this.arabicName,
    required this.image,
  });

  String getSurahLink(int surahNumber) {
    final padded = surahNumber.toString().padLeft(3, '0');
    switch (this) {
      case SurahReciter.abdulwaliarkani:
        return "https://cdn.mp3quran.net/audio/abdulwali-arkani/r1/$padded.mp3";
      case SurahReciter.saadalghamdi:
        return "https://cdn.mp3quran.net/audio/saad-ghamdi/r1/$padded.mp3";
      case SurahReciter.minshawi:
        return "https://cdn.mp3quran.net/audio/muhammad-minshawi/r1/$padded.mp3";
      case SurahReciter.nasserqatami:
        return "https://cdn.mp3quran.net/audio/nasser-qatami/r1/$padded.mp3";
      case SurahReciter.raadalkurdi:
        return "https://cdn.mp3quran.net/audio/raad-kurdi/r1/$padded.mp3";
      case SurahReciter.mahermuaiqly:
        return "https://server12.mp3quran.net/maher/$padded.mp3";
      case SurahReciter.saudalshuraim:
        return "https://cdn.mp3quran.net/audio/saud-shuraim/r1/$padded.mp3";
      case SurahReciter.yasseraldousary:
        return "https://github.com/The-Quran-Project/Quran-Audio-Chapters/raw/refs/heads/main/Data/4/$surahNumber.mp3";
      default:
        return "https://cdn.islamic.network/quran/audio-surah/128/$identifier/$surahNumber.mp3";
    }
  }
}
