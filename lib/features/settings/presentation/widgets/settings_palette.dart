import 'package:flutter/material.dart';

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
    background: Color(0xFFF8FAF8),
    card: Color(0xFFFFFFFF),
    selectedCard: Color(0xFF047857),
    title: Color(0xFF0D251F),
    subtitle: Color(0xFF435A52),
    accent: Color(0xFF047857),
    divider: Color(0x14000000),
    checkForeground: Color(0xFFFFFFFF),
    selectedTitle: Color(0xFFFFFFFF),
    selectedSubtitle: Color(0xFFECFDF5),
  );

  static const dark = SettingsPalette(
    background: Color(0xFF0B0F0E),
    card: Color(0xFF141A18),
    selectedCard: Color(0xFF065F46),
    title: Color(0xFFF2F6F4),
    subtitle: Color(0xFF8B9E96),
    accent: Color(0xFF10B981),
    divider: Color(0x1FFFFFFF),
    checkForeground: Color(0xFF0B0F0E),
    selectedTitle: Color(0xFFFFFFFF),
    selectedSubtitle: Color(0xFFD1FAE5),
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
