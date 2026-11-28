import 'package:adhan/adhan.dart';
import 'package:flutter/material.dart';
import 'package:muslim_hub/features/prayer_times/application/prayer_times_settings.dart';

/// Pure logic and presentation utilities for Monthly Prayer Timetable
class MonthlyTimetableLogic {
  MonthlyTimetableLogic._();

  static DateTime getPrayerTime(PrayerTimes times, Prayer prayer) {
    return switch (prayer) {
      Prayer.fajr => times.fajr,
      Prayer.sunrise => times.sunrise,
      Prayer.dhuhr => times.dhuhr,
      Prayer.asr => times.asr,
      Prayer.maghrib => times.maghrib,
      Prayer.isha => times.isha,
      _ => times.fajr,
    };
  }

  static String getPrayerName(Prayer? prayer, bool isUrdu) {
    if (prayer == null) return isUrdu ? 'تمام اوقات' : 'All Prayers';
    return switch (prayer) {
      Prayer.fajr => isUrdu ? 'فجر' : 'Fajr',
      Prayer.sunrise => isUrdu ? 'طلوع' : 'Sunrise',
      Prayer.dhuhr => isUrdu ? 'ظہر' : 'Dhuhr',
      Prayer.asr => isUrdu ? 'عصر' : 'Asr',
      Prayer.maghrib => isUrdu ? 'مغرب' : 'Maghrib',
      Prayer.isha => isUrdu ? 'عشاء' : 'Isha',
      _ => '',
    };
  }

  static String getArabicPrayerName(Prayer? prayer) {
    if (prayer == null) return 'الكل';
    return switch (prayer) {
      Prayer.fajr => 'الفجر',
      Prayer.sunrise => 'الشروق',
      Prayer.dhuhr => 'الظهر',
      Prayer.asr => 'العصر',
      Prayer.maghrib => 'المغرب',
      Prayer.isha => 'العشاء',
      _ => '',
    };
  }

  static IconData getPrayerIcon(Prayer? prayer) {
    if (prayer == null) return Icons.view_agenda_rounded;
    return switch (prayer) {
      Prayer.fajr => Icons.nights_stay_rounded,
      Prayer.sunrise => Icons.wb_sunny_outlined,
      Prayer.dhuhr => Icons.wb_sunny_rounded,
      Prayer.asr => Icons.wb_cloudy_rounded,
      Prayer.maghrib => Icons.wb_twilight_rounded,
      Prayer.isha => Icons.bedtime_rounded,
      _ => Icons.access_time_rounded,
    };
  }

  static ({String mainLabel, String subLabel}) getPrayerWindowInfo(
    BuildContext context,
    Prayer prayer,
    PrayerTimes times,
    PrayerTimesSettings settings,
    bool isUrdu,
  ) {
    final tf = settings.timeFormat;
    switch (prayer) {
      case Prayer.fajr:
        final dur = times.sunrise.difference(times.fajr);
        final sunStr = tf.formatTimeWithContext(context, times.sunrise);
        final main = isUrdu
            ? 'طلوع آفتاب $sunStr تک'
            : 'Ends at Sunrise $sunStr';
        final sub = isUrdu
            ? '${dur.inHours > 0 ? '${dur.inHours} گھنٹے ' : ''}${dur.inMinutes % 60} منٹ دورانیہ'
            : '${dur.inHours > 0 ? '${dur.inHours}h ' : ''}${dur.inMinutes % 60}m duration';
        return (mainLabel: main, subLabel: sub);

      case Prayer.sunrise:
        final main = isUrdu
            ? 'مکروہ نماز کا وقت'
            : 'Forbidden prayer time';
        final sub = isUrdu
            ? '~۲۰ منٹ بعد اشراق'
            : '~20m until Ishraq';
        return (mainLabel: main, subLabel: sub);

      case Prayer.dhuhr:
        final dur = times.asr.difference(times.dhuhr);
        final asrStr = tf.formatTimeWithContext(context, times.asr);
        final main = isUrdu
            ? 'عصر $asrStr تک'
            : 'Ends at Asr $asrStr';
        final sub = isUrdu
            ? '${dur.inHours > 0 ? '${dur.inHours} گھنٹے ' : ''}${dur.inMinutes % 60} منٹ دورانیہ'
            : '${dur.inHours > 0 ? '${dur.inHours}h ' : ''}${dur.inMinutes % 60}m duration';
        return (mainLabel: main, subLabel: sub);

      case Prayer.asr:
        final dur = times.maghrib.difference(times.asr);
        final magStr = tf.formatTimeWithContext(context, times.maghrib);
        final main = isUrdu
            ? 'مغرب $magStr تک'
            : 'Ends at Maghrib $magStr';
        final sub = isUrdu
            ? '${dur.inHours > 0 ? '${dur.inHours} گھنٹے ' : ''}${dur.inMinutes % 60} منٹ دورانیہ'
            : '${dur.inHours > 0 ? '${dur.inHours}h ' : ''}${dur.inMinutes % 60}m duration';
        return (mainLabel: main, subLabel: sub);

      case Prayer.maghrib:
        final dur = times.isha.difference(times.maghrib);
        final ishaStr = tf.formatTimeWithContext(context, times.isha);
        final main = isUrdu
            ? 'عشاء $ishaStr تک'
            : 'Ends at Isha $ishaStr';
        final sub = isUrdu
            ? '${dur.inHours > 0 ? '${dur.inHours} گھنٹے ' : ''}${dur.inMinutes % 60} منٹ دورانیہ'
            : '${dur.inHours > 0 ? '${dur.inHours}h ' : ''}${dur.inMinutes % 60}m duration';
        return (mainLabel: main, subLabel: sub);

      case Prayer.isha:
        final main = isUrdu
            ? 'نصف رات تک مسنون وقت'
            : 'Sunnah until Islamic Midnight';
        final sub = isUrdu
            ? 'فجر کے آغاز تک شرعی وقت'
            : 'Valid until Fajr dawn';
        return (mainLabel: main, subLabel: sub);

      default:
        return (mainLabel: '', subLabel: '');
    }
  }
}

