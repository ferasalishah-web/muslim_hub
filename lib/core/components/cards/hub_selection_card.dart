import 'package:flutter/material.dart';
import 'package:muslim_hub/core/components/hub_touch_feedback.dart';
import 'package:muslim_hub/core/theme/app_colors.dart';
import 'package:muslim_hub/core/typography/app_typography.dart';

/// A quiet-luxury, reusable card-based selection tile used for Pickers
/// (Reciters, Translations, Languages, Calculation Methods).
///
/// Features distinct tactile selected/unselected visual styling,
/// smooth spring touch response, support for leading avatars/badges,
/// and accessible semantics.
class HubSelectionCard extends StatelessWidget {
  const HubSelectionCard({
    super.key,
    required this.title,
    required this.isSelected,
    required this.onTap,
    this.leading,
    this.subtitle,
    this.titleFontFamily = 'Urbanist',
    this.subtitleFontFamily,
    this.badge,
    this.trailing,
    this.showCheckmark = true,
    this.padding = const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
    this.margin = const EdgeInsets.symmetric(vertical: 4),
    this.borderRadius = 16.0,
  });

  final Widget? leading;
  final String title;
  final String? subtitle;
  final String titleFontFamily;
  final String? subtitleFontFamily;
  final String? badge;
  final Widget? trailing;
  final bool isSelected;
  final bool showCheckmark;
  final VoidCallback onTap;
  final EdgeInsetsGeometry padding;
  final EdgeInsetsGeometry margin;
  final double borderRadius;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final bgColor = isSelected
        ? (isDark ? const Color(0xFF1F1C17) : const Color(0xFFF6F1E7))
        : (isDark ? HubColors.darkSurface : Colors.white);

    final borderColor = isSelected
        ? (isDark ? const Color(0xFFE2C67E) : const Color(0xFF9A762A))
        : HubColors.borderSubtle(isDark);

    final titleColor = isSelected
        ? (isDark ? const Color(0xFFE7CE8E) : const Color(0xFF181715))
        : HubColors.textPrimary(isDark);

    final subtitleColor = isSelected
        ? (isDark ? const Color(0xFFD1C5AE) : const Color(0xFF5D5952))
        : HubColors.textSecondary(isDark);

    final shadows = const <BoxShadow>[];

    Widget? effectiveTrailing = trailing;
    if (effectiveTrailing == null && showCheckmark) {
      effectiveTrailing = AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        curve: Curves.easeOutCubic,
        width: 24,
        height: 24,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: isSelected
              ? (isDark ? const Color(0xFFE2C67E) : const Color(0xFF1C1A17))
              : Colors.transparent,
          border: Border.all(
            color: isSelected
                ? (isDark ? const Color(0xFFE2C67E) : const Color(0xFF1C1A17))
                : (isDark ? Colors.white24 : const Color(0xFFD1CCC2)),
            width: isSelected ? 1.5 : 1.2,
          ),
        ),
        child: isSelected
            ? Center(
                child: Icon(
                  Icons.check_rounded,
                  size: 15,
                  color: isDark ? const Color(0xFF161513) : Colors.white,
                ),
              )
            : null,
      );
    }

    return Padding(
      padding: margin,
      child: Semantics(
        button: true,
        selected: isSelected,
        child: HubTouchFeedback(
          onTap: onTap,
          borderRadius: BorderRadius.circular(borderRadius),
          scaleFactor: 0.985,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            curve: Curves.easeOutCubic,
            padding: padding,
            decoration: BoxDecoration(
              color: bgColor,
              borderRadius: BorderRadius.circular(borderRadius),
              border: Border.all(
                color: borderColor,
                width: isSelected ? 1.5 : 0.9,
              ),
              boxShadow: shadows,
            ),
            child: Row(
              children: [
                if (leading != null) ...[
                  leading!,
                  const SizedBox(width: 14),
                ],
                Expanded(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontFamily: titleFontFamily,
                                color: titleColor,
                                fontSize: 15,
                                fontWeight: isSelected
                                    ? FontWeight.w700
                                    : FontWeight.w600,
                                height: 1.25,
                              ),
                            ),
                          ),
                          if (badge != null) ...[
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 6.5,
                                vertical: 2.5,
                              ),
                              decoration: BoxDecoration(
                                color: isSelected
                                    ? const Color(0xFF9A762A)
                                        .withValues(alpha: isDark ? 0.35 : 0.12)
                                    : (isDark
                                        ? Colors.white.withValues(alpha: 0.08)
                                        : const Color(0xFFF1F5F9)),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                badge!,
                                style: TextStyle(
                                  fontFamily: 'Urbanist',
                                  fontSize: 10,
                                  fontWeight: FontWeight.w700,
                                  color: isSelected
                                      ? (isDark
                                          ? const Color(0xFFE7CE8E)
                                          : const Color(0xFF9A762A))
                                      : HubColors.textMuted(isDark),
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                      if (subtitle != null && subtitle!.isNotEmpty) ...[
                        const SizedBox(height: 3),
                        Text(
                          subtitle!,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontFamily: subtitleFontFamily ?? 'Urbanist',
                            color: subtitleColor,
                            fontSize:
                                HubTypography.isArabicFontFamily(
                                  subtitleFontFamily,
                                )
                                ? 15.5
                                : 12.5,
                            height:
                                HubTypography.isArabicFontFamily(
                                  subtitleFontFamily,
                                )
                                ? 1.6
                                : 1.3,
                            fontWeight: FontWeight.w400,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                if (effectiveTrailing != null) ...[
                  const SizedBox(width: 12),
                  effectiveTrailing,
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

