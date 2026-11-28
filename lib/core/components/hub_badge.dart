import 'package:flutter/material.dart';
import 'package:muslim_hub/core/theme/app_colors.dart';
import 'package:muslim_hub/core/typography/localized_font.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';

enum HubBadgeType {
  success,
  warning,
  neutral,
  danger,
}

class HubBadge extends StatelessWidget {
  const HubBadge({
    super.key,
    required this.label,
    this.type = HubBadgeType.neutral,
    this.icon,
    this.fontSize = 11,
  });

  final String label;
  final HubBadgeType type;
  final PhosphorIconData? icon;
  final double fontSize;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final successColor = HubColors.accentText(isDark);
    final warningColor = isDark
        ? const Color(0xFFFBBF24)
        : const Color(0xFF92400E);
    final dangerColor = isDark
        ? const Color(0xFFF87171)
        : HubColors.error;

    final (color, bg, border) = switch (type) {
      HubBadgeType.success => (
          successColor,
          successColor.withValues(alpha: isDark ? 0.16 : 0.10),
          successColor.withValues(alpha: isDark ? 0.34 : 0.25),
        ),
      HubBadgeType.warning => (
          warningColor,
          warningColor.withValues(alpha: isDark ? 0.16 : 0.12),
          warningColor.withValues(alpha: isDark ? 0.34 : 0.26),
        ),
      HubBadgeType.danger => (
          dangerColor,
          dangerColor.withValues(alpha: isDark ? 0.16 : 0.10),
          dangerColor.withValues(alpha: isDark ? 0.34 : 0.25),
        ),
      HubBadgeType.neutral => (
          HubColors.textSecondary(isDark),
          HubColors.surfaceElevated(isDark),
          HubColors.borderSubtle(isDark),
        ),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: border, width: 0.8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            PhosphorIcon(icon!, size: fontSize + 2, color: color),
            const SizedBox(width: 4),
          ],
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontFamily: localizedFontFamily(context),
                fontSize: fontSize,
                fontWeight: FontWeight.w600,
                color: color,
                letterSpacing: isUrduLocale(context) ? 0 : -0.1,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

