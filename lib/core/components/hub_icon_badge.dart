import 'package:flutter/material.dart';
import 'package:muslim_hub/core/design_system/hub_design_tokens.dart';

/// Canonical unified feature icon badge for Muslim Hub.
///
/// Controlled centrally by [HubDesignTokens]: change `iconForeground`,
/// `iconSurface`, or `iconBorder` in `hub_design_tokens.dart` to restyle every
/// icon badge across the entire application in one edit.
///
/// Pass [color] only for semantic states (e.g. destructive red on Reset/Delete).
class HubIconBadge extends StatelessWidget {
  const HubIconBadge({
    super.key,
    required this.icon,
    this.size = HubDesignTokens.iconBadgeSize,
    this.iconSize = HubDesignTokens.iconBadgeIconSize,
    this.borderRadius = HubDesignTokens.iconBadgeRadius,
    this.color,
    this.pressed = false,
  });

  final IconData icon;
  final double size;
  final double iconSize;
  final double borderRadius;
  final Color? color;
  final bool pressed;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final fg = color ?? HubDesignTokens.iconForeground(isDark);
    final bg = color != null
        ? color!.withValues(alpha: isDark ? 0.15 : 0.09)
        : (pressed
              ? HubDesignTokens.iconPressedSurface(isDark)
              : HubDesignTokens.iconSurface(isDark));
    final border = color != null
        ? color!.withValues(alpha: isDark ? 0.28 : 0.20)
        : HubDesignTokens.iconBorder(isDark);

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(borderRadius),
        border: Border.all(color: border, width: HubDesignTokens.borderWidth),
      ),
      alignment: Alignment.center,
      child: Icon(icon, size: iconSize, color: fg),
    );
  }
}
