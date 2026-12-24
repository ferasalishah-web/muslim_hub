import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:muslim_hub/core/design_system/hub_design_system.dart';
import 'package:muslim_hub/core/typography/localized_font.dart';
import 'package:muslim_hub/core/typography/runtime_clock_font_loader.dart';
import 'package:muslim_hub/core/utils/test_environment.dart';
import 'package:muslim_hub/features/quran/domain/quran_arabic_normalizer.dart';

/// Unified, flagship Resume Quran card reused across Home, Holy Quran Hub,
/// Hafizi Mushaf Index, and Quran Reader Home — built strictly on Muslim Hub's
/// Warm Parchment, Obsidian Ink & Illuminated Antique Gold design language.
class QuranResumeBannerCard extends StatelessWidget {
  const QuranResumeBannerCard({
    super.key,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.eyebrow,
    this.badgeLabel,
    this.arabicTitle,
    this.progress,
    this.ctaLabel,
  });

  /// Optional small gold eyebrow above [title] (e.g. "Hafizi Quran · Page 522").
  final String? eyebrow;

  /// Primary Surah or section title (e.g. "Al-Muddaththir").
  final String title;

  /// Supporting metadata line (e.g. "Juz 29 of 30 · 95%" or "7 Verses").
  final String subtitle;

  /// Optional short pill badge next to the eyebrow (e.g. "Sabaq").
  final String? badgeLabel;

  /// Optional Arabic Surah name rendered inside the framed right medallion.
  final String? arabicTitle;

  /// Optional reading progress in [0.0, 1.0]. When provided, renders a slim
  /// illuminated gold progress track.
  final double? progress;

  /// Optional custom CTA button text (defaults to "Continue" / "جاری رکھیں").
  final String? ctaLabel;

  final VoidCallback onTap;

  /// Strips the leading "سورة " prefix and normalizes Arabic Surah calligraphy
  /// for clean medallion display.
  static String normalizeMedallionArabic(String rawArabic) {
    final stripped = rawArabic.trim().replaceFirst(
      RegExp(
        r'^س[\u064B-\u065F\u0670]*و[\u064B-\u065F\u0670]*ر[\u064B-\u065F\u0670]*ة[\u064B-\u065F\u0670]*\s+',
      ),
      '',
    );
    if (stripped.isEmpty) return '';
    return QuranArabicNormalizer.normalizeForIndoPak(stripped);
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isUrdu = isUrduLocale(context);
    final fontFamily = localizedFontFamily(context);
    final goldIcon = HubDesignTokens.iconForeground(isDark);
    final recessColor = HubDesignTokens.parchmentRecess(isDark);
    final borderColor = HubDesignTokens.parchmentBorder(isDark);

    final normalizedArabic = arabicTitle != null && arabicTitle!.trim().isNotEmpty
        ? normalizeMedallionArabic(arabicTitle!)
        : '';
    final effectiveCta = ctaLabel ?? (isUrdu ? 'جاری رکھیں' : 'Continue');

    return HubEditorialCard(
      tone: HubEditorialTone.parchment,
      onTap: () {
        if (!isTestBinding) HapticFeedback.lightImpact();
        onTap();
      },
      padding: const EdgeInsets.fromLTRB(18, 16, 16, 16),
      trailing: normalizedArabic.isNotEmpty
          ? Container(
              width: 84,
              height: 80,
              padding: const EdgeInsets.symmetric(horizontal: 10),
              decoration: BoxDecoration(
                color: recessColor,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                  color: HubColors.goldBorder(isDark),
                  width: 1.0,
                ),
              ),
              child: Center(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    normalizedArabic,
                    textDirection: TextDirection.rtl,
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    style: TextStyle(
                      fontFamily: urduFontFamily,
                      fontSize: 26,
                      fontWeight: FontWeight.w600,
                      height: 1.4,
                      color: HubColors.textPrimary(isDark),
                    ),
                  ),
                ),
              ),
            )
          : null,
      art: normalizedArabic.isEmpty ? HubEditorialArt.mushaf : null,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (eyebrow != null && eyebrow!.isNotEmpty) ...[
            Row(
              children: [
                Flexible(
                  child: Text(
                    eyebrow!,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontFamily:
                          isUrdu ? fontFamily : RuntimeClockFontLoader.family,
                      fontFamilyFallback: const ['Urbanist'],
                      fontSize: 11.5,
                      fontWeight: FontWeight.w700,
                      color: goldIcon,
                      height: isUrdu ? 1.45 : 1.2,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ),
                if (badgeLabel != null && badgeLabel!.isNotEmpty) ...[
                  const SizedBox(width: 7),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 7,
                      vertical: 1.5,
                    ),
                    decoration: BoxDecoration(
                      color: HubColors.goldSurface(isDark),
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(
                        color: HubColors.goldBorder(isDark),
                        width: 0.7,
                      ),
                    ),
                    child: Text(
                      badgeLabel!,
                      style: TextStyle(
                        fontFamily: fontFamily,
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        height: isUrdu ? 1.3 : 1.15,
                        color: goldIcon,
                      ),
                    ),
                  ),
                ],
              ],
            ),
            const SizedBox(height: 5),
          ],
          Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontFamily: fontFamily,
              fontSize: 20,
              fontWeight: FontWeight.w800,
              color: HubColors.textPrimary(isDark),
              letterSpacing: isUrdu ? 0 : -0.35,
              height: isUrdu ? 1.4 : 1.15,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            subtitle,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontFamily: isUrdu ? fontFamily : RuntimeClockFontLoader.family,
              fontFamilyFallback: const ['Urbanist'],
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: HubColors.textSecondary(isDark),
              height: isUrdu ? 1.45 : 1.2,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
          if (progress != null) ...[
            const SizedBox(height: 12),
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: SizedBox(
                height: 4,
                child: LinearProgressIndicator(
                  value: progress!.clamp(0.01, 1.0),
                  backgroundColor: borderColor,
                  valueColor: AlwaysStoppedAnimation<Color>(goldIcon),
                ),
              ),
            ),
            const SizedBox(height: 11),
          ] else
            const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 7),
            decoration: BoxDecoration(
              color: HubDesignTokens.primaryButtonBg(isDark),
              borderRadius: BorderRadius.circular(999),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  effectiveCta,
                  style: TextStyle(
                    fontFamily: fontFamily,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: HubDesignTokens.primaryButtonFg(isDark),
                    height: isUrdu ? 1.35 : 1.15,
                  ),
                ),
                const SizedBox(width: 4),
                Icon(
                  HubIcons.chevron(context),
                  size: 13,
                  color: HubDesignTokens.primaryButtonFg(isDark)
                      .withValues(alpha: 0.85),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
