import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:muslim_hub/core/design_system/hub_design_system.dart';
import 'package:muslim_hub/core/typography/localized_font.dart';
import 'package:muslim_hub/features/quran/hafizi_quran/application/hafizi_page_theme.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';

/// Unified [HubBottomSheet] allowing users to switch across 8 distinct duotone
/// Mushaf reading themes, toggle page-flip sound, view zoom tips, and jump to
/// the Surah & Juz index.
class HafiziDisplaySheet extends ConsumerWidget {
  const HafiziDisplaySheet({
    super.key,
    required this.colors,
    this.onOpenIndex,
  });

  final HafiziPageColors colors;
  final VoidCallback? onOpenIndex;

  static Future<void> show(
    BuildContext context, {
    required HafiziPageColors colors,
    VoidCallback? onOpenIndex,
  }) {
    final isUrdu = Localizations.localeOf(context).languageCode == 'ur';
    return HubBottomSheet.show<void>(
      context: context,
      title: isUrdu ? 'مطالعہ، تھیمز اور آواز' : 'Reading Themes & Sound',
      subtitle: isUrdu
          ? 'مصحف کا رنگ اور صفحہ پلٹنے کی آواز'
          : 'Mushaf paper themes & page-turn audio',
      child: HafiziDisplaySheet(colors: colors, onOpenIndex: onOpenIndex),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isUrdu = Localizations.localeOf(context).languageCode == 'ur';
    final fontFamily = isUrdu ? urduFontFamily : latinFontFamily;
    final currentTheme = ref.watch(hafiziThemeProvider);
    final soundEnabled = ref.watch(hafiziFlipSoundProvider);
    final gold = HubColors.goldIcon(isDark);

    final themeOptions = <({
      HafiziTheme theme,
      String title,
      String? tag,
      Color bgColor,
      Color accentColor,
      Color inkColor,
    })>[
      (
        theme: HafiziTheme.classic,
        title: isUrdu ? 'کلاسک' : 'Classic',
        tag: isUrdu ? 'ڈیفالٹ' : 'Default',
        bgColor: const Color(0xFFFFFFFF),
        accentColor: const Color(0xFF9A762A),
        inkColor: const Color(0xFF1C1A17),
      ),
      (
        theme: HafiziTheme.sepia,
        title: isUrdu ? 'سیپیا' : 'Sepia',
        tag: null,
        bgColor: const Color(0xFFF6EEDB),
        accentColor: const Color(0xFFA15517),
        inkColor: const Color(0xFF3A2212),
      ),
      (
        theme: HafiziTheme.rose,
        title: isUrdu ? 'گلابی' : 'Rose',
        tag: null,
        bgColor: const Color(0xFFF7EAEB),
        accentColor: const Color(0xFFBE185D),
        inkColor: const Color(0xFF331822),
      ),
      (
        theme: HafiziTheme.mint,
        title: isUrdu ? 'سبز کاغذ' : 'Soft Mint',
        tag: null,
        bgColor: const Color(0xFFE6F4EC),
        accentColor: const Color(0xFF059669),
        inkColor: const Color(0xFF102B20),
      ),
      (
        theme: HafiziTheme.midnight,
        title: isUrdu ? 'مڈ نائٹ' : 'Midnight',
        tag: null,
        bgColor: const Color(0xFF11100E),
        accentColor: const Color(0xFFE7CE8E),
        inkColor: const Color(0xFFF6F3EC),
      ),
      (
        theme: HafiziTheme.emerald,
        title: isUrdu ? 'زمرد' : 'Emerald',
        tag: null,
        bgColor: const Color(0xFF081C15),
        accentColor: const Color(0xFF34D399),
        inkColor: const Color(0xFFDFF6EB),
      ),
      (
        theme: HafiziTheme.navy,
        title: isUrdu ? 'نیوی شب' : 'Royal Navy',
        tag: null,
        bgColor: const Color(0xFF0B1528),
        accentColor: const Color(0xFF60A5FA),
        inkColor: const Color(0xFFE2ECFA),
      ),
      (
        theme: HafiziTheme.amoled,
        title: isUrdu ? 'خالص سیاہ' : 'AMOLED',
        tag: null,
        bgColor: const Color(0xFF000000),
        accentColor: const Color(0xFFE5B842),
        inkColor: const Color(0xFFF5EAD6),
      ),
    ];

    return Padding(
      padding: const EdgeInsets.fromLTRB(
        HubSpacing.lg,
        HubSpacing.md,
        HubSpacing.lg,
        HubSpacing.lg,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            isUrdu ? 'مصحف کے تھیمز' : 'Reading Themes',
            style: TextStyle(
              fontFamily: fontFamily,
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: HubColors.textSecondary(isDark),
            ),
          ),
          const SizedBox(height: 10),

          // Uniform 4-column grid of all 8 duotone themes
          LayoutBuilder(
            builder: (context, constraints) {
              const spacing = 8.0;
              final columns = constraints.maxWidth < 280 ? 2 : 4;
              final tileWidth =
                  (constraints.maxWidth - spacing * (columns - 1)) / columns;
              return Wrap(
                spacing: spacing,
                runSpacing: 10,
                children: themeOptions.map((item) {
                  return SizedBox(
                    width: tileWidth,
                    child: _ThemeOptionTile(
                      title: item.title,
                      tag: item.tag,
                      isSelected: currentTheme == item.theme,
                      bgColor: item.bgColor,
                      accentColor: item.accentColor,
                      inkColor: item.inkColor,
                      activeBorderColor: gold,
                      fontFamily: fontFamily,
                      isUrdu: isUrdu,
                      onTap: () {
                        HapticFeedback.selectionClick();
                        ref
                            .read(hafiziThemeProvider.notifier)
                            .setTheme(item.theme);
                      },
                    ),
                  );
                }).toList(),
              );
            },
          ),

          const SizedBox(height: 16),

          // Unified Settings Group Card (Audio, Zoom Tip, Surah & Juz Index)
          HubSheetGroupCard(
            key: const ValueKey('sixteen-line-sound-toggle-card'),
            children: [
              HubSheetToggleTile(
                key: const ValueKey('sixteen-line-sound-switch'),
                icon: soundEnabled
                    ? PhosphorIcons.speakerHigh
                    : PhosphorIcons.speakerSlash,
                title: isUrdu ? 'صفحہ پلٹنے کی آواز' : 'Page-Turn Sound',
                subtitle: soundEnabled
                    ? (isUrdu
                          ? 'صفحہ پلٹتے وقت کاغذ کی آواز آن ہے'
                          : 'Paper flip sound effect is on')
                    : (isUrdu
                          ? 'خاموش مطالعہ کے لیے آواز بند ہے'
                          : 'Silent reading mode'),
                value: soundEnabled,
                onChanged: (value) {
                  ref.read(hafiziFlipSoundProvider.notifier).setEnabled(value);
                },
              ),
              HubSheetActionTile(
                icon: PhosphorIcons.magnifyingGlassPlus,
                title: isUrdu ? 'زوم اور آف لائن مطالعہ' : 'Zoom & Offline Mode',
                subtitle: isUrdu
                    ? 'دو انگلیوں سے ۳ گنا زوم · ڈبل ٹیپ سے ری سیٹ'
                    : 'Pinch to zoom up to 3x · Double-tap to reset',
                showChevron: false,
                onTap: () {},
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ThemeOptionTile extends StatelessWidget {
  const _ThemeOptionTile({
    required this.title,
    this.tag,
    required this.isSelected,
    required this.bgColor,
    required this.accentColor,
    required this.inkColor,
    required this.activeBorderColor,
    required this.fontFamily,
    required this.isUrdu,
    required this.onTap,
  });

  final String title;
  final String? tag;
  final bool isSelected;
  final Color bgColor;
  final Color accentColor;
  final Color inkColor;
  final Color activeBorderColor;
  final String fontFamily;
  final bool isUrdu;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isDarkBg = bgColor.computeLuminance() < 0.5;
    return HubTouchFeedback(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: ConstrainedBox(
        constraints: BoxConstraints(minHeight: isUrdu ? 86 : 76),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: EdgeInsets.symmetric(
            vertical: isUrdu ? 8 : 9,
            horizontal: 6,
          ),
          decoration: BoxDecoration(
            color: bgColor,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: isSelected
                  ? activeBorderColor
                  : (isDarkBg
                        ? Colors.white.withValues(alpha: 0.16)
                        : Colors.black.withValues(alpha: 0.12)),
              width: isSelected ? 1.8 : 1.0,
            ),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    'ع',
                    style: TextStyle(
                      fontFamily: HubTypography.arabicFontFamily,
                      fontFamilyFallback: HubTypography.arabicFontFallback,
                      fontSize: 18,
                      height: 1.25,
                      color: inkColor,
                    ),
                  ),
                  if (isSelected) ...[
                    const SizedBox(width: 4),
                    Icon(
                      PhosphorIcons.checkCircleFill,
                      size: 14,
                      color: activeBorderColor,
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 5),
              Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: fontFamily,
                  fontSize: 11.5,
                  fontWeight: isSelected ? FontWeight.w700 : FontWeight.w600,
                  color: inkColor,
                  height: isUrdu ? 1.4 : 1.2,
                ),
              ),
              if (tag != null) ...[
                const SizedBox(height: 2),
                Text(
                  tag!,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontFamily: fontFamily,
                    fontSize: 9.5,
                    fontWeight: FontWeight.w600,
                    color: accentColor,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
