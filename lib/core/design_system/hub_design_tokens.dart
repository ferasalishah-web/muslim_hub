import 'package:flutter/material.dart';
import 'package:muslim_hub/core/theme/app_colors.dart';

/// Single Source of Truth for Muslim Hub's visual design tokens.
///
/// Change any value here (brand primary, illuminated gold icon color, soft
/// icon backdrop, card radius, border, or shadow) and it automatically updates
/// across Home, Quran, Settings, Reading View, Duas, and Amal.
abstract final class HubDesignTokens {
  // --- Brand Anchor (Primary Actions, Headers, Active Switches & Tabs) ---
  static const Color primary = HubColors.sagePrimary;
  static const Color primaryDark = HubColors.sageDark;
  static Color primaryText(bool isDark) => HubColors.accentText(isDark);

  /// Adaptive primary pill/button fill: Obsidian Ink in Light, Champagne Gold in Dark.
  static Color primaryButtonBg(bool isDark) =>
      isDark ? const Color(0xFFE2C67E) : const Color(0xFF1C1A17);
  static Color primaryButtonFg(bool isDark) =>
      isDark ? const Color(0xFF161513) : Colors.white;

  // --- Signature Feature Icon System (Illuminated Warm Gold + Soft Glow) ---
  static Color iconForeground(bool isDark) => HubColors.goldIcon(isDark);
  static Color iconSurface(bool isDark) => HubColors.goldSurface(isDark);
  static Color iconBorder(bool isDark) => HubColors.goldBorder(isDark);
  static Color iconPressedSurface(bool isDark) =>
      HubColors.goldAccent.withValues(alpha: isDark ? 0.24 : 0.18);

  // --- Curated Editorial Card Surfaces (Warm Parchment, Soft Linen & Stone) ---
  static Color parchmentSurface(bool isDark) =>
      isDark ? const Color(0xFF1B1916) : const Color(0xFFF3EDE2);
  static Color parchmentBorder(bool isDark) =>
      isDark ? const Color(0xFF2D2A24) : const Color(0xFFE4DCCD);
  static Color parchmentRecess(bool isDark) =>
      isDark ? const Color(0xFF24211D) : const Color(0xFFE9E1D2);

  static Color sageMistSurface(bool isDark) =>
      isDark ? const Color(0xFF181715) : const Color(0xFFEFECE6);
  static Color sageMistBorder(bool isDark) =>
      isDark ? const Color(0xFF2B2925) : const Color(0xFFE0DBD1);
  static Color sageMistRecess(bool isDark) =>
      isDark ? const Color(0xFF22201D) : const Color(0xFFE5E0D6);

  static Color linenSurface(bool isDark) =>
      isDark ? const Color(0xFF191815) : const Color(0xFFF5F1E8);

  // --- Standard Geometry ---
  static const double cardRadius = 18.0;
  static const double cardRadiusLarge = 22.0;
  static const double iconBadgeSize = 38.0;
  static const double iconBadgeIconSize = 19.5;
  static const double iconBadgeRadius = 11.0;
  static const double borderWidth = 1.0;

  /// Canonical Tactile Paper / Obsidian card decoration shared across tabs.
  /// Crisp 1px hairline border with calm, flat elevation (zero blurry shadows).
  static BoxDecoration cardDecoration(
    bool isDark, {
    double radius = cardRadius,
    Color? color,
    Color? borderColor,
  }) {
    return BoxDecoration(
      color: color ?? HubColors.surface(isDark),
      borderRadius: BorderRadius.circular(radius),
      border: Border.all(
        color: borderColor ?? HubColors.borderSubtle(isDark),
        width: borderWidth,
      ),
    );
  }
}

