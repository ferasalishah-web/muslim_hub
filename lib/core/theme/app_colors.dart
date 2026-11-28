import 'package:flutter/material.dart';

/// Clean design tokens for Muslim Hub.
/// Strict quiet-luxury aesthetic with Dark Botanical Obsidian & Medina Palm Green and Light Alabaster Silk.
abstract final class HubColors {
  // --- Strict Luxury Off-Black & Off-White (Never pure #000000 or #FFFFFF) ---
  static const Color offBlack = Color(0xFF090E0C); // Deep Botanical Obsidian
  static const Color offBlackSlate = Color(0xFF121816); // Smoky Slate Container
  static const Color offWhite = Color(0xFFFAFBF9); // Warm Alabaster Silk
  static const Color offWhiteElevated = Color(0xFFF2F5F3); // Soft Pearl Mist

  // --- Dark Mode (Obsidian & Medina Palm) ---
  static const Color darkBackground = Color(0xFF090E0C);
  static const Color darkSurface = Color(0xFF121816);
  static const Color darkSurfaceElevated = Color(0xFF18221E);
  static const Color darkBorder = Color(0x1EFFFFFF); // 12% off-white border
  static const Color darkBorderSubtle = Color(0x0EFFFFFF); // 5% off-white border
  static const Color darkTextPrimary = Color(0xFFF2F5F3);
  static const Color darkTextSecondary = Color(0xFFA3B8B0); // High-contrast, crystal-clear readability
  static const Color darkTextMuted = Color(0xFF839C92);

  // --- Light Mode (Alabaster Silk & Botanical Slate) ---
  static const Color lightBackground = Color(0xFFF5F7F5);
  static const Color lightSurface = Color(0xFFFAFBF9);
  static const Color lightSurfaceElevated = Color(0xFFEEF2EF);
  static const Color lightBorder = Color(0x1A14241C); // 10% botanical slate border
  static const Color lightBorderSubtle = Color(0x0E14241C); // 5% botanical slate border
  static const Color lightTextPrimary = Color(0xFF0A1F1A);
  static const Color lightTextSecondary = Color(0xFF3F564F);
  static const Color lightTextMuted = Color(0xFF566E66);

  // --- Shared Brand Accents (Option 1: Medina Deep Palm & Sand Gold) ---
  static const Color sagePrimary = Color(0xFF055C43); // Medina Deep Forest Palm
  static const Color sageAccent = Color(0xFF10B981); // Alive Spring Mint
  static const Color sageDark = Color(0xFF044834); // Deep Umber Palm
  static const Color sageGlow = Color(0x33055C43);

  static const Color goldAccent = Color(0xFFC5A059); // Sacred Warm Sand Gold
  static const Color goldSoft = Color(0xFFE2C98C); // Luminous Satin Gold

  // --- Semantic Status ---
  static const Color success = Color(0xFF10B981);
  static const Color warning = Color(0xFFF59E0B);
  static const Color error = Color(0xFFEF4444);

  /// Helper to pick color according to brightness
  static Color background(bool isDark) =>
      isDark ? darkBackground : lightBackground;
  static Color surface(bool isDark) => isDark ? darkSurface : lightSurface;
  static Color surfaceElevated(bool isDark) =>
      isDark ? darkSurfaceElevated : lightSurfaceElevated;
  static Color border(bool isDark) => isDark ? darkBorder : lightBorder;
  static Color borderSubtle(bool isDark) =>
      isDark ? darkBorderSubtle : lightBorderSubtle;
  static Color textPrimary(bool isDark) =>
      isDark ? darkTextPrimary : lightTextPrimary;
  static Color textSecondary(bool isDark) =>
      isDark ? darkTextSecondary : lightTextSecondary;
  static Color textMuted(bool isDark) => isDark ? darkTextMuted : lightTextMuted;

  /// High-contrast emerald accent for foreground text & icons on Light & Dark surfaces.
  static Color accentText(bool isDark) =>
      isDark ? const Color(0xFF34D399) : sagePrimary;
}

