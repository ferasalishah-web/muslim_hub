import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:intl/intl.dart' hide TextDirection;
import 'package:muslim_hub/core/components/hub_card.dart';
import 'package:muslim_hub/core/theme/app_colors.dart';
import 'package:muslim_hub/core/typography/localized_font.dart';
import 'package:muslim_hub/features/amal_tracker/application/amal_provider.dart';
import 'package:muslim_hub/features/amal_tracker/domain/amal_insights_models.dart';

class AmalWeeklyBarChart extends ConsumerWidget {
  final AmalWeeklyInsights insights;

  const AmalWeeklyBarChart({super.key, required this.insights});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isUrdu = Localizations.localeOf(context).languageCode == 'ur';
    final now = DateTime.now();
    final gold = isDark ? const Color(0xFFE7CE8E) : const Color(0xFF9A762A);
    final softGold =
        isDark ? const Color(0xFF9A7B3B) : const Color(0xFFD2B472);
    final emptyBar =
        isDark ? const Color(0xFF26231E) : const Color(0xFFEDE6D9);

    return HubCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  isUrdu ? '7 روزہ روحانی کارکردگی' : '7-Day Spiritual Momentum',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontFamily: localizedFontFamily(context),
                    fontSize: 15.5,
                    fontWeight: FontWeight.w700,
                    height: isUrdu ? 1.55 : 1.25,
                    color: HubColors.textPrimary(isDark),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: isDark
                      ? const Color(0xFF221F1A)
                      : const Color(0xFFF3EDE2),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  isUrdu
                      ? 'اوسط ${insights.averageScore}%'
                      : '${insights.averageScore}% Avg',
                  style: TextStyle(
                    fontFamily: localizedFontFamily(context),
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                    color: gold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          SizedBox(
            height: 156,
            child: Directionality(
              textDirection: TextDirection.ltr,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: List.generate(insights.days.length, (index) {
                  final record = insights.days[index];
                  final date = DateTime.tryParse(record.dateKey) ??
                      insights.weekStart.add(Duration(days: index));
                  final isToday = date.year == now.year &&
                      date.month == now.month &&
                      date.day == now.day;
                  final dayName = DateFormat('E').format(date);
                  final dayNumber = DateFormat('d').format(date);
                  final score = record.spiritualScore;
                  final ratio = (score / 100.0).clamp(0.06, 1.0);

                  return Expanded(
                    child: InkWell(
                      borderRadius: BorderRadius.circular(10),
                      onTap: () {
                        ref.read(selectedAmalDateProvider.notifier).state =
                            date;
                        ref.read(amalViewPeriodProvider.notifier).state =
                            AmalViewPeriod.today;
                      },
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 3),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            Text(
                              '$score%',
                              style: TextStyle(
                                fontFamily: 'Urbanist',
                                fontSize: 9.5,
                                fontWeight: FontWeight.w600,
                                color: score > 0
                                    ? HubColors.textSecondary(isDark)
                                    : Colors.transparent,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Expanded(
                              child: Align(
                                alignment: Alignment.bottomCenter,
                                child: AnimatedContainer(
                                  duration: const Duration(milliseconds: 320),
                                  curve: Curves.easeOutCubic,
                                  height: 92 * ratio,
                                  width: double.infinity,
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(8),
                                    color: score >= 70
                                        ? gold
                                        : score >= 35
                                        ? softGold
                                        : emptyBar,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              dayName.substring(0, 1),
                              style: TextStyle(
                                fontFamily: 'Urbanist',
                                fontSize: 12,
                                fontWeight: isToday
                                    ? FontWeight.w800
                                    : FontWeight.w600,
                                color: isToday
                                    ? gold
                                    : HubColors.textPrimary(isDark),
                              ),
                            ),
                            Text(
                              dayNumber,
                              style: TextStyle(
                                fontFamily: 'Urbanist',
                                fontSize: 10,
                                fontWeight: isToday
                                    ? FontWeight.w700
                                    : FontWeight.w500,
                                color: isToday
                                    ? gold
                                    : HubColors.textMuted(isDark),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                }),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
