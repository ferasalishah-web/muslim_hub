import 'package:flutter/material.dart';
import 'package:flutter_islamic_icons/flutter_islamic_icons.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:muslim_hub/core/components/hub_app_bar.dart';
import 'package:muslim_hub/core/components/hub_badge.dart';
import 'package:muslim_hub/core/components/hub_bottom_sheet.dart';
import 'package:muslim_hub/core/components/hub_card.dart';
import 'package:muslim_hub/core/di/di_container.dart';
import 'package:muslim_hub/core/extensions/number_localization.dart';
import 'package:muslim_hub/core/navigation/app_routes.dart';
import 'package:muslim_hub/core/theme/app_colors.dart';
import 'package:muslim_hub/core/theme/hub_physics.dart';
import 'package:muslim_hub/core/theme/hub_spacing.dart';
import 'package:muslim_hub/data/static_data/daily_prayers_data.dart';
import 'package:muslim_hub/data/models/daily_prayer.dart';
import 'package:muslim_hub/l10n/app_localization_ext.dart';

class DailyPrayerScreen extends HookConsumerWidget {
  const DailyPrayerScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isUrdu = Localizations.localeOf(context).languageCode == 'ur';

    return Scaffold(
      backgroundColor: HubColors.background(isDark),
      appBar: HubAppBar(
        title: context.loc.dailyPrayer,
        showBackButton: true,
        actions: [
          IconButton(
            onPressed: () => _showPrayerInfoSheet(context, isDark, isUrdu),
            icon: Icon(
              Icons.info_outline_rounded,
              color: HubColors.textPrimary(isDark),
            ),
            tooltip: 'About Daily Prayers',
          ),
          const SizedBox(width: HubSpacing.xs),
        ],
      ),
      body: SingleChildScrollView(
        physics: kHubScrollPhysics,
        padding: const EdgeInsets.only(top: HubSpacing.sm, bottom: HubSpacing.xxl),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeader(context, isDark, isUrdu),
            const SizedBox(height: HubSpacing.xl),
            _buildCategoriesList(context, isDark, isUrdu),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context, bool isDark, bool isUrdu) {
    final fontFamily = isUrdu ? 'Noto Nastaliq Urdu' : 'Urbanist';

    return Padding(
      padding: HubSpacing.screenHorizontal,
      child: HubCard(
        borderRadius: HubSpacing.radiusHero,
        padding: const EdgeInsets.all(HubSpacing.xlCompact),
        borderColor: HubColors.sagePrimary.withValues(alpha: isDark ? 0.35 : 0.2),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(
                    color: HubColors.sagePrimary.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(HubSpacing.radiusMd),
                  ),
                  alignment: Alignment.center,
                  child: const Icon(
                    FlutterIslamicIcons.prayer,
                    color: HubColors.sagePrimary,
                    size: 28,
                  ),
                ),
                const SizedBox(width: HubSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        context.loc.dailyPrayer,
                        style: TextStyle(
                          color: HubColors.textPrimary(isDark),
                          fontWeight: FontWeight.w700,
                          fontSize: 20,
                          height: isUrdu ? 1.5 : 1.25,
                          fontFamily: fontFamily,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        context.loc.dailyPrayerSubtitle,
                        style: TextStyle(
                          color: HubColors.textSecondary(isDark),
                          fontSize: 13.5,
                          fontFamily: fontFamily,
                          height: isUrdu ? 1.55 : 1.35,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: HubSpacing.md),
            HubBadge(
              label:
                  '${kAllDailyPrayers.length.toLocalizedNumber(context)} ${context.loc.dailyPrayer}',
              type: HubBadgeType.success,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCategoriesList(
    BuildContext context,
    bool isDark,
    bool isUrdu,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: HubSpacing.lg,
            vertical: HubSpacing.xs,
          ),
          child: Text(
            'CATEGORIES',
            style: TextStyle(
              fontFamily: 'Urbanist',
              fontSize: 11.5,
              fontWeight: FontWeight.w700,
              color: HubColors.textMuted(isDark),
              letterSpacing: 1.1,
            ),
          ),
        ),
        const SizedBox(height: HubSpacing.xs),
        ListView.separated(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          padding: HubSpacing.screenHorizontal,
          itemCount: kPrayerCategories.length,
          separatorBuilder: (_, _) => const SizedBox(height: HubSpacing.sm),
          itemBuilder: (context, index) {
            final category = kPrayerCategories[index];
            final prayersInCategory = getPrayersByCategory(category.id);

            return _CategoryCard(
              category: category,
              prayerCount: prayersInCategory.length,
              isDark: isDark,
              isUrdu: isUrdu,
              onTap: () {
                di.appRouter.pushNamed(
                  AppRoutes.prayerCategory,
                  arguments: {
                    'categoryId': category.id,
                    'categoryName': isUrdu ? category.nameUr : category.nameEn,
                  },
                );
              },
            );
          },
        ),
      ],
    );
  }

  void _showPrayerInfoSheet(BuildContext context, bool isDark, bool isUrdu) {
    final fontFamily = isUrdu ? 'Noto Nastaliq Urdu' : 'Urbanist';
    HubBottomSheet.show<void>(
      context: context,
      title: 'About Daily Prayers',
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          HubSpacing.lg,
          HubSpacing.md,
          HubSpacing.lg,
          HubSpacing.lg,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'This collection includes authentic daily supplications from the Quran and Sunnah, recited at specific times of the day.',
              style: TextStyle(
                fontFamily: fontFamily,
                color: HubColors.textSecondary(isDark),
                fontSize: 13.5,
                height: 1.5,
              ),
            ),
            const SizedBox(height: HubSpacing.sm),
            Text(
              'Each prayer includes:\n• Arabic text\n• Transliteration\n• English translation\n• Urdu translation\n• Reference',
              style: TextStyle(
                fontFamily: fontFamily,
                color: HubColors.textSecondary(isDark),
                fontSize: 13.5,
                height: 1.5,
              ),
            ),
            const SizedBox(height: HubSpacing.lg),
            FilledButton(
              onPressed: () => Navigator.pop(context),
              style: FilledButton.styleFrom(
                backgroundColor: HubColors.sagePrimary,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(HubSpacing.radiusMd),
                ),
                padding: const EdgeInsets.symmetric(vertical: 12),
              ),
              child: const Text(
                'Got it',
                style: TextStyle(fontFamily: 'Urbanist', fontWeight: FontWeight.w600),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CategoryCard extends StatelessWidget {
  final PrayerCategory category;
  final int prayerCount;
  final bool isDark;
  final bool isUrdu;
  final VoidCallback onTap;

  const _CategoryCard({
    required this.category,
    required this.prayerCount,
    required this.isDark,
    required this.isUrdu,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return HubCard(
      onTap: onTap,
      padding: HubSpacing.cardPadding,
      child: Row(
        children: [
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              color: HubColors.sagePrimary.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(HubSpacing.radiusMd),
            ),
            alignment: Alignment.center,
            child: Icon(
              _getCategoryIconData(category.icon),
              color: HubColors.sagePrimary,
              size: 22,
            ),
          ),
          const SizedBox(width: HubSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isUrdu ? category.nameUr : category.nameEn,
                  style: TextStyle(
                    color: HubColors.textPrimary(isDark),
                    fontWeight: FontWeight.w600,
                    fontSize: 15.5,
                    height: isUrdu ? 1.55 : 1.25,
                    fontFamily: isUrdu ? 'Noto Nastaliq Urdu' : 'Urbanist',
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  isUrdu
                      ? '${prayerCount.toLocalizedNumber(context)} دعائیں'
                      : '${prayerCount.toLocalizedNumber(context)} prayers',
                  style: TextStyle(
                    fontFamily: isUrdu ? 'Noto Nastaliq Urdu' : 'Urbanist',
                    color: HubColors.textSecondary(isDark),
                    fontSize: 12.5,
                    height: isUrdu ? 1.5 : 1.25,
                  ),
                ),
              ],
            ),
          ),
          Icon(
            Icons.chevron_right_rounded,
            color: HubColors.textMuted(isDark),
            size: 20,
          ),
        ],
      ),
    );
  }

  IconData _getCategoryIconData(String iconName) {
    switch (iconName) {
      case 'wb_sunny':
        return Icons.wb_sunny_outlined;
      case 'nights_stay':
        return Icons.nights_stay_outlined;
      case 'bedtime':
        return Icons.bedtime_outlined;
      case 'prayer':
        return FlutterIslamicIcons.prayer;
      default:
        return Icons.menu_book_outlined;
    }
  }
}
