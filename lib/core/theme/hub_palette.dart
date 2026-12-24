import 'package:flutter/material.dart';

/// Canonical global surface & typography palette for Muslim Hub screens.
class SettingsPalette {
  const SettingsPalette({
    required this.background,
    required this.card,
    required this.selectedCard,
    required this.title,
    required this.subtitle,
    required this.accent,
    required this.divider,
    required this.checkForeground,
    required this.selectedTitle,
    required this.selectedSubtitle,
  });

  static const light = SettingsPalette(
    background: Color(0xFFF7F5F0),
    card: Color(0xFFFFFFFF),
    selectedCard: Color(0xFF1C1A17),
    title: Color(0xFF181715),
    subtitle: Color(0xFF5D5952),
    accent: Color(0xFF9A762A),
    divider: Color(0x141C1A17),
    checkForeground: Color(0xFFFFFFFF),
    selectedTitle: Color(0xFFFFFFFF),
    selectedSubtitle: Color(0xFFE7CE8E),
  );

  static const dark = SettingsPalette(
    background: Color(0xFF0D0D0C),
    card: Color(0xFF161513),
    selectedCard: Color(0xFF2A261E),
    title: Color(0xFFF4F1EA),
    subtitle: Color(0xFFA9A396),
    accent: Color(0xFFE2C67E),
    divider: Color(0x1FFAF7F0),
    checkForeground: Color(0xFF161513),
    selectedTitle: Color(0xFFF4F1EA),
    selectedSubtitle: Color(0xFFE7CE8E),
  );

  factory SettingsPalette.of(BuildContext context) {
    return Theme.of(context).brightness == Brightness.light ? light : dark;
  }

  final Color background;
  final Color card;
  final Color selectedCard;
  final Color title;
  final Color subtitle;
  final Color accent;
  final Color divider;
  final Color checkForeground;
  final Color selectedTitle;
  final Color selectedSubtitle;
}

typedef HubPalette = SettingsPalette;

