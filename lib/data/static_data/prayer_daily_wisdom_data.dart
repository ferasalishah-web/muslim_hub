import 'package:adhan/adhan.dart';

enum PrayerWisdomType { quran, hadith }

class PrayerDailyWisdom {
  final PrayerWisdomType type;
  final String titleEn;
  final String titleUr;
  final String arabicText;
  final String englishTranslation;
  final String urduTranslation;
  final String reference;

  const PrayerDailyWisdom({
    required this.type,
    required this.titleEn,
    required this.titleUr,
    required this.arabicText,
    required this.englishTranslation,
    required this.urduTranslation,
    required this.reference,
  });
}

class PrayerDailyWisdomCatalog {
  const PrayerDailyWisdomCatalog._();

  static const Map<Prayer, List<PrayerDailyWisdom>> _wisdomByPrayer = {
    Prayer.fajr: [
      PrayerDailyWisdom(
        type: PrayerWisdomType.quran,
        titleEn: 'The Witnessed Recitation',
        titleUr: 'فجر کا قرآن مشہود ہے',
        arabicText:
            'أَقِمِ الصَّلَاةَ لِدُلُوكِ الشَّمْسِ إِلَىٰ غَسَقِ اللَّيْلِ وَقُرْآنَ الْفَجْرِ ۖ إِنَّ قُرْآنَ الْفَجْرِ كَانَ مَشْهُودًا',
        englishTranslation:
            'Establish prayer at the decline of the sun until the darkness of the night and [also] the Quran of dawn. Indeed, the recitation of dawn is ever witnessed.',
        urduTranslation:
            'نماز قائم کریں سورج ڈھلنے سے لے کر رات کی تاریکی تک، اور فجر کا قرآن؛ بے شک فجر کے قرآن میں فرشتے حاضر ہوتے ہیں۔',
        reference: 'Surah Al-Isra 17:78',
      ),
      PrayerDailyWisdom(
        type: PrayerWisdomType.hadith,
        titleEn: "Under Allah's Protection",
        titleUr: 'اللہ کی امان و حفاظت',
        arabicText: 'مَنْ صَلَّى الصُّبْحَ فَهُوَ فِي ذِمَّةِ اللَّهِ',
        englishTranslation:
            'Whoever prays the morning prayer is under the protection and guarantee of Allah.',
        urduTranslation:
            'جس نے صبح (فجر) کی نماز پڑھی، وہ اللہ تعالیٰ کے ذمہ اور پناہ میں آگیا۔',
        reference: 'Sahih Muslim 657',
      ),
      PrayerDailyWisdom(
        type: PrayerWisdomType.hadith,
        titleEn: 'Better Than the World',
        titleUr: 'دنیا اور مافیہا سے بہتر',
        arabicText: 'رَكْعَتَا الْفَجْرِ خَيْرٌ مِنَ الدُّنْيَا وَمَا فِيهَا',
        englishTranslation:
            'The two Rakahs before dawn (Fajr Sunnah) are better than the world and all that is in it.',
        urduTranslation:
            'فجر کی دو رکعتیں (سنتیں) دنیا اور جو کچھ اس میں ہے اس سے کہیں بہتر ہیں۔',
        reference: 'Sahih Muslim 725',
      ),
      PrayerDailyWisdom(
        type: PrayerWisdomType.hadith,
        titleEn: 'Glad Tidings of Perfect Light',
        titleUr: 'قیامت کے دن کامل نور کی خوشخبری',
        arabicText:
            'بَشِّرِ الْمَشَّائِينَ فِي الظُّلَمِ إِلَى الْمَسَاجِدِ بِالنُّورِ التَّامِّ يَوْمَ الْقِيَامَةِ',
        englishTranslation:
            'Give glad tidings to those who walk to the mosques in the dark of complete and perfect light on the Day of Resurrection.',
        urduTranslation:
            'تاریکیوں میں مساجد کی طرف چل کر جانے والوں کو قیامت کے دن کامل نور کی خوشخبری دے دو۔',
        reference: 'Sunan Abi Dawud 561',
      ),
    ],
    Prayer.dhuhr: [
      PrayerDailyWisdom(
        type: PrayerWisdomType.hadith,
        titleEn: 'Gates of Heaven Opened',
        titleUr: 'آسمان کے دروازے کھلنے کا وقت',
        arabicText:
            'إِنَّهَا سَاعَةٌ تُفْتَحُ فِيهَا أَبْوَابُ السَّمَاءِ، فَأُحِبُّ أَنْ يَصْعَدَ لِي فِيهَا عَمَلٌ صَالِحٌ',
        englishTranslation:
            'It is an hour during which the gates of heaven are opened, and I love that a righteous deed of mine should ascend during it.',
        urduTranslation:
            'یہ وہ گھڑی ہے جس میں آسمان کے دروازے کھولے جاتے ہیں، پس میں پسند کرتا ہوں کہ اس وقت میرا کوئی نیک عمل اوپر جائے۔',
        reference: 'Jami` at-Tirmidhi 478',
      ),
      PrayerDailyWisdom(
        type: PrayerWisdomType.quran,
        titleEn: 'Remember Allah with Humility',
        titleUr: 'عاجزی و خشوع کے ساتھ ذکر',
        arabicText:
            'فِي بُيُوتٍ أَذِنَ اللَّهُ أَن تُرْفَعَ وَيُذْكَرَ فِيهَا اسْمُهُ يُسَبِّحُ لَهُ فِيهَا بِالْغُدُوِّ وَالْآصَالِ',
        englishTranslation:
            '[Such niches are] in mosques which Allah has ordered to be raised and that His name be mentioned therein; exalting Him within them in the mornings and the evenings.',
        urduTranslation:
            'ان گھروں (مساجد) میں جن کے بلند کرنے اور جن میں اپنے نام کا ذکر کیے جانے کا اللہ نے حکم دیا ہے، صبح و شام تسبیح کرتے ہیں۔',
        reference: 'Surah An-Nur 24:36',
      ),
      PrayerDailyWisdom(
        type: PrayerWisdomType.hadith,
        titleEn: 'Shade on the Day of Judgment',
        titleUr: 'عرش کے سائے میں جگہ',
        arabicText:
            'سَبْعَةٌ يُظِلُّهُمُ اللَّهُ فِي ظِلِّهِ يَوْمَ لاَ ظِلَّ إِلاَّ ظِلُّهُ... وَرَجُلٌ قَلْبُهُ مُعَلَّقٌ فِي الْمَسَاجِدِ',
        englishTranslation:
            'Seven whom Allah will shade under His shade... including a person whose heart is attached to the mosques.',
        urduTranslation:
            'سات قسم کے لوگ جنہیں اللہ اپنے سائے میں رکھے گا... ان میں وہ شخص جس کا دل مسجدوں سے معلق (جڑا) رہتا ہے۔',
        reference: 'Sahih al-Bukhari 660',
      ),
    ],
    Prayer.asr: [
      PrayerDailyWisdom(
        type: PrayerWisdomType.quran,
        titleEn: 'The Middle Prayer',
        titleUr: 'صلوٰۃِ وسطیٰ کی حفاظت',
        arabicText:
            'حَافِظُوا عَلَى الصَّلَوَاتِ وَالصَّلَاةِ الْوُسْطَىٰ وَقُومُوا لِلَّهِ قَانِتِينَ',
        englishTranslation:
            'Maintain with care the [obligatory] prayers and [in particular] the middle prayer and stand before Allah, devoutly obedient.',
        urduTranslation:
            'تمام نمازوں کی نگہبانی کرو بالخصوص درمیان والی نماز (عصر) کی، اور اللہ کے حضور باادب فرمانبردار بن کر کھڑے رہو۔',
        reference: 'Surah Al-Baqarah 2:238',
      ),
      PrayerDailyWisdom(
        type: PrayerWisdomType.hadith,
        titleEn: 'The Two Cool Prayers',
        titleUr: 'دو ٹھنڈی نمازوں کا اجر عظیم',
        arabicText: 'مَنْ صَلَّى الْبَرْدَيْنِ دَخَلَ الْجَنَّةَ',
        englishTranslation:
            'Whoever prays the two cool prayers (Asr and Fajr) will enter Paradise.',
        urduTranslation:
            'جس نے دو ٹھنڈے اوقات کی نمازیں (فجر اور عصر) باقاعدگی سے پڑھیں، وہ جنت میں داخل ہوگا۔',
        reference: 'Sahih al-Bukhari 574',
      ),
      PrayerDailyWisdom(
        type: PrayerWisdomType.hadith,
        titleEn: 'Angels Gather at Asr',
        titleUr: 'فرشتوں کا اجتماع اور گواہی',
        arabicText:
            'يَتَعَاقَبُونَ فِيكُمْ مَلاَئِكَةٌ بِاللَّيْلِ وَمَلاَئِكَةٌ بِالنَّهَارِ، وَيَجْتَمِعُونَ فِي صَلاَةِ الْفَجْرِ وَصَلاَةِ الْعَصْرِ',
        englishTranslation:
            'Angels take turns among you by night and by day, and they assemble together at the Fajr and Asr prayers.',
        urduTranslation:
            'رات اور دن کے فرشتے باری باری تمہارے پاس آتے ہیں اور فجر اور عصر کی نماز کے وقت اکٹھے ہوتے ہیں۔',
        reference: 'Sahih al-Bukhari 555',
      ),
    ],
    Prayer.maghrib: [
      PrayerDailyWisdom(
        type: PrayerWisdomType.quran,
        titleEn: 'Glorify Your Lord at Sunset',
        titleUr: 'غروبِ آفتاب پر تسبیح و حمد',
        arabicText:
            'فَسَبِّحْ بِحَمْدِ رَبِّكَ قَبْلَ طُلُوعِ الشَّمْسِ وَقَبْلَ الْغُرُوبِ',
        englishTranslation:
            'And celebrate the praise of your Lord before the rising of the sun and before sunset.',
        urduTranslation:
            'اور اپنے رب کی حمد کے ساتھ تسبیح بیان کیجیے سورج نکلنے سے پہلے اور اس کے ڈوبنے سے پہلے۔',
        reference: 'Surah Qaf 50:39',
      ),
      PrayerDailyWisdom(
        type: PrayerWisdomType.hadith,
        titleEn: 'Hasten to Maghrib',
        titleUr: 'مغرب کے وقت کی فضیلت',
        arabicText:
            'لاَ تَزَالُ أُمَّتِي بِخَيْرٍ - أَوْ عَلَى الْفِطْرَةِ - مَا لَمْ يُؤَخِّرُوا الْمَغْرِبَ حَتَّى تَشْتَبِكَ النُّجُومُ',
        englishTranslation:
            'My Ummah will continue to be upon good and fitrah as long as they do not delay Maghrib until the stars intertwine.',
        urduTranslation:
            'میری امت ہمیشہ خیر (بھلائی) پر رہے گی جب تک وہ مغرب کی نماز میں ستاروں کے خوب نکل آنے تک تاخیر نہ کرے۔',
        reference: 'Sunan Abi Dawud 418',
      ),
      PrayerDailyWisdom(
        type: PrayerWisdomType.quran,
        titleEn: 'Patience & Constancy',
        titleUr: 'صبر اور سجدہ ریزی',
        arabicText:
            'فَاصْبِرْ عَلَىٰ مَا يَقُولُونَ وَسَبِّحْ بِحَمْدِ رَبِّكَ وَكُن مِّنَ السَّاجِدِينَ',
        englishTranslation:
            'So be patient over what they say and exalt with praise of your Lord and be of those who prostrate.',
        urduTranslation:
            'پس جو کچھ وہ کہتے ہیں اس پر صبر کیجیے اور اپنے رب کی حمد کے ساتھ تسبیح کیجیے اور سجدہ کرنے والوں میں شامل رہیے۔',
        reference: 'Surah Al-Hijr 15:98',
      ),
    ],
    Prayer.isha: [
      PrayerDailyWisdom(
        type: PrayerWisdomType.hadith,
        titleEn: 'Half the Night in Prayer',
        titleUr: 'آدھی رات کی عبادت کا ثواب',
        arabicText:
            'مَنْ صَلَّى الْعِشَاءَ فِي جَمَاعَةٍ فَكَأَنَّمَا قَامَ نِصْفَ اللَّيْلِ',
        englishTranslation:
            'Whoever prays the Isha prayer in congregation, it is as if he spent half the night in prayer.',
        urduTranslation:
            'جس نے عشاء کی نماز باجماعت پڑھی گویا اس نے آدھی رات قیام (عبادت) کیا۔',
        reference: 'Sahih Muslim 656',
      ),
      PrayerDailyWisdom(
        type: PrayerWisdomType.quran,
        titleEn: 'Tahajjud & High Station',
        titleUr: 'مقامِ محمود اور شب بیداری',
        arabicText:
            'وَمِنَ اللَّيْلِ فَتَهَجَّدْ بِهِ نَافِلَةً لَّكَ عَسَىٰ أَن يَبْعَثَكَ رَبُّكَ مَقَامًا مَّحْمُودًا',
        englishTranslation:
            'And from [part of] the night, pray with it as additional [worship] for you; it is expected that your Lord will resurrect you to a praised station.',
        urduTranslation:
            'اور رات کے کچھ حصے میں تہجد پڑھیے جو آپ کے لیے نفل ہے، قریب ہے کہ آپ کا رب آپ کو مقام محمود پر فائز فرمائے۔',
        reference: 'Surah Al-Isra 17:79',
      ),
      PrayerDailyWisdom(
        type: PrayerWisdomType.hadith,
        titleEn: 'Light in the Grave',
        titleUr: 'قبر اور تاریکی میں روشنی',
        arabicText:
            'وَلَوْ يَعْلَمُونَ مَا فِي الْعَتَمَةِ وَالصُّبْحِ لأَتَوْهُمَا وَلَوْ حَبْوًا',
        englishTranslation:
            'If they knew what [reward] is in the Isha and Fajr prayers, they would come to them even if they had to crawl.',
        urduTranslation:
            'اگر لوگوں کو معلوم ہو جائے کہ عشاء اور فجر میں کتنا اجر ہے تو وہ ان کے لیے ضرور حاضر ہوں خواہ گھٹنوں کے بل گھسٹ کر آنا پڑے۔',
        reference: 'Sahih al-Bukhari 615',
      ),
    ],
  };

  /// Returns the daily rotating reflection for a given prayer based on the date.
  static PrayerDailyWisdom getDailyWisdom(Prayer prayer, DateTime date) {
    final list = _wisdomByPrayer[prayer] ?? _wisdomByPrayer[Prayer.fajr]!;
    final dayIndex =
        (date.year * 365 + date.month * 31 + date.day).abs() % list.length;
    return list[dayIndex];
  }
}

