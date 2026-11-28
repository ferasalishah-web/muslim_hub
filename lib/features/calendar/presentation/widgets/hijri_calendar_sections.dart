import 'dart:math' as math;

import 'package:clock/clock.dart';
import 'package:flutter/material.dart';
import 'package:hijri/hijri_calendar.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:muslim_hub/core/components/hub_badge.dart';
import 'package:muslim_hub/core/components/hub_card.dart';
import 'package:muslim_hub/core/components/hub_touch_feedback.dart';
import 'package:muslim_hub/core/extensions/hijri_date_formatter.dart';
import 'package:muslim_hub/core/extensions/number_localization.dart';
import 'package:muslim_hub/core/navigation/app_routes.dart';
import 'package:muslim_hub/core/theme/app_colors.dart';
import 'package:muslim_hub/core/theme/hub_spacing.dart';
import 'package:muslim_hub/core/typography/localized_font.dart';
import 'package:muslim_hub/data/models/hijri_correction.dart';
import 'package:muslim_hub/features/calendar/domain/hijri_calendar_events.dart';
import 'package:muslim_hub/features/prayer_times/application/prayer_times_provider.dart';
import 'package:muslim_hub/features/prayer_times/application/prayer_times_settings.dart';
import 'package:muslim_hub/features/prayer_times/application/user_location_notifier.dart';
import 'package:muslim_hub/features/settings/presentation/widgets/settings_palette.dart';
import 'package:muslim_hub/l10n/app_localization_ext.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';

/// Compact month navigation header showing the Hijri month/year, full
/// Gregorian month span (e.g. "Nov – Dec 2026"), and active moon-sighting offset.
class HijriMonthHeaderCard extends StatelessWidget {
  const HijriMonthHeaderCard({
    super.key,
    required this.hijriMonth,
    required this.hijriCorrection,
    required this.palette,
    required this.canGoPrevious,
    required this.canGoNext,
    required this.onPrevious,
    required this.onNext,
    required this.onCorrectionTap,
  });

  final HijriCalendar hijriMonth;
  final HijriCorrection hijriCorrection;
  final SettingsPalette palette;
  final bool canGoPrevious;
  final bool canGoNext;
  final VoidCallback onPrevious;
  final VoidCallback onNext;
  final VoidCallback onCorrectionTap;

  @override
  Widget build(BuildContext context) {
    final language = Localizations.localeOf(context).languageCode;
    final isUrdu = language == 'ur';
    final hijriMonthName = isUrdu
        ? HijriDateFormatter.getUrduHijriMonth(hijriMonth.hMonth)
        : hijriMonth.longMonthName;
    final hijriYear = isUrdu
        ? '${hijriMonth.hYear.toLocalizedNumber(context)} ھ'
        : '${hijriMonth.hYear} AH';
    final gregSpan = formatGregorianSpanForHijriMonth(
      hYear: hijriMonth.hYear,
      hMonth: hijriMonth.hMonth,
      correction: hijriCorrection,
      languageCode: language,
    );

    final offsetDays = hijriCorrectionOffsetDays(hijriCorrection);
    final correctionBadgeLabel = offsetDays == 0
        ? context.loc.auto
        : (offsetDays > 0 ? '+$offsetDays d' : '$offsetDays d');

    return HubCard(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      borderRadius: HubSpacing.radiusLg,
      child: Row(
        children: [
          _MonthNavButton(
            onPressed: canGoPrevious ? onPrevious : null,
            icon: Icons.chevron_left_rounded,
            palette: palette,
            tooltip: 'Previous month',
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              children: [
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    '$hijriMonthName $hijriYear',
                    maxLines: 1,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontWeight: FontWeight.w800,
                      color: palette.title,
                      fontFamily: localizedFontFamily(context),
                      fontSize: 18,
                    ),
                  ),
                ),
                const SizedBox(height: 4),
                Wrap(
                  alignment: WrapAlignment.center,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 6,
                  runSpacing: 4,
                  children: [
                    Text(
                      gregSpan,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: palette.subtitle,
                        fontWeight: FontWeight.w600,
                        fontFamily: localizedFontFamily(context),
                        fontSize: 12.5,
                      ),
                    ),
                    GestureDetector(
                      onTap: onCorrectionTap,
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: HubBadge(
                          label:
                              '${context.loc.hijriCorrection}: $correctionBadgeLabel',
                          type: offsetDays == 0
                              ? HubBadgeType.neutral
                              : HubBadgeType.warning,
                          icon: PhosphorIcons.moonStarsBold,
                          fontSize: 10,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          _MonthNavButton(
            onPressed: canGoNext ? onNext : null,
            icon: Icons.chevron_right_rounded,
            palette: palette,
            tooltip: 'Next month',
          ),
        ],
      ),
    );
  }
}

class _MonthNavButton extends StatelessWidget {
  const _MonthNavButton({
    required this.onPressed,
    required this.icon,
    required this.palette,
    required this.tooltip,
  });

  final VoidCallback? onPressed;
  final IconData icon;
  final SettingsPalette palette;
  final String tooltip;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return IconButton.filledTonal(
      tooltip: tooltip,
      onPressed: onPressed,
      icon: Icon(icon, size: 22),
      color: palette.title,
      style: IconButton.styleFrom(
        backgroundColor: HubColors.surfaceElevated(isDark),
        disabledBackgroundColor: HubColors.surfaceElevated(
          isDark,
        ).withValues(alpha: 0.45),
        minimumSize: const Size.square(38),
      ),
    );
  }
}

/// Shrink-wrapped calendar month grid with weekday headers, clean Islamic day
/// indicators (White Days, Events, Sunnah Fasts), and bottom legend strip.
class HijriCalendarGridCard extends StatelessWidget {
  const HijriCalendarGridCard({
    super.key,
    required this.displayedMonth,
    required this.todayHijri,
    required this.selectedGregorian,
    required this.hijriCorrection,
    required this.palette,
    required this.onDaySelected,
    required this.onPreviousMonth,
    required this.onNextMonth,
  });

  final HijriCalendar displayedMonth;
  final HijriCalendar todayHijri;
  final DateTime selectedGregorian;
  final HijriCorrection hijriCorrection;
  final SettingsPalette palette;
  final void Function(DateTime gregorianDate) onDaySelected;
  final VoidCallback onPreviousMonth;
  final VoidCallback onNextMonth;

  @override
  Widget build(BuildContext context) {
    final language = Localizations.localeOf(context).languageCode;
    final isUrdu = language == 'ur';
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final daysInMonth = HijriCalendar().getDaysInMonth(
      displayedMonth.hYear,
      displayedMonth.hMonth,
    );
    final firstGreg = gregorianForCorrectedHijri(
      displayedMonth.hYear,
      displayedMonth.hMonth,
      1,
      hijriCorrection,
    );
    final startOffset = firstGreg.weekday - 1; // Mon = 0 .. Sun = 6
    final totalCells = startOffset + daysInMonth;

    return GestureDetector(
      behavior: HitTestBehavior.translucent,
      onHorizontalDragEnd: (details) {
        final vx = details.primaryVelocity ?? 0;
        if (vx.abs() < 260) return;
        if (vx < 0) {
          onNextMonth();
        } else {
          onPreviousMonth();
        }
      },
      child: HubCard(
        padding: const EdgeInsets.fromLTRB(10, 14, 10, 12),
        borderRadius: HubSpacing.radiusLg,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _WeekDayHeaderRow(language: language, palette: palette),
            const SizedBox(height: 8),
            GridView.builder(
              key: const ValueKey('hijri_calendar_grid'),
              padding: const EdgeInsets.symmetric(horizontal: 2),
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 7,
                crossAxisSpacing: 5,
                mainAxisSpacing: 5,
                childAspectRatio: 0.9,
              ),
              itemCount: totalCells,
              itemBuilder: (context, index) {
                if (index < startOffset) return const SizedBox.shrink();

                final hijriDay = index - startOffset + 1;
                final gregDate = gregorianForCorrectedHijri(
                  displayedMonth.hYear,
                  displayedMonth.hMonth,
                  hijriDay,
                  hijriCorrection,
                );

                final isToday =
                    todayHijri.hYear == displayedMonth.hYear &&
                    todayHijri.hMonth == displayedMonth.hMonth &&
                    todayHijri.hDay == hijriDay;

                final isSelected =
                    selectedGregorian.year == gregDate.year &&
                    selectedGregorian.month == gregDate.month &&
                    selectedGregorian.day == gregDate.day;

                final hasMajorEvent =
                    majorEventForHijriDate(displayedMonth.hMonth, hijriDay) !=
                    null;
                final whiteDay = isWhiteDay(hijriDay);
                final sunnahFast = isSunnahMondayOrThursday(gregDate);

                final hijriDayLabel = isUrdu
                    ? hijriDay.toLocalizedNumber(context)
                    : hijriDay.toString();
                final gregDayLabel = DateFormat('d', language).format(gregDate);

                return HubTouchFeedback(
                  onTap: () => onDaySelected(gregDate),
                  borderRadius: BorderRadius.circular(11),
                  child: _DayCellTile(
                    key: ValueKey('hijri_day_${displayedMonth.hMonth}_$hijriDay'),
                    hijriDay: hijriDayLabel,
                    gregDay: gregDayLabel,
                    isToday: isToday,
                    isSelected: isSelected,
                    hasMajorEvent: hasMajorEvent,
                    isWhiteDay: whiteDay,
                    isSunnahFast: sunnahFast,
                    isDark: isDark,
                    palette: palette,
                  ),
                );
              },
            ),
            const SizedBox(height: 12),
            Divider(height: 1, color: palette.divider),
            const SizedBox(height: 10),
            Wrap(
              spacing: 14,
              runSpacing: 6,
              alignment: WrapAlignment.center,
              children: [
                _LegendDot(
                  color: HubColors.sagePrimary,
                  label: context.loc.hijriLegendToday,
                  palette: palette,
                ),
                _LegendDot(
                  color: HubColors.goldAccent,
                  label: context.loc.hijriLegendWhiteDays,
                  palette: palette,
                ),
                _LegendDot(
                  color: const Color(0xFF38BDF8),
                  label: context.loc.hijriLegendEvent,
                  palette: palette,
                ),
                _LegendDot(
                  color: HubColors.sageAccent,
                  label: context.loc.hijriLegendSunnahFast,
                  palette: palette,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _WeekDayHeaderRow extends StatelessWidget {
  const _WeekDayHeaderRow({required this.language, required this.palette});

  final String language;
  final SettingsPalette palette;

  @override
  Widget build(BuildContext context) {
    final weekDays = List.generate(
      7,
      (i) => DateFormat.E(
        language,
      ).format(DateTime(2024, 1, 1).add(Duration(days: i))),
    );

    return Row(
      children: weekDays
          .map(
            (day) => Expanded(
              child: Text(
                day.toUpperCase(),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                  color: palette.subtitle,
                  fontFamily: localizedFontFamily(context),
                  fontSize: 11,
                  letterSpacing: 0.4,
                ),
              ),
            ),
          )
          .toList(),
    );
  }
}

class _DayCellTile extends StatelessWidget {
  const _DayCellTile({
    super.key,
    required this.hijriDay,
    required this.gregDay,
    required this.isToday,
    required this.isSelected,
    required this.hasMajorEvent,
    required this.isWhiteDay,
    required this.isSunnahFast,
    required this.isDark,
    required this.palette,
  });

  final String hijriDay;
  final String gregDay;
  final bool isToday;
  final bool isSelected;
  final bool hasMajorEvent;
  final bool isWhiteDay;
  final bool isSunnahFast;
  final bool isDark;
  final SettingsPalette palette;

  @override
  Widget build(BuildContext context) {
    final Color bgColor;
    if (isToday) {
      bgColor = HubColors.sagePrimary;
    } else if (isSelected) {
      bgColor = HubColors.sagePrimary.withValues(alpha: isDark ? 0.22 : 0.14);
    } else {
      bgColor = HubColors.surfaceElevated(isDark);
    }

    final BoxBorder border;
    if (isSelected && !isToday) {
      border = Border.all(color: HubColors.sagePrimary, width: 1.6);
    } else if (hasMajorEvent && !isToday) {
      border = Border.all(
        color: HubColors.goldAccent.withValues(alpha: 0.45),
        width: 1,
      );
    } else {
      border = Border.all(
        color: isToday
            ? HubColors.sagePrimary
            : HubColors.borderSubtle(isDark),
        width: 0.7,
      );
    }

    final hijriTextColor = isToday ? Colors.white : palette.title;
    final gregTextColor = isToday
        ? Colors.white.withValues(alpha: 0.85)
        : palette.subtitle;

    return Container(
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(11),
        border: border,
      ),
      padding: const EdgeInsets.symmetric(vertical: 3, horizontal: 2),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            hijriDay,
            maxLines: 1,
            style: TextStyle(
              fontSize: 13.5,
              fontWeight: FontWeight.w800,
              color: hijriTextColor,
              height: 1.1,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            gregDay,
            maxLines: 1,
            style: TextStyle(
              fontSize: 10.5,
              fontWeight: FontWeight.w500,
              color: gregTextColor,
              height: 1.1,
            ),
          ),
          const SizedBox(height: 3),
          SizedBox(
            height: 4,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (hasMajorEvent)
                  _MarkerDot(
                    color: isToday ? Colors.white : const Color(0xFF38BDF8),
                  ),
                if (isWhiteDay)
                  _MarkerDot(
                    color: isToday ? Colors.white : HubColors.goldAccent,
                  ),
                if (isSunnahFast)
                  _MarkerDot(
                    color: isToday
                        ? Colors.white.withValues(alpha: 0.75)
                        : HubColors.sageAccent,
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _MarkerDot extends StatelessWidget {
  const _MarkerDot({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 4,
      height: 4,
      margin: const EdgeInsets.symmetric(horizontal: 1),
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
    );
  }
}

class _LegendDot extends StatelessWidget {
  const _LegendDot({
    required this.color,
    required this.label,
    required this.palette,
  });

  final Color color;
  final String label;
  final SettingsPalette palette;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 7,
          height: 7,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 5),
        Text(
          label,
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w600,
            color: palette.subtitle,
            fontFamily: localizedFontFamily(context),
          ),
        ),
      ],
    );
  }
}

/// Deep Inspector card for the tapped date: live moon phase disc, full Hijri &
/// Gregorian date, contextual Sunnah fasting/sacred event badges, and exact
/// solar prayer times computed for that specific day.
class HijriSelectedDayInspectorCard extends ConsumerWidget {
  const HijriSelectedDayInspectorCard({
    super.key,
    required this.selectedGregorian,
    required this.selectedHijri,
    required this.palette,
  });

  final DateTime selectedGregorian;
  final HijriCalendar selectedHijri;
  final SettingsPalette palette;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final language = Localizations.localeOf(context).languageCode;
    final isUrdu = language == 'ur';
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final fontFamily = localizedFontFamily(context);

    final daysInMonth = HijriCalendar().getDaysInMonth(
      selectedHijri.hYear,
      selectedHijri.hMonth,
    );
    final lunar = lunarPhaseForHijriDay(selectedHijri.hDay, daysInMonth);
    final illuminationPct = (lunar.illumination * 100).round();
    final event = majorEventForHijriDate(
      selectedHijri.hMonth,
      selectedHijri.hDay,
    );
    final isJumah = selectedGregorian.weekday == DateTime.friday;
    final whiteDay = isWhiteDay(selectedHijri.hDay);
    final sunnahFast = isSunnahMondayOrThursday(selectedGregorian);

    final hijriFull = HijriDateFormatter.formatLong(context, selectedHijri);
    final gregFull = DateFormat('EEEE, d MMMM yyyy', language).format(
      selectedGregorian,
    );

    final location = ref.watch(userLocationNotifierProvider);
    final timeFormat = ref.watch(
      prayerTimesSettingsNotifierProvider.select((s) => s.timeFormat),
    );
    final selectedPrayers = location == null
        ? null
        : ref.watch(prayerTimesForDateProvider((location, selectedGregorian)));

    return HubCard(
      key: const ValueKey('hijri_selected_day_inspector'),
      padding: const EdgeInsets.all(16),
      borderRadius: HubSpacing.radiusLg,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              _LunarPhaseDisc(
                illumination: lunar.illumination,
                isWaxing: lunar.isWaxing,
                isDark: isDark,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      hijriFull,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontFamily: fontFamily,
                        fontSize: 17,
                        fontWeight: FontWeight.w800,
                        color: palette.title,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      gregFull,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontFamily: fontFamily,
                        fontSize: 12.5,
                        fontWeight: FontWeight.w500,
                        color: palette.subtitle,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              HubBadge(
                label: '${lunar.label(isUrdu: isUrdu)} · $illuminationPct%',
                type: HubBadgeType.neutral,
                fontSize: 10.5,
              ),
            ],
          ),
          if (isJumah || whiteDay || sunnahFast || event != null) ...[
            const SizedBox(height: 12),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                if (isJumah)
                  HubBadge(
                    label: context.loc.fridayMubarak,
                    type: HubBadgeType.success,
                    icon: PhosphorIcons.mosqueBold,
                  ),
                if (whiteDay)
                  HubBadge(
                    label: context.loc.hijriWhiteDays,
                    type: HubBadgeType.warning,
                    icon: PhosphorIcons.moonStarsBold,
                  ),
                if (sunnahFast)
                  HubBadge(
                    label: context.loc.hijriSunnahFast,
                    type: HubBadgeType.success,
                    icon: PhosphorIcons.sparkleBold,
                  ),
                if (event != null)
                  HubBadge(
                    label: event.title(isUrdu: isUrdu),
                    type: HubBadgeType.warning,
                    icon: PhosphorIcons.starFourBold,
                  ),
              ],
            ),
          ],
          if (event != null) ...[
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: HubColors.goldAccent.withValues(
                  alpha: isDark ? 0.1 : 0.08,
                ),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: HubColors.goldAccent.withValues(alpha: 0.3),
                  width: 0.8,
                ),
              ),
              child: Text(
                event.description(isUrdu: isUrdu),
                style: TextStyle(
                  fontFamily: fontFamily,
                  fontSize: 13,
                  height: 1.45,
                  color: palette.title,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
          if (selectedPrayers != null) ...[
            const SizedBox(height: 14),
            Divider(height: 1, color: palette.divider),
            const SizedBox(height: 12),
            Row(
              children: [
                const PhosphorIcon(
                  PhosphorIcons.sunHorizonBold,
                  size: 15,
                  color: HubColors.sagePrimary,
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    context.loc.hijriPrayerTimesForDay,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontFamily: fontFamily,
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                      color: HubColors.sagePrimary,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                _MiniPrayerCell(
                  label: context.loc.prayerFajr,
                  time: timeFormat.formatTime(
                    selectedPrayers.fajr,
                    languageCode: language,
                  ),
                  isDark: isDark,
                  palette: palette,
                ),
                _MiniPrayerCell(
                  label: context.loc.prayerSunrise,
                  time: timeFormat.formatTime(
                    selectedPrayers.sunrise,
                    languageCode: language,
                  ),
                  isDark: isDark,
                  palette: palette,
                ),
                _MiniPrayerCell(
                  label: isJumah
                      ? context.loc.prayerJumma
                      : context.loc.prayerDhuhr,
                  time: timeFormat.formatTime(
                    selectedPrayers.dhuhr,
                    languageCode: language,
                  ),
                  isDark: isDark,
                  palette: palette,
                ),
                _MiniPrayerCell(
                  label: context.loc.prayerAsr,
                  time: timeFormat.formatTime(
                    selectedPrayers.asr,
                    languageCode: language,
                  ),
                  isDark: isDark,
                  palette: palette,
                ),
                _MiniPrayerCell(
                  label: context.loc.prayerMaghrib,
                  time: timeFormat.formatTime(
                    selectedPrayers.maghrib,
                    languageCode: language,
                  ),
                  isDark: isDark,
                  palette: palette,
                ),
                _MiniPrayerCell(
                  label: context.loc.prayerIsha,
                  time: timeFormat.formatTime(
                    selectedPrayers.isha,
                    languageCode: language,
                  ),
                  isDark: isDark,
                  palette: palette,
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _MiniPrayerCell extends StatelessWidget {
  const _MiniPrayerCell({
    required this.label,
    required this.time,
    required this.isDark,
    required this.palette,
  });

  final String label;
  final String time;
  final bool isDark;
  final SettingsPalette palette;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 2),
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 7),
        decoration: BoxDecoration(
          color: HubColors.surfaceElevated(isDark),
          borderRadius: BorderRadius.circular(10),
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
                maxLines: 1,
                style: TextStyle(
                  fontSize: 10.5,
                  fontWeight: FontWeight.w600,
                  color: palette.subtitle,
                ),
              ),
            ),
            const SizedBox(height: 3),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                time,
                maxLines: 1,
                style: TextStyle(
                  fontSize: 10.5,
                  fontWeight: FontWeight.w800,
                  color: palette.title,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Interactive list of upcoming sacred Islamic milestones with exact countdown
/// and 1-tap navigation to that month/day in the calendar grid.
class HijriUpcomingMilestonesCard extends ConsumerWidget {
  const HijriUpcomingMilestonesCard({
    super.key,
    required this.todayGregorian,
    required this.hijriCorrection,
    required this.palette,
    required this.onJumpToDate,
  });

  final DateTime todayGregorian;
  final HijriCorrection hijriCorrection;
  final SettingsPalette palette;
  final void Function(DateTime gregorianDate) onJumpToDate;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final language = Localizations.localeOf(context).languageCode;
    final isUrdu = language == 'ur';
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final fontFamily = localizedFontFamily(context);
    final milestones = upcomingMilestonesFrom(
      todayGregorian: todayGregorian,
      correction: hijriCorrection,
      limit: 4,
    );

    if (milestones.isEmpty) return const SizedBox.shrink();

    return HubCard(
      key: const ValueKey('hijri_upcoming_milestones'),
      padding: const EdgeInsets.all(16),
      borderRadius: HubSpacing.radiusLg,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const PhosphorIcon(
                PhosphorIcons.sparkleFill,
                size: 16,
                color: HubColors.goldAccent,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  context.loc.hijriUpcomingMilestones,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontFamily: fontFamily,
                    fontSize: 14.5,
                    fontWeight: FontWeight.w800,
                    color: palette.title,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          for (var i = 0; i < milestones.length; i++) ...[
            if (i > 0) ...[
              const SizedBox(height: 6),
              Divider(height: 1, color: palette.divider),
              const SizedBox(height: 6),
            ],
            _MilestoneRow(
              milestone: milestones[i],
              language: language,
              isUrdu: isUrdu,
              isDark: isDark,
              palette: palette,
              onTap: () => onJumpToDate(milestones[i].gregorianDate),
            ),
          ],
        ],
      ),
    );
  }
}

class _MilestoneRow extends StatelessWidget {
  const _MilestoneRow({
    required this.milestone,
    required this.language,
    required this.isUrdu,
    required this.isDark,
    required this.palette,
    required this.onTap,
  });

  final UpcomingMilestone milestone;
  final String language;
  final bool isUrdu;
  final bool isDark;
  final SettingsPalette palette;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final fontFamily = localizedFontFamily(context);
    final hijri = HijriCalendar.fromDate(
      HijriCalendar().hijriToGregorian(
        milestone.hYear,
        milestone.event.hMonth,
        milestone.event.hDay,
      ),
    );
    final hijriLabel = HijriDateFormatter.formatShort(context, hijri);
    final gregLabel = DateFormat('d MMM yyyy', language).format(
      milestone.gregorianDate,
    );
    final countdown = milestone.daysRemaining == 0
        ? context.loc.hijriToday
        : context.loc.hijriInDays(milestone.daysRemaining);

    return HubTouchFeedback(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 2),
        child: Row(
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: HubColors.surfaceElevated(isDark),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: HubColors.borderSubtle(isDark),
                  width: 0.7,
                ),
              ),
              alignment: Alignment.center,
              child: Text(
                isUrdu
                    ? milestone.event.hDay.toLocalizedNumber(context)
                    : milestone.event.hDay.toString(),
                style: const TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w800,
                  color: HubColors.sagePrimary,
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    milestone.event.title(isUrdu: isUrdu),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontFamily: fontFamily,
                      fontSize: 13.5,
                      fontWeight: FontWeight.w700,
                      color: palette.title,
                    ),
                  ),
                  Text(
                    '$hijriLabel · $gregLabel',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontFamily: fontFamily,
                      fontSize: 11.5,
                      color: palette.subtitle,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            HubBadge(
              label: countdown,
              type: milestone.daysRemaining <= 7
                  ? HubBadgeType.warning
                  : HubBadgeType.success,
              fontSize: 10.5,
            ),
          ],
        ),
      ),
    );
  }
}

/// Quick action strip: Gregorian <-> Hijri date picker + Ramadan Calendar link.
class HijriQuickActionsRow extends StatelessWidget {
  const HijriQuickActionsRow({
    super.key,
    required this.selectedGregorian,
    required this.hijriCorrection,
    required this.palette,
    required this.onJumpToDate,
  });

  final DateTime selectedGregorian;
  final HijriCorrection hijriCorrection;
  final SettingsPalette palette;
  final void Function(DateTime gregorianDate) onJumpToDate;

  Future<void> _pickDate(BuildContext context) async {
    final now = clock.now();
    final minGreg = gregorianForCorrectedHijri(
      kMinSupportedHijriYear,
      1,
      1,
      hijriCorrection,
    );
    final maxGreg = gregorianForCorrectedHijri(
      kMaxSupportedHijriYear,
      12,
      29,
      hijriCorrection,
    );
    final initial = selectedGregorian.isBefore(minGreg) ||
            selectedGregorian.isAfter(maxGreg)
        ? now
        : selectedGregorian;

    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: minGreg,
      lastDate: maxGreg,
    );
    if (picked != null) {
      onJumpToDate(picked);
    }
  }

  @override
  Widget build(BuildContext context) {
    final fontFamily = localizedFontFamily(context);
    return Row(
      children: [
        Expanded(
          child: HubCard(
            onTap: () => _pickDate(context),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 13),
            borderRadius: HubSpacing.radiusLg,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const PhosphorIcon(
                  PhosphorIcons.calendarCheckBold,
                  size: 18,
                  color: HubColors.sagePrimary,
                ),
                const SizedBox(width: 8),
                Flexible(
                  child: Text(
                    context.loc.hijriJumpToDate,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontFamily: fontFamily,
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: palette.title,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: HubCard(
            onTap: () =>
                Navigator.of(context).pushNamed(AppRoutes.ramadanCalendar),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 13),
            borderRadius: HubSpacing.radiusLg,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const PhosphorIcon(
                  PhosphorIcons.moonStarsBold,
                  size: 18,
                  color: HubColors.goldAccent,
                ),
                const SizedBox(width: 8),
                Flexible(
                  child: Text(
                    context.loc.ramadanCalendarTitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontFamily: fontFamily,
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: palette.title,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _LunarPhaseDisc extends StatelessWidget {
  const _LunarPhaseDisc({
    required this.illumination,
    required this.isWaxing,
    required this.isDark,
  });

  final double illumination;
  final bool isWaxing;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 38,
      height: 38,
      child: CustomPaint(
        painter: _LunarDiscPainter(
          illumination: illumination,
          isWaxing: isWaxing,
          litColor: HubColors.goldAccent,
          shadowColor: HubColors.surfaceElevated(isDark),
          ringColor: HubColors.goldAccent.withValues(alpha: 0.4),
        ),
      ),
    );
  }
}

class _LunarDiscPainter extends CustomPainter {
  const _LunarDiscPainter({
    required this.illumination,
    required this.isWaxing,
    required this.litColor,
    required this.shadowColor,
    required this.ringColor,
  });

  final double illumination;
  final bool isWaxing;
  final Color litColor;
  final Color shadowColor;
  final Color ringColor;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = math.min(size.width, size.height) / 2 - 2;

    canvas.drawCircle(
      center,
      radius,
      Paint()..color = shadowColor,
    );

    final rect = Rect.fromCircle(center: center, radius: radius);
    canvas.save();
    canvas.clipPath(Path()..addOval(rect));

    final litWidth = (radius * 2 * illumination).clamp(2.0, radius * 2);
    final left = isWaxing ? center.dx + radius - litWidth : center.dx - radius;
    canvas.drawOval(
      Rect.fromLTWH(left, center.dy - radius, litWidth, radius * 2),
      Paint()..color = litColor.withValues(alpha: 0.9),
    );
    canvas.restore();

    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..color = ringColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2,
    );
  }

  @override
  bool shouldRepaint(covariant _LunarDiscPainter oldDelegate) =>
      oldDelegate.illumination != illumination ||
      oldDelegate.isWaxing != isWaxing ||
      oldDelegate.litColor != litColor;
}
