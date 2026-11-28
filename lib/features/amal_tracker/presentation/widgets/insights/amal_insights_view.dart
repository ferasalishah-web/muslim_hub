import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:intl/intl.dart' hide TextDirection;
import 'package:muslim_hub/core/components/center_loading_view.dart';
import 'package:muslim_hub/core/components/hub_card.dart';
import 'package:muslim_hub/core/theme/app_colors.dart';
import 'package:muslim_hub/core/typography/localized_font.dart';
import 'package:muslim_hub/features/amal_tracker/application/amal_provider.dart';
import 'package:muslim_hub/features/amal_tracker/presentation/widgets/insights/amal_monthly_heatmap.dart';
import 'package:muslim_hub/features/amal_tracker/presentation/widgets/insights/amal_prayer_donut_chart.dart';
import 'package:muslim_hub/features/amal_tracker/presentation/widgets/insights/amal_streak_banner.dart';
import 'package:muslim_hub/features/amal_tracker/presentation/widgets/insights/amal_weekly_bar_chart.dart';
import 'package:muslim_hub/features/amal_tracker/presentation/widgets/insights/amal_yearly_trend_chart.dart';

class AmalInsightsView extends ConsumerWidget {
  const AmalInsightsView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final period = ref.watch(amalViewPeriodProvider);

    switch (period) {
      case AmalViewPeriod.weekly:
        return const _WeeklyView();
      case AmalViewPeriod.monthly:
        return const _MonthlyView();
      case AmalViewPeriod.yearly:
        return const _YearlyView();
      case AmalViewPeriod.today:
        return const SizedBox.shrink();
    }
  }
}

class _WeeklyView extends ConsumerWidget {
  const _WeeklyView();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isUrdu = Localizations.localeOf(context).languageCode == 'ur';
    final weeklyAsync = ref.watch(amalWeeklyInsightsProvider);
    final refDate = ref.watch(selectedInsightDateProvider);

    final weekStart = refDate.subtract(Duration(days: refDate.weekday - 1));
    final weekEnd = weekStart.add(const Duration(days: 6));
    final weekLabel =
        '${DateFormat('d MMM').format(weekStart)} – ${DateFormat('d MMM yyyy').format(weekEnd)}';

    return Column(
      children: [
        _buildDateNavigator(
          context: context,
          ref: ref,
          label: weekLabel,
          onPrevious: () {
            ref.read(selectedInsightDateProvider.notifier).state =
                refDate.subtract(const Duration(days: 7));
          },
          onNext: () {
            ref.read(selectedInsightDateProvider.notifier).state =
                refDate.add(const Duration(days: 7));
          },
        ),
        const SizedBox(height: 14),
        weeklyAsync.when(
          loading: () => const Padding(
            padding: EdgeInsets.all(32),
            child: CenterLoadingView(),
          ),
          error: (err, _) => Center(child: Text('Error: $err')),
          data: (insights) {
            return Column(
              children: [
                AmalStreakBanner(
                  streakDays: insights.currentStreak,
                  bestStreak: insights.bestStreak,
                ),
                const SizedBox(height: 14),
                AmalWeeklyBarChart(insights: insights),
                const SizedBox(height: 14),
                AmalPrayerDonutChart(
                  jamaatCount: insights.jamaatCount,
                  aloneCount: insights.aloneCount,
                  qadhaCount: insights.qadhaCount,
                  missedCount: insights.missedFarzCount,
                  title: isUrdu ? 'ہفتہ وار نمازیں' : 'Weekly Prayers Breakdown',
                ),
                const SizedBox(height: 14),
                _buildQuickMetricsGrid(
                  context,
                  isDark: isDark,
                  isUrdu: isUrdu,
                  sunanRakats: '${insights.totalRawatibRakats} / 84',
                  quranPages: '${insights.totalQuranPages}',
                  fastingDays: '${insights.totalFastingDays}',
                  sadaqahDays: '${insights.totalSadaqahDays}',
                ),
              ],
            );
          },
        ),
      ],
    );
  }
}

class _MonthlyView extends ConsumerWidget {
  const _MonthlyView();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isUrdu = Localizations.localeOf(context).languageCode == 'ur';
    final monthlyAsync = ref.watch(amalMonthlyInsightsProvider);
    final refDate = ref.watch(selectedInsightDateProvider);
    final monthLabel = DateFormat('MMMM yyyy').format(refDate);

    return Column(
      children: [
        _buildDateNavigator(
          context: context,
          ref: ref,
          label: monthLabel,
          onPrevious: () {
            ref.read(selectedInsightDateProvider.notifier).state =
                DateTime(refDate.year, refDate.month - 1, 1);
          },
          onNext: () {
            ref.read(selectedInsightDateProvider.notifier).state =
                DateTime(refDate.year, refDate.month + 1, 1);
          },
        ),
        const SizedBox(height: 14),
        monthlyAsync.when(
          loading: () => const Padding(
            padding: EdgeInsets.all(32),
            child: CenterLoadingView(),
          ),
          error: (err, _) => Center(child: Text('Error: $err')),
          data: (insights) {
            final weeklyData = ref.watch(amalWeeklyInsightsProvider);
            final currentStreak = weeklyData.asData?.value.currentStreak ?? 0;
            final bestStreak = weeklyData.asData?.value.bestStreak ?? currentStreak;

            return Column(
              children: [
                AmalStreakBanner(
                  streakDays: currentStreak,
                  bestStreak: bestStreak,
                ),
                const SizedBox(height: 14),
                AmalMonthlyHeatmap(insights: insights),
                const SizedBox(height: 14),
                AmalPrayerDonutChart(
                  jamaatCount: insights.jamaatCount,
                  aloneCount: insights.aloneCount,
                  qadhaCount: insights.qadhaCount,
                  missedCount: insights.missedFarzCount,
                  title: isUrdu ? 'ماہانہ نمازیں' : 'Monthly Prayers Breakdown',
                ),
                const SizedBox(height: 14),
                _buildQuickMetricsGrid(
                  context,
                  isDark: isDark,
                  isUrdu: isUrdu,
                  sunanRakats: '${insights.totalRawatibRakats}',
                  quranPages: '${insights.totalQuranPages}',
                  fastingDays: '${insights.totalFastingDays}',
                  sadaqahDays: '${insights.totalSadaqahDays}',
                ),
              ],
            );
          },
        ),
      ],
    );
  }
}

class _YearlyView extends ConsumerWidget {
  const _YearlyView();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isUrdu = Localizations.localeOf(context).languageCode == 'ur';
    final yearlyAsync = ref.watch(amalYearlyInsightsProvider);
    final refDate = ref.watch(selectedInsightDateProvider);
    final yearLabel = '${refDate.year}';

    return Column(
      children: [
        _buildDateNavigator(
          context: context,
          ref: ref,
          label: yearLabel,
          onPrevious: () {
            ref.read(selectedInsightDateProvider.notifier).state =
                DateTime(refDate.year - 1, refDate.month, 1);
          },
          onNext: () {
            ref.read(selectedInsightDateProvider.notifier).state =
                DateTime(refDate.year + 1, refDate.month, 1);
          },
        ),
        const SizedBox(height: 14),
        yearlyAsync.when(
          loading: () => const Padding(
            padding: EdgeInsets.all(32),
            child: CenterLoadingView(),
          ),
          error: (err, _) => Center(child: Text('Error: $err')),
          data: (insights) {
            return Column(
              children: [
                AmalYearlyTrendChart(insights: insights),
                const SizedBox(height: 14),
                AmalPrayerDonutChart(
                  jamaatCount: insights.totalJamaatCount,
                  aloneCount: insights.totalAloneCount,
                  qadhaCount: insights.totalDailyQadhaCount +
                      insights.totalQadhaUmriPrayedThisYear,
                  missedCount: insights.totalMissedFarzCount,
                  title: isUrdu ? 'سالانہ نمازوں کا جائزہ' : 'Yearly Prayer Habits',
                ),
                const SizedBox(height: 14),
                _buildQuickMetricsGrid(
                  context,
                  isDark: isDark,
                  isUrdu: isUrdu,
                  sunanRakats: '${insights.totalRawatibRakats}',
                  quranPages: '${insights.totalQuranPagesRead}',
                  fastingDays: '${insights.totalFastingDays}',
                  sadaqahDays: '${insights.totalSadaqahDays}',
                ),
              ],
            );
          },
        ),
      ],
    );
  }
}

Widget _buildDateNavigator({
  required BuildContext context,
  required WidgetRef ref,
  required String label,
  required VoidCallback onPrevious,
  required VoidCallback onNext,
}) {
  final isDark = Theme.of(context).brightness == Brightness.dark;

  return Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
    decoration: BoxDecoration(
      color: HubColors.surface(isDark),
      borderRadius: BorderRadius.circular(16),
      border: Border.all(
        color: HubColors.borderSubtle(isDark),
        width: 0.8,
      ),
    ),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        IconButton(
          onPressed: onPrevious,
          icon: const Icon(Icons.chevron_left_rounded, size: 22),
          tooltip: 'Previous',
        ),
        Expanded(
          child: Directionality(
            textDirection: TextDirection.ltr,
            child: Text(
              label,
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontFamily: 'Urbanist',
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: HubColors.accentText(isDark),
              ),
            ),
          ),
        ),
        IconButton(
          onPressed: onNext,
          icon: const Icon(Icons.chevron_right_rounded, size: 22),
          tooltip: 'Next',
        ),
      ],
    ),
  );
}

Widget _buildQuickMetricsGrid(
  BuildContext context, {
  required bool isDark,
  required bool isUrdu,
  required String sunanRakats,
  required String quranPages,
  required String fastingDays,
  required String sadaqahDays,
}) {
  final metrics = [
    (
      isUrdu ? 'سننِ رواتب' : 'Sunan Rawatib',
      isUrdu ? '$sunanRakats رکعات' : '$sunanRakats rakats',
      Icons.auto_awesome_rounded,
      HubColors.accentText(isDark),
    ),
    (
      isUrdu ? 'تلاوتِ قرآن' : 'Quran Read',
      isUrdu ? '$quranPages صفحات' : '$quranPages pages',
      Icons.menu_book_rounded,
      const Color(0xFF2E8B75),
    ),
    (
      isUrdu ? 'روزے' : 'Fasts Kept',
      isUrdu ? '$fastingDays دن' : '$fastingDays days',
      Icons.wb_sunny_outlined,
      HubColors.goldAccent,
    ),
    (
      isUrdu ? 'صدقہ و خیرات' : 'Sadaqah Given',
      isUrdu ? '$sadaqahDays دن' : '$sadaqahDays days',
      Icons.favorite_outline_rounded,
      const Color(0xFFE07A5F),
    ),
  ];

  return GridView.builder(
    padding: EdgeInsets.zero,
    shrinkWrap: true,
    physics: const NeverScrollableScrollPhysics(),
    itemCount: metrics.length,
    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
      crossAxisCount: 2,
      crossAxisSpacing: 12,
      mainAxisSpacing: 12,
      childAspectRatio: 2.2,
    ),
    itemBuilder: (context, index) {
      final m = metrics[index];
      return HubCard(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: m.$4.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(m.$3, size: 18, color: m.$4),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: AlignmentDirectional.centerStart,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                  Text(
                    m.$1,
                    style: TextStyle(
                      fontFamily: isUrdu ? urduFontFamily : latinFontFamily,
                      fontSize: 11,
                      height: isUrdu ? 1.45 : 1.2,
                      color: HubColors.textSecondary(isDark),
                    ),
                  ),
                  Text(
                    m.$2,
                    style: TextStyle(
                      fontFamily: isUrdu ? urduFontFamily : latinFontFamily,
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      height: isUrdu ? 1.45 : 1.25,
                      color: HubColors.textPrimary(isDark),
                    ),
                  ),
                ],
              ),
              ),
            ),
          ],
        ),
      );
    },
  );
}

