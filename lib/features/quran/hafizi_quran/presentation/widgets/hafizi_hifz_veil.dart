import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:muslim_hub/core/design_system/hub_design_system.dart';
import 'package:muslim_hub/core/typography/localized_font.dart';
import 'package:muslim_hub/features/quran/hafizi_quran/application/hafizi_page_theme.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';

/// Tactile Hifz Revision Silk Curtain for the 16-Line Mushaf.
///
/// Supports both smooth vertical dragging and 1-tap line-by-line stepping
/// (`-1 Line` / `+1 Line` / `Close`) so Huffaz can test memorization without
/// clumsy dragging.
class HafiziHifzVeil extends StatelessWidget {
  const HafiziHifzVeil({
    super.key,
    required this.colors,
    required this.topFraction,
    required this.isUrdu,
    required this.onFractionChanged,
    required this.onClose,
  });

  final HafiziPageColors colors;
  final double topFraction;
  final bool isUrdu;
  final ValueChanged<double> onFractionChanged;
  final VoidCallback onClose;

  static const double _lineStep = 1.0 / 16.0;

  @override
  Widget build(BuildContext context) {
    final isDarkBg = colors.background.computeLuminance() < 0.5;
    final gold = isDarkBg ? const Color(0xFFE7CE8E) : const Color(0xFF9A762A);
    final veilBg = isDarkBg
        ? const Color(0xF5151412)
        : const Color(0xF5F5EFE4);

    return Positioned.fill(
      child: SafeArea(
        child: LayoutBuilder(
          builder: (ctx, box) {
            final topY = (box.maxHeight * topFraction).clamp(
              44.0,
              box.maxHeight - 86.0,
            );
            return Stack(
              children: [
                Positioned(
                  top: topY,
                  left: 0,
                  right: 0,
                  bottom: 0,
                  child: GestureDetector(
                    onVerticalDragUpdate: (d) {
                      final next = ((topY + d.delta.dy) / box.maxHeight).clamp(
                        0.08,
                        0.86,
                      );
                      onFractionChanged(next);
                    },
                    child: Container(
                      decoration: BoxDecoration(
                        color: veilBg,
                        border: Border(
                          top: BorderSide(color: gold, width: 2.0),
                        ),
                      ),
                      child: Column(
                        children: [
                          Container(
                            margin: const EdgeInsets.only(top: 8),
                            width: 42,
                            height: 4,
                            decoration: BoxDecoration(
                              color: gold.withValues(alpha: 0.72),
                              borderRadius: BorderRadius.circular(999),
                            ),
                          ),
                          const SizedBox(height: 8),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 14),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                _VeilChip(
                                  icon: PhosphorIcons.caretUpBold,
                                  label: isUrdu ? 'چھپائیں' : 'Hide',
                                  gold: gold,
                                  colors: colors,
                                  isDarkBg: isDarkBg,
                                  isUrdu: isUrdu,
                                  onTap: () {
                                    HapticFeedback.selectionClick();
                                    onFractionChanged(
                                      (topFraction - _lineStep).clamp(
                                        0.08,
                                        0.86,
                                      ),
                                    );
                                  },
                                ),
                                const SizedBox(width: 8),
                                _VeilChip(
                                  icon: PhosphorIcons.caretDownBold,
                                  label: isUrdu ? 'اگلی سطر' : 'Next Line',
                                  gold: gold,
                                  colors: colors,
                                  isDarkBg: isDarkBg,
                                  isUrdu: isUrdu,
                                  emphasized: true,
                                  onTap: () {
                                    HapticFeedback.selectionClick();
                                    onFractionChanged(
                                      (topFraction + _lineStep).clamp(
                                        0.08,
                                        0.86,
                                      ),
                                    );
                                  },
                                ),
                                const SizedBox(width: 8),
                                _VeilChip(
                                  icon: PhosphorIcons.xBold,
                                  label: isUrdu ? 'بند' : 'Close',
                                  gold: gold,
                                  colors: colors,
                                  isDarkBg: isDarkBg,
                                  isUrdu: isUrdu,
                                  onTap: () {
                                    HapticFeedback.selectionClick();
                                    onClose();
                                  },
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            isUrdu
                                ? 'حفظ پردہ · نیچے کھینچیں یا سطر بہ سطر کھولیں'
                                : 'Hifz Veil · Drag or reveal line by line',
                            style: TextStyle(
                              fontFamily: localizedFontFamily(ctx),
                              fontSize: 11.5,
                              fontWeight: FontWeight.w600,
                              color: colors.text.withValues(alpha: 0.62),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _VeilChip extends StatelessWidget {
  const _VeilChip({
    required this.icon,
    required this.label,
    required this.gold,
    required this.colors,
    required this.isDarkBg,
    required this.isUrdu,
    required this.onTap,
    this.emphasized = false,
  });

  final IconData icon;
  final String label;
  final Color gold;
  final HafiziPageColors colors;
  final bool isDarkBg;
  final bool isUrdu;
  final VoidCallback onTap;
  final bool emphasized;

  @override
  Widget build(BuildContext context) {
    final bg = emphasized
        ? gold.withValues(alpha: isDarkBg ? 0.24 : 0.16)
        : (isDarkBg
              ? Colors.white.withValues(alpha: 0.06)
              : Colors.white.withValues(alpha: 0.78));
    final fg = emphasized ? gold : colors.text.withValues(alpha: 0.82);

    return HubTouchFeedback(
      onTap: onTap,
      borderRadius: BorderRadius.circular(999),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(
            color: emphasized
                ? gold.withValues(alpha: 0.55)
                : colors.text.withValues(alpha: 0.12),
            width: 0.9,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 12.5, color: fg),
            const SizedBox(width: 4),
            Text(
              label,
              style: TextStyle(
                fontFamily: isUrdu ? urduFontFamily : 'Urbanist',
                fontSize: 11.5,
                fontWeight: FontWeight.w700,
                color: fg,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
