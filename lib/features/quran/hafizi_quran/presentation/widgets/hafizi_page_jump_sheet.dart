import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:muslim_hub/core/design_system/hub_design_system.dart';
import 'package:muslim_hub/core/extensions/number_localization.dart';
import 'package:muslim_hub/core/typography/localized_font.dart';
import 'package:muslim_hub/core/typography/runtime_clock_font_loader.dart';
import 'package:muslim_hub/features/quran/hafizi_quran/data/hafizi_quran_data.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';

/// Unified [HubBottomSheet] for scrubbing to any Mushaf page with live Surah &
/// Juz preview, fine `-1/+1` steppers, and direct access to the Surah/Juz Index.
abstract final class HafiziPageJumpSheet {
  static Future<void> show({
    required BuildContext context,
    required int currentPage,
    required int maxPages,
    required HafiziQuranData? quran,
    required String Function(int page) surahNameForPage,
    required ValueChanged<int> onJumpToPage,
    required VoidCallback onOpenIndex,
  }) async {
    final isUrdu = Localizations.localeOf(context).languageCode == 'ur';
    final maxPrinted = maxPages + 1;
    var tempPrinted = (currentPage + 1).clamp(2, maxPrinted).toDouble();

    await HubBottomSheet.show<void>(
      context: context,
      title: isUrdu ? 'صفحہ منتخب کریں' : 'Jump to Page',
      subtitle: isUrdu
          ? 'صفحہ نمبر، سورۃ یا پارہ سے فوری جائیں'
          : 'Scrub to any page or browse Surahs & Juz',
      child: StatefulBuilder(
        builder: (ctx, setSheetState) {
          final isDark = Theme.of(ctx).brightness == Brightness.dark;
          final gold = HubColors.goldIcon(isDark);
          final roundedPrinted = tempPrinted.round().clamp(2, maxPrinted);
          final internalPage = (roundedPrinted - 1).clamp(1, maxPages);
          final liveSurah = surahNameForPage(internalPage);
          final liveJuz = quran?.juzForPage(internalPage) ?? 1;

          void step(int delta) {
            HapticFeedback.selectionClick();
            setSheetState(() {
              tempPrinted = (roundedPrinted + delta)
                  .clamp(2, maxPrinted)
                  .toDouble();
            });
          }

          return Padding(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 22),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Live Warm Parchment Preview Card
                HubEditorialCard(
                  tone: HubEditorialTone.parchment,
                  borderRadius: 18,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 14,
                  ),
                  child: Row(
                    children: [
                      _StepperButton(
                        icon: isUrdu
                            ? PhosphorIcons.plusBold
                            : PhosphorIcons.minusBold,
                        isDark: isDark,
                        onTap: () => step(isUrdu ? 1 : -1),
                      ),
                      Expanded(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              crossAxisAlignment: CrossAxisAlignment.baseline,
                              textBaseline: TextBaseline.alphabetic,
                              children: [
                                Text(
                                  roundedPrinted.toLocalizedNumber(ctx),
                                  style: TextStyle(
                                    fontFamily: RuntimeClockFontLoader.family,
                                    fontFamilyFallback: const ['Urbanist'],
                                    fontSize: 28,
                                    fontWeight: FontWeight.w800,
                                    color: HubColors.textPrimary(isDark),
                                    fontFeatures: const [
                                      FontFeature.tabularFigures(),
                                    ],
                                  ),
                                ),
                                Text(
                                  ' / ${maxPrinted.toLocalizedNumber(ctx)}',
                                  style: TextStyle(
                                    fontFamily: RuntimeClockFontLoader.family,
                                    fontFamilyFallback: const ['Urbanist'],
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                    color: HubColors.textMuted(isDark),
                                    fontFeatures: const [
                                      FontFeature.tabularFigures(),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Text(
                              isUrdu
                                  ? '$liveSurah · پارہ ${liveJuz.toLocalizedNumber(ctx)}'
                                  : '$liveSurah · Juz $liveJuz',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontFamily: localizedFontFamily(ctx),
                                fontSize: 12.5,
                                fontWeight: FontWeight.w700,
                                color: gold,
                              ),
                            ),
                          ],
                        ),
                      ),
                      _StepperButton(
                        icon: isUrdu
                            ? PhosphorIcons.minusBold
                            : PhosphorIcons.plusBold,
                        isDark: isDark,
                        onTap: () => step(isUrdu ? -1 : 1),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 12),

                // Illuminated Antique Gold Scrubber
                SliderTheme(
                  data: SliderTheme.of(ctx).copyWith(
                    trackHeight: 4,
                    thumbShape: const RoundSliderThumbShape(
                      enabledThumbRadius: 8,
                    ),
                  ),
                  child: Slider(
                    value: tempPrinted.clamp(2, maxPrinted.toDouble()),
                    min: 2,
                    max: maxPrinted.toDouble(),
                    activeColor: gold,
                    inactiveColor: HubColors.borderSubtle(isDark),
                    onChanged: (v) => setSheetState(() => tempPrinted = v),
                  ),
                ),

                const SizedBox(height: 12),

                // Adaptive Primary + Secondary Actions
                HubSheetPrimaryButton(
                  label: isUrdu
                      ? 'صفحہ ${roundedPrinted.toLocalizedNumber(ctx)} کھولیں'
                      : 'Go to Page $roundedPrinted',
                  icon: PhosphorIcons.arrowRightBold,
                  onTap: () {
                    Navigator.of(ctx).pop();
                    onJumpToPage(internalPage);
                  },
                ),
                const SizedBox(height: 10),
                HubSheetSecondaryButton(
                  label: isUrdu
                      ? 'تمام ۱۱۴ سورتیں اور ۳۰ پارے دیکھیں'
                      : 'Open Surah & Juz Index',
                  icon: PhosphorIcons.listBullets,
                  onTap: () {
                    Navigator.of(ctx).pop();
                    onOpenIndex();
                  },
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _StepperButton extends StatelessWidget {
  const _StepperButton({
    required this.icon,
    required this.isDark,
    required this.onTap,
  });

  final IconData icon;
  final bool isDark;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return HubTouchFeedback(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        width: 38,
        height: 38,
        decoration: BoxDecoration(
          color: HubColors.surface(isDark),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: HubDesignTokens.parchmentBorder(isDark),
            width: 0.9,
          ),
        ),
        alignment: Alignment.center,
        child: Icon(
          icon,
          size: 16,
          color: HubColors.textPrimary(isDark),
        ),
      ),
    );
  }
}
