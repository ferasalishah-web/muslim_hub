import 'package:flutter/material.dart';
import 'package:muslim_hub/core/theme/app_colors.dart';
import 'package:muslim_hub/core/theme/hub_spacing.dart';
import 'package:muslim_hub/core/typography/app_typography.dart';

/// Calm, zero-dependency error fallback rendered in release builds via
/// [ErrorWidget.builder] so users never see Flutter's unstyled grey crash box.
class HubErrorFallback extends StatelessWidget {
  const HubErrorFallback({super.key});

  @override
  Widget build(BuildContext context) {
    final brightness =
        MediaQuery.maybePlatformBrightnessOf(context) ?? Brightness.dark;
    final isDark = brightness == Brightness.dark;
    final locale = Localizations.maybeLocaleOf(context);
    final isUrdu = locale?.languageCode == 'ur';
    final gold = HubColors.goldIcon(isDark);

    return Directionality(
      textDirection: isUrdu ? TextDirection.rtl : TextDirection.ltr,
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(HubSpacing.lg),
          child: Container(
            constraints: const BoxConstraints(maxWidth: 320),
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
            decoration: BoxDecoration(
              color: HubColors.surface(isDark),
              borderRadius: BorderRadius.circular(HubSpacing.radiusHero),
              border: Border.all(
                color: HubColors.goldBorder(isDark),
                width: 0.9,
              ),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    color: HubColors.goldSurface(isDark),
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: HubColors.goldBorder(isDark),
                      width: 0.85,
                    ),
                  ),
                  child: Icon(
                    Icons.refresh_rounded,
                    size: 20,
                    color: gold,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  isUrdu ? 'کچھ غلط ہو گیا' : 'Something went wrong',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontFamily: isUrdu
                        ? HubTypography.urduFontFamily
                        : HubTypography.englishFontFamily,
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: HubColors.textPrimary(isDark),
                    decoration: TextDecoration.none,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  isUrdu
                      ? 'براہِ کرم اس صفحے کو دوبارہ کھولیں'
                      : 'Please reopen this section to try again.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontFamily: isUrdu
                        ? HubTypography.urduFontFamily
                        : HubTypography.englishFontFamily,
                    fontSize: 12.5,
                    fontWeight: FontWeight.w400,
                    height: 1.4,
                    color: HubColors.textSecondary(isDark),
                    decoration: TextDecoration.none,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

