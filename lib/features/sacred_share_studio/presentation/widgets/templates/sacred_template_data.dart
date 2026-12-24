import 'package:auto_size_text/auto_size_text.dart';
import 'package:flutter/material.dart';
import 'package:muslim_hub/core/typography/app_typography.dart';
import 'package:muslim_hub/core/typography/localized_font.dart';

/// Immutable normalized content passed into every Sacred Share Studio template.
class SacredTemplateData {
  const SacredTemplateData({
    required this.arabicText,
    required this.translationText,
    required this.referenceLabel,
    required this.watermarkLabel,
    required this.hasArabic,
    required this.hasTranslation,
    required this.translationIsRtl,
    required this.isLoading,
    required this.urduMode,
  });

  final String arabicText;
  final String translationText;
  final String referenceLabel;
  final String watermarkLabel;
  final bool hasArabic;
  final bool hasTranslation;
  final bool translationIsRtl;
  final bool isLoading;
  final bool urduMode;
}

/// Shared non-overlapping typography body rendered strictly inside each
/// template's safe content zone.
class SacredTemplateBody extends StatelessWidget {
  const SacredTemplateBody({
    super.key,
    required this.data,
    required this.arabicColor,
    required this.translationColor,
    required this.loadingColor,
    this.arabicAlign = TextAlign.center,
    this.translationAlign = TextAlign.center,
    this.dividerColor,
  });

  final SacredTemplateData data;
  final Color arabicColor;
  final Color translationColor;
  final Color loadingColor;
  final TextAlign arabicAlign;
  final TextAlign translationAlign;
  final Color? dividerColor;

  @override
  Widget build(BuildContext context) {
    if (data.isLoading) {
      return Center(
        child: SacredShareLoadingIndicator(color: loadingColor),
      );
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final arabicMaxSize = (constraints.maxHeight * 0.16).clamp(22.0, 42.0);
        final translationMaxSize = (constraints.maxHeight * 0.072).clamp(
          12.0,
          19.0,
        );

        final arabicLoad = data.arabicText.runes.length * 1.25;
        final translationLoad = data.translationText.runes.length;
        final combinedLoad = (arabicLoad + translationLoad).clamp(1.0, 1e9);
        final arabicFlex = data.hasArabic && data.hasTranslation
            ? ((arabicLoad / combinedLoad) * 10).round().clamp(3, 7)
            : 1;
        final translationFlex =
            data.hasArabic && data.hasTranslation ? 10 - arabicFlex : 1;

        return Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (data.hasArabic)
              Flexible(
                flex: arabicFlex,
                fit: FlexFit.loose,
                child: MediaQuery.withNoTextScaling(
                  child: Directionality(
                    textDirection: TextDirection.rtl,
                    child: AutoSizeText(
                      data.arabicText,
                      key: const ValueKey('ayah_picture_arabic'),
                      textAlign: arabicAlign,
                      maxLines: 50,
                      minFontSize: 2,
                      stepGranularity: 0.5,
                      style: TextStyle(
                        color: arabicColor,
                        fontFamily: arabicFontFamily,
                        fontFamilyFallback: HubTypography.arabicFontFallback,
                        fontSize: arabicMaxSize,
                        height: 1.58,
                      ),
                    ),
                  ),
                ),
              ),
            if (data.hasArabic && data.hasTranslation)
              const SizedBox(height: 8),
            if (data.hasTranslation)
              Flexible(
                flex: translationFlex,
                fit: FlexFit.loose,
                child: MediaQuery.withNoTextScaling(
                  child: Directionality(
                    textDirection: data.translationIsRtl
                        ? TextDirection.rtl
                        : TextDirection.ltr,
                    child: AutoSizeText(
                      data.translationText,
                      key: const ValueKey('ayah_picture_translation'),
                      textAlign: translationAlign,
                      maxLines: 50,
                      minFontSize: 2,
                      stepGranularity: 0.5,
                      style: TextStyle(
                        color: translationColor,
                        fontFamily: data.translationIsRtl
                            ? urduFontFamily
                            : 'Urbanist',
                        fontSize: translationMaxSize,
                        fontWeight: FontWeight.w500,
                        height: data.translationIsRtl ? 1.65 : 1.42,
                      ),
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}

/// Shared clean reference pill for template header safe zones.
class SacredReferenceBadge extends StatelessWidget {
  const SacredReferenceBadge({
    super.key,
    required this.label,
    required this.textColor,
    required this.backgroundColor,
    required this.borderColor,
    required this.urduMode,
  });

  final String label;
  final Color textColor;
  final Color backgroundColor;
  final Color borderColor;
  final bool urduMode;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 4),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: borderColor, width: 0.75),
      ),
      child: Text(
        label,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          color: textColor,
          fontFamily: urduMode ? urduFontFamily : 'Urbanist',
          fontSize: 10.5,
          fontWeight: FontWeight.w700,
          letterSpacing: urduMode ? 0 : 0.4,
          height: urduMode ? 1.45 : 1.2,
        ),
      ),
    );
  }
}

/// Shared subtle brand colophon seated cleanly inside the footer safe zone.
class SacredFooterColophon extends StatelessWidget {
  const SacredFooterColophon({
    super.key,
    required this.label,
    required this.color,
    this.alignment = MainAxisAlignment.center,
  });

  final String label;
  final Color color;
  final MainAxisAlignment alignment;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: alignment,
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 4,
          height: 4,
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.65),
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: 6),
        Text(
          label,
          style: TextStyle(
            color: color.withValues(alpha: 0.85),
            fontFamily: 'Urbanist',
            fontSize: 10,
            fontWeight: FontWeight.w700,
            letterSpacing: 1.1,
          ),
        ),
        const SizedBox(width: 6),
        Container(
          width: 4,
          height: 4,
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.65),
            shape: BoxShape.circle,
          ),
        ),
      ],
    );
  }
}

/// Clean circular progress indicator used while translation text loads.
class SacredShareLoadingIndicator extends StatelessWidget {
  const SacredShareLoadingIndicator({
    super.key,
    required this.color,
  });

  final Color color;

  @override
  Widget build(BuildContext context) {
    return SizedBox.square(
      dimension: 24,
      child: CircularProgressIndicator(
        key: const ValueKey('ayah_picture_loading_indicator'),
        strokeWidth: 2,
        strokeCap: StrokeCap.round,
        color: color,
      ),
    );
  }
}

