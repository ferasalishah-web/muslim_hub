import 'package:adhan/adhan.dart';
import 'package:muslim_hub/core/typography/localized_font.dart';
import 'package:flutter/material.dart';
import 'package:hijri/hijri_calendar.dart';
import 'package:intl/intl.dart';
import 'package:muslim_hub/core/components/hub_badge.dart';
import 'package:muslim_hub/core/components/hub_card.dart';
import 'package:muslim_hub/core/extensions/hijri_date_formatter.dart';
import 'package:muslim_hub/core/theme/app_colors.dart';
import 'package:muslim_hub/core/theme/hub_spacing.dart';
import 'package:muslim_hub/features/prayer_times/application/prayer_times_settings.dart';

/// Five equal-width micro prayer tiles row built on [HubCard] and [HubBadge].
class AllPrayersDailyCard extends StatelessWidget {
  final DateTime date;
  final PrayerTimes times;
  final HijriCalendar? hijri;
  final bool isCurrentDay;
  final bool isDark;
  final bool isUrdu;
  final PrayerTimesSettings settings;

  const AllPrayersDailyCard({
    super.key,
    required this.date,
    required this.times,
    required this.hijri,
    required this.isCurrentDay,
    required this.isDark,
    required this.isUrdu,
    required this.settings,
  });

  @override
  Widget build(BuildContext context) {
    final timeFormat = settings.timeFormat;
    final dayFormat = DateFormat('d MMM (EEE)').format(date);
    final hijriStr = hijri != null
        ? HijriDateFormatter.formatShort(context, hijri!)
        : DateFormat('d MMM yyyy').format(date);

    final cardBg = isCurrentDay
        ? HubColors.sagePrimary.withValues(alpha: isDark ? 0.14 : 0.05)
        : HubColors.surface(isDark);

    return Padding(
      padding: const EdgeInsets.only(bottom: HubSpacing.xs),
      child: HubCard(
        backgroundColor: cardBg,
        borderColor: isCurrentDay ? HubColors.goldBorder(isDark) : null,
        padding: const EdgeInsets.all(HubSpacing.sm),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Row(
                    children: [
                      Text(
                        dayFormat,
                        style: TextStyle(
                          fontFamily: 'Urbanist',
                          fontSize: 13.5,
                          fontWeight:
                              isCurrentDay ? FontWeight.w700 : FontWeight.w600,
                          color: isCurrentDay
                              ? HubColors.goldIcon(isDark)
                              : HubColors.textPrimary(isDark),
                        ),
                      ),
                      const SizedBox(width: HubSpacing.xs),
                      Expanded(
                        child: Text(
                          hijriStr,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontFamily: 'Urbanist',
                            fontSize: 11.5,
                            color: HubColors.textMuted(isDark),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                if (isCurrentDay)
                  Padding(
                    padding: const EdgeInsets.only(left: HubSpacing.xs),
                    child: HubBadge(
                      label: isUrdu ? 'آج' : 'TODAY',
                      type: HubBadgeType.success,
                      fontSize: 9.5,
                    ),
                  ),
              ],
            ),
            const SizedBox(height: HubSpacing.xs),
            Row(
              children: [
                _buildMicroTile(
                  context,
                  isUrdu ? 'فجر' : 'Fajr',
                  timeFormat.formatTimeWithContext(context, times.fajr),
                  isDark,
                ),
                const SizedBox(width: HubSpacing.compact),
                _buildMicroTile(
                  context,
                  isUrdu ? 'ظہر' : 'Dhuhr',
                  timeFormat.formatTimeWithContext(context, times.dhuhr),
                  isDark,
                ),
                const SizedBox(width: HubSpacing.compact),
                _buildMicroTile(
                  context,
                  isUrdu ? 'عصر' : 'Asr',
                  timeFormat.formatTimeWithContext(context, times.asr),
                  isDark,
                ),
                const SizedBox(width: HubSpacing.compact),
                _buildMicroTile(
                  context,
                  isUrdu ? 'مغرب' : 'Maghrib',
                  timeFormat.formatTimeWithContext(context, times.maghrib),
                  isDark,
                ),
                const SizedBox(width: HubSpacing.compact),
                _buildMicroTile(
                  context,
                  isUrdu ? 'عشاء' : 'Isha',
                  timeFormat.formatTimeWithContext(context, times.isha),
                  isDark,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMicroTile(
    BuildContext context,
    String label,
    String timeStr,
    bool isDark,
  ) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 2),
        decoration: BoxDecoration(
          color: HubColors.surfaceElevated(isDark),
          borderRadius: BorderRadius.circular(HubSpacing.radiusBtn),
          border: Border.all(
            color: HubColors.borderSubtle(isDark),
            width: 0.6,
          ),
        ),
        child: Column(
          children: [
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                label,
                style: TextStyle(
                  fontFamily: isUrdu ? urduFontFamily : 'Urbanist',
                  fontSize: 10,
                  fontWeight: FontWeight.w600,
                  color: HubColors.textSecondary(isDark),
                ),
              ),
            ),
            const SizedBox(height: 2),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                timeStr,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: 'Urbanist',
                  fontSize: 10.5,
                  fontWeight: FontWeight.w700,
                  fontFeatures: const [FontFeature.tabularFigures()],
                  color: HubColors.textPrimary(isDark),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
