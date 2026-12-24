import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:muslim_hub/core/design_system/hub_design_system.dart';
import 'package:muslim_hub/core/extensions/hijri_date_formatter.dart';
import 'package:muslim_hub/core/extensions/number_localization.dart';
import 'package:muslim_hub/core/typography/localized_font.dart';
import 'package:muslim_hub/core/utils/test_environment.dart';
import 'package:muslim_hub/data/models/hijri_correction.dart';
import 'package:muslim_hub/features/calendar/domain/hijri_calendar_events.dart';

/// Upcoming Sacred Milestones card built on Muslim Hub's Warm Paper &
/// Illuminated Antique Gold language with 2-line-safe titles (zero cutouts).
class HijriMilestonesCard extends StatelessWidget {
  const HijriMilestonesCard({
    super.key,
    required this.todayGregorian,
    required this.hijriCorrection,
    required this.onJumpToDate,
  });

  final DateTime todayGregorian;
  final HijriCorrection hijriCorrection;
  final ValueChanged<DateTime> onJumpToDate;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final language = Localizations.localeOf(context).languageCode;
    final isUrdu = language == 'ur';
    final font = localizedFontFamily(context);
    final gold = isDark ? const Color(0xFFE7CE8E) : const Color(0xFF9A762A);

    final milestones = upcomingMilestonesFrom(
      todayGregorian: todayGregorian,
      correction: hijriCorrection,
    );
    if (milestones.isEmpty) return const SizedBox.shrink();

    return HubCard(
      key: const ValueKey('hijri_upcoming_milestones'),
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const HubIconBadge(
                icon: HubIcons.islamicCalendar,
                size: 34,
                iconSize: 17,
                borderRadius: 10,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  isUrdu ? 'آنے والے مبارک ایام' : 'Upcoming Sacred Milestones',
                  style: TextStyle(
                    fontFamily: font,
                    fontSize: 15.5,
                    fontWeight: FontWeight.w700,
                    color: HubColors.textPrimary(isDark),
                    height: isUrdu ? 1.45 : 1.2,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          for (var i = 0; i < milestones.length; i++) ...[
            if (i > 0) const SizedBox(height: 6),
            Builder(
              builder: (context) {
                final m = milestones[i];
                final hijriShort = HijriDateFormatter.formatShort(
                  context,
                  correctedHijriForGregorian(m.gregorianDate, hijriCorrection),
                );
                final gregDate = DateFormat(
                  'd MMM yyyy',
                  language,
                ).format(m.gregorianDate);
                final countdownLabel = m.daysRemaining == 0
                    ? (isUrdu ? 'آج' : 'Today')
                    : (isUrdu
                          ? '${m.daysRemaining.toLocalizedNumber(context)} دن'
                          : 'In ${m.daysRemaining}d');

                return Material(
                  color: Colors.transparent,
                  borderRadius: BorderRadius.circular(14),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(14),
                    onTap: () {
                      if (!isTestBinding) HapticFeedback.selectionClick();
                      onJumpToDate(m.gregorianDate);
                    },
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 8,
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 40,
                            height: 40,
                            decoration: BoxDecoration(
                              color: isDark
                                  ? const Color(0xFF221F1A)
                                  : const Color(0xFFF3EDE2),
                              borderRadius: BorderRadius.circular(11),
                              border: Border.all(
                                color: gold.withValues(alpha: 0.22),
                                width: 0.8,
                              ),
                            ),
                            alignment: Alignment.center,
                            child: Text(
                              m.event.hDay.toLocalizedNumber(context),
                              style: TextStyle(
                                fontFamily: font,
                                fontSize: 15,
                                fontWeight: FontWeight.w800,
                                color: gold,
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  m.event.title(isUrdu: isUrdu),
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontFamily: font,
                                    fontSize: 14,
                                    fontWeight: FontWeight.w700,
                                    color: HubColors.textPrimary(isDark),
                                    height: isUrdu ? 1.45 : 1.25,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  '$hijriShort · $gregDate',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontFamily: font,
                                    fontSize: 12,
                                    color: HubColors.textSecondary(isDark),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 5,
                            ),
                            decoration: BoxDecoration(
                              color: isDark
                                  ? const Color(0xFF221F1A)
                                  : const Color(0xFFF5EFE4),
                              borderRadius: BorderRadius.circular(999),
                              border: Border.all(
                                color: gold.withValues(alpha: 0.28),
                                width: 0.8,
                              ),
                            ),
                            child: Text(
                              countdownLabel,
                              style: TextStyle(
                                fontFamily: font,
                                fontSize: 11.5,
                                fontWeight: FontWeight.w700,
                                color: gold,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ],
        ],
      ),
    );
  }
}
