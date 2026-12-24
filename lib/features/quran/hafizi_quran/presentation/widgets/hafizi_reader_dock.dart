import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:muslim_hub/core/design_system/hub_design_system.dart';
import 'package:muslim_hub/core/extensions/number_localization.dart';
import 'package:muslim_hub/core/typography/runtime_clock_font_loader.dart';
import 'package:muslim_hub/features/quran/hafizi_quran/application/hafizi_page_theme.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';

/// Unified Warm Obsidian & Illuminated Antique Gold floating reader dock for
/// the 16-Line Hafizi Mushaf, with inline Brightness presets & slider mode.
class HafiziReaderDock extends StatelessWidget {
  const HafiziReaderDock({
    super.key,
    required this.colors,
    required this.currentPage,
    required this.totalPages,
    required this.isBookmarked,
    required this.isBrightnessOpen,
    required this.brightness,
    required this.isHifzActive,
    required this.isUrdu,
    required this.onBookmarkTap,
    required this.onBrightnessTap,
    required this.onBrightnessChanged,
    required this.onPageJumpTap,
    required this.onThemeCycleTap,
    required this.onHifzVeilTap,
  });

  final HafiziPageColors colors;
  final int currentPage;
  final int totalPages;
  final bool isBookmarked;
  final bool isBrightnessOpen;
  final double brightness;
  final bool isHifzActive;
  final bool isUrdu;
  final VoidCallback onBookmarkTap;
  final VoidCallback onBrightnessTap;
  final ValueChanged<double> onBrightnessChanged;
  final VoidCallback onPageJumpTap;
  final VoidCallback onThemeCycleTap;
  final VoidCallback onHifzVeilTap;

  @override
  Widget build(BuildContext context) {
    final isDarkBg = colors.background.computeLuminance() < 0.5;
    final gold = isDarkBg ? const Color(0xFFE7CE8E) : const Color(0xFF9A762A);
    final pillBg = isDarkBg
        ? const Color(0xF2191714)
        : const Color(0xF7FFFFFF);
    final border = isDarkBg
        ? const Color(0xFF312D26)
        : const Color(0xFFE5DDD0);

    return AnimatedContainer(
      duration: const Duration(milliseconds: 220),
      curve: Curves.easeOutCubic,
      padding: EdgeInsets.symmetric(
        horizontal: isBrightnessOpen ? 12 : 10,
        vertical: isBrightnessOpen ? 10 : 4,
      ),
      decoration: BoxDecoration(
        color: pillBg,
        borderRadius: BorderRadius.circular(isBrightnessOpen ? 20 : 999),
        border: Border.all(color: border, width: 1.0),
      ),
      child: AnimatedSwitcher(
        duration: const Duration(milliseconds: 200),
        switchInCurve: Curves.easeOutCubic,
        switchOutCurve: Curves.easeInCubic,
        child: isBrightnessOpen
            ? _BrightnessPanel(
                key: const ValueKey('dock_brightness'),
                brightness: brightness,
                gold: gold,
                colors: colors,
                isDarkBg: isDarkBg,
                isUrdu: isUrdu,
                onChanged: onBrightnessChanged,
                onClose: onBrightnessTap,
              )
            : SizedBox(
                key: const ValueKey('dock_actions'),
                height: 42,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _DockIconButton(
                      icon: isBookmarked
                          ? PhosphorIcons.bookmarkSimpleFill
                          : PhosphorIcons.bookmarkSimple,
                      isActive: isBookmarked,
                      gold: gold,
                      colors: colors,
                      tooltip: isUrdu ? 'نشانی' : 'Bookmark',
                      onTap: onBookmarkTap,
                    ),
                    _DockIconButton(
                      icon: brightness < 0.99
                          ? PhosphorIcons.sunFill
                          : PhosphorIcons.sunDim,
                      isActive: brightness < 0.99,
                      gold: gold,
                      colors: colors,
                      tooltip: isUrdu ? 'روشنی' : 'Brightness',
                      onTap: onBrightnessTap,
                    ),
                    HubTouchFeedback(
                      key: const ValueKey('sixteen-line-page-jump-pill'),
                      onTap: onPageJumpTap,
                      borderRadius: BorderRadius.circular(999),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 13,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: isDarkBg
                              ? const Color(0xFF25221C)
                              : const Color(0xFFF3EDE2),
                          borderRadius: BorderRadius.circular(999),
                          border: Border.all(
                            color: gold.withValues(alpha: 0.28),
                            width: 0.9,
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              currentPage.toLocalizedNumber(context),
                              style: TextStyle(
                                fontFamily: RuntimeClockFontLoader.family,
                                fontFamilyFallback: const ['Urbanist'],
                                fontSize: 13,
                                fontWeight: FontWeight.w800,
                                color: colors.text,
                                fontFeatures: const [
                                  FontFeature.tabularFigures(),
                                ],
                              ),
                            ),
                            Text(
                              ' / ${totalPages.toLocalizedNumber(context)}',
                              style: TextStyle(
                                fontFamily: RuntimeClockFontLoader.family,
                                fontFamilyFallback: const ['Urbanist'],
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: colors.text.withValues(alpha: 0.58),
                                fontFeatures: const [
                                  FontFeature.tabularFigures(),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    _DockIconButton(
                      key: const ValueKey(
                        'sixteen-line-display-settings-action',
                      ),
                      icon: PhosphorIcons.palette,
                      isActive: false,
                      gold: gold,
                      colors: colors,
                      tooltip: isUrdu ? 'تھیمز اور آواز' : 'Themes & Sound',
                      onTap: onThemeCycleTap,
                    ),
                    _DockIconButton(
                      key: const ValueKey('sixteen-line-hifz-veil-action'),
                      icon: isHifzActive
                          ? PhosphorIcons.eyeSlashFill
                          : PhosphorIcons.eye,
                      isActive: isHifzActive,
                      gold: gold,
                      colors: colors,
                      tooltip: isUrdu ? 'حفظ پردہ' : 'Hifz Veil',
                      onTap: onHifzVeilTap,
                    ),
                  ],
                ),
              ),
      ),
    );
  }
}

class _BrightnessPanel extends StatelessWidget {
  const _BrightnessPanel({
    super.key,
    required this.brightness,
    required this.gold,
    required this.colors,
    required this.isDarkBg,
    required this.isUrdu,
    required this.onChanged,
    required this.onClose,
  });

  final double brightness;
  final Color gold;
  final HafiziPageColors colors;
  final bool isDarkBg;
  final bool isUrdu;
  final ValueChanged<double> onChanged;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final pct = (brightness * 100).round();
    final presets = <({double value, String label})>[
      (value: 0.45, label: isUrdu ? 'رات' : 'Night'),
      (value: 0.75, label: isUrdu ? 'آرام دہ' : 'Comfort'),
      (value: 1.00, label: isUrdu ? 'مکمل' : 'Full'),
    ];

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            Icon(PhosphorIcons.sunDim, size: 17, color: gold),
            const SizedBox(width: 6),
            Text(
              '$pct%',
              style: TextStyle(
                fontFamily: RuntimeClockFontLoader.family,
                fontFamilyFallback: const ['Urbanist'],
                fontSize: 12.5,
                fontWeight: FontWeight.w800,
                color: colors.text,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
            Expanded(
              child: SliderTheme(
                data: SliderTheme.of(context).copyWith(
                  trackHeight: 3.2,
                  thumbShape: const RoundSliderThumbShape(
                    enabledThumbRadius: 6.5,
                  ),
                  overlayShape: const RoundSliderOverlayShape(
                    overlayRadius: 14,
                  ),
                ),
                child: Slider(
                  value: brightness,
                  min: 0.35,
                  max: 1.0,
                  activeColor: gold,
                  inactiveColor: colors.text.withValues(alpha: 0.14),
                  onChanged: onChanged,
                ),
              ),
            ),
            HubTouchFeedback(
              onTap: onClose,
              borderRadius: BorderRadius.circular(999),
              child: Container(
                width: 30,
                height: 30,
                decoration: BoxDecoration(
                  color: gold.withValues(alpha: 0.16),
                  shape: BoxShape.circle,
                ),
                alignment: Alignment.center,
                child: Icon(Icons.check_rounded, size: 17, color: gold),
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Row(
          children: [
            for (final preset in presets) ...[
              Expanded(
                child: _PresetChip(
                  label: preset.label,
                  selected: (brightness - preset.value).abs() < 0.06,
                  gold: gold,
                  colors: colors,
                  isDarkBg: isDarkBg,
                  isUrdu: isUrdu,
                  onTap: () {
                    HapticFeedback.selectionClick();
                    onChanged(preset.value);
                  },
                ),
              ),
              if (preset != presets.last) const SizedBox(width: 6),
            ],
          ],
        ),
      ],
    );
  }
}

class _PresetChip extends StatelessWidget {
  const _PresetChip({
    required this.label,
    required this.selected,
    required this.gold,
    required this.colors,
    required this.isDarkBg,
    required this.isUrdu,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final Color gold;
  final HafiziPageColors colors;
  final bool isDarkBg;
  final bool isUrdu;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return HubTouchFeedback(
      onTap: onTap,
      borderRadius: BorderRadius.circular(999),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(vertical: 5.5),
        decoration: BoxDecoration(
          color: selected
              ? gold.withValues(alpha: isDarkBg ? 0.22 : 0.14)
              : colors.text.withValues(alpha: 0.05),
          borderRadius: BorderRadius.circular(999),
          border: Border.all(
            color: selected
                ? gold.withValues(alpha: 0.65)
                : colors.text.withValues(alpha: 0.10),
            width: 0.9,
          ),
        ),
        alignment: Alignment.center,
        child: Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontFamily: isUrdu ? HubTypography.urduFontFamily : 'Urbanist',
            fontSize: 11.5,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
            color: selected ? gold : colors.text.withValues(alpha: 0.72),
          ),
        ),
      ),
    );
  }
}

class _DockIconButton extends StatelessWidget {
  const _DockIconButton({
    super.key,
    required this.icon,
    required this.isActive,
    required this.gold,
    required this.colors,
    required this.tooltip,
    required this.onTap,
  });

  final PhosphorIconData icon;
  final bool isActive;
  final Color gold;
  final HafiziPageColors colors;
  final String tooltip;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: tooltip,
      visualDensity: VisualDensity.compact,
      onPressed: onTap,
      icon: PhosphorIcon(
        icon,
        size: 19.5,
        color: isActive ? gold : colors.text.withValues(alpha: 0.76),
      ),
    );
  }
}
