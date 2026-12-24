import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:muslim_hub/core/design_system/hub_design_system.dart';
import 'package:muslim_hub/core/typography/localized_font.dart';
import 'package:muslim_hub/features/zakat/domain/zakat_calculator_model.dart';

/// Clean Dribbble/Wise-inspired ledger card for Zakat inputs.
///
/// Uses borderless inline numeric rows instead of clunky M3 outlined boxes so
/// the screen feels like a calm, flagship financial instrument.
class ZakatLedgerGroup extends StatelessWidget {
  const ZakatLedgerGroup({
    super.key,
    required this.title,
    required this.children,
    this.trailing,
  });

  final String title;
  final List<Widget> children;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(4, 0, 4, 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                title,
                style: TextStyle(
                  fontFamily: localizedFontFamily(context),
                  fontSize: 13.5,
                  fontWeight: FontWeight.w700,
                  color: HubColors.textSecondary(isDark),
                ),
              ),
              ?trailing,
            ],
          ),
        ),
        HubCard(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: children,
          ),
        ),
      ],
    );
  }
}

/// Minimal inline financial input row: icon badge + label on the leading side,
/// crisp right-aligned tabular numeric input with subtle prefix on the trailing side.
class ZakatLedgerRow extends StatelessWidget {
  const ZakatLedgerRow({
    super.key,
    required this.icon,
    required this.label,
    required this.controller,
    required this.prefix,
    required this.onChanged,
    this.hint,
  });

  final IconData icon;
  final String label;
  final String? hint;
  final TextEditingController controller;
  final String prefix;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isUrdu = isUrduLocale(context);
    final gold = isDark ? const Color(0xFFE7CE8E) : const Color(0xFF9A762A);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      child: Row(
        children: [
          HubIconBadge(
            icon: icon,
            size: 34,
            iconSize: 17,
            borderRadius: 10,
          ),
          const SizedBox(width: 12),
          Expanded(
            flex: 6,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontFamily: localizedFontFamily(context),
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: HubColors.textPrimary(isDark),
                    height: isUrdu ? 1.45 : 1.2,
                  ),
                ),
                if (hint != null)
                  Text(
                    hint!,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontFamily: localizedFontFamily(context),
                      fontSize: 11,
                      color: HubColors.textMuted(isDark),
                      height: isUrdu ? 1.4 : 1.2,
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            flex: 5,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              decoration: BoxDecoration(
                color: isDark
                    ? const Color(0xFF1F1D19)
                    : const Color(0xFFF7F4EE),
                borderRadius: BorderRadius.circular(11),
              ),
              child: Directionality(
                textDirection: TextDirection.ltr,
                child: Row(
                  children: [
                    Text(
                      prefix,
                      style: TextStyle(
                        fontFamily: 'Urbanist',
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: gold,
                      ),
                    ),
                    const SizedBox(width: 4),
                    Expanded(
                      child: TextField(
                        controller: controller,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        textAlign: TextAlign.right,
                        inputFormatters: [
                          FilteringTextInputFormatter.allow(
                            RegExp(r'[0-9.,]'),
                          ),
                        ],
                        onChanged: onChanged,
                        style: TextStyle(
                          fontFamily: 'Urbanist',
                          fontSize: 14.5,
                          fontWeight: FontWeight.w700,
                          color: HubColors.textPrimary(isDark),
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                        decoration: InputDecoration(
                          isDense: true,
                          contentPadding: EdgeInsets.zero,
                          border: InputBorder.none,
                          hintText: '0',
                          hintStyle: TextStyle(
                            fontFamily: 'Urbanist',
                            color: HubColors.textMuted(isDark).withValues(
                              alpha: 0.45,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Compact Tola / Gram segmented pill for the Gold & Silver section header.
class ZakatWeightUnitToggle extends StatelessWidget {
  const ZakatWeightUnitToggle({
    super.key,
    required this.unit,
    required this.onChanged,
  });

  final MetalWeightUnit unit;
  final ValueChanged<MetalWeightUnit> onChanged;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isUrdu = isUrduLocale(context);
    final activeBg = HubDesignTokens.primaryButtonBg(isDark);
    final activeFg = HubDesignTokens.primaryButtonFg(isDark);

    Widget chip(MetalWeightUnit target, String label) {
      final selected = unit == target;
      return GestureDetector(
        onTap: () => onChanged(target),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(
            color: selected ? activeBg : Colors.transparent,
            borderRadius: BorderRadius.circular(999),
          ),
          child: Text(
            label,
            style: TextStyle(
              fontFamily: localizedFontFamily(context),
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: selected ? activeFg : HubColors.textSecondary(isDark),
            ),
          ),
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(2.5),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF221F1A) : const Color(0xFFF3EDE2),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          chip(MetalWeightUnit.tola, isUrdu ? 'تولہ' : 'Tola'),
          chip(MetalWeightUnit.gram, isUrdu ? 'گرام' : 'Gram'),
        ],
      ),
    );
  }
}
