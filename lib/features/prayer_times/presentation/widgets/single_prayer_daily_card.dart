import 'package:adhan/adhan.dart';
import 'package:flutter/material.dart';
import 'package:hijri/hijri_calendar.dart';
import 'package:intl/intl.dart';
import 'package:muslim_hub/core/components/hub_badge.dart';
import 'package:muslim_hub/core/components/hub_card.dart';
import 'package:muslim_hub/core/extensions/hijri_date_formatter.dart';
import 'package:muslim_hub/core/theme/app_colors.dart';
import 'package:muslim_hub/core/theme/hub_spacing.dart';
import 'package:muslim_hub/features/prayer_times/application/prayer_times_settings.dart';

/// Calm, editorial single-prayer daily row built on [HubCard] and [HubBadge].
class SinglePrayerDailyCard extends StatelessWidget {
  final DateTime date;
  final PrayerTimes times;
  final Prayer prayer;
  final PrayerTimes day1Times;
  final HijriCalendar? hijri;
  final bool isCurrentDay;
  final bool isDark;
  final bool isUrdu;
  final PrayerTimesSettings settings;
  final ({String mainLabel, String subLabel}) windowInfo;
  final DateTime prayerTime;

  const SinglePrayerDailyCard({
    super.key,
    required this.date,
    required this.times,
    required this.prayer,
    required this.day1Times,
    required this.hijri,
    required this.isCurrentDay,
    required this.isDark,
    required this.isUrdu,
    required this.settings,
    required this.windowInfo,
    required this.prayerTime,
  });

  DateTime _getPrayerTime(PrayerTimes t, Prayer p) {
    return switch (p) {
      Prayer.fajr => t.fajr,
      Prayer.sunrise => t.sunrise,
      Prayer.dhuhr => t.dhuhr,
      Prayer.asr => t.asr,
      Prayer.maghrib => t.maghrib,
      Prayer.isha => t.isha,
      _ => t.fajr,
    };
  }

  int _timeOfDayMinutes(DateTime dt) => dt.hour * 60 + dt.minute;

  @override
  Widget build(BuildContext context) {
    final timeFormat = settings.timeFormat;
    final formattedTime = timeFormat.formatTimeWithContext(context, prayerTime);
    final dayNum = date.day.toString().padLeft(2, '0');
    final weekday = DateFormat('EEE').format(date);
    final hijriStr = hijri != null
        ? HijriDateFormatter.formatShort(context, hijri!)
        : DateFormat('d MMM yyyy').format(date);

    // Astronomical solar shift relative to the 1st of the month.
    final day1PrayerTime = _getPrayerTime(day1Times, prayer);
    final driftMinutes =
        _timeOfDayMinutes(prayerTime) - _timeOfDayMinutes(day1PrayerTime);

    final driftText = driftMinutes == 0
        ? '—'
        : (driftMinutes > 0 ? '+${driftMinutes}m' : '${driftMinutes}m');

    final cardBg = isCurrentDay
        ? HubColors.sagePrimary.withValues(alpha: isDark ? 0.14 : 0.05)
        : HubColors.surface(isDark);

    return Padding(
      padding: const EdgeInsets.only(bottom: HubSpacing.xs),
      child: HubCard(
        backgroundColor: cardBg,
        borderColor: isCurrentDay
            ? HubColors.sagePrimary.withValues(alpha: 0.65)
            : null,
        padding: const EdgeInsets.symmetric(
          horizontal: HubSpacing.mdCompact,
          vertical: HubSpacing.sm,
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // 1. Editorial Date Block (solid sage anchor on Today)
            Container(
              width: 46,
              height: 50,
              decoration: BoxDecoration(
                color: isCurrentDay
                    ? HubColors.sagePrimary
                    : HubColors.surfaceElevated(isDark),
                borderRadius: BorderRadius.circular(HubSpacing.radiusMd),
                border: isCurrentDay
                    ? null
                    : Border.all(
                        color: HubColors.borderSubtle(isDark),
                        width: 0.8,
                      ),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    dayNum,
                    style: TextStyle(
                      fontFamily: 'Urbanist',
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      fontFeatures: const [FontFeature.tabularFigures()],
                      color: isCurrentDay
                          ? Colors.white
                          : HubColors.textPrimary(isDark),
                      height: 1.15,
                    ),
                  ),
                  Text(
                    weekday,
                    style: TextStyle(
                      fontFamily: 'Urbanist',
                      fontSize: 10.5,
                      fontWeight: FontWeight.w600,
                      color: isCurrentDay
                          ? Colors.white.withValues(alpha: 0.85)
                          : HubColors.textSecondary(isDark),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: HubSpacing.mdCompact),

            // 2. Prayer Time, Contextual Window & Hijri Date
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    children: [
                      Text(
                        formattedTime,
                        maxLines: 1,
                        style: TextStyle(
                          fontFamily: 'Urbanist',
                          fontSize: 16.5,
                          fontWeight: FontWeight.w700,
                          fontFeatures: const [FontFeature.tabularFigures()],
                          color: isCurrentDay
                              ? (isDark
                                  ? const Color(0xFF6EE7B7)
                                  : HubColors.sagePrimary)
                              : HubColors.textPrimary(isDark),
                        ),
                      ),
                      if (isCurrentDay) ...[
                        const SizedBox(width: HubSpacing.xs),
                        HubBadge(
                          label: isUrdu ? 'آج' : 'TODAY',
                          type: HubBadgeType.success,
                          fontSize: 9.5,
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    windowInfo.mainLabel,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontFamily: isUrdu ? 'Noto Nastaliq Urdu' : 'Urbanist',
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: HubColors.textSecondary(isDark),
                    ),
                  ),
                  const SizedBox(height: 1),
                  Text(
                    '$hijriStr · ${windowInfo.subLabel}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontFamily: isUrdu ? 'Noto Nastaliq Urdu' : 'Urbanist',
                      fontSize: 11,
                      fontWeight: FontWeight.w400,
                      color: HubColors.textMuted(isDark),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: HubSpacing.xs),

            // 3. Quiet Editorial Solar Offset (No clunky dashboard pills)
            Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  driftText,
                  style: TextStyle(
                    fontFamily: 'Urbanist',
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                    fontFeatures: const [FontFeature.tabularFigures()],
                    color: driftMinutes > 0
                        ? (isDark
                            ? const Color(0xFF6EE7B7)
                            : HubColors.sagePrimary)
                        : (driftMinutes < 0
                            ? HubColors.goldAccent
                            : HubColors.textMuted(isDark)),
                  ),
                ),
                const SizedBox(height: 1),
                Text(
                  isUrdu ? 'یکم سے فرق' : 'vs 1st',
                  style: TextStyle(
                    fontFamily: isUrdu ? 'Noto Nastaliq Urdu' : 'Urbanist',
                    fontSize: 10,
                    fontWeight: FontWeight.w500,
                    color: HubColors.textMuted(isDark),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
