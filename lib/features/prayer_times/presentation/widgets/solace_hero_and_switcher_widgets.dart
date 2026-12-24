import 'package:adhan/adhan.dart';
import 'package:flutter/material.dart';
import 'package:muslim_hub/core/design_system/hub_design_system.dart';
import 'package:muslim_hub/core/typography/localized_font.dart';
import 'package:muslim_hub/core/typography/runtime_clock_font_loader.dart';
import 'package:muslim_hub/features/prayer_times/application/prayer_solace_logic.dart';
import 'package:muslim_hub/features/prayer_times/application/prayer_times_settings.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';

/// Compact 5-Prayer switcher built on Muslim Hub's Warm Paper & Warm Parchment
/// design language with online-cached `Outfit` tabular numerals.
class SolacePrayerSwitcher extends StatelessWidget {
  const SolacePrayerSwitcher({
    super.key,
    required this.currentPrayer,
    required this.prayerTimes,
    required this.timeFormat,
    required this.isDark,
    required this.isUrdu,
    required this.onSelectPrayer,
  });

  final Prayer currentPrayer;
  final PrayerTimes? prayerTimes;
  final TimeFormatOption timeFormat;
  final bool isDark;
  final bool isUrdu;
  final ValueChanged<Prayer> onSelectPrayer;

  DateTime? _getPrayerStartTime(PrayerTimes? times, Prayer prayer) {
    if (times == null) return null;
    return switch (prayer) {
      Prayer.fajr => times.fajr,
      Prayer.sunrise => times.sunrise,
      Prayer.dhuhr => times.dhuhr,
      Prayer.asr => times.asr,
      Prayer.maghrib => times.maghrib,
      Prayer.isha => times.isha,
      _ => null,
    };
  }

  @override
  Widget build(BuildContext context) {
    const list = [
      Prayer.fajr,
      Prayer.dhuhr,
      Prayer.asr,
      Prayer.maghrib,
      Prayer.isha,
    ];
    final selectedBg =
        isDark ? const Color(0xFF221F1A) : const Color(0xFFF5EFE4);
    final selectedBorder =
        HubColors.goldAccent.withValues(alpha: isDark ? 0.42 : 0.38);
    final goldTint = HubDesignTokens.iconForeground(isDark);

    return Container(
      decoration: HubDesignTokens.cardDecoration(isDark, radius: 18),
      padding: const EdgeInsets.all(6),
      child: ValueListenableBuilder<bool>(
        valueListenable: RuntimeClockFontLoader.isLoaded,
        builder: (context, outfitReady, _) {
          final timeFamily = isUrdu
              ? urduFontFamily
              : (outfitReady ? RuntimeClockFontLoader.family : 'Urbanist');
          return Row(
            children: list.map((p) {
              final isSelected = p == currentPrayer;
              final time = _getPrayerStartTime(prayerTimes, p);
              final compactTime = time != null
                  ? timeFormat
                      .formatTimeWithContext(context, time)
                      .replaceAll(RegExp(r'\s*(AM|PM|am|pm)'), '')
                  : null;

              return Expanded(
                child: InkWell(
                  onTap: () => onSelectPrayer(p),
                  borderRadius: BorderRadius.circular(13),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    curve: Curves.easeOutCubic,
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    decoration: BoxDecoration(
                      color: isSelected ? selectedBg : Colors.transparent,
                      borderRadius: BorderRadius.circular(13),
                      border: Border.all(
                        color: isSelected ? selectedBorder : Colors.transparent,
                        width: 0.9,
                      ),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        PhosphorIcon(
                          PrayerSolaceLogic.getPrayerIcon(p),
                          size: 16,
                          color: isSelected
                              ? goldTint
                              : HubColors.textMuted(isDark),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          PrayerSolaceLogic.getShortPrayerName(p, isUrdu),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontFamily: localizedFontFamily(context),
                            fontSize: 11.5,
                            height: isUrdu ? 1.35 : 1.2,
                            fontWeight:
                                isSelected ? FontWeight.w700 : FontWeight.w500,
                            color: isSelected
                                ? HubColors.textPrimary(isDark)
                                : HubColors.textSecondary(isDark),
                          ),
                        ),
                        if (compactTime != null) ...[
                          const SizedBox(height: 2),
                          Text(
                            compactTime,
                            maxLines: 1,
                            style: TextStyle(
                              fontFamily: timeFamily,
                              fontSize: 10.5,
                              fontWeight: isSelected
                                  ? FontWeight.w700
                                  : FontWeight.w500,
                              fontVariations: (!isUrdu && outfitReady)
                                  ? [FontVariation('wght', isSelected ? 700 : 500)]
                                  : null,
                              color: isSelected
                                  ? goldTint
                                  : HubColors.textMuted(isDark),
                              fontFeatures: const [
                                FontFeature.tabularFigures(),
                              ],
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              );
            }).toList(),
          );
        },
      ),
    );
  }
}
