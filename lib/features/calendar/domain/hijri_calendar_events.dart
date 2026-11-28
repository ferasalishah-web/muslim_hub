import 'package:hijri/hijri_calendar.dart';
import 'package:intl/intl.dart';
import 'package:muslim_hub/data/models/hijri_correction.dart';

/// Supported year bounds of the underlying `hijri` conversion package.
const int kMinSupportedHijriYear = 1356;
const int kMaxSupportedHijriYear = 1500;

enum IslamicEventCategory {
  eid,
  sacredNight,
  holyDay,
  whiteDays,
}

class IslamicCalendarEvent {
  const IslamicCalendarEvent({
    required this.hMonth,
    required this.hDay,
    required this.titleEn,
    required this.titleUr,
    required this.descriptionEn,
    required this.descriptionUr,
    required this.category,
  });

  final int hMonth;
  final int hDay;
  final String titleEn;
  final String titleUr;
  final String descriptionEn;
  final String descriptionUr;
  final IslamicEventCategory category;

  String title({required bool isUrdu}) => isUrdu ? titleUr : titleEn;
  String description({required bool isUrdu}) =>
      isUrdu ? descriptionUr : descriptionEn;
}

class UpcomingMilestone {
  const UpcomingMilestone({
    required this.event,
    required this.hYear,
    required this.gregorianDate,
    required this.daysRemaining,
  });

  final IslamicCalendarEvent event;
  final int hYear;
  final DateTime gregorianDate;
  final int daysRemaining;
}

class LunarPhaseInfo {
  const LunarPhaseInfo({
    required this.illumination,
    required this.isWaxing,
    required this.labelEn,
    required this.labelUr,
  });

  /// Normalized illuminated fraction from `0.0` (new moon) to `1.0` (full moon).
  final double illumination;
  final bool isWaxing;
  final String labelEn;
  final String labelUr;

  String label({required bool isUrdu}) => isUrdu ? labelUr : labelEn;
}

int hijriCorrectionOffsetDays(HijriCorrection correction) => switch (correction) {
  HijriCorrection.minus2Days => -2,
  HijriCorrection.minus1Day => -1,
  HijriCorrection.none => 0,
  HijriCorrection.plus1Day => 1,
  HijriCorrection.plus2Days => 2,
};

/// Converts a user-corrected Hijri date `(hYear, hMonth, hDay)` back to its
/// true Gregorian calendar date so weekdays and solar prayer times never drift.
DateTime gregorianForCorrectedHijri(
  int hYear,
  int hMonth,
  int hDay,
  HijriCorrection correction,
) {
  final rawGregorian = HijriCalendar().hijriToGregorian(hYear, hMonth, hDay);
  final offset = hijriCorrectionOffsetDays(correction);
  final adjusted = rawGregorian.subtract(Duration(days: offset));
  return DateTime(adjusted.year, adjusted.month, adjusted.day);
}

/// Converts a real Gregorian calendar date into its user-corrected [HijriCalendar].
HijriCalendar correctedHijriForGregorian(
  DateTime gregorianDate,
  HijriCorrection correction,
) {
  final cleanGregorian = DateTime(
    gregorianDate.year,
    gregorianDate.month,
    gregorianDate.day,
  );
  return HijriCalendar.fromDate(cleanGregorian.getAdjusted(correction));
}

/// Safely steps by [deltaMonths] (`-1` or `+1`) clamped within package bounds.
({int year, int month}) stepHijriMonth(
  int hYear,
  int hMonth,
  int deltaMonths,
) {
  var totalMonths = hYear * 12 + (hMonth - 1) + deltaMonths;
  final minTotal = kMinSupportedHijriYear * 12;
  final maxTotal = kMaxSupportedHijriYear * 12 + 11;
  totalMonths = totalMonths.clamp(minTotal, maxTotal);
  return (year: totalMonths ~/ 12, month: (totalMonths % 12) + 1);
}

bool canStepHijriMonth(int hYear, int hMonth, int deltaMonths) {
  final stepped = stepHijriMonth(hYear, hMonth, deltaMonths);
  return stepped.year != hYear || stepped.month != hMonth;
}

/// Formats the Gregorian range spanned by a complete Hijri month, e.g.
/// `"November 2026"`, `"Nov – Dec 2026"`, or `"Dec 2026 – Jan 2027"`.
String formatGregorianSpanForHijriMonth({
  required int hYear,
  required int hMonth,
  required HijriCorrection correction,
  required String languageCode,
}) {
  final daysInMonth = HijriCalendar().getDaysInMonth(hYear, hMonth);
  final firstGreg = gregorianForCorrectedHijri(hYear, hMonth, 1, correction);
  final lastGreg = gregorianForCorrectedHijri(
    hYear,
    hMonth,
    daysInMonth,
    correction,
  );

  if (firstGreg.year == lastGreg.year && firstGreg.month == lastGreg.month) {
    return DateFormat('MMMM yyyy', languageCode).format(firstGreg);
  }
  if (firstGreg.year == lastGreg.year) {
    final startMonth = DateFormat('MMM', languageCode).format(firstGreg);
    final endMonthYear = DateFormat('MMM yyyy', languageCode).format(lastGreg);
    return '$startMonth – $endMonthYear';
  }
  final startMonthYear = DateFormat('MMM yyyy', languageCode).format(firstGreg);
  final endMonthYear = DateFormat('MMM yyyy', languageCode).format(lastGreg);
  return '$startMonthYear – $endMonthYear';
}

bool isWhiteDay(int hDay) => hDay == 13 || hDay == 14 || hDay == 15;

bool isSunnahMondayOrThursday(DateTime gregorianDate) =>
    gregorianDate.weekday == DateTime.monday ||
    gregorianDate.weekday == DateTime.thursday;

LunarPhaseInfo lunarPhaseForHijriDay(int hDay, int daysInMonth) {
  final clampedMonthDays = daysInMonth.clamp(29, 30);
  final halfMonth = clampedMonthDays / 2.0;
  final progress = ((hDay - 1) / (clampedMonthDays - 1)).clamp(0.0, 1.0);
  final isWaxing = hDay <= halfMonth;
  final illumination = (1.0 - ((hDay - halfMonth).abs() / halfMonth)).clamp(
    0.04,
    1.0,
  );

  if (hDay <= 2 || progress >= 0.96) {
    return LunarPhaseInfo(
      illumination: illumination,
      isWaxing: isWaxing,
      labelEn: 'New Crescent',
      labelUr: 'نیا چاند (ہلال)',
    );
  }
  if (hDay <= 6) {
    return LunarPhaseInfo(
      illumination: illumination,
      isWaxing: true,
      labelEn: 'Waxing Crescent',
      labelUr: 'بڑھتا ہلال',
    );
  }
  if (hDay <= 9) {
    return LunarPhaseInfo(
      illumination: illumination,
      isWaxing: true,
      labelEn: 'First Quarter',
      labelUr: 'پہلی تربیع',
    );
  }
  if (hDay <= 12) {
    return LunarPhaseInfo(
      illumination: illumination,
      isWaxing: true,
      labelEn: 'Waxing Gibbous',
      labelUr: 'بڑھتا قمر',
    );
  }
  if (hDay <= 16) {
    return LunarPhaseInfo(
      illumination: 1.0,
      isWaxing: isWaxing,
      labelEn: 'Full Moon (Badr)',
      labelUr: 'چودھویں کا چاند (بدر)',
    );
  }
  if (hDay <= 20) {
    return LunarPhaseInfo(
      illumination: illumination,
      isWaxing: false,
      labelEn: 'Waning Gibbous',
      labelUr: 'گھٹتا قمر',
    );
  }
  if (hDay <= 23) {
    return LunarPhaseInfo(
      illumination: illumination,
      isWaxing: false,
      labelEn: 'Last Quarter',
      labelUr: 'آخری تربیع',
    );
  }
  return LunarPhaseInfo(
    illumination: illumination,
    isWaxing: false,
    labelEn: 'Waning Crescent',
    labelUr: 'آخری ہلال',
  );
}

const List<IslamicCalendarEvent> kMajorIslamicEvents = [
  IslamicCalendarEvent(
    hMonth: 1,
    hDay: 1,
    titleEn: 'Islamic New Year',
    titleUr: 'نیا اسلامی سال (یکم محرم)',
    descriptionEn: 'First day of Muharram marking the Hijrah calendar year.',
    descriptionUr: 'ہجری سال کا پہلا مبارک دن اور محرم الحرام کا آغاز۔',
    category: IslamicEventCategory.holyDay,
  ),
  IslamicCalendarEvent(
    hMonth: 1,
    hDay: 9,
    titleEn: "Tasu'a (Day Before Ashura)",
    titleUr: 'تاسوعا (۹ محرم)',
    descriptionEn: 'Recommended Sunnah fast paired with the 10th of Muharram.',
    descriptionUr: 'یومِ عاشوراء کے ساتھ ۹ محرم کا مسنون روزہ رکھنا مستحب ہے۔',
    category: IslamicEventCategory.holyDay,
  ),
  IslamicCalendarEvent(
    hMonth: 1,
    hDay: 10,
    titleEn: 'Day of Ashura',
    titleUr: 'یومِ عاشوراء (۱۰ محرم)',
    descriptionEn: 'Fasting expiates the sins of the previous year (Muslim).',
    descriptionUr: 'اس دن کا روزہ گزشتہ ایک سال کے گناہوں کا کفارہ ہے۔',
    category: IslamicEventCategory.holyDay,
  ),
  IslamicCalendarEvent(
    hMonth: 3,
    hDay: 12,
    titleEn: "12 Rabi' al-Awwal",
    titleUr: '۱۲ ربیع الاول',
    descriptionEn: 'Remembering the noble Seerah & sending abundant Salawat.',
    descriptionUr: 'سیرتِ طیبہ ﷺ کا تذکرہ اور کثرتِ درود و سلام کا دن۔',
    category: IslamicEventCategory.holyDay,
  ),
  IslamicCalendarEvent(
    hMonth: 7,
    hDay: 27,
    titleEn: "Isra' & Mi'raj",
    titleUr: 'شبِ معراج (۲۷ رجب)',
    descriptionEn: 'Commemorating the Night Journey and gift of five daily prayers.',
    descriptionUr: 'واقعۂ معراج اور پنجگانہ نمازوں کے عظیم تحفے کی یاد۔',
    category: IslamicEventCategory.sacredNight,
  ),
  IslamicCalendarEvent(
    hMonth: 8,
    hDay: 15,
    titleEn: 'Mid-Sha‘ban (Shab-e-Barat)',
    titleUr: 'نصف شعبان (شبِ برات)',
    descriptionEn: 'Night of seeking forgiveness and preparing the heart for Ramadan.',
    descriptionUr: 'مغفرت کی طلب اور رمضان المبارک کی تیاری کی مبارک گھڑی۔',
    category: IslamicEventCategory.sacredNight,
  ),
  IslamicCalendarEvent(
    hMonth: 9,
    hDay: 1,
    titleEn: 'Start of Ramadan',
    titleUr: 'آغازِ رمضان المبارک',
    descriptionEn: 'Beginning of the blessed month of fasting, Qur’an, and mercy.',
    descriptionUr: 'روزے، تلاوتِ قرآن اور رحمت و مغفرت کے بابرکت مہینے کا آغاز۔',
    category: IslamicEventCategory.sacredNight,
  ),
  IslamicCalendarEvent(
    hMonth: 9,
    hDay: 21,
    titleEn: 'First Odd Night of Last Ashra',
    titleUr: 'آخری عشرے کی پہلی طاق رات',
    descriptionEn: 'Seek Laylat al-Qadr in prayer, Qur’an, and sincere Dua.',
    descriptionUr: 'شبِ قدر کی تلاش میں قیامِ لیل، تلاوت اور دعاؤں کی رات۔',
    category: IslamicEventCategory.sacredNight,
  ),
  IslamicCalendarEvent(
    hMonth: 9,
    hDay: 23,
    titleEn: '23rd Ramadan (Odd Night)',
    titleUr: '۲۳ رمضان (طاق رات)',
    descriptionEn: 'Blessed odd night to seek Laylat al-Qadr.',
    descriptionUr: 'شبِ قدر کی جستجو کی بابرکت طاق رات۔',
    category: IslamicEventCategory.sacredNight,
  ),
  IslamicCalendarEvent(
    hMonth: 9,
    hDay: 25,
    titleEn: '25th Ramadan (Odd Night)',
    titleUr: '۲۵ رمضان (طاق رات)',
    descriptionEn: 'Blessed odd night to seek Laylat al-Qadr.',
    descriptionUr: 'شبِ قدر کی جستجو کی بابرکت طاق رات۔',
    category: IslamicEventCategory.sacredNight,
  ),
  IslamicCalendarEvent(
    hMonth: 9,
    hDay: 27,
    titleEn: '27th Ramadan (Laylat al-Qadr Night)',
    titleUr: '۲۷ رمضان (ممکنہ شبِ قدر)',
    descriptionEn: 'Worship in Laylat al-Qadr is better than a thousand months.',
    descriptionUr: 'شبِ قدر کی عبادت ہزار مہینوں کی عبادت سے بہتر ہے۔',
    category: IslamicEventCategory.sacredNight,
  ),
  IslamicCalendarEvent(
    hMonth: 9,
    hDay: 29,
    titleEn: '29th Ramadan (Last Odd Night)',
    titleUr: '۲۹ رمضان (آخری طاق رات)',
    descriptionEn: 'Final odd night of Ramadan seeking acceptance and forgiveness.',
    descriptionUr: 'رمضان کی آخری طاق رات، قبولیت اور مغفرت کی دعا۔',
    category: IslamicEventCategory.sacredNight,
  ),
  IslamicCalendarEvent(
    hMonth: 10,
    hDay: 1,
    titleEn: 'Eid al-Fitr',
    titleUr: 'عید الفطر',
    descriptionEn: 'Festival of gratitude completing the blessed month of Ramadan.',
    descriptionUr: 'رمضان المبارک کی تکمیل پر شکر و مسرت کا عظیم دن۔',
    category: IslamicEventCategory.eid,
  ),
  IslamicCalendarEvent(
    hMonth: 12,
    hDay: 1,
    titleEn: 'First Ten Days of Dhul Hijjah',
    titleUr: 'عشرۂ ذو الحجہ کا آغاز',
    descriptionEn: 'No days are greater to Allah for righteous deeds than these ten.',
    descriptionUr: 'سال کے سب سے افضل دس دن جن میں نیک عمل اللہ کو بے حد محبوب ہے۔',
    category: IslamicEventCategory.holyDay,
  ),
  IslamicCalendarEvent(
    hMonth: 12,
    hDay: 8,
    titleEn: 'Day of Tarwiyah',
    titleUr: 'یومِ ترویہ (۸ ذو الحجہ)',
    descriptionEn: 'Beginning of the sacred Hajj rites toward Mina.',
    descriptionUr: 'حج کے مبارک مناسک اور منیٰ کی روانگی کا دن۔',
    category: IslamicEventCategory.holyDay,
  ),
  IslamicCalendarEvent(
    hMonth: 12,
    hDay: 9,
    titleEn: 'Day of Arafah',
    titleUr: 'یومِ عرفہ (۹ ذو الحجہ)',
    descriptionEn: 'Fasting expiates two years of sins for non-pilgrims (Muslim).',
    descriptionUr: 'غیر حاجی کے لیے اس دن کا روزہ دو سال کے گناہوں کا کفارہ ہے۔',
    category: IslamicEventCategory.eid,
  ),
  IslamicCalendarEvent(
    hMonth: 12,
    hDay: 10,
    titleEn: 'Eid al-Adha',
    titleUr: 'عید الاضحیٰ (۱۰ ذو الحجہ)',
    descriptionEn: 'Festival of Sacrifice honoring Prophet Ibrahim’s devotion.',
    descriptionUr: 'سنتِ ابراہیمیؑ کی یاد میں قربانی اور خوشی کا عظیم دن۔',
    category: IslamicEventCategory.eid,
  ),
  IslamicCalendarEvent(
    hMonth: 12,
    hDay: 11,
    titleEn: 'Days of Tashreeq',
    titleUr: 'ایامِ تشریق (۱۱ ذو الحجہ)',
    descriptionEn: 'Days of Takbeer, gratitude, and remembrance of Allah.',
    descriptionUr: 'تکبیراتِ تشریق اور اللہ کے شکر و ذکر کا مبارک دن۔',
    category: IslamicEventCategory.holyDay,
  ),
  IslamicCalendarEvent(
    hMonth: 12,
    hDay: 12,
    titleEn: 'Days of Tashreeq',
    titleUr: 'ایامِ تشریق (۱۲ ذو الحجہ)',
    descriptionEn: 'Days of Takbeer, gratitude, and remembrance of Allah.',
    descriptionUr: 'تکبیراتِ تشریق اور اللہ کے شکر و ذکر کا مبارک دن۔',
    category: IslamicEventCategory.holyDay,
  ),
  IslamicCalendarEvent(
    hMonth: 12,
    hDay: 13,
    titleEn: 'Days of Tashreeq',
    titleUr: 'ایامِ تشریق (۱۳ ذو الحجہ)',
    descriptionEn: 'Final day of Tashreeq and Takbeer after obligatory prayers.',
    descriptionUr: 'ایامِ تشریق کا آخری دن اور فرض نمازوں کے بعد تکبیرات۔',
    category: IslamicEventCategory.holyDay,
  ),
];

IslamicCalendarEvent? majorEventForHijriDate(int hMonth, int hDay) {
  for (final event in kMajorIslamicEvents) {
    if (event.hMonth == hMonth && event.hDay == hDay) {
      return event;
    }
  }
  return null;
}

List<IslamicCalendarEvent> eventsForHijriMonth(int hMonth) {
  return kMajorIslamicEvents
      .where((e) => e.hMonth == hMonth)
      .toList(growable: false);
}

/// Computes upcoming sacred milestones relative to [todayGregorian].
/// Prioritizes major Islamic holidays and also includes the next White Days
/// (13th of the upcoming or current Hijri month) when helpful.
List<UpcomingMilestone> upcomingMilestonesFrom({
  required DateTime todayGregorian,
  required HijriCorrection correction,
  int limit = 4,
}) {
  final todayClean = DateTime(
    todayGregorian.year,
    todayGregorian.month,
    todayGregorian.day,
  );
  final todayHijri = correctedHijriForGregorian(todayClean, correction);
  final candidates = <UpcomingMilestone>[];

  for (final event in kMajorIslamicEvents) {
    final candidateYear =
        (event.hMonth > todayHijri.hMonth ||
            (event.hMonth == todayHijri.hMonth && event.hDay >= todayHijri.hDay))
        ? todayHijri.hYear
        : todayHijri.hYear + 1;
    if (candidateYear > kMaxSupportedHijriYear) continue;

    final greg = gregorianForCorrectedHijri(
      candidateYear,
      event.hMonth,
      event.hDay,
      correction,
    );
    final diff = greg.difference(todayClean).inDays;
    if (diff >= 0) {
      candidates.add(
        UpcomingMilestone(
          event: event,
          hYear: candidateYear,
          gregorianDate: greg,
          daysRemaining: diff,
        ),
      );
    }
  }

  // Also offer the next Ayyam al-Beed (13th) starting day so active months
  // without annual Eid/Ashura still show an actionable Sunnah fast milestone.
  var whiteYear = todayHijri.hYear;
  var whiteMonth = todayHijri.hMonth;
  if (todayHijri.hDay > 13) {
    final nextMonth = stepHijriMonth(whiteYear, whiteMonth, 1);
    whiteYear = nextMonth.year;
    whiteMonth = nextMonth.month;
  }
  if (whiteMonth != 9 && whiteMonth != 12) {
    final whiteGreg = gregorianForCorrectedHijri(
      whiteYear,
      whiteMonth,
      13,
      correction,
    );
    final whiteDiff = whiteGreg.difference(todayClean).inDays;
    if (whiteDiff >= 0) {
      candidates.add(
        UpcomingMilestone(
          event: IslamicCalendarEvent(
            hMonth: whiteMonth,
            hDay: 13,
            titleEn: 'Ayyam al-Beed (White Days 13–15)',
            titleUr: 'ایامِ بیض کے روزے (۱۳ تا ۱۵)',
            descriptionEn:
                'Fasting the 13th, 14th, and 15th carries the reward of fasting all year.',
            descriptionUr:
                'ہر ہجری مہینے کی ۱۳، ۱۴ اور ۱۵ تاریخ کے مسنون روزے۔',
            category: IslamicEventCategory.whiteDays,
          ),
          hYear: whiteYear,
          gregorianDate: whiteGreg,
          daysRemaining: whiteDiff,
        ),
      );
    }
  }

  candidates.sort((a, b) => a.daysRemaining.compareTo(b.daysRemaining));
  return candidates.take(limit).toList(growable: false);
}

