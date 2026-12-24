import 'package:adhan/adhan.dart';
import 'package:flutter/material.dart';
import 'package:hijri/hijri_calendar.dart';
import 'package:muslim_hub/core/components/hub_dialog.dart';
import 'package:muslim_hub/core/design_system/hub_design_tokens.dart';
import 'package:muslim_hub/core/theme/app_colors.dart';
import 'package:muslim_hub/features/prayer_times/application/prayer_times_settings.dart';
import 'package:muslim_hub/features/prayer_times/presentation/widgets/prayer_times_card_widgets.dart';
import 'package:muslim_hub/l10n/app_localization_ext.dart';

/// Pure logic & helpers for Prayer Times calculation & display
class PrayerTimesLogic {
  PrayerTimesLogic._();

  static bool isToday(DateTime date) {
    final now = DateTime.now();
    return now.year == date.year &&
        now.month == date.month &&
        now.day == date.day;
  }

  static Prayer? activePrayer(PrayerTimes times, PrayerTimes nextTimes) {
    final now = DateTime.now();
    final ranges = [
      (Prayer.fajr, times.fajr, times.dhuhr),
      (Prayer.dhuhr, times.dhuhr, times.asr),
      (Prayer.asr, times.asr, times.maghrib),
      (Prayer.maghrib, times.maghrib, times.isha),
      (Prayer.isha, times.isha, nextTimes.fajr),
    ];
    for (final range in ranges) {
      if (!now.isBefore(range.$2) && now.isBefore(range.$3)) return range.$1;
    }
    return null;
  }

  static List<PrayerRowData> prayerItems(
    BuildContext context,
    PrayerTimes times,
    PrayerTimes nextTimes,
    DateTime date,
  ) {
    final isFriday = date.weekday == DateTime.friday;
    final result = [
      PrayerRowData(
        Prayer.fajr,
        context.loc.prayerFajr,
        times.fajr,
        times.dhuhr,
        PrayerNotifKey.fajr,
        Icons.wb_twilight_outlined,
      ),
      PrayerRowData(
        Prayer.dhuhr,
        isFriday ? context.loc.prayerJumma : context.loc.prayerDhuhr,
        times.dhuhr,
        times.asr,
        PrayerNotifKey.dhuhr,
        Icons.wb_sunny_outlined,
      ),
      PrayerRowData(
        Prayer.asr,
        context.loc.prayerAsr,
        times.asr,
        times.maghrib,
        PrayerNotifKey.asr,
        Icons.wb_cloudy_outlined,
      ),
      PrayerRowData(
        Prayer.maghrib,
        context.loc.prayerMaghrib,
        times.maghrib,
        times.isha,
        PrayerNotifKey.maghrib,
        Icons.wb_twilight_outlined,
      ),
      PrayerRowData(
        Prayer.isha,
        context.loc.prayerIsha,
        times.isha,
        nextTimes.fajr,
        PrayerNotifKey.isha,
        Icons.nightlight_outlined,
      ),
    ];
    final hijri = HijriCalendar.fromDate(date);
    final showEid =
        (hijri.hMonth == 9 && (hijri.hDay == 29 || hijri.hDay == 30)) ||
        (hijri.hMonth == 10 && hijri.hDay == 1);
    if (showEid) {
      final eid = times.sunrise.add(const Duration(minutes: 30));
      result.add(
        PrayerRowData(
          Prayer.none,
          context.loc.eidPrayer,
          eid,
          eid.add(const Duration(minutes: 45)),
          PrayerNotifKey.eid,
          Icons.mosque_outlined,
        ),
      );
    }
    return result;
  }

  static void showForbiddenDialog(BuildContext context, ForbiddenRowData item) {
    HubDialog.show<void>(
      context: context,
      icon: Icon(item.icon, color: HubColors.sagePrimary, size: 28),
      title: item.label,
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '${item.start} – ${item.end}',
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              fontFamily: 'Urbanist',
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Avoid voluntary prayer during this interval.',
            style: TextStyle(fontSize: 14, height: 1.4),
          ),
        ],
      ),
      actions: [
        SizedBox(
          width: double.infinity,
          height: 40,
          child: FilledButton(
            onPressed: () => Navigator.of(context).pop(),
            style: FilledButton.styleFrom(
              backgroundColor: HubDesignTokens.primaryButtonBg(
                Theme.of(context).brightness == Brightness.dark,
              ),
              foregroundColor: HubDesignTokens.primaryButtonFg(
                Theme.of(context).brightness == Brightness.dark,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: Text(context.loc.cancel),
          ),
        ),
      ],
    );
  }
}

