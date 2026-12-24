import 'package:flutter/material.dart';
import 'package:muslim_hub/core/components/hub_bottom_sheet.dart';
import 'package:muslim_hub/core/components/hub_card.dart';
import 'package:muslim_hub/core/components/hub_dialog.dart';
import 'package:muslim_hub/core/components/hub_icon_badge.dart';
import 'package:muslim_hub/core/theme/app_colors.dart';
import 'package:muslim_hub/core/typography/localized_font.dart';
import 'package:muslim_hub/features/amal_tracker/presentation/widgets/insights/amal_sunnah_guide_dialog.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';

class AmalStreakBanner extends StatelessWidget {
  final int streakDays;
  final int bestStreak;

  const AmalStreakBanner({
    super.key,
    required this.streakDays,
    required this.bestStreak,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isUrdu = Localizations.localeOf(context).languageCode == 'ur';
    final gold = isDark ? const Color(0xFFE7CE8E) : const Color(0xFF9A762A);

    return HubCard(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
      child: Row(
        children: [
          const HubIconBadge(
            icon: PhosphorIcons.flame,
            size: 40,
            iconSize: 20,
            borderRadius: 12,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      isUrdu
                          ? '$streakDays دن کا تسلسل'
                          : '$streakDays ${streakDays == 1 ? 'Day' : 'Days'} Streak',
                      style: TextStyle(
                        fontFamily: localizedFontFamily(context),
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        height: isUrdu ? 1.5 : 1.25,
                        color: HubColors.textPrimary(isDark),
                      ),
                    ),
                    if (bestStreak > streakDays) ...[
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 7,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: isDark
                              ? const Color(0xFF221F1A)
                              : const Color(0xFFF3EDE2),
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          '${isUrdu ? 'بہترین' : 'Best'}: $bestStreak',
                          style: TextStyle(
                            fontFamily: localizedFontFamily(context),
                            fontSize: 10.5,
                            fontWeight: FontWeight.w600,
                            color: gold,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  isUrdu
                      ? 'اللہ کو وہ عمل سب سے پسند ہے جو ہمیشگی سے کیا جائے'
                      : 'The deeds most loved by Allah are those done regularly.',
                  style: TextStyle(
                    fontFamily: localizedFontFamily(context),
                    fontSize: 11.5,
                    height: isUrdu ? 1.55 : 1.35,
                    color: HubColors.textSecondary(isDark),
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            tooltip: isUrdu ? 'سنت رہنمائی' : 'Sunnah Guide',
            onPressed: () {
              HubDialog.show<void>(
                context: context,
                title: isUrdu
                    ? 'احادیثِ مبارکہ و سنت رہنمائی'
                    : 'Authentic Sunnah Guide',
                content: const AmalSunnahGuideContent(),
                actions: [
                  HubSheetPrimaryButton(
                    label: isUrdu ? 'سمجھ آ گئی' : 'Got It',
                    onTap: () => Navigator.of(context).pop(),
                  ),
                ],
              );
            },
            icon: Icon(
              Icons.info_outline_rounded,
              size: 19,
              color: gold,
            ),
          ),
        ],
      ),
    );
  }
}
