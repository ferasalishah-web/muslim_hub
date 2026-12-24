import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:hijri/hijri_calendar.dart';
import 'package:muslim_hub/core/design_system/hub_design_system.dart';
import 'package:muslim_hub/core/extensions/hijri_date_formatter.dart';
import 'package:muslim_hub/core/extensions/number_localization.dart';
import 'package:muslim_hub/core/typography/localized_font.dart';
import 'package:muslim_hub/core/utils/test_environment.dart';
import 'package:muslim_hub/data/models/hijri_correction.dart';
import 'package:muslim_hub/features/calendar/domain/hijri_calendar_events.dart';
import 'package:muslim_hub/l10n/app_localization_ext.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';

/// Unified Month Header + 7-Column Hijri Grid + Harmonized Distinct Legend
/// built on Muslim Hub's Warm Paper & Illuminated Antique Gold system.
class HijriMonthCard extends StatelessWidget {
  const HijriMonthCard({
    super.key,
    required this.displayedMonth,
    required this.todayHijri,
    required this.selectedGregorian,
    required this.hijriCorrection,
    required this.canGoPrevious,
    required this.canGoNext,
    required this.onPreviousMonth,
    required this.onNextMonth,
    required this.onDaySelected,
    required this.onCorrectionTap,
  });

  final HijriCalendar displayedMonth;
  final HijriCalendar todayHijri;
  final DateTime selectedGregorian;
  final HijriCorrection hijriCorrection;
  final bool canGoPrevious;
  final bool canGoNext;
  final VoidCallback onPreviousMonth;
  final VoidCallback onNextMonth;
  final ValueChanged<DateTime> onDaySelected;
  final VoidCallback onCorrectionTap;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final language = Localizations.localeOf(context).languageCode;
    final isUrdu = language == 'ur';
    final gold = isDark ? const Color(0xFFE7CE8E) : const Color(0xFF9A762A);
    // Curated Manuscript Jewel-Tone Calendar Palette (Light & Dark tuned)
    final todayColor = HubDesignTokens.primaryButtonBg(isDark);
    final eventColor = isDark
        ? const Color(0xFFF5B942) // Luminous Amber
        : const Color(0xFFC47D12); // Royal Saffron Gold
    final whiteDayColor = isDark
        ? const Color(0xFF8FA4FF) // Moonlit Periwinkle
        : const Color(0xFF4B5FD6); // Celestial Lapis
    final sunnahColor = isDark
        ? const Color(0xFF4AD4B8) // Luminous Mint Jade
        : const Color(0xFF127A67); // Andalusian Jade

    final hYear = displayedMonth.hYear;
    final hMonth = displayedMonth.hMonth;
    final daysInMonth = HijriCalendar().getDaysInMonth(hYear, hMonth);

    final hijriMonthName = isUrdu
        ? HijriDateFormatter.getUrduHijriMonth(hMonth)
        : displayedMonth.longMonthName;
    final hijriYearStr = isUrdu
        ? '${hYear.toLocalizedNumber(context)} ھ'
        : '$hYear AH';
    final gregSpan = formatGregorianSpanForHijriMonth(
      hYear: hYear,
      hMonth: hMonth,
      correction: hijriCorrection,
      languageCode: language,
    );

    final offsetDays = hijriCorrectionOffsetDays(hijriCorrection);
    final hasCustomCorrection = offsetDays != 0;
    final correctionLabel = offsetDays > 0 ? '+$offsetDays d' : '$offsetDays d';

    final firstGreg = gregorianForCorrectedHijri(
      hYear,
      hMonth,
      1,
      hijriCorrection,
    );
    // Dart weekday: Mon=1 .. Sun=7 -> leading blanks with Sunday=0 column
    final leadingBlanks = firstGreg.weekday % 7;

    final weekdays = isUrdu
        ? const ['ات', 'پ', 'م', 'ب', 'جم', 'جمعہ', 'ہ']
        : const ['S', 'M', 'T', 'W', 'T', 'F', 'S'];

    return HubCard(
      key: const ValueKey('hijri_calendar_grid'),
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // 1. Month Navigation Header
          Row(
            children: [
              _NavArrow(
                icon: isUrdu
                    ? PhosphorIcons.caretRight
                    : PhosphorIcons.caretLeft,
                isDark: isDark,
                onTap: canGoPrevious ? onPreviousMonth : null,
                tooltip: 'Previous month',
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  children: [
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        '$hijriMonthName $hijriYearStr',
                        maxLines: 1,
                        style: TextStyle(
                          fontFamily: localizedFontFamily(context),
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                          color: HubColors.textPrimary(isDark),
                          height: isUrdu ? 1.45 : 1.2,
                        ),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Wrap(
                      alignment: WrapAlignment.center,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      spacing: 8,
                      runSpacing: 4,
                      children: [
                        Text(
                          gregSpan,
                          style: TextStyle(
                            fontFamily: localizedFontFamily(context),
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: HubColors.textSecondary(isDark),
                          ),
                        ),
                        if (hasCustomCorrection)
                          GestureDetector(
                            onTap: onCorrectionTap,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 2.5,
                              ),
                              decoration: BoxDecoration(
                                color: isDark
                                    ? const Color(0xFF221F1A)
                                    : const Color(0xFFF3EDE2),
                                borderRadius: BorderRadius.circular(999),
                                border: Border.all(
                                  color: gold.withValues(alpha: 0.28),
                                  width: 0.75,
                                ),
                              ),
                              child: Text(
                                '${context.loc.hijriCorrection}: $correctionLabel',
                                style: TextStyle(
                                  fontFamily: localizedFontFamily(context),
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.w700,
                                  color: gold,
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              _NavArrow(
                icon: isUrdu
                    ? PhosphorIcons.caretLeft
                    : PhosphorIcons.caretRight,
                isDark: isDark,
                onTap: canGoNext ? onNextMonth : null,
                tooltip: 'Next month',
              ),
            ],
          ),

          const SizedBox(height: 14),

          // 2. Weekday Labels
          Row(
            children: [
              for (var i = 0; i < 7; i++)
                Expanded(
                  child: Center(
                    child: Text(
                      weekdays[i],
                      style: TextStyle(
                        fontFamily: localizedFontFamily(context),
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                        color: i == 5
                            ? gold
                            : HubColors.textMuted(isDark),
                      ),
                    ),
                  ),
                ),
            ],
          ),

          const SizedBox(height: 8),

          // 3. 7-Column Uniform Day Grid
          GridView.builder(
            padding: EdgeInsets.zero,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: leadingBlanks + daysInMonth,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 7,
              crossAxisSpacing: 4,
              mainAxisSpacing: 4,
              childAspectRatio: 0.92,
            ),
            itemBuilder: (context, index) {
              if (index < leadingBlanks) return const SizedBox.shrink();
              final hDay = index - leadingBlanks + 1;
              final greg = gregorianForCorrectedHijri(
                hYear,
                hMonth,
                hDay,
                hijriCorrection,
              );
              final isToday = hYear == todayHijri.hYear &&
                  hMonth == todayHijri.hMonth &&
                  hDay == todayHijri.hDay;
              final isSelected = greg.year == selectedGregorian.year &&
                  greg.month == selectedGregorian.month &&
                  greg.day == selectedGregorian.day;
              final hasMajorEvent = majorEventForHijriDate(hMonth, hDay) != null;
              final whiteDay = isWhiteDay(hDay);
              final sunnahFast = isSunnahMondayOrThursday(greg);

              final cellBg = isToday
                  ? todayColor
                  : isSelected
                  ? (isDark
                        ? const Color(0xFF221F1A)
                        : const Color(0xFFF5EFE4))
                  : hasMajorEvent
                  ? eventColor.withValues(alpha: isDark ? 0.14 : 0.09)
                  : whiteDay
                  ? whiteDayColor.withValues(alpha: isDark ? 0.12 : 0.07)
                  : Colors.transparent;

              final cellBorder = isSelected && !isToday
                  ? gold.withValues(alpha: isDark ? 0.70 : 0.65)
                  : hasMajorEvent && !isToday
                  ? eventColor.withValues(alpha: isDark ? 0.34 : 0.26)
                  : whiteDay && !isToday
                  ? whiteDayColor.withValues(alpha: isDark ? 0.30 : 0.22)
                  : Colors.transparent;

              final numColor = isToday
                  ? HubDesignTokens.primaryButtonFg(isDark)
                  : HubColors.textPrimary(isDark);
              final subColor = isToday
                  ? HubDesignTokens.primaryButtonFg(isDark).withValues(
                      alpha: 0.72,
                    )
                  : HubColors.textMuted(isDark);

              return GestureDetector(
                key: ValueKey('hijri_day_${hMonth}_$hDay'),
                behavior: HitTestBehavior.opaque,
                onTap: () {
                  if (!isTestBinding) HapticFeedback.selectionClick();
                  onDaySelected(greg);
                },
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  decoration: BoxDecoration(
                    color: cellBg,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: cellBorder,
                      width: 1.1,
                    ),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        hDay.toLocalizedNumber(context),
                        style: TextStyle(
                          fontFamily: localizedFontFamily(context),
                          fontSize: 13.5,
                          fontWeight: (isToday || isSelected)
                              ? FontWeight.w800
                              : FontWeight.w600,
                          color: numColor,
                          height: 1.1,
                        ),
                      ),
                      const SizedBox(height: 1),
                      Text(
                        '${greg.day}',
                        style: TextStyle(
                          fontFamily: 'Urbanist',
                          fontSize: 9.5,
                          fontWeight: FontWeight.w500,
                          color: subColor,
                          height: 1.0,
                        ),
                      ),
                      const SizedBox(height: 3),
                      // Distinct jewel-tone markers: Saffron dot (event), Lapis lunar ring (white day), Jade pill (Sunnah fast)
                      SizedBox(
                        height: 6.5,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            if (hasMajorEvent)
                              Container(
                                width: 5.5,
                                height: 5.5,
                                decoration: BoxDecoration(
                                  color: isToday
                                      ? HubDesignTokens.primaryButtonFg(isDark)
                                      : eventColor,
                                  shape: BoxShape.circle,
                                ),
                              )
                            else if (whiteDay)
                              Container(
                                width: 6,
                                height: 6,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: isToday
                                        ? HubDesignTokens.primaryButtonFg(
                                            isDark,
                                          )
                                        : whiteDayColor,
                                    width: 1.5,
                                  ),
                                ),
                              )
                            else if (sunnahFast)
                              Container(
                                width: 9,
                                height: 2.5,
                                decoration: BoxDecoration(
                                  color: isToday
                                      ? HubDesignTokens.primaryButtonFg(isDark)
                                          .withValues(alpha: 0.8)
                                      : sunnahColor,
                                  borderRadius: BorderRadius.circular(999),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),

          const SizedBox(height: 12),

          // 4. Harmonized Distinct Jewel-Tone Legend (Light & Dark Optimized)
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 14,
            runSpacing: 6,
            children: [
              _LegendChip(
                label: isUrdu ? 'آج' : 'Today',
                isDark: isDark,
                marker: Container(
                  width: 7.5,
                  height: 7.5,
                  decoration: BoxDecoration(
                    color: todayColor,
                    shape: BoxShape.circle,
                  ),
                ),
              ),
              _LegendChip(
                label: isUrdu ? 'اسلامی دن' : 'Event',
                isDark: isDark,
                marker: Container(
                  width: 7.5,
                  height: 7.5,
                  decoration: BoxDecoration(
                    color: eventColor,
                    shape: BoxShape.circle,
                  ),
                ),
              ),
              _LegendChip(
                label: isUrdu ? 'ایامِ بیض' : 'White Days',
                isDark: isDark,
                marker: Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: whiteDayColor, width: 1.6),
                  ),
                ),
              ),
              _LegendChip(
                label: isUrdu ? 'سنت روزہ' : 'Sunnah Fast',
                isDark: isDark,
                marker: Container(
                  width: 10,
                  height: 2.8,
                  decoration: BoxDecoration(
                    color: sunnahColor,
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _NavArrow extends StatelessWidget {
  const _NavArrow({
    required this.icon,
    required this.isDark,
    required this.onTap,
    required this.tooltip,
  });

  final IconData icon;
  final bool isDark;
  final VoidCallback? onTap;
  final String tooltip;

  @override
  Widget build(BuildContext context) {
    final enabled = onTap != null;
    return Tooltip(
      message: tooltip,
      child: Material(
        color: isDark
            ? const Color(0xFF221F1A)
            : const Color(0xFFF3EDE2),
        borderRadius: BorderRadius.circular(11),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(11),
          child: SizedBox(
            width: 34,
            height: 34,
            child: Icon(
              icon,
              size: 17,
              color: enabled
                  ? HubColors.textPrimary(isDark)
                  : HubColors.textMuted(isDark).withValues(alpha: 0.4),
            ),
          ),
        ),
      ),
    );
  }
}

class _LegendChip extends StatelessWidget {
  const _LegendChip({
    required this.label,
    required this.isDark,
    required this.marker,
  });

  final String label;
  final bool isDark;
  final Widget marker;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        marker,
        const SizedBox(width: 5),
        Text(
          label,
          style: TextStyle(
            fontFamily: localizedFontFamily(context),
            fontSize: 11,
            fontWeight: FontWeight.w600,
            color: HubColors.textSecondary(isDark),
          ),
        ),
      ],
    );
  }
}

