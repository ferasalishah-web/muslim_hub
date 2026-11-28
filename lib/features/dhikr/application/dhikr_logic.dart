import 'package:flutter/services.dart';

class DhikrItem {
  final String id;
  final String arabic;
  final String transliteration;
  final String englishMeaning;
  final String urduMeaning;
  final int defaultTarget;

  const DhikrItem({
    required this.id,
    required this.arabic,
    required this.transliteration,
    required this.englishMeaning,
    required this.urduMeaning,
    this.defaultTarget = 33,
  });
}

class AdhkarItem {
  final String title;
  final String arabic;
  final String transliteration;
  final String translation;
  final int targetCount;
  final String virtue;

  const AdhkarItem({
    required this.title,
    required this.arabic,
    required this.transliteration,
    required this.translation,
    required this.targetCount,
    required this.virtue,
  });
}

abstract final class DhikrLogics {
  /// Pre-loaded Sunnah Dhikr presets
  static const List<DhikrItem> presets = [
    DhikrItem(
      id: 'subhanallah',
      arabic: 'سُبْحَانَ اللَّهِ',
      transliteration: 'SubhanAllah',
      englishMeaning: 'Glory be to Allah',
      urduMeaning: 'اللہ پاک ہے',
      defaultTarget: 33,
    ),
    DhikrItem(
      id: 'alhamdulillah',
      arabic: 'الْحَمْدُ لِلَّهِ',
      transliteration: 'Alhamdulillah',
      englishMeaning: 'Praise be to Allah',
      urduMeaning: 'تمام تعریفیں اللہ کے لیے ہیں',
      defaultTarget: 33,
    ),
    DhikrItem(
      id: 'allahuakbar',
      arabic: 'اللَّهُ أَكْبَرُ',
      transliteration: 'Allahu Akbar',
      englishMeaning: 'Allah is the Greatest',
      urduMeaning: 'اللہ سب سے بڑا ہے',
      defaultTarget: 34,
    ),
    DhikrItem(
      id: 'astaghfirullah',
      arabic: 'أَسْتَغْفِرُ اللَّهَ',
      transliteration: 'Astaghfirullah',
      englishMeaning: 'I seek forgiveness from Allah',
      urduMeaning: 'میں اللہ سے بخشش مانگتا ہوں',
      defaultTarget: 100,
    ),
    DhikrItem(
      id: 'durood',
      arabic: 'اللَّهُمَّ صَلِّ عَلَىٰ مُحَمَّدٍ',
      transliteration: 'Allahumma Salli Ala Muhammad',
      englishMeaning: 'O Allah, send blessings upon Muhammad',
      urduMeaning: 'اے اللہ، محمد صلی اللہ علیہ وسلم پر رحمت نازل فرما',
      defaultTarget: 100,
    ),
    DhikrItem(
      id: 'lailaha',
      arabic: 'لَا إِلَٰهَ إِلَّا اللَّهُ',
      transliteration: 'La ilaha illallah',
      englishMeaning: 'There is no god but Allah',
      urduMeaning: 'اللہ کے سوا کوئی معبود نہیں',
      defaultTarget: 100,
    ),
    DhikrItem(
      id: 'subhanallahi_wabihamdihi',
      arabic: 'سُبْحَانَ اللَّهِ وَبِحَمْدِهِ',
      transliteration: 'Subhan-Allahi wa bihamdihi',
      englishMeaning: 'Glory and praise be to Allah',
      urduMeaning: 'اللہ پاک ہے اور اپنی تعریفوں کے ساتھ',
      defaultTarget: 100,
    ),
  ];

  /// Authentic Morning Adhkar (Hisn al-Muslim)
  static const List<AdhkarItem> morningAdhkar = [
    AdhkarItem(
      title: 'Ayat-ul-Kursi',
      arabic:
          'اللَّهُ لَا إِلَٰهَ إِلَّا هُوَ الْحَيُّ الْقَيُّومُ ۚ لَا تَأْخُذُهُ سِنَةٌ وَلَا نَوْمٌ',
      transliteration:
          'Allahu la ilaha illa Huwa, Al-Hayyul-Qayyum. La ta\'khudhuhu sinatun wa la nawm...',
      translation:
          'Allah! There is no deity except Him, the Ever-Living, the Sustainer of all existence.',
      targetCount: 1,
      virtue: 'Protection from all evils until evening.',
    ),
    AdhkarItem(
      title: 'Sayyidul Istighfar',
      arabic:
          'اللَّهُمَّ أَنْتَ رَبِّي لَا إِلَهَ إِلَّا أَنْتَ، خَلَقْتَنِي وَأَنَا عَبْدُكَ',
      transliteration:
          'Allahumma Anta Rabbi la ilaha illa Anta, khalaqtani wa ana \'abduk...',
      translation:
          'O Allah, You are my Lord; none has the right to be worshipped but You.',
      targetCount: 1,
      virtue: 'Whosoever recites it and dies that day enters Paradise.',
    ),
    AdhkarItem(
      title: 'Protection from Harm',
      arabic:
          'بِسْمِ اللَّهِ الَّذِي لَا يَضُرُّ مَعَ اسْمِهِ شَيْءٌ فِي الْأَرْضِ وَلَا فِي السَّمَاءِ',
      transliteration:
          'Bismillahil-ladhi la yadurru ma\'as-mihi shay\'un fil-ardi wa la fis-sama\'...',
      translation:
          'In the Name of Allah, with Whose Name nothing can cause harm in the earth nor in the heavens.',
      targetCount: 3,
      virtue: 'Nothing will harm the reciter on that day.',
    ),
    AdhkarItem(
      title: 'Remembrance of Allah',
      arabic: 'سُبْحَانَ اللَّهِ وَبِحَمْدِهِ',
      transliteration: 'Subhan-Allahi wa bihamdihi',
      translation: 'Glory and praise be to Allah.',
      targetCount: 100,
      virtue: 'Sins forgiven even if they are like the foam of the sea.',
    ),
  ];

  /// Authentic Evening Adhkar (Hisn al-Muslim)
  static const List<AdhkarItem> eveningAdhkar = [
    AdhkarItem(
      title: 'Ayat-ul-Kursi',
      arabic:
          'اللَّهُ لَا إِلَٰهَ إِلَّا هُوَ الْحَيُّ الْقَيُّومُ ۚ لَا تَأْخُذُهُ سِنَةٌ وَلَا نَوْمٌ',
      transliteration:
          'Allahu la ilaha illa Huwa, Al-Hayyul-Qayyum. La ta\'khudhuhu sinatun wa la nawm...',
      translation:
          'Allah! There is no deity except Him, the Ever-Living, the Sustainer of all existence.',
      targetCount: 1,
      virtue: 'Protection from all evils until morning.',
    ),
    AdhkarItem(
      title: 'Surah Al-Ikhlas, Al-Falaq, An-Nas',
      arabic: 'قُلْ هُوَ اللَّهُ أَحَدٌ ... قُلْ أَعُوذُ بِرَبِّ الْفَلَقِ ... قُلْ أَعُوذُ بِرَبِّ النَّاسِ',
      transliteration: 'Qul Huwa Allahu Ahad... Qul A\'udhu bi Rabbil-Falaq... Qul A\'udhu bi Rabbin-Nas...',
      translation: 'The 3 Quls for complete refuge and protection.',
      targetCount: 3,
      virtue: 'Suffices you against everything.',
    ),
    AdhkarItem(
      title: 'Seeking Protection in Allah\'s Words',
      arabic: 'أَعُوذُ بِكَلِمَاتِ اللَّهِ التَّامَّاتِ مِنْ شَرِّ مَا خَلَقَ',
      transliteration: 'A\'udhu bi kalimatil-lahit-tammati min sharri ma khalaq',
      translation: 'I seek refuge in the perfect words of Allah from the evil of what He created.',
      targetCount: 3,
      virtue: 'Protection from poisonous stings, insects, and harm.',
    ),
  ];

  /// Tactile feedback on tap with distinct double-pulse on milestones (33, 66, 100 or target)
  static void onCountTap({required bool isMilestone}) {
    if (isMilestone) {
      HapticFeedback.heavyImpact();
      Future.delayed(const Duration(milliseconds: 90), () {
        HapticFeedback.mediumImpact();
      });
    } else {
      HapticFeedback.selectionClick();
    }
  }

  /// Reset tactile feedback
  static void onReset() {
    HapticFeedback.mediumImpact();
  }
}

