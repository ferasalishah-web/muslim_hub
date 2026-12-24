import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:muslim_hub/core/components/hub_section_header.dart';
import 'package:muslim_hub/core/components/hub_touch_feedback.dart';
import 'package:muslim_hub/core/theme/app_colors.dart';
import 'package:muslim_hub/core/theme/hub_physics.dart';
import 'package:muslim_hub/core/typography/localized_font.dart';
import 'package:muslim_hub/core/typography/runtime_clock_font_loader.dart';

class DailySurahShortcut {
  const DailySurahShortcut({
    required this.surahNumber,
    required this.titleEn,
    required this.titleUr,
    required this.tagEn,
    required this.tagUr,
  });

  final int surahNumber;
  final String titleEn;
  final String titleUr;
  final String tagEn;
  final String tagUr;
}

/// Reusable horizontal quick-access strip for the most-recited daily Surahs
/// (Yaseen, Al-Mulk / Tabarakallazi, Al-Kahf, Ar-Rahman, Al-Waqi'ah, etc.).
/// Shared across Quran Reader and Hafizi (16-Line IndoPak) Quran.
class QuranDailySurahsStrip extends StatelessWidget {
  const QuranDailySurahsStrip({
    super.key,
    required this.onSelectSurah,
    this.padding = const EdgeInsets.symmetric(horizontal: 16),
  });

  final ValueChanged<int> onSelectSurah;
  final EdgeInsetsGeometry padding;

  static const List<DailySurahShortcut> shortcuts = [
    DailySurahShortcut(
      surahNumber: 36,
      titleEn: 'Yaseen',
      titleUr: 'سورۃ یٰسین',
      tagEn: 'Heart of Quran',
      tagUr: 'قرآن کا دل',
    ),
    DailySurahShortcut(
      surahNumber: 67,
      titleEn: 'Al-Mulk',
      titleUr: 'سورۃ الملک',
      tagEn: 'Nightly Protection',
      tagUr: 'رات کی حفاظت',
    ),
    DailySurahShortcut(
      surahNumber: 18,
      titleEn: 'Al-Kahf',
      titleUr: 'سورۃ الکہف',
      tagEn: 'Friday Light',
      tagUr: 'جمعہ کا نور',
    ),
    DailySurahShortcut(
      surahNumber: 55,
      titleEn: 'Ar-Rahman',
      titleUr: 'سورۃ الرحمٰن',
      tagEn: 'Mercy & Beauty',
      tagUr: 'رحمت و جمال',
    ),
    DailySurahShortcut(
      surahNumber: 56,
      titleEn: 'Al-Waqi\'ah',
      titleUr: 'سورۃ الواقعہ',
      tagEn: 'Provision',
      tagUr: 'وسعتِ رزق',
    ),
    DailySurahShortcut(
      surahNumber: 73,
      titleEn: 'Al-Muzzammil',
      titleUr: 'سورۃ المزمل',
      tagEn: 'Night Prayer',
      tagUr: 'قیام اللیل',
    ),
    DailySurahShortcut(
      surahNumber: 48,
      titleEn: 'Al-Fath',
      titleUr: 'سورۃ الفتح',
      tagEn: 'Victory & Peace',
      tagUr: 'فتح و سکون',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isUrdu = isUrduLocale(context);
    final accent = HubColors.accentText(isDark);
    final gold = isDark ? HubColors.goldSoft : HubColors.goldAccent;
    final fontFamily = localizedFontFamily(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        HubSectionHeader(
          title: isUrdu ? 'مسنون سورتیں' : 'Daily Surahs',
          padding: padding,
        ),
        const SizedBox(height: 8),
        SizedBox(
          height: isUrdu ? 56 : 52,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            physics: kHubScrollPhysics,
            padding: padding,
            itemCount: shortcuts.length,
            separatorBuilder: (_, _) => const SizedBox(width: 8),
            itemBuilder: (context, index) {
              final item = shortcuts[index];
              return HubTouchFeedback(
                key: ValueKey('daily-surah-${item.surahNumber}'),
                onTap: () {
                  HapticFeedback.selectionClick();
                  onSelectSurah(item.surahNumber);
                },
                borderRadius: BorderRadius.circular(14),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 7,
                  ),
                  decoration: BoxDecoration(
                    color: HubColors.surface(isDark),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: HubColors.borderSubtle(isDark),
                      width: 0.9,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 28,
                        height: 28,
                        decoration: BoxDecoration(
                          color: gold.withValues(alpha: isDark ? 0.14 : 0.10),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          '${item.surahNumber}',
                          style: TextStyle(
                            fontFamily: RuntimeClockFontLoader.family,
                            fontFamilyFallback: const ['Urbanist'],
                            fontSize: 12,
                            fontWeight: FontWeight.w800,
                            color: gold,
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            isUrdu ? item.titleUr : item.titleEn,
                            maxLines: 1,
                            style: TextStyle(
                              fontFamily: fontFamily,
                              fontSize: 12.5,
                              fontWeight: FontWeight.w700,
                              height: isUrdu ? 1.3 : 1.15,
                              color: HubColors.textPrimary(isDark),
                            ),
                          ),
                          Text(
                            isUrdu ? item.tagUr : item.tagEn,
                            maxLines: 1,
                            style: TextStyle(
                              fontFamily: fontFamily,
                              fontSize: 10.5,
                              fontWeight: FontWeight.w500,
                              height: isUrdu ? 1.25 : 1.15,
                              color: accent.withValues(alpha: 0.85),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

