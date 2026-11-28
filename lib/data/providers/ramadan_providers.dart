import 'package:clock/clock.dart';
import 'package:hijri/hijri_calendar.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:muslim_hub/core/providers/app_settings_notifier.dart';
import 'package:muslim_hub/data/repositories/fasting_repository.dart';
import 'package:muslim_hub/data/models/ramadan_day_info.dart';
import 'package:muslim_hub/features/calendar/domain/hijri_calendar_events.dart';
import 'package:muslim_hub/features/prayer_times/application/prayer_times_provider.dart';
import 'package:muslim_hub/features/prayer_times/application/user_location_notifier.dart';

/// Computes all 29 or 30 days of the active Ramadan (when in Hijri month 9)
/// or the next upcoming Ramadan so the Ramadan Calendar never shows a blank
/// screen during the other 11 months of the year.
final ramadanDaysProvider = Provider<List<RamadanDayInfo>>((ref) {
  final userLocation = ref.watch(userLocationNotifierProvider);
  final hijriCorrection = ref.watch(
    appSettingsNotifierProvider.select((e) => e.hijriCorrection),
  );

  if (userLocation == null) return [];

  final now = clock.now();
  final todayClean = DateTime(now.year, now.month, now.day);
  final todayHijri = correctedHijriForGregorian(todayClean, hijriCorrection);
  final targetHijriYear =
      todayHijri.hMonth <= 9 ? todayHijri.hYear : todayHijri.hYear + 1;
  if (targetHijriYear > kMaxSupportedHijriYear) return [];

  final daysInRamadan = HijriCalendar().getDaysInMonth(targetHijriYear, 9);
  final startDate = gregorianForCorrectedHijri(
    targetHijriYear,
    9,
    1,
    hijriCorrection,
  );

  final days = <RamadanDayInfo>[];
  for (int i = 0; i < daysInRamadan; i++) {
    final date = DateTime(
      startDate.year,
      startDate.month,
      startDate.day + i,
    );
    final hDate = correctedHijriForGregorian(date, hijriCorrection);
    if (hDate.hMonth != 9) continue;

    final prayerTimes = ref.watch(
      prayerTimesForDateProvider((userLocation, date)),
    );

    days.add(
      RamadanDayInfo(
        date: date,
        hijriDate: hDate,
        suhoor: prayerTimes.fajr,
        iftar: prayerTimes.maghrib,
      ),
    );
  }
  return days;
});

// Stats Provider
final ramadanStatsProvider = FutureProvider<Map<FastingStatus, int>>((
  ref,
) async {
  final days = ref.watch(ramadanDaysProvider);
  if (days.isEmpty) return {};

  final repo = ref.watch(fastingRepositoryProvider);
  final dates = days.map((e) => e.date).toList();
  return repo.getStatsForRange(dates);
});
