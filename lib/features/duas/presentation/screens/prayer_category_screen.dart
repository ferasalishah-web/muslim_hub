import 'package:flutter/material.dart';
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
import 'package:muslim_hub/core/typography/localized_font.dart';
import 'package:muslim_hub/data/static_data/daily_prayers_data.dart';
import 'package:muslim_hub/data/models/daily_prayer.dart';

class PrayerCategoryScreen extends HookConsumerWidget {
  final String categoryId;
  final String categoryName;

  const PrayerCategoryScreen({
    super.key,
    required this.categoryId,
    required this.categoryName,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final prayers = getPrayersByCategory(categoryId);
    final isUrdu = Localizations.localeOf(context).languageCode == 'ur';

    return Scaffold(
      backgroundColor: HubColors.background(isDark),
      appBar: HubAppBar(
        title: categoryName,
        showBackButton: true,
        actions: [
          IconButton(
            onPressed: () => _showPrayersListSheet(context, prayers, isDark, isUrdu),
            icon: Icon(
              Icons.format_list_bulleted_rounded,
              color: HubColors.textPrimary(isDark),
            ),
            tooltip: 'View List',
          ),
          const SizedBox(width: HubSpacing.xs),
        ],
      ),
      body: ListView.separated(
        physics: kHubScrollPhysics,
        padding: const EdgeInsets.fromLTRB(
          HubSpacing.lg,
          HubSpacing.sm,
          HubSpacing.lg,
          HubSpacing.xxl,
        ),
        itemCount: prayers.length,
        separatorBuilder: (_, _) => const SizedBox(height: HubSpacing.sm),
        itemBuilder: (context, index) {
          final prayer = prayers[index];
          return _PrayerCard(
            prayer: prayer,
            index: index,
            isDark: isDark,
            isUrdu: isUrdu,
            onTap: () {
              di.appRouter.pushNamed(
                AppRoutes.prayerDetail,
                arguments: {'prayer': prayer},
              );
            },
          );
        },
      ),
    );
  }

  void _showPrayersListSheet(
    BuildContext context,
    List<DailyPrayer> prayers,
    bool isDark,
    bool isUrdu,
  ) {
    HubBottomSheet.show<void>(
      context: context,
      title: 'Prayers in this Category (${prayers.length})',
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          HubSpacing.lg,
          HubSpacing.sm,
          HubSpacing.lg,
          HubSpacing.lg,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (var index = 0; index < prayers.length; index++) ...[
              if (index > 0) const SizedBox(height: HubSpacing.xs),
              HubCard(
                isElevated: true,
                padding: const EdgeInsets.symmetric(
                  horizontal: HubSpacing.sm,
                  vertical: HubSpacing.smCompact,
                ),
                onTap: () {
                  Navigator.pop(context);
                  di.appRouter.pushNamed(
                    AppRoutes.prayerDetail,
                    arguments: {'prayer': prayers[index]},
                  );
                },
                child: Row(
                  children: [
                    Container(
                      width: 28,
                      height: 28,
                      decoration: BoxDecoration(
                        color: HubColors.sagePrimary.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(HubSpacing.radiusSm),
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        (index + 1).toLocalizedNumber(context),
                        style: TextStyle(
                          fontFamily: 'Urbanist',
                          color: HubColors.accentText(isDark),
                          fontWeight: FontWeight.w700,
                          fontSize: 12,
                        ),
                      ),
                    ),
                    const SizedBox(width: HubSpacing.sm),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(
                            prayers[index].arabicText,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            textDirection: TextDirection.rtl,
                            style: TextStyle(
                              color: HubColors.textPrimary(isDark),
                              fontFamily: arabicFontFamily,
                              fontSize: 17,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            isUrdu
                                ? prayers[index].urduTranslation
                                : prayers[index].englishTranslation,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontFamily: isUrdu ? 'Noto Nastaliq Urdu' : 'Urbanist',
                              fontSize: 12,
                              color: HubColors.textSecondary(isDark),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _PrayerCard extends StatelessWidget {
  final DailyPrayer prayer;
  final int index;
  final bool isDark;
  final bool isUrdu;
  final VoidCallback onTap;

  const _PrayerCard({
    required this.prayer,
    required this.index,
    required this.isDark,
    required this.isUrdu,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return HubCard(
      onTap: onTap,
      padding: HubSpacing.cardPadding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: HubColors.sagePrimary.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(HubSpacing.radiusSm),
                ),
                alignment: Alignment.center,
                child: Text(
                  (index + 1).toLocalizedNumber(context),
                  style: TextStyle(
                    fontFamily: 'Urbanist',
                    color: HubColors.accentText(isDark),
                    fontWeight: FontWeight.w700,
                    fontSize: 13.5,
                  ),
                ),
              ),
              const SizedBox(width: HubSpacing.sm),
              if (prayer.recommendedCount != null && prayer.recommendedCount! > 1)
                HubBadge(
                  label: '${prayer.recommendedCount!.toLocalizedNumber(context)}x',
                  type: HubBadgeType.warning,
                ),
            ],
          ),
          const SizedBox(height: HubSpacing.sm),
          Text(
            prayer.arabicText,
            style: TextStyle(
              fontFamily: arabicFontFamily,
              fontSize: 21,
              height: 1.65,
              color: HubColors.textPrimary(isDark),
            ),
            textAlign: TextAlign.right,
            textDirection: TextDirection.rtl,
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: HubSpacing.sm),
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: HubSpacing.smCompact,
              vertical: HubSpacing.xs,
            ),
            decoration: BoxDecoration(
              color: HubColors.surfaceElevated(isDark),
              borderRadius: BorderRadius.circular(HubSpacing.radiusSm),
            ),
            child: Text(
              isUrdu ? prayer.urduTranslation : prayer.englishTranslation,
              style: TextStyle(
                fontFamily: isUrdu ? 'Noto Nastaliq Urdu' : 'Urbanist',
                fontSize: 13,
                color: HubColors.textSecondary(isDark),
                height: 1.4,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}
