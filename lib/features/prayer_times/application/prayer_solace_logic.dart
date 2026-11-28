import 'package:adhan/adhan.dart';
import 'package:muslim_hub/core/components/artwork/prayer_thumbnail_artwork.dart';
import 'package:muslim_hub/core/components/artwork/scene_artwork.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';

class RakatItem {
  final String title;
  final String stage;
  final int count;
  final bool isFard;

  const RakatItem({
    required this.title,
    required this.stage,
    required this.count,
    required this.isFard,
  });
}

class PrayerSolaceLogic {
  static PhosphorIconData getPrayerIcon(Prayer prayer) {
    return switch (prayer) {
      Prayer.fajr => PhosphorIcons.moonStarsFill,
      Prayer.sunrise => PhosphorIcons.sunHorizonFill,
      Prayer.dhuhr => PhosphorIcons.sunFill,
      Prayer.asr => PhosphorIcons.cloudSunFill,
      Prayer.maghrib => PhosphorIcons.sunHorizonFill,
      Prayer.isha => PhosphorIcons.moonFill,
      _ => PhosphorIcons.sparkleFill,
    };
  }

  static String getEndTargetName(Prayer prayer, bool isUrdu) {
    return switch (prayer) {
      Prayer.fajr => isUrdu ? 'طلوعِ آفتاب' : 'Sunrise',
      Prayer.sunrise => isUrdu ? 'نمازِ ظہر' : 'Dhuhr',
      Prayer.dhuhr => isUrdu ? 'نمازِ عصر' : 'Asr',
      Prayer.asr => isUrdu ? 'نمازِ مغرب' : 'Maghrib',
      Prayer.maghrib => isUrdu ? 'نمازِ عشاء' : 'Isha',
      Prayer.isha => isUrdu ? 'نمازِ فجر' : 'Fajr',
      _ => '',
    };
  }

  static PrayerThumbnailType getThumbnailType(Prayer prayer) {
    return switch (prayer) {
      Prayer.fajr => PrayerThumbnailType.fajr,
      Prayer.sunrise => PrayerThumbnailType.sunrise,
      Prayer.dhuhr => PrayerThumbnailType.dhuhr,
      Prayer.asr => PrayerThumbnailType.asr,
      Prayer.maghrib => PrayerThumbnailType.maghrib,
      Prayer.isha => PrayerThumbnailType.isha,
      _ => PrayerThumbnailType.dhuhr,
    };
  }

  static String getPrayerAsset(Prayer prayer) {
    return switch (prayer) {
      Prayer.fajr => 'assets/images/fajr.webp',
      Prayer.sunrise => 'assets/images/fajr.webp',
      Prayer.dhuhr => 'assets/images/dhuhr.webp',
      Prayer.asr => 'assets/images/asr.webp',
      Prayer.maghrib => 'assets/images/maghrib.webp',
      Prayer.isha => 'assets/images/isha.webp',
      _ => 'assets/images/fajr.webp',
    };
  }

  static SceneArt getFallbackScene(Prayer prayer) {
    return switch (prayer) {
      Prayer.fajr => SceneArt.madinah,
      Prayer.sunrise => SceneArt.sunrise,
      Prayer.dhuhr => SceneArt.noon,
      Prayer.asr => SceneArt.mosque,
      Prayer.maghrib => SceneArt.sunset,
      Prayer.isha => SceneArt.makkah,
      _ => SceneArt.mosque,
    };
  }

  static String getArabicName(Prayer prayer) {
    return switch (prayer) {
      Prayer.fajr => 'صَلَاةُ الفَجْرِ',
      Prayer.sunrise => 'الشُّرُوق',
      Prayer.dhuhr => 'صَلَاةُ الظُّهْرِ',
      Prayer.asr => 'صَلَاةُ العَصْرِ',
      Prayer.maghrib => 'صَلَاةُ المَغْرِبِ',
      Prayer.isha => 'صَلَاةُ العِشَاءِ',
      _ => 'الصَّلَاة',
    };
  }

  static String getEnglishName(Prayer prayer) {
    return switch (prayer) {
      Prayer.fajr => 'Fajr (Dawn Prayer)',
      Prayer.sunrise => 'Sunrise (Shuruq)',
      Prayer.dhuhr => 'Dhuhr (Midday Prayer)',
      Prayer.asr => 'Asr (Afternoon Prayer)',
      Prayer.maghrib => 'Maghrib (Sunset Prayer)',
      Prayer.isha => 'Isha (Night Prayer)',
      _ => 'Prayer',
    };
  }

  static String getUrduName(Prayer prayer) {
    return switch (prayer) {
      Prayer.fajr => 'نمازِ فجر (صبح صادق)',
      Prayer.sunrise => 'طلوعِ آفتاب (اشراق)',
      Prayer.dhuhr => 'نمازِ ظہر (دوپہر)',
      Prayer.asr => 'نمازِ عصر (سہ پہر)',
      Prayer.maghrib => 'نمازِ مغرب (غروبِ آفتاب)',
      Prayer.isha => 'نمازِ عشاء (رات)',
      _ => 'نماز',
    };
  }

  static List<RakatItem> getRakatList(Prayer prayer, bool isUrdu) {
    return switch (prayer) {
      Prayer.fajr => [
        RakatItem(
          title: isUrdu ? '۲ رکعت سنتِ مؤکدہ' : '2 Sunnah Mu\'akkadah',
          stage: isUrdu ? 'پہلے' : 'Before',
          count: 2,
          isFard: false,
        ),
        RakatItem(
          title: isUrdu ? '۲ رکعت فرض' : '2 Fard',
          stage: isUrdu ? 'فرض' : 'Obligatory',
          count: 2,
          isFard: true,
        ),
      ],
      Prayer.dhuhr => [
        RakatItem(
          title: isUrdu ? '۴ رکعت سنتِ مؤکدہ' : '4 Sunnah Mu\'akkadah',
          stage: isUrdu ? 'پہلے' : 'Before',
          count: 4,
          isFard: false,
        ),
        RakatItem(
          title: isUrdu ? '۴ رکعت فرض' : '4 Fard',
          stage: isUrdu ? 'فرض' : 'Obligatory',
          count: 4,
          isFard: true,
        ),
        RakatItem(
          title: isUrdu ? '۲ رکعت سنتِ مؤکدہ' : '2 Sunnah Mu\'akkadah',
          stage: isUrdu ? 'بعد' : 'After',
          count: 2,
          isFard: false,
        ),
        RakatItem(
          title: isUrdu ? '۲ رکعت نفل' : '2 Nafl',
          stage: isUrdu ? 'نفل' : 'Optional',
          count: 2,
          isFard: false,
        ),
      ],
      Prayer.asr => [
        RakatItem(
          title: isUrdu ? '۴ رکعت سنتِ غیر مؤکدہ' : '4 Sunnah Ghayr-Mu\'akkadah',
          stage: isUrdu ? 'پہلے' : 'Before',
          count: 4,
          isFard: false,
        ),
        RakatItem(
          title: isUrdu ? '۴ رکعت فرض' : '4 Fard',
          stage: isUrdu ? 'فرض' : 'Obligatory',
          count: 4,
          isFard: true,
        ),
      ],
      Prayer.maghrib => [
        RakatItem(
          title: isUrdu ? '۳ رکعت فرض' : '3 Fard',
          stage: isUrdu ? 'فرض' : 'Obligatory',
          count: 3,
          isFard: true,
        ),
        RakatItem(
          title: isUrdu ? '۲ رکعت سنتِ مؤکدہ' : '2 Sunnah Mu\'akkadah',
          stage: isUrdu ? 'بعد' : 'After',
          count: 2,
          isFard: false,
        ),
        RakatItem(
          title: isUrdu ? '۲ رکعت نفل' : '2 Nafl',
          stage: isUrdu ? 'نفل' : 'Optional',
          count: 2,
          isFard: false,
        ),
      ],
      Prayer.isha => [
        RakatItem(
          title: isUrdu ? '۴ رکعت فرض' : '4 Fard',
          stage: isUrdu ? 'فرض' : 'Obligatory',
          count: 4,
          isFard: true,
        ),
        RakatItem(
          title: isUrdu ? '۲ رکعت سنتِ مؤکدہ' : '2 Sunnah Mu\'akkadah',
          stage: isUrdu ? 'بعد' : 'After',
          count: 2,
          isFard: false,
        ),
        RakatItem(
          title: isUrdu ? '۳ رکعت وتر واجب' : '3 Witr Wajib',
          stage: isUrdu ? 'واجب' : 'Wajib',
          count: 3,
          isFard: true,
        ),
        RakatItem(
          title: isUrdu ? '۲ رکعت نفل' : '2 Nafl',
          stage: isUrdu ? 'نفل' : 'Optional',
          count: 2,
          isFard: false,
        ),
      ],
      _ => [],
    };
  }

  static String getSpiritualTitle(Prayer prayer, bool isUrdu) {
    return switch (prayer) {
      Prayer.fajr => isUrdu ? 'فجر کی برکت اور صبح کا نور' : 'Dawn\'s Renewal & Awakening',
      Prayer.sunrise => isUrdu ? 'اشراق کا وقت اور دن کا آغاز' : 'Post-Sunrise Illumination',
      Prayer.dhuhr => isUrdu ? 'دوپہر کی یکسوئی اور استقامت' : 'Midday Stillness & Surrender',
      Prayer.asr => isUrdu ? 'عصر کی حفاظت اور گواہی' : 'Afternoon Sentinel & Vigil',
      Prayer.maghrib => isUrdu ? 'غروب اور شکر گزاری' : 'Twilight Gratitude & Dusk',
      Prayer.isha => isUrdu ? 'رات کی آسودگی اور وتر کا کمال' : 'Night\'s Solace & Rest',
      _ => '',
    };
  }

  static String getSpiritualDescription(Prayer prayer, bool isUrdu) {
    return switch (prayer) {
      Prayer.fajr => isUrdu
          ? 'صبح صادق کا وقت فرشتوں کی حاضری اور دن کے آغاز میں برکت کا چشمہ ہے۔'
          : 'Witnessed by the angels of dawn; the soul awakens in gratitude before the world stirs.',
      Prayer.sunrise => isUrdu
          ? 'آفتاب کے افق سے بلند ہوتے ہی اشراق کی رکعتیں رزق اور دن کے احوال میں نور بھر دیتی ہیں۔'
          : 'As the sun ascends, remembrance clears the heart for purposeful labor and inner peace.',
      Prayer.dhuhr => isUrdu
          ? 'دن کے ہنگاموں میں سر تسلیم خم کر کے بندہ دنیا کی مصروفیات کو رب کے حضور روک دیتا ہے۔'
          : 'Midday brings pause from the rush of world affairs, renewing our conscious covenant with the Creator.',
      Prayer.asr => isUrdu
          ? 'نمازِ وسطیٰ جس کی تاکید قرآنِ مجید میں خاص طور پر فرمائی گئی، فرشتوں کی تبدیلی کا پاکیزہ لمحہ۔'
          : 'The middle prayer of paramount vigilance, honored by Allah as angels ascend to bear testimony.',
      Prayer.maghrib => isUrdu
          ? 'روزہ دار کا افطار، دن کا خاتمہ اور رب کی نعمات کا شکر ادا کرنے کا متبرک وقت۔'
          : 'The transition from daylight into twilight, an oasis of grateful repentance and reflection.',
      Prayer.isha => isUrdu
          ? 'رات کی چادر تلے آخری فرض سجدہ، جو دل کو پرسکون نیند اور اگلی صبح کے عزم سے ہمکنار کرتا ہے۔'
          : 'The sacred nocturnal sanctuary before sleep; standing in tranquil devotion beneath the starry mantle.',
      _ => '',
    };
  }
}

