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

    return HubCard(
      padding: const EdgeInsets.all(18),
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
                    fontFamily: isUrdu ? urduFontFamily : 'Urbanist',
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    height: isUrdu ? 1.55 : 1.25,
                    color: HubColors.textPrimary(isDark),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: HubColors.sagePrimary.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  isUrdu ? 'اوسط ${insights.averageScore}%' : '${insights.averageScore}% Avg',
                  style: TextStyle(
                    fontFamily: isUrdu ? urduFontFamily : 'Urbanist',
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    height: isUrdu ? 1.45 : 1.2,
                    color: HubColors.accentText(isDark),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          SizedBox(
            height: 160,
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
                final ratio = (score / 100.0).clamp(0.04, 1.0);

                return Expanded(
                  child: InkWell(
                    borderRadius: BorderRadius.circular(10),
                    onTap: () {
                      ref.read(selectedAmalDateProvider.notifier).state = date;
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
                              fontSize: 9,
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
                                duration: const Duration(milliseconds: 350),
                                curve: Curves.easeOutCubic,
                                height: 95 * ratio,
                                width: double.infinity,
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(8),
                                  gradient: LinearGradient(
                                    begin: Alignment.bottomCenter,
                                    end: Alignment.topCenter,
                                    colors: score >= 70
                                        ? [
                                            HubColors.sagePrimary,
                                            HubColors.sagePrimary.withValues(alpha: 0.8),
                                          ]
                                        : score >= 40
                                            ? [
                                                const Color(0xFF4D9E90),
                                                const Color(0xFF7CBFB3),
                                              ]
                                            : [
                                                HubColors.borderSubtle(isDark),
                                                HubColors.borderSubtle(isDark)
                                                    .withValues(alpha: 0.5),
                                              ],
                                  ),
                                  boxShadow: isToday
                                      ? [
                                          BoxShadow(
                                            color: HubColors.goldAccent.withValues(alpha: 0.4),
                                            blurRadius: 6,
                                            offset: const Offset(0, 2),
                                          ),
                                        ]
                                      : null,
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
                              fontWeight: isToday ? FontWeight.w800 : FontWeight.w600,
                              color: isToday
                                  ? HubColors.goldAccent
                                  : HubColors.textPrimary(isDark),
                            ),
                          ),
                          Text(
                            dayNumber,
                            style: TextStyle(
                              fontFamily: 'Urbanist',
                              fontSize: 10,
                              color: isToday
                                  ? HubColors.goldAccent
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

