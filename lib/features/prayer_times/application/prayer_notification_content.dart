import 'package:muslim_hub/core/providers/app_settings_notifier.dart';
import 'package:muslim_hub/features/prayer_times/application/prayer_times_settings.dart';

/// Localized, authentic notification content for prayer times.
class PrayerNotificationContent {
  PrayerNotificationContent._();

  /// Formats time in clean 12-hour format without external intl dependency.
  static String formatTimeShort(DateTime time, {bool is24Hour = false}) {
    if (is24Hour) {
      final h = time.hour.toString().padLeft(2, '0');
      final m = time.minute.toString().padLeft(2, '0');
      return '$h:$m';
    }
    final hour = time.hour == 0 ? 12 : (time.hour > 12 ? time.hour - 12 : time.hour);
    final minute = time.minute.toString().padLeft(2, '0');
    final period = time.hour >= 12 ? 'PM' : 'AM';
    return '$hour:$minute $period';
  }

  /// Returns a meaningful notification body for the given [key] and [language].
  static String getBody(
    PrayerNotifKey key,
    AppLanguage language, {
    DateTime? time,
  }) {
    return switch (key) {
      PrayerNotifKey.fajr => switch (language) {
        AppLanguage.ur => 'الصلاة خير من النوم — نماز نیند سے بہتر ہے۔',
        AppLanguage.en => 'As-Salatu khayrum minan-nawm — Time for Fajr prayer.',
      },
      PrayerNotifKey.dhuhr => switch (language) {
        AppLanguage.ur => time?.weekday == DateTime.friday
            ? 'حی علی الفلاح — نمازِ جمعہ اور خطبہ کا وقت ہو گیا ہے۔'
            : 'حی علی الصلاۃ — ظہر کی نماز کا وقت ہو گیا ہے۔',
        AppLanguage.en => time?.weekday == DateTime.friday
            ? 'Hayya \'alal-Falah — Time for Friday Jumma prayer.'
            : 'Hayya \'alas-Salah — Time for Dhuhr prayer.',
      },
      PrayerNotifKey.asr => switch (language) {
        AppLanguage.ur => 'حی علی الصلاۃ — عصر کی نماز کا وقت ہو گیا ہے۔',
        AppLanguage.en => 'Hayya \'alas-Salah — Time for Asr prayer.',
      },
      PrayerNotifKey.maghrib => switch (language) {
        AppLanguage.ur => 'حی علی الصلاۃ — مغرب کی نماز کا وقت ہو گیا ہے۔',
        AppLanguage.en => 'Hayya \'alas-Salah — Time for Maghrib prayer.',
      },
      PrayerNotifKey.isha => switch (language) {
        AppLanguage.ur => 'حی علی الفلاح — عشاء کی نماز کا وقت ہو گیا ہے۔',
        AppLanguage.en => 'Hayya \'alal-Falah — Time for Isha prayer.',
      },
      PrayerNotifKey.suhoor => switch (language) {
        AppLanguage.ur => 'سحری کا وقت ختم ہونے کے قریب ہے، روزہ کی نیت فرمائیں۔',
        AppLanguage.en => 'Suhoor time is ending soon. Prepare for fasting.',
      },
      PrayerNotifKey.iftar => switch (language) {
        AppLanguage.ur => 'افطار کا مبارک وقت ہو گیا ہے، دعا اور افطار فرمائیں۔',
        AppLanguage.en => 'It is time for Iftar. May Allah accept your fast.',
      },
      PrayerNotifKey.sunrise => switch (language) {
        AppLanguage.ur => 'سورج طلوع ہو چکا ہے، اشراق کا وقت داخل ہو رہا ہے۔',
        AppLanguage.en => 'The sun has risen. Duha / Ishraq window is opening.',
      },
      PrayerNotifKey.eid => switch (language) {
        AppLanguage.ur => 'عید مبارک! عید کی نماز کی تیاری فرمائیں۔',
        AppLanguage.en => 'Eid Mubarak! Time to prepare for Eid prayer.',
      },
    };
  }

  /// Returns a notification title string for the given [key] and [language].
  /// [time] is used to format the prayer time and determine Friday Jumma.
  static String getTitle(
    PrayerNotifKey key,
    AppLanguage language, {
    DateTime? time,
  }) {
    final timeStr = time != null ? ' • ${formatTimeShort(time)}' : '';
    switch (key) {
      case PrayerNotifKey.suhoor:
        return switch (language) {
          AppLanguage.ur => 'سحری کا وقت$timeStr',
          AppLanguage.en => 'Suhoor Reminder$timeStr',
        };
      case PrayerNotifKey.fajr:
        return switch (language) {
          AppLanguage.ur => 'فجر$timeStr',
          AppLanguage.en => 'Fajr$timeStr',
        };
      case PrayerNotifKey.sunrise:
        return switch (language) {
          AppLanguage.ur => 'طلوع آفتاب$timeStr',
          AppLanguage.en => 'Sunrise$timeStr',
        };
      case PrayerNotifKey.dhuhr:
        final isFriday = time?.weekday == DateTime.friday;
        return switch (language) {
          AppLanguage.ur => isFriday ? 'جمعہ مبارک$timeStr' : 'ظہر$timeStr',
          AppLanguage.en => isFriday ? 'Jumma Mubarak$timeStr' : 'Dhuhr$timeStr',
        };
      case PrayerNotifKey.asr:
        return switch (language) {
          AppLanguage.ur => 'عصر$timeStr',
          AppLanguage.en => 'Asr$timeStr',
        };
      case PrayerNotifKey.iftar:
        return switch (language) {
          AppLanguage.ur => 'افطار کا وقت$timeStr',
          AppLanguage.en => 'Iftar Time$timeStr',
        };
      case PrayerNotifKey.maghrib:
        return switch (language) {
          AppLanguage.ur => 'مغرب$timeStr',
          AppLanguage.en => 'Maghrib$timeStr',
        };
      case PrayerNotifKey.isha:
        return switch (language) {
          AppLanguage.ur => 'عشاء$timeStr',
          AppLanguage.en => 'Isha$timeStr',
        };
      case PrayerNotifKey.eid:
        return switch (language) {
          AppLanguage.ur => 'عید کی نماز$timeStr',
          AppLanguage.en => 'Eid Prayer$timeStr',
        };
    }
  }
}
