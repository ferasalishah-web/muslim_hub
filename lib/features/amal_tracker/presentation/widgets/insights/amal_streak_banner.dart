import 'package:flutter/material.dart';
import 'package:muslim_hub/core/components/hub_card.dart';
import 'package:muslim_hub/core/components/hub_dialog.dart';
import 'package:muslim_hub/core/theme/app_colors.dart';
import 'package:muslim_hub/core/typography/localized_font.dart';
import 'package:muslim_hub/features/amal_tracker/presentation/widgets/insights/amal_sunnah_guide_dialog.dart';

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

    return HubCard(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: HubColors.goldAccent.withValues(alpha: 0.15),
              shape: BoxShape.circle,
            ),
            child: const Text('🔥', style: TextStyle(fontSize: 22)),
          ),
          const SizedBox(width: 14),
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
                        fontFamily: isUrdu ? urduFontFamily : 'Urbanist',
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        height: isUrdu ? 1.5 : 1.25,
                        color: HubColors.textPrimary(isDark),
                      ),
                    ),
                    const SizedBox(width: 8),
                    if (bestStreak > streakDays)
                      Text(
                        '(${isUrdu ? 'بہترین' : 'Best'}: $bestStreak)',
                        style: TextStyle(
                          fontFamily: isUrdu ? urduFontFamily : 'Urbanist',
                          fontSize: 11,
                          color: HubColors.textMuted(isDark),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  isUrdu
                      ? 'اللہ کو وہ عمل سب سے پسند ہے جو ہمیشگی سے کیا جائے'
                      : 'The deeds most loved by Allah are those done regularly.',
                  style: TextStyle(
                    fontFamily: isUrdu ? urduFontFamily : 'Urbanist',
                    fontSize: 11,
                    height: isUrdu ? 1.6 : 1.35,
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
                icon: const Icon(
                  Icons.auto_stories_rounded,
                  size: 22,
                  color: HubColors.sagePrimary,
                ),
                content: const AmalSunnahGuideContent(),
                actions: [
                  FilledButton(
                    style: FilledButton.styleFrom(
                      backgroundColor: HubColors.sagePrimary,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    onPressed: () => Navigator.of(context).pop(),
                    child: Text(
                      isUrdu ? 'سمجھ آ گئی' : 'Got it',
                      style: TextStyle(
                        fontFamily: isUrdu ? urduFontFamily : 'Urbanist',
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              );
            },
            icon: Icon(
              Icons.info_outline_rounded,
              size: 20,
              color: HubColors.accentText(isDark),
            ),
          ),
        ],
      ),
    );
  }
}
