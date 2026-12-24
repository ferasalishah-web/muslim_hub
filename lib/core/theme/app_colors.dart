import 'package:flutter/material.dart';

/// Clean design tokens for Muslim Hub.
/// Timeless Kiswah-inspired luxury palette: Warm Obsidian Ink, Illuminated
/// Antique Gold, and Warm Alabaster Parchment — zero generic green.
abstract final class HubColors {
  // --- Strict Luxury Off-Black & Off-White (Warm Obsidian & Alabaster) ---
  static const Color offBlack = Color(0xFF0D0D0C); // Deep Carbon Obsidian
  static const Color offBlackSlate = Color(0xFF161513); // Smoked Charcoal
  static const Color offWhite = Color(0xFFFFFFFF); // Crisp Warm Paper
  static const Color offWhiteElevated = Color(0xFFF1EDE5); // Soft Warm Stone

  // --- Dark Mode (Carbon Obsidian & Illuminated Gold) ---
  static const Color darkBackground = Color(0xFF0D0D0C);
  static const Color darkSurface = Color(0xFF161513);
  static const Color darkSurfaceElevated = Color(0xFF1F1D1A);
  static const Color darkBorder = Color(0x1EFAF7F0); // 12% warm ivory border
  static const Color darkBorderSubtle = Color(0x0FFAF7F0); // 6% warm ivory border
  static const Color darkTextPrimary = Color(0xFFF4F1EA);
  static const Color darkTextSecondary = Color(0xFFA9A396);
  static const Color darkTextMuted = Color(0xFF837D72);

  // --- Light Mode (Warm Alabaster & Deep Obsidian Ink) ---
  static const Color lightBackground = Color(0xFFF7F5F0);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightSurfaceElevated = Color(0xFFF1EDE5);
  static const Color lightBorder = Color(0x1A1C1A17); // 10% warm obsidian border
  static const Color lightBorderSubtle = Color(0x0F1C1A17); // 6% warm obsidian border
  static const Color lightTextPrimary = Color(0xFF181715);
  static const Color lightTextSecondary = Color(0xFF5D5952);
  static const Color lightTextMuted = Color(0xFF7D786F);

  // --- Shared Brand Accents (Warm Obsidian Ink & Illuminated Antique Gold) ---
  static const Color obsidianInk = Color(0xFF1C1A17); // Warm Obsidian Ink
  static const Color antiqueGold = Color(0xFFC5A059); // Illuminated Antique Gold

  // Legacy token aliases preserved for backward compatibility
  static const Color sagePrimary = obsidianInk;
  static const Color sageAccent = antiqueGold;
  static const Color sageDark = Color(0xFF12110F); // Deep Obsidian
  static const Color sageGlow = Color(0x2EC5A059); // Soft Warm Gold Glow

  static const Color goldAccent = Color(0xFFC5A059); // Sacred Warm Sand Gold
  static const Color goldSoft = Color(0xFFE7CE8E); // Luminous Satin Gold

  // --- Semantic Status ---
  static const Color success = Color(0xFF9A762A); // Warm Antique Gold completion
  static const Color warning = Color(0xFFD97706);
  static const Color error = Color(0xFFDC2626);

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

  /// High-contrast Antique Gold accent for foreground text & icons on Light & Dark surfaces.
  static Color accentText(bool isDark) =>
      isDark ? const Color(0xFFE7CE8E) : const Color(0xFF9A762A);

  /// Illuminated Warm Gold icon foreground across Light & Dark surfaces.
  static Color goldIcon(bool isDark) =>
      isDark ? const Color(0xFFE7CE8E) : const Color(0xFF9A762A);

  /// Soft Warm Gold glow backdrop for unified feature icon badges.
  static Color goldSurface(bool isDark) =>
      goldAccent.withValues(alpha: isDark ? 0.14 : 0.10);

  /// Delicate Warm Gold hairline border for unified feature icon badges.
  static Color goldBorder(bool isDark) =>
      goldAccent.withValues(alpha: isDark ? 0.28 : 0.22);
}
