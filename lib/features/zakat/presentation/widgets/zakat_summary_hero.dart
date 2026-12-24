import 'package:flutter/material.dart';
import 'package:muslim_hub/core/design_system/hub_design_system.dart';
import 'package:muslim_hub/core/typography/localized_font.dart';
import 'package:muslim_hub/core/typography/runtime_clock_font_loader.dart';
import 'package:muslim_hub/features/zakat/domain/zakat_calculator_model.dart';

/// Editorial Warm Parchment Zakat Summary Hero.
///
/// Displays live 2.5% Zakat Payable in `Outfit` tabular numerals, a clean
/// Nisab eligibility pill, a delicate 3px antique gold progress hairline,
/// and balanced Net Wealth / Nisab Threshold stats.
class ZakatSummaryHero extends StatelessWidget {
  const ZakatSummaryHero({
    super.key,
    required this.result,
    this.liveRateDate,
  });

  final ZakatCalculationResult result;
  final String? liveRateDate;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isUrdu = isUrduLocale(context);
    final font = localizedFontFamily(context);
    final gold = isDark ? const Color(0xFFE7CE8E) : const Color(0xFF9A762A);

    return HubEditorialCard(
      tone: HubEditorialTone.parchment,
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                isUrdu ? 'واجب الادا زکوٰۃ (۲.۵٪)' : 'Zakat Payable (2.5%)',
                style: TextStyle(
                  fontFamily: font,
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                  color: gold,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: result.isEligible
                      ? gold.withValues(alpha: isDark ? 0.22 : 0.16)
                      : (isDark
                            ? Colors.white.withValues(alpha: 0.06)
                            : Colors.black.withValues(alpha: 0.045)),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  result.isEligible
                      ? (isUrdu ? 'نصاب سے زائد' : 'Above Nisab')
                      : (isUrdu ? 'نصاب سے کم' : 'Below Nisab'),
                  style: TextStyle(
                    fontFamily: font,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: result.isEligible
                        ? gold
                        : HubColors.textSecondary(isDark),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          ValueListenableBuilder<bool>(
            valueListenable: RuntimeClockFontLoader.isLoaded,
            builder: (context, outfitReady, _) {
              final numFamily =
                  outfitReady ? RuntimeClockFontLoader.family : 'Urbanist';
              return Directionality(
                textDirection: TextDirection.ltr,
                child: Text(
                  result.formatAmount(result.zakatPayable),
                  textAlign: isUrdu ? TextAlign.right : TextAlign.left,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontFamily: numFamily,
                    fontSize: 34,
                    fontWeight: FontWeight.w700,
                    fontVariations:
                        outfitReady ? const [FontVariation('wght', 700)] : null,
                    letterSpacing: -0.8,
                    color: HubColors.textPrimary(isDark),
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              );
            },
          ),
          const SizedBox(height: 14),
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: LinearProgressIndicator(
              value: result.nisabProgress,
              minHeight: 3.5,
              backgroundColor: isDark
                  ? Colors.white.withValues(alpha: 0.08)
                  : const Color(0xFFE3DAC9),
              valueColor: AlwaysStoppedAnimation<Color>(gold),
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: _MetaStat(
                  label: isUrdu ? 'خالص قابلِ زکوٰۃ مال' : 'Net Wealth',
                  value: result.formatAmount(result.netZakatableWealth),
                  isDark: isDark,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _MetaStat(
                  label: isUrdu ? 'مقدارِ نصاب' : 'Nisab Threshold',
                  value: result.formatAmount(result.nisabThreshold),
                  isDark: isDark,
                  alignEnd: true,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Container(
                width: 6,
                height: 6,
                decoration: BoxDecoration(
                  color: liveRateDate != null
                      ? gold
                      : HubColors.textMuted(isDark).withValues(alpha: 0.5),
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  liveRateDate != null
                      ? (isUrdu
                            ? 'لائیو مارکیٹ ریٹ · $liveRateDate (تبدیل کر سکتے ہیں)'
                            : 'Live market rate · $liveRateDate (editable)')
                      : (isUrdu
                            ? 'اندازاً ریٹ · اپنا مقامی ریٹ درج کر سکتے ہیں'
                            : 'Estimated rate · tap rates below to edit'),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontFamily: font,
                    fontSize: 10.5,
                    color: HubColors.textMuted(isDark),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _MetaStat extends StatelessWidget {
  const _MetaStat({
    required this.label,
    required this.value,
    required this.isDark,
    this.alignEnd = false,
  });

  final String label;
  final String value;
  final bool isDark;
  final bool alignEnd;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment:
          alignEnd ? CrossAxisAlignment.end : CrossAxisAlignment.start,
      children: [
        Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontFamily: localizedFontFamily(context),
            fontSize: 11,
            color: HubColors.textSecondary(isDark),
          ),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontFamily: 'Urbanist',
            fontSize: 13.5,
            fontWeight: FontWeight.w700,
            color: HubColors.textPrimary(isDark),
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
      ],
    );
  }
}

