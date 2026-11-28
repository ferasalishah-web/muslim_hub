import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:muslim_hub/core/components/hub_bottom_sheet.dart';
import 'package:muslim_hub/core/components/hub_card.dart';
import 'package:muslim_hub/core/components/hub_touch_feedback.dart';
import 'package:muslim_hub/core/theme/hub_spacing.dart';
import 'package:muslim_hub/core/typography/localized_font.dart';
import 'package:muslim_hub/features/quran/hafizi_quran/application/hafizi_page_theme.dart';

/// Modal bottom card allowing users to switch across 8 distinct duotone Mushaf
/// reading themes, toggle page-flip sound on/off, view pinch-zoom tips, and jump
/// to the Surah/Juz index — with uniform card styling and zero text cutouts.
class HafiziDisplaySheet extends ConsumerWidget {
  const HafiziDisplaySheet({
    super.key,
    required this.colors,
    required this.onOpenIndex,
  });

  final HafiziPageColors colors;
  final VoidCallback onOpenIndex;

  static Future<void> show(
    BuildContext context, {
    required HafiziPageColors colors,
    required VoidCallback onOpenIndex,
  }) {
    final isUrdu = Localizations.localeOf(context).languageCode == 'ur';
    return HubBottomSheet.show<void>(
      context: context,
      backgroundColor: colors.background,
      borderColor: colors.frame.withValues(alpha: 0.4),
      title: isUrdu ? 'مطالعہ، تھیمز اور آواز' : 'Reading Themes & Sound',
      titleColor: colors.text,
      child: HafiziDisplaySheet(colors: colors, onOpenIndex: onOpenIndex),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isUrdu = Localizations.localeOf(context).languageCode == 'ur';
    final fontFamily = isUrdu ? urduFontFamily : latinFontFamily;
    final currentTheme = ref.watch(hafiziThemeProvider);
    final soundEnabled = ref.watch(hafiziFlipSoundProvider);

    final text = colors.text;
    final accent = colors.accent;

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
        accentColor: const Color(0xFF0F766E),
        inkColor: const Color(0xFF141A17),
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
        bgColor: const Color(0xFF111212),
        accentColor: const Color(0xFF94A3B8),
        inkColor: const Color(0xFFF6F6F2),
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

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(
        HubSpacing.lg,
        HubSpacing.sm,
        HubSpacing.lg,
        HubSpacing.lg,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            isUrdu ? 'مصحف کے تھیمز' : 'READING THEMES',
            style: TextStyle(
              fontFamily: fontFamily,
              fontSize: 11.5,
              fontWeight: FontWeight.w700,
              letterSpacing: isUrdu ? 0 : 1.0,
              color: text.withValues(alpha: 0.6),
            ),
          ),
          const SizedBox(height: 10),

          // Uniform 4-column grid of all 8 themes with matching geometry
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
                      activeBorderColor: accent,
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

          // Uniform Action Card 1: Page-Turn Sound On/Off
          _UnifiedSheetCard(
            key: const ValueKey('sixteen-line-sound-toggle-card'),
            colors: colors,
            isHighlighted: soundEnabled,
            icon: soundEnabled
                ? Icons.volume_up_rounded
                : Icons.volume_off_rounded,
            title: isUrdu ? 'صفحہ پلٹنے کی آواز' : 'Page-Turn Sound',
            subtitle: soundEnabled
                ? (isUrdu
                      ? 'صفحہ پلٹتے وقت کاغذ کی آواز آن ہے'
                      : 'Paper flip sound effect is On')
                : (isUrdu
                      ? 'خاموش مطالعہ کے لیے آواز بند ہے'
                      : 'Silent reading mode (Sound Off)'),
            fontFamily: fontFamily,
            isUrdu: isUrdu,
            onTap: () {
              HapticFeedback.selectionClick();
              ref
                  .read(hafiziFlipSoundProvider.notifier)
                  .setEnabled(!soundEnabled);
            },
            trailing: Switch.adaptive(
              key: const ValueKey('sixteen-line-sound-switch'),
              value: soundEnabled,
              activeTrackColor: accent,
              onChanged: (value) {
                HapticFeedback.selectionClick();
                ref.read(hafiziFlipSoundProvider.notifier).setEnabled(value);
              },
            ),
          ),
          const SizedBox(height: 10),

          // Uniform Action Card 2: Zoom & Offline Tip
          _UnifiedSheetCard(
            colors: colors,
            icon: Icons.pinch_rounded,
            title: isUrdu ? 'زوم اور آف لائن مطالعہ' : 'Zoom & Offline Mode',
            subtitle: isUrdu
                ? 'دو انگلیوں سے ۳ گنا زوم • ڈبل ٹیپ سے ری سیٹ'
                : 'Pinch to zoom up to 3x • Double-tap to reset',
            fontFamily: fontFamily,
            isUrdu: isUrdu,
          ),
          const SizedBox(height: 10),

          // Uniform Action Card 3: Open Surah & Juz Index
          _UnifiedSheetCard(
            key: const ValueKey('sixteen-line-open-index-card'),
            colors: colors,
            icon: Icons.format_list_bulleted_rounded,
            title: isUrdu
                ? 'سورۃ اور پارہ انڈیکس کھولیں'
                : 'Open Surah & Juz Index',
            subtitle: isUrdu
                ? 'تمام ۱۱۴ سورتیں اور ۳۰ پارے دیکھیں'
                : 'Browse all 114 Surahs & 30 Juz',
            fontFamily: fontFamily,
            isUrdu: isUrdu,
            onTap: () {
              Navigator.of(context).pop();
              onOpenIndex();
            },
            trailing: Icon(
              isUrdu
                  ? Icons.chevron_left_rounded
                  : Icons.chevron_right_rounded,
              size: 20,
              color: accent,
            ),
          ),
        ],
      ),
    );
  }
}

/// Consistent card shell shared across every row below the theme grid so all
/// cards match in radius, border hairline, padding, and icon container size.
class _UnifiedSheetCard extends StatelessWidget {
  const _UnifiedSheetCard({
    super.key,
    required this.colors,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.fontFamily,
    required this.isUrdu,
    this.isHighlighted = false,
    this.trailing,
    this.onTap,
  });

  final HafiziPageColors colors;
  final IconData icon;
  final String title;
  final String subtitle;
  final String fontFamily;
  final bool isUrdu;
  final bool isHighlighted;
  final Widget? trailing;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final text = colors.text;
    final accent = colors.accent;
    final frame = colors.frame;

    return HubCard(
      onTap: onTap,
      borderRadius: 14,
      padding: const EdgeInsets.symmetric(
        horizontal: HubSpacing.mdCompact,
        vertical: 11,
      ),
      backgroundColor: isHighlighted
          ? accent.withValues(alpha: 0.08)
          : text.withValues(alpha: 0.04),
      borderColor: isHighlighted
          ? accent.withValues(alpha: 0.45)
          : frame.withValues(alpha: 0.28),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: accent.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(10),
            ),
            alignment: Alignment.center,
            child: Icon(icon, size: 19, color: accent),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontFamily: fontFamily,
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                    color: text,
                    height: isUrdu ? 1.45 : 1.25,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: TextStyle(
                    fontFamily: fontFamily,
                    fontSize: 11.5,
                    color: text.withValues(alpha: 0.68),
                    height: isUrdu ? 1.4 : 1.25,
                  ),
                ),
              ],
            ),
          ),
          if (trailing != null) ...[
            const SizedBox(width: 8),
            trailing!,
          ],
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
                  : inkColor.withValues(alpha: isDarkBg ? 0.22 : 0.16),
              width: isSelected ? 2.0 : 1.0,
            ),
            boxShadow: isSelected
                ? [
                    BoxShadow(
                      color: activeBorderColor.withValues(alpha: 0.25),
                      blurRadius: 6,
                      offset: const Offset(0, 2),
                    ),
                  ]
                : [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.04),
                      blurRadius: 3,
                      offset: const Offset(0, 1),
                    ),
                  ],
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 24,
                height: 24,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: accentColor,
                  border: Border.all(
                    color: inkColor.withValues(alpha: isSelected ? 0.9 : 0.35),
                    width: 1.4,
                  ),
                ),
                child: isSelected
                    ? Icon(
                        Icons.check_rounded,
                        size: 14,
                        color: isDarkBg
                            ? const Color(0xFF0A0E0C)
                            : Colors.white,
                      )
                    : null,
              ),
              const SizedBox(height: 5),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  title,
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  style: TextStyle(
                    fontFamily: fontFamily,
                    fontSize: 11.5,
                    height: isUrdu ? 1.4 : 1.2,
                    fontWeight: isSelected ? FontWeight.w700 : FontWeight.w600,
                    color: isSelected
                        ? (isDarkBg ? accentColor : activeBorderColor)
                        : inkColor.withValues(alpha: 0.88),
                  ),
                ),
              ),
              if (tag != null)
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    tag!,
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    style: TextStyle(
                      fontFamily: fontFamily,
                      fontSize: 9.5,
                      height: isUrdu ? 1.3 : 1.15,
                      fontWeight: FontWeight.w600,
                      color: (isDarkBg ? accentColor : activeBorderColor)
                          .withValues(alpha: 0.78),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
