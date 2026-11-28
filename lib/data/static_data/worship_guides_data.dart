import 'package:muslim_hub/core/components/hub_badge.dart';
import 'package:muslim_hub/data/models/worship_guide_models.dart';

/// Daily 5-prayer Rak'at reference strip.
const List<PrayerRakatSummary> kDailyRakatSummaries = [
  PrayerRakatSummary(
    nameEn: 'Fajr',
    nameUr: 'فجر',
    breakdownEn: '2 Sunnah · 2 Fard',
    breakdownUr: '۲ سنت · ۲ فرض',
    totalRakats: 4,
  ),
  PrayerRakatSummary(
    nameEn: 'Dhuhr',
    nameUr: 'ظہر',
    breakdownEn: '4 Sunnah · 4 Fard · 2 Sunnah · 2 Nafl',
    breakdownUr: '۴ سنت · ۴ فرض · ۲ سنت · ۲ نفل',
    totalRakats: 12,
  ),
  PrayerRakatSummary(
    nameEn: 'Asr',
    nameUr: 'عصر',
    breakdownEn: '4 Sunnah · 4 Fard',
    breakdownUr: '۴ سنت · ۴ فرض',
    totalRakats: 8,
  ),
  PrayerRakatSummary(
    nameEn: 'Maghrib',
    nameUr: 'مغرب',
    breakdownEn: '3 Fard · 2 Sunnah · 2 Nafl',
    breakdownUr: '۳ فرض · ۲ سنت · ۲ نفل',
    totalRakats: 7,
  ),
  PrayerRakatSummary(
    nameEn: 'Isha',
    nameUr: 'عشاء',
    breakdownEn: '4 Sunnah · 4 Fard · 2 Sunnah · 2 Nafl · 3 Witr · 2 Nafl',
    breakdownUr: '۴ سنت · ۴ فرض · ۲ سنت · ۲ نفل · ۳ وتر · ۲ نفل',
    totalRakats: 17,
  ),
];

/// Complete 4-Takbeer Salat al-Janazah (Funeral Prayer) guide.
const List<WorshipGuideStep> kJanazahSteps = [
  WorshipGuideStep(
    id: 'janazah_niyyah_takbeer1',
    titleEn: 'Niyyah & 1st Takbeer (Sana)',
    titleUr: 'نیت اور پہلی تکبیر (ثناء)',
    badgeEn: 'Standing · Hands Folded',
    badgeUr: 'قیام · ہاتھ باندھیں',
    badgeType: HubBadgeType.success,
    arabicText:
        'سُبْحَانَكَ اللَّهُمَّ وَبِحَمْدِكَ وَتَبَارَكَ اسْمُكَ وَتَعَالَى جَدُّكَ وَجَلَّ ثَنَاؤُكَ وَلَا إِلَهَ غَيْرُكَ',
    transliteration:
        "Subhanakallahumma wa bihamdika, wa tabarakasmuka, wa ta'ala jadduka, wa jalla thana'uka, wa la ilaha ghayruka.",
    translationEn:
        'Glory and praise be to You, O Allah. Blessed is Your name, exalted is Your majesty, mighty is Your praise, and there is no deity worthy of worship besides You.',
    translationUr:
        'اے اللہ! تو پاک ہے اپنی خوبیوں سمیت، تیرا نام برکت والا ہے، تیری شان بلند ہے، تیری تعریف عظیم ہے اور تیرے سوا کوئی معبود نہیں۔',
    noteEn:
        'Raise hands to the ears for the 1st Takbeer ("Allahu Akbar"), fold them, and recite Sana silently.',
    noteUr:
        'پہلی تکبیر (اللہ اکبر) پر کانوں تک ہاتھ اٹھائیں، پھر ہاتھ باندھ کر آہستہ ثناء پڑھیں۔',
  ),
  WorshipGuideStep(
    id: 'janazah_takbeer2_durood',
    titleEn: '2nd Takbeer (Durood-e-Ibrahim)',
    titleUr: 'دوسری تکبیر (درودِ ابراہیم)',
    badgeEn: 'Do Not Raise Hands',
    badgeUr: 'ہاتھ نہ اٹھائیں',
    badgeType: HubBadgeType.neutral,
    arabicText:
        'اللَّهُمَّ صَلِّ عَلَى مُحَمَّدٍ وَعَلَى آلِ مُحَمَّدٍ كَمَا صَلَّيْتَ عَلَى إِبْرَاهِيمَ وَعَلَى آلِ إِبْرَاهِيمَ إِنَّكَ حَمِيدٌ مَجِيدٌ ۞ اللَّهُمَّ بَارِكْ عَلَى مُحَمَّدٍ وَعَلَى آلِ مُحَمَّدٍ كَمَا بَارَكْتَ عَلَى إِبْرَاهِيمَ وَعَلَى آلِ إِبْرَاهِيمَ إِنَّكَ حَمِيدٌ مَجِيدٌ',
    transliteration:
        'Allahumma salli ala Muhammadin wa ala ali Muhammadin kama sallayta ala Ibrahima wa ala ali Ibrahima innaka Hamidun Majid. Allahumma barik ala Muhammadin wa ala ali Muhammadin kama barakta ala Ibrahima wa ala ali Ibrahima innaka Hamidun Majid.',
    translationEn:
        'O Allah, send mercy and blessings upon Muhammad ﷺ and the family of Muhammad ﷺ as You sent mercy and blessings upon Ibrahim and the family of Ibrahim. Surely You are Praiseworthy and Glorious.',
    translationUr:
        'اے اللہ! رحمت اور برکت نازل فرما محمد ﷺ پر اور ان کی آل پر جیسے تو نے ابراہیمؑ اور ان کی آل پر نازل فرمائی۔ بے شک تو تعریف والا اور بزرگی والا ہے۔',
    noteEn:
        'Say "Allahu Akbar" after the Imam without raising your hands, then recite Durood-e-Ibrahim silently.',
    noteUr:
        'امام کے ساتھ بغیر ہاتھ اٹھائے اللہ اکبر کہیں اور آہستہ درودِ ابراہیم پڑھیں۔',
  ),
  WorshipGuideStep(
    id: 'janazah_takbeer3_dua',
    titleEn: '3rd Takbeer (Dua for Deceased)',
    titleUr: 'تیسری تکبیر (میت کے لیے دعا)',
    badgeEn: 'Select Deceased',
    badgeUr: 'میت منتخب کریں',
    badgeType: HubBadgeType.warning,
    translationEn: '',
    translationUr: '',
    hasJanazahVariants: true,
    noteEn:
        'Say "Allahu Akbar" without raising hands and recite the Dua matching the deceased.',
    noteUr:
        'بغیر ہاتھ اٹھائے اللہ اکبر کہیں اور میت کے مطابق مسنون دعا پڑھیں۔',
  ),
  WorshipGuideStep(
    id: 'janazah_takbeer4_salam',
    titleEn: '4th Takbeer & Salam',
    titleUr: 'چوتھی تکبیر اور سلام',
    badgeEn: 'Completion',
    badgeUr: 'اختتام',
    badgeType: HubBadgeType.success,
    arabicText: 'السَّلَامُ عَلَيْكُمْ وَرَحْمَةُ اللَّهِ',
    transliteration: 'Assalamu alaykum wa rahmatullah.',
    translationEn: 'Peace and the mercy of Allah be upon you.',
    translationUr: 'تم پر اللہ کی سلامتی اور رحمت ہو۔',
    noteEn:
        'Say the 4th Takbeer ("Allahu Akbar") without raising hands, pause briefly, then turn right and left for Salam.',
    noteUr:
        'چوتھی تکبیر بغیر ہاتھ اٹھائے کہیں، تھوڑا توقف کر کے دائیں اور بائیں سلام پھیریں۔',
  ),
];

/// Authentic 3rd-Takbeer Duas for Adult, Male Child, and Female Child.
const List<JanazahDuaVariant> kJanazahDuaVariants = [
  JanazahDuaVariant(
    type: JanazahDeceasedType.adult,
    labelEn: 'Adult',
    labelUr: 'بالغ',
    arabicText:
        'اللَّهُمَّ اغْفِرْ لِحَيِّنَا وَمَيِّتِنَا وَشَاهِدِنَا وَغَائِبِنَا وَصَغِيرِنَا وَكَبِيرِنَا وَذَكَرِنَا وَأُنْثَانَا اللَّهُمَّ مَنْ أَحْيَيْتَهُ مِنَّا فَأَحْيِهِ عَلَى الْإِسْلَامِ وَمَنْ تَوَفَّيْتَهُ مِنَّا فَتَوَفَّهُ عَلَى الْإِيمَانِ',
    transliteration:
        "Allahummaghfir lihayyina wa mayyitina wa shahidina wa gha'ibina wa saghirina wa kabirina wa dhakarina wa unthana. Allahumma man ahyaytahu minna fa-ahyihi alal-Islam, wa man tawaffaytahu minna fatawaffahu alal-Iman.",
    translationEn:
        'O Allah, forgive our living and our dead, those present and those absent, our young and our old, our males and our females. O Allah, whomsoever among us You keep alive, keep him alive upon Islam, and whomsoever You take away, take him away upon Iman.',
    translationUr:
        'اے اللہ! ہمارے زندوں اور مردوں، حاضر اور غائب، چھوٹوں اور بڑوں، مردوں اور عورتوں کو بخش دے۔ اے اللہ! ہم میں سے جسے تو زندہ رکھے اسے اسلام پر زندہ رکھ اور جسے وفات دے اسے ایمان پر وفات دے۔',
  ),
  JanazahDuaVariant(
    type: JanazahDeceasedType.boy,
    labelEn: 'Boy',
    labelUr: 'نابالغ لڑکا',
    arabicText:
        'اللَّهُمَّ اجْعَلْهُ لَنَا فَرَطًا وَاجْعَلْهُ لَنَا أَجْرًا وَذُخْرًا وَاجْعَلْهُ لَنَا شَافِعًا وَمُشَفَّعًا',
    transliteration:
        "Allahummaj'alhu lana faratan waj'alhu lana ajran wa dhukhran waj'alhu lana shafi'an wa mushaffa'a.",
    translationEn:
        'O Allah, make him a forerunner for us, make him a reward and treasure for us, and make him an intercessor whose intercession is accepted.',
    translationUr:
        'اے اللہ! اسے ہمارے لیے آگے جا کر سامان کرنے والا، اجر و ذخیرہ، اور ایسا سفارشی بنا جس کی سفارش قبول ہو۔',
  ),
  JanazahDuaVariant(
    type: JanazahDeceasedType.girl,
    labelEn: 'Girl',
    labelUr: 'نابالغ لڑکی',
    arabicText:
        'اللَّهُمَّ اجْعَلْهَا لَنَا فَرَطًا وَاجْعَلْهَا لَنَا أَجْرًا وَذُخْرًا وَاجْعَلْهَا لَنَا شَافِعَةً وَمُشَفَّعَةً',
    transliteration:
        "Allahummaj'alha lana faratan waj'alha lana ajran wa dhukhran waj'alha lana shafi'atan wa mushaffa'ah.",
    translationEn:
        'O Allah, make her a forerunner for us, make her a reward and treasure for us, and make her an intercessor whose intercession is accepted.',
    translationUr:
        'اے اللہ! اسے ہمارے لیے آگے جا کر سامان کرنے والی، اجر و ذخیرہ، اور ایسی سفارشی بنا جس کی سفارش قبول ہو۔',
  ),
];

/// Essential Ghusl & Tayammum steps shown alongside Wudu.
const List<WorshipGuideStep> kPurityEssentialSteps = [
  WorshipGuideStep(
    id: 'ghusl_fard',
    titleEn: 'Ghusl — 3 Obligatory (Fard) Acts',
    titleUr: 'غسل کے ۳ فرائض',
    badgeEn: 'Ghusl · Fard',
    badgeUr: 'غسل · فرض',
    badgeType: HubBadgeType.success,
    translationEn:
        '1. Rinse the mouth thoroughly (Madmadah).\n2. Rinse the nostrils up to the soft bone (Istinshaq).\n3. Pour water over the entire body so not even a hair-width remains dry.',
    translationUr:
        '۱۔ اچھی طرح کلی کرنا (منہ کے ہر حصے تک پانی پہنچانا)۔\n۲۔ ناک کے نرم حصے تک پانی چڑھانا۔\n۳۔ پورے جسم پر اس طرح پانی بہانا کہ بال برابر جگہ بھی خشک نہ رہے۔',
  ),
  WorshipGuideStep(
    id: 'tayammum_steps',
    titleEn: 'Tayammum (Dry Purification)',
    titleUr: 'تیمم کا طریقہ',
    badgeEn: 'When Water Unavailable',
    badgeUr: 'پانی نہ ملنے پر',
    badgeType: HubBadgeType.warning,
    arabicText: 'بِسْمِ اللَّهِ',
    transliteration: 'Bismillah.',
    translationEn:
        '1. Make Niyyah and say Bismillah.\n2. Strike both palms on pure earth/dust, shake off excess, and wipe the entire face.\n3. Strike palms again and wipe both arms up to and including the elbows.',
    translationUr:
        '۱۔ دل میں نیت کریں اور بسم اللہ پڑھیں۔\n۲۔ دونوں ہاتھ پاک مٹی پر مار کر جھاڑیں اور پورے چہرے پر مسح کریں۔\n۳۔ دوبارہ ہاتھ مٹی پر ماریں اور کہنیوں سمیت دونوں بازوؤں کا مسح کریں۔',
  ),
];

/// Eid, Jumu'ah, Istikhara & Qasr guide steps.
const List<WorshipGuideStep> kSpecialPrayerSteps = [
  WorshipGuideStep(
    id: 'eid_takbeers',
    titleEn: 'Eid-ul-Fitr & Eid-ul-Adha (6 Extra Takbeers)',
    titleUr: 'نمازِ عیدین (۶ زائد تکبیریں)',
    badgeEn: '2 Rak\'at · Congregation',
    badgeUr: '۲ رکعت · باجماعت',
    badgeType: HubBadgeType.success,
    arabicText: 'اللهُ أَكْبَرْ',
    transliteration: 'Allahu Akbar.',
    translationEn:
        'Rak\'at 1: After Sana, say 3 extra Takbeers raising hands to ears (drop hands on 1st & 2nd, fold on 3rd). Then Imam recites Fatiha & Surah.\nRak\'at 2: After Fatiha & Surah, say 3 extra Takbeers raising hands and dropping them, then say the 4th Takbeer to go into Ruku.',
    translationUr:
        'پہلی رکعت: ثناء کے بعد ۳ زائد تکبیریں کانوں تک ہاتھ اٹھا کر کہیں (پہلی دو میں ہاتھ چھوڑ دیں، تیسری پر باندھ لیں)، پھر قراءت ہوگی۔\nدوسری رکعت: قراءت کے بعد رکوع سے پہلے ۳ زائد تکبیریں ہاتھ اٹھا کر کہیں اور ہاتھ چھوڑ دیں، پھر چوتھی تکبیر سے رکوع میں جائیں۔',
  ),
  WorshipGuideStep(
    id: 'jumuah_summary',
    titleEn: "Jumu'ah Prayer & Etiquette",
    titleUr: 'نمازِ جمعہ اور آداب',
    badgeEn: 'Friday · 2 Fard',
    badgeUr: 'جمعہ · ۲ فرض',
    badgeType: HubBadgeType.neutral,
    translationEn:
        'Perform Ghusl, wear clean clothes, arrive early, and listen silently during the Khutbah. Pray 4 Sunnah before Khutbah, 2 Fard behind the Imam, then 4 Sunnah + 2 Sunnah after.',
    translationUr:
        'جمعہ کے دن غسل کریں، صاف لباس پہنیں، جلدی مسجد پہنچیں اور خطبہ خاموشی سے سنیں۔ خطبے سے پہلے ۴ سنت، امام کے ساتھ ۲ فرض، اور بعد میں ۴ سنت اور ۲ سنت ادا کریں۔',
  ),
  WorshipGuideStep(
    id: 'istikhara_dua',
    titleEn: 'Salat al-Istikhara (Seeking Guidance)',
    titleUr: 'نمازِ استخارہ اور دعا',
    badgeEn: '2 Rak\'at Nafl',
    badgeUr: '۲ رکعت نفل',
    badgeType: HubBadgeType.warning,
    arabicText:
        'اللَّهُمَّ إِنِّي أَسْتَخِيرُكَ بِعِلْمِكَ وَأَسْتَقْدِرُكَ بِقُدْرَتِكَ وَأَسْأَلُكَ مِنْ فَضْلِكَ الْعَظِيمِ',
    transliteration:
        'Allahumma inni astakhiruka bi-ilmika wa astaqdiruka bi-qudratika wa as-aluka min fadlikal-azim.',
    translationEn:
        'Pray 2 Rak\'at Nafl with the intention of Istikhara, then praise Allah, send Durood upon the Prophet ﷺ, and recite Dua-e-Istikhara asking Allah for what is best in your religion, livelihood, and outcome.',
    translationUr:
        'استخارہ کی نیت سے ۲ رکعت نفل پڑھیں، پھر اللہ کی حمد و ثناء اور درود شریف کے بعد دعا استخارہ پڑھیں اور اپنے معاملے میں خیر طلب کریں۔',
  ),
  WorshipGuideStep(
    id: 'qasr_rules',
    titleEn: 'Qasr (Traveler Prayer)',
    titleUr: 'قصر نماز (مسافر کی نماز)',
    badgeEn: 'Travel ≥ 78 km',
    badgeUr: 'سفر ≥ ۷۸ کلومیٹر',
    badgeType: HubBadgeType.neutral,
    translationEn:
        'When traveling 78 km (48 miles) or more with intention to stay under 15 days:\n• Dhuhr, Asr, Isha (4 Fard) -> shortened to 2 Fard.\n• Fajr (2 Fard), Maghrib (3 Fard), Witr (3) -> unchanged.\n• Behind a resident Imam -> pray full 4 Rak\'at.',
    translationUr:
        'جب ۷۸ کلومیٹر یا اس سے زیادہ سفر ہو اور ۱۵ دن سے کم قیام کی نیت ہو:\n• ظہر، عصر، عشاء کے ۴ فرض -> ۲ فرض پڑھیں۔\n• فجر (۲)، مغرب (۳) اور وتر (۳) پورے رہیں گے۔\n• مقیم امام کے پیچھے پوری ۴ رکعت پڑھیں۔',
  ),
];

