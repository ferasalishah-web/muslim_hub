import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:intl/intl.dart' hide TextDirection;
import 'package:muslim_hub/core/components/center_loading_view.dart';
import 'package:muslim_hub/core/components/hub_card.dart';
import 'package:muslim_hub/core/components/hub_editorial_card.dart';
import 'package:muslim_hub/core/components/hub_icon_badge.dart';
import 'package:muslim_hub/core/theme/app_colors.dart';
import 'package:muslim_hub/core/typography/localized_font.dart';
import 'package:muslim_hub/core/utils/test_environment.dart';
import 'package:muslim_hub/features/amal_tracker/application/amal_provider.dart';
import 'package:muslim_hub/features/amal_tracker/presentation/widgets/insights/amal_monthly_heatmap.dart';
import 'package:muslim_hub/features/amal_tracker/presentation/widgets/insights/amal_prayer_donut_chart.dart';
import 'package:muslim_hub/features/amal_tracker/presentation/widgets/insights/amal_streak_banner.dart';
import 'package:muslim_hub/features/amal_tracker/presentation/widgets/insights/amal_weekly_bar_chart.dart';
import 'package:muslim_hub/features/amal_tracker/presentation/widgets/insights/amal_yearly_trend_chart.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';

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
    final now = DateTime.now();

    final weekStart = refDate.subtract(Duration(days: refDate.weekday - 1));
    final weekEnd = weekStart.add(const Duration(days: 6));
    final currentWeekStart = DateTime(
      now.year,
      now.month,
      now.day,
    ).subtract(Duration(days: now.weekday - 1));
    final isCurrentWeek = !DateTime(
      weekStart.year,
      weekStart.month,
      weekStart.day,
    ).isBefore(currentWeekStart);

    final localeCode = isUrdu ? 'ur' : 'en';
    final weekLabel =
        '${DateFormat('d MMM', localeCode).format(weekStart)} – ${DateFormat('d MMM yyyy', localeCode).format(weekEnd)}';

    return Column(
      children: [
        _buildDateNavigator(
          context: context,
          ref: ref,
          label: weekLabel,
          isCurrentPeriod: isCurrentWeek,
          jumpLabel: isUrdu ? 'اس ہفتے پر جائیں' : 'This Week',
          onPrevious: () {
            ref.read(selectedInsightDateProvider.notifier).state =
                refDate.subtract(const Duration(days: 7));
          },
          onNext: isCurrentWeek
              ? null
              : () {
                  ref.read(selectedInsightDateProvider.notifier).state =
                      refDate.add(const Duration(days: 7));
                },
        ),
        const SizedBox(height: 12),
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
                const SizedBox(height: 12),
                AmalWeeklyBarChart(insights: insights),
                const SizedBox(height: 12),
                AmalPrayerDonutChart(
                  jamaatCount: insights.jamaatCount,
                  aloneCount: insights.aloneCount,
                  qadhaCount: insights.qadhaCount,
                  missedCount: insights.missedFarzCount,
                  title: isUrdu ? 'ہفتہ وار نمازیں' : 'Weekly Prayers Breakdown',
                ),
                const SizedBox(height: 12),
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
    final now = DateTime.now();
    final isCurrentMonth =
        refDate.year > now.year ||
        (refDate.year == now.year && refDate.month >= now.month);
    final monthLabel = DateFormat(
      'MMMM yyyy',
      isUrdu ? 'ur' : 'en',
    ).format(refDate);

    return Column(
      children: [
        _buildDateNavigator(
          context: context,
          ref: ref,
          label: monthLabel,
          isCurrentPeriod: isCurrentMonth,
          jumpLabel: isUrdu ? 'اس مہینے پر جائیں' : 'This Month',
          onPrevious: () {
            ref.read(selectedInsightDateProvider.notifier).state =
                DateTime(refDate.year, refDate.month - 1, 1);
          },
          onNext: isCurrentMonth
              ? null
              : () {
                  ref.read(selectedInsightDateProvider.notifier).state =
                      DateTime(refDate.year, refDate.month + 1, 1);
                },
        ),
        const SizedBox(height: 12),
        monthlyAsync.when(
          loading: () => const Padding(
            padding: EdgeInsets.all(32),
            child: CenterLoadingView(),
          ),
          error: (err, _) => Center(child: Text('Error: $err')),
          data: (insights) {
            final weeklyData = ref.watch(amalWeeklyInsightsProvider);
            final currentStreak = weeklyData.asData?.value.currentStreak ?? 0;
            final bestStreak =
                weeklyData.asData?.value.bestStreak ?? currentStreak;

            return Column(
              children: [
                AmalStreakBanner(
                  streakDays: currentStreak,
                  bestStreak: bestStreak,
                ),
                const SizedBox(height: 12),
                AmalMonthlyHeatmap(insights: insights),
                const SizedBox(height: 12),
                AmalPrayerDonutChart(
                  jamaatCount: insights.jamaatCount,
                  aloneCount: insights.aloneCount,
                  qadhaCount: insights.qadhaCount,
                  missedCount: insights.missedFarzCount,
                  title: isUrdu ? 'ماہانہ نمازیں' : 'Monthly Prayers Breakdown',
                ),
                const SizedBox(height: 12),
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
    final now = DateTime.now();
    final isCurrentYear = refDate.year >= now.year;
    final yearLabel = '${refDate.year}';

    return Column(
      children: [
        _buildDateNavigator(
          context: context,
          ref: ref,
          label: yearLabel,
          isCurrentPeriod: isCurrentYear,
          jumpLabel: isUrdu ? 'اس سال پر جائیں' : 'This Year',
          onPrevious: () {
            ref.read(selectedInsightDateProvider.notifier).state =
                DateTime(refDate.year - 1, refDate.month, 1);
          },
          onNext: isCurrentYear
              ? null
              : () {
                  ref.read(selectedInsightDateProvider.notifier).state =
                      DateTime(refDate.year + 1, refDate.month, 1);
                },
        ),
        const SizedBox(height: 12),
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
                const SizedBox(height: 12),
                AmalPrayerDonutChart(
                  jamaatCount: insights.totalJamaatCount,
                  aloneCount: insights.totalAloneCount,
                  qadhaCount: insights.totalDailyQadhaCount +
                      insights.totalQadhaUmriPrayedThisYear,
                  missedCount: insights.totalMissedFarzCount,
                  title: isUrdu ? 'سالانہ نمازوں کا جائزہ' : 'Yearly Prayer Habits',
                ),
                const SizedBox(height: 12),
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
  required bool isCurrentPeriod,
  required String jumpLabel,
  required VoidCallback onPrevious,
  required VoidCallback? onNext,
}) {
  final isDark = Theme.of(context).brightness == Brightness.dark;
  final isUrdu = Localizations.localeOf(context).languageCode == 'ur';
  final gold = isDark ? const Color(0xFFE7CE8E) : const Color(0xFF9A762A);

  return HubEditorialCard(
    tone: HubEditorialTone.parchment,
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
    child: Row(
      children: [
        _PeriodArrowBtn(
          icon: isUrdu ? PhosphorIcons.caretRight : PhosphorIcons.caretLeft,
          isDark: isDark,
          onTap: () {
            if (!isTestBinding) HapticFeedback.selectionClick();
            onPrevious();
          },
        ),
        Expanded(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Directionality(
                textDirection: isUrdu ? TextDirection.rtl : TextDirection.ltr,
                child: Text(
                  label,
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontFamily: localizedFontFamily(context),
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: isCurrentPeriod ? gold : HubColors.textPrimary(isDark),
                  ),
                ),
              ),
              if (!isCurrentPeriod)
                GestureDetector(
                  onTap: () {
                    if (!isTestBinding) HapticFeedback.selectionClick();
                    ref.read(selectedInsightDateProvider.notifier).state =
                        DateTime.now();
                  },
                  child: Text(
                    jumpLabel,
                    style: TextStyle(
                      fontFamily: localizedFontFamily(context),
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: gold,
                    ),
                  ),
                ),
            ],
          ),
        ),
        _PeriodArrowBtn(
          icon: isUrdu ? PhosphorIcons.caretLeft : PhosphorIcons.caretRight,
          isDark: isDark,
          onTap: onNext == null
              ? null
              : () {
                  if (!isTestBinding) HapticFeedback.selectionClick();
                  onNext();
                },
        ),
      ],
    ),
  );
}

class _PeriodArrowBtn extends StatelessWidget {
  const _PeriodArrowBtn({
    required this.icon,
    required this.isDark,
    required this.onTap,
  });

  final IconData icon;
  final bool isDark;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final enabled = onTap != null;
    return Material(
      color: isDark
          ? Colors.white.withValues(alpha: enabled ? 0.07 : 0.03)
          : Colors.black.withValues(alpha: enabled ? 0.045 : 0.02),
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: SizedBox(
          width: 32,
          height: 32,
          child: Icon(
            icon,
            size: 16,
            color: enabled
                ? HubColors.textPrimary(isDark)
                : HubColors.textMuted(isDark).withValues(alpha: 0.45),
          ),
        ),
      ),
    );
  }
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
      PhosphorIcons.handsPraying,
    ),
    (
      isUrdu ? 'تلاوتِ قرآن' : 'Quran Read',
      isUrdu ? '$quranPages صفحات' : '$quranPages pages',
      PhosphorIcons.bookOpenText,
    ),
    (
      isUrdu ? 'روزے' : 'Fasts Kept',
      isUrdu ? '$fastingDays دن' : '$fastingDays days',
      PhosphorIcons.sunHorizon,
    ),
    (
      isUrdu ? 'صدقہ و خیرات' : 'Sadaqah Given',
      isUrdu ? '$sadaqahDays دن' : '$sadaqahDays days',
      PhosphorIcons.heart,
    ),
  ];

  return GridView.builder(
    padding: EdgeInsets.zero,
    shrinkWrap: true,
    physics: const NeverScrollableScrollPhysics(),
    itemCount: metrics.length,
    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
      crossAxisCount: 2,
      crossAxisSpacing: 10,
      mainAxisSpacing: 10,
      childAspectRatio: 2.15,
    ),
    itemBuilder: (context, index) {
      final m = metrics[index];
      return HubCard(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        child: Row(
          children: [
            HubIconBadge(
              icon: m.$3,
              size: 36,
              iconSize: 17,
              borderRadius: 11,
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
                        fontFamily: localizedFontFamily(context),
                        fontSize: 11,
                        height: isUrdu ? 1.45 : 1.2,
                        color: HubColors.textSecondary(isDark),
                      ),
                    ),
                    Text(
                      m.$2,
                      style: TextStyle(
                        fontFamily: localizedFontFamily(context),
                        fontSize: 13.5,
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
