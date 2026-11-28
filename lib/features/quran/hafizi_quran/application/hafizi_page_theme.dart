import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:muslim_hub/data/providers/shared_prefs_provider.dart';
import 'package:muslim_hub/features/settings/presentation/widgets/settings_palette.dart';

/// Available reading themes for the 16-Line Indo-Pak Mushaf.
enum HafiziTheme {
  classic,
  sepia,
  rose,
  mint,
  midnight,
  emerald,
  navy,
  amoled,
}

/// Manages and persists the user's chosen 16-line Mushaf reading theme.
final hafiziThemeProvider =
    NotifierProvider<HafiziThemeNotifier, HafiziTheme>(
  HafiziThemeNotifier.new,
);

class HafiziThemeNotifier extends Notifier<HafiziTheme> {
  static const _key = 'sixteen_line_quran_theme_mode';

  @override
  HafiziTheme build() {
    final saved = ref.watch(sharedPreferencesProvider).getString(_key);
    return HafiziTheme.values.firstWhere(
      (t) => t.name == saved,
      orElse: () => HafiziTheme.classic,
    );
  }

  void setTheme(HafiziTheme theme) {
    if (state == theme) return;
    state = theme;
    ref.read(sharedPreferencesProvider).setString(_key, theme.name);
  }
}

/// Manages and persists whether realistic page-turn flip sound is enabled.
final hafiziFlipSoundProvider =
    NotifierProvider<HafiziFlipSoundNotifier, bool>(
  HafiziFlipSoundNotifier.new,
);

class HafiziFlipSoundNotifier extends Notifier<bool> {
  static const _key = 'sixteen_line_quran_flip_sound';

  @override
  bool build() => ref.watch(sharedPreferencesProvider).getBool(_key) ?? true;

  void setEnabled(bool enabled) {
    if (state == enabled) return;
    state = enabled;
    ref.read(sharedPreferencesProvider).setBool(_key, enabled);
  }

  void toggle() => setEnabled(!state);
}

/// Palette and linear duotone color-matrix filters for 16-Line Mushaf modes.
@immutable
class HafiziPageColors {
  const HafiziPageColors({
    required this.background,
    required this.text,
    required this.accent,
    required this.frame,
    this.colorFilter,
  });

  factory HafiziPageColors.of(SettingsPalette palette) {
    final isDark = palette.background.computeLuminance() < 0.5;
    return isDark ? darkMushaf : lightMushaf;
  }

  static const lightMushaf = HafiziPageColors(
    background: Color(0xFFFFFFFF),
    text: Color(0xFF141A17),
    accent: Color(0xFF0F766E),
    frame: Color(0xFF634E25),
  );

  static const sepia = HafiziPageColors(
    background: Color(0xFFF6EEDB),
    text: Color(0xFF281F17),
    accent: Color(0xFFA15517),
    frame: Color(0xFFCBB18B),
    colorFilter: ColorFilter.matrix(<double>[
      0.745, 0, 0, 0, 56,
      0, 0.792, 0, 0, 36,
      0, 0, 0.780, 0, 20,
      0, 0, 0, 1, 0,
    ]),
  );

  static const rose = HafiziPageColors(
    background: Color(0xFFF7EAEB),
    text: Color(0xFF331822),
    accent: Color(0xFFBE185D),
    frame: Color(0xFFD8B4C0),
    colorFilter: ColorFilter.matrix(<double>[
      0.769, 0, 0, 0, 51,
      0, 0.824, 0, 0, 24,
      0, 0, 0.788, 0, 34,
      0, 0, 0, 1, 0,
    ]),
  );

  static const mint = HafiziPageColors(
    background: Color(0xFFE6F4EC),
    text: Color(0xFF102B20),
    accent: Color(0xFF059669),
    frame: Color(0xFFA7C9B8),
    colorFilter: ColorFilter.matrix(<double>[
      0.839, 0, 0, 0, 16,
      0, 0.788, 0, 0, 43,
      0, 0, 0.800, 0, 32,
      0, 0, 0, 1, 0,
    ]),
  );

  static const darkMushaf = HafiziPageColors(
    background: Color(0xFF111212),
    text: Color(0xFFF6F6F2),
    accent: Color(0xFF94A3B8),
    frame: Color(0xFF285853),
    colorFilter: ColorFilter.matrix(<double>[
      -0.875, 0, 0, 0, 240,
      0, -0.878, 0, 0, 242,
      0, 0, -0.886, 0, 244,
      0, 0, 0, 1, 0,
    ]),
  );

  static const classic = HafiziPageColors(
    background: Color(0xFFFAF7F2),
    text: Color(0xFF181D1A),
    accent: Color(0xFF0F766E),
    frame: Color(0xFF634E25),
  );

  static const midnight = HafiziPageColors(
    background: Color(0xFF111714),
    text: Color(0xFFE4ECE8),
    accent: Color(0xFF94A3B8),
    frame: Color(0xFF285853),
    colorFilter: ColorFilter.matrix(<double>[
      -0.875, 0, 0, 0, 240,
      0, -0.878, 0, 0, 242,
      0, 0, -0.886, 0, 244,
      0, 0, 0, 1, 0,
    ]),
  );

  static const emerald = HafiziPageColors(
    background: Color(0xFF081C15),
    text: Color(0xFFDFF6EB),
    accent: Color(0xFF34D399),
    frame: Color(0xFF1C3B32),
    colorFilter: ColorFilter.matrix(<double>[
      -0.843, 0, 0, 0, 223,
      0, -0.855, 0, 0, 246,
      0, 0, -0.839, 0, 235,
      0, 0, 0, 1, 0,
    ]),
  );

  static const navy = HafiziPageColors(
    background: Color(0xFF0B1528),
    text: Color(0xFFE2ECFA),
    accent: Color(0xFF60A5FA),
    frame: Color(0xFF23395B),
    colorFilter: ColorFilter.matrix(<double>[
      -0.843, 0, 0, 0, 226,
      0, -0.843, 0, 0, 236,
      0, 0, -0.824, 0, 250,
      0, 0, 0, 1, 0,
    ]),
  );

  static const amoled = HafiziPageColors(
    background: Color(0xFF000000),
    text: Color(0xFFF5EAD6),
    accent: Color(0xFFE5B842),
    frame: Color(0xFF2C2A24),
    colorFilter: ColorFilter.matrix(<double>[
      -0.961, 0, 0, 0, 245,
      0, -0.918, 0, 0, 234,
      0, 0, -0.839, 0, 214,
      0, 0, 0, 1, 0,
    ]),
  );

  static HafiziPageColors forTheme(HafiziTheme theme) =>
      switch (theme) {
        HafiziTheme.classic => lightMushaf,
        HafiziTheme.sepia => sepia,
        HafiziTheme.rose => rose,
        HafiziTheme.mint => mint,
        HafiziTheme.midnight => darkMushaf,
        HafiziTheme.emerald => emerald,
        HafiziTheme.navy => navy,
        HafiziTheme.amoled => amoled,
      };

  final Color background;
  final Color text;
  final Color accent;
  final Color frame;
  final ColorFilter? colorFilter;

  SettingsPalette toSettingsPalette() {
    return SettingsPalette(
      background: background,
      card: background,
      selectedCard: accent,
      title: text,
      subtitle: text.withValues(alpha: 0.65),
      accent: accent,
      divider: frame,
      checkForeground: background,
      selectedTitle: background,
      selectedSubtitle: background.withValues(alpha: 0.8),
    );
  }

  @override
  bool operator ==(Object other) =>
      other is HafiziPageColors &&
      other.background == background &&
      other.text == text &&
      other.accent == accent &&
      other.frame == frame &&
      other.colorFilter == colorFilter;

  @override
  int get hashCode => Object.hash(background, text, accent, frame, colorFilter);
}
