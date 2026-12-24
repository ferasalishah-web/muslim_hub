import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:muslim_hub/core/components/hub_card.dart';
import 'package:muslim_hub/core/theme/app_colors.dart';
import 'package:muslim_hub/core/typography/localized_font.dart';
import 'package:muslim_hub/features/amal_tracker/application/amal_provider.dart';
import 'package:muslim_hub/features/amal_tracker/domain/amal_insights_models.dart';

class AmalMonthlyHeatmap extends ConsumerWidget {
  final AmalMonthlyInsights insights;

  const AmalMonthlyHeatmap({super.key, required this.insights});

  /// Warm Parchment → Champagne → Illuminated Antique Gold 4-step heat scale.
  Color _cellColor(int score, bool isDark) {
    if (score <= 0) {
      return isDark ? const Color(0xFF1F1D19) : const Color(0xFFF3EDE2);
    } else if (score < 40) {
      return isDark ? const Color(0xFF3E3422) : const Color(0xFFE7D6B2);
    } else if (score < 75) {
      return isDark ? const Color(0xFF7C6026) : const Color(0xFFC8A352);
    } else {
      return isDark ? const Color(0xFFE7CE8E) : const Color(0xFF9A762A);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isUrdu = Localizations.localeOf(context).languageCode == 'ur';
    final gold = isDark ? const Color(0xFFE7CE8E) : const Color(0xFF9A762A);
    final now = DateTime.now();

    final firstDayWeekday = DateTime(insights.year, insights.month, 1).weekday;
    final leadingBlanks = firstDayWeekday - 1;

    final weekHeaders = isUrdu
        ? ['پ', 'م', 'ب', 'ج', 'ج', 'ہ', 'ا']
        : ['M', 'T', 'W', 'T', 'F', 'S', 'S'];

    return HubCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                isUrdu ? 'ماہانہ روحانی سرگرمی' : 'Spiritual Heatmap',
                style: TextStyle(
                  fontFamily: localizedFontFamily(context),
                  fontSize: 15.5,
                  fontWeight: FontWeight.w700,
                  color: HubColors.textPrimary(isDark),
                ),
              ),
              Text(
                insights.monthName,
                style: TextStyle(
                  fontFamily: 'Urbanist',
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                  color: gold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),

          Row(
            children: weekHeaders.map((header) {
              return Expanded(
                child: Center(
                  child: Text(
                    header,
                    style: TextStyle(
                      fontFamily: localizedFontFamily(context),
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: HubColors.textMuted(isDark),
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 8),

          GridView.builder(
            padding: EdgeInsets.zero,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: leadingBlanks + insights.days.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 7,
              crossAxisSpacing: 6,
              mainAxisSpacing: 6,
              childAspectRatio: 1.0,
            ),
            itemBuilder: (context, index) {
              if (index < leadingBlanks) {
                return const SizedBox.shrink();
              }
              final dayIndex = index - leadingBlanks;
              final record = insights.days[dayIndex];
              final date = DateTime(insights.year, insights.month, dayIndex + 1);
              final isToday = date.year == now.year &&
                  date.month == now.month &&
                  date.day == now.day;
              final score = record.spiritualScore;
              final cellColor = _cellColor(score, isDark);
              final highContrastText = score >= 75
                  ? (isDark ? const Color(0xFF161513) : Colors.white)
                  : HubColors.textPrimary(isDark);

              return InkWell(
                borderRadius: BorderRadius.circular(8),
                onTap: () {
                  ref.read(selectedAmalDateProvider.notifier).state = date;
                  ref.read(amalViewPeriodProvider.notifier).state =
                      AmalViewPeriod.today;
                },
                child: Container(
                  decoration: BoxDecoration(
                    color: cellColor,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: isToday
                          ? gold
                          : HubColors.borderSubtle(isDark).withValues(
                              alpha: 0.45,
                            ),
                      width: isToday ? 1.5 : 0.6,
                    ),
                  ),
                  child: Center(
                    child: Text(
                      '${dayIndex + 1}',
                      style: TextStyle(
                        fontFamily: 'Urbanist',
                        fontSize: 11,
                        fontWeight:
                            (score >= 40 || isToday)
                                ? FontWeight.w700
                                : FontWeight.w500,
                        color: highContrastText,
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
          const SizedBox(height: 14),

          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              Text(
                isUrdu ? 'کم' : 'Less',
                style: TextStyle(
                  fontFamily: localizedFontFamily(context),
                  fontSize: 10,
                  color: HubColors.textMuted(isDark),
                ),
              ),
              const SizedBox(width: 6),
              ...[0, 30, 60, 90].map((s) {
                return Container(
                  width: 12,
                  height: 12,
                  margin: const EdgeInsets.symmetric(horizontal: 2),
                  decoration: BoxDecoration(
                    color: _cellColor(s, isDark),
                    borderRadius: BorderRadius.circular(3),
                  ),
                );
              }),
              const SizedBox(width: 6),
              Text(
                isUrdu ? 'زیادہ' : 'More',
                style: TextStyle(
                  fontFamily: localizedFontFamily(context),
                  fontSize: 10,
                  color: HubColors.textMuted(isDark),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
