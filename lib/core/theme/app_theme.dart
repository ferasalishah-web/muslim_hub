import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:muslim_hub/core/typography/localized_font.dart';

const List<BoxShadow> kSubtleBoxShadow = [
  BoxShadow(
    color: Color(0x0D000000), // black with 5% alpha
    blurRadius: 4,
    offset: Offset(0, 2),
  ),
];

// 041C32
// 04293A
// 064663
// ECB365
const _brandBlueDark = Color(0xff041c32); // Background
const _brandBlueMedium = Color(0xff04293a); // Surface / Container
const _brandBlueLight = Color(0xff064663); // Primary
const _brandLime = Colors.limeAccent; // Accent / Text
const _brandWhite = Color(0xffffffff);

// Emerald Green
const _brandGreenDark = Color(0xff011c11);
const _brandGreenMedium = Color(0xff032d1d);
const _brandGreenLight = Color(0xff0d5236);
const _brandGreenAccent = Color(0xff00ff9d);

// Ocean Teal
const _brandTealDark = Color(0xff001e1d);
const _brandTealMedium = Color(0xff003330);
const _brandTealLight = Color(0xff006064);
const _brandTealAccent = Color(0xff00e5ff);

// Slate Grey
const _brandGreyDark = Color(0xff121212);
const _brandGreyMedium = Color(0xff252525);
const _brandGreyLight = Color(0xFF455A64);
const _brandGreyAccent = Color(0xffcfd8dc);

class AppThemeOption {
  final String name;
  final Color seedColor;
  final Color? primaryOverride;
  final Color? onPrimaryOverride;
  final Color? secondaryOverride;
  final Color? surfaceOverride;
  final Color? onSurfaceOverride;
  final Color? primaryContainerOverride;

  const AppThemeOption({
    required this.name,
    required this.seedColor,
    this.primaryOverride,
    this.onPrimaryOverride,
    this.secondaryOverride,
    this.surfaceOverride,
    this.onSurfaceOverride,
    this.primaryContainerOverride,
  });
}

class AppTheme {
  const AppTheme._();

  static const brandLime = _brandLime;

  static const List<AppThemeOption> availableOptions = [
    AppThemeOption(
      name: 'Slate Grey',
      seedColor: Colors.blueGrey,
      primaryOverride: _brandGreyAccent,
      onPrimaryOverride: _brandGreyDark,
      secondaryOverride: _brandGreyLight,
      surfaceOverride: _brandGreyDark,
      onSurfaceOverride: _brandGreyAccent,
      primaryContainerOverride: _brandGreyMedium,
    ),
    AppThemeOption(
      name: 'Lime & Blue',
      seedColor: _brandBlueDark,
      primaryOverride: _brandLime,
      onPrimaryOverride: _brandBlueDark,
      secondaryOverride: _brandBlueLight,
      surfaceOverride: _brandBlueDark,
      onSurfaceOverride: _brandLime,
      primaryContainerOverride: _brandBlueMedium,
    ),
    AppThemeOption(
      name: 'Emerald Green',
      seedColor: Colors.green,
      primaryOverride: _brandGreenAccent,
      onPrimaryOverride: _brandGreenDark,
      secondaryOverride: _brandGreenLight,
      surfaceOverride: _brandGreenDark,
      onSurfaceOverride: _brandGreenAccent,
      primaryContainerOverride: _brandGreenMedium,
    ),
    AppThemeOption(
      name: 'Ocean Teal',
      seedColor: Colors.teal,
      primaryOverride: _brandTealAccent,
      onPrimaryOverride: _brandTealDark,
      secondaryOverride: _brandTealLight,
      surfaceOverride: _brandTealDark,
      onSurfaceOverride: _brandTealAccent,
      primaryContainerOverride: _brandTealMedium,
    ),
  ];

  static ThemeData getTheme(
    int index, {
    String? languageCode,
    Brightness brightness = Brightness.dark,
  }) {
    final option =
        availableOptions.elementAtOrNull(index) ?? availableOptions[0];
    final isLight = brightness == Brightness.light;
    final colorScheme = isLight
        ? ColorScheme.fromSeed(
            seedColor: const Color(0xFF047857),
            brightness: Brightness.light,
          ).copyWith(
            primary: const Color(0xFF047857),
            onPrimary: Colors.white,
            secondary: const Color(0xFF065F46),
            onSecondary: Colors.white,
            surface: const Color(0xFFFFFFFF),
            onSurface: const Color(0xFF0D251F),
            primaryContainer: const Color(0xFFE8F5E9),
            onPrimaryContainer: const Color(0xFF065F46),
          )
        : ColorScheme.fromSeed(
            seedColor: option.seedColor,
            brightness: Brightness.dark,
            primary: option.primaryOverride,
            onPrimary: option.onPrimaryOverride,
            secondary: option.secondaryOverride,
            onSecondary: _brandWhite,
            surface: option.surfaceOverride,
            onSurface: option.onSurfaceOverride,
          );

    final effectiveTextColor = isLight
        ? colorScheme.onSurface
        : option.onSurfaceOverride ?? colorScheme.onSurface;
    final effectiveBackgroundColor = isLight
        ? const Color(0xFFF8FAF8)
        : option.surfaceOverride ?? colorScheme.surface;
    final effectivePrimaryContainer = isLight
        ? const Color(0xFFFFFFFF)
        : option.primaryContainerOverride ??
              (option.primaryOverride != null
                  ? option.primaryOverride!.withValues(alpha: 0.8)
                  : colorScheme.primaryContainer);

    // Create the HubTheme extension
    final hubTheme = HubTheme(
      bgColor: effectiveBackgroundColor,
      primaryColor: effectivePrimaryContainer,
      secondaryColor: colorScheme.secondary,
      textColor: effectiveTextColor,
    );

    final themeData = ThemeData(
      useMaterial3: true,
      fontFamily: languageCode == 'ur'
          ? urduFontFamily
          : 'Urbanist',
      colorScheme: colorScheme,
      scaffoldBackgroundColor: effectiveBackgroundColor,
      appBarTheme: AppBarTheme(
        iconTheme: IconThemeData(color: effectiveTextColor),
        backgroundColor: hubTheme.primaryColor,
        foregroundColor: effectiveTextColor,
        elevation: 0,
        scrolledUnderElevation: 0,
        titleTextStyle: (languageCode == 'ur')
            ? TextStyle(
                fontFamily: urduFontFamily,
                color: effectiveTextColor,
                fontWeight: FontWeight.w600,
                fontSize: 18,
                height: 1.55,
              )
            : TextStyle(
                fontFamily: 'Urbanist',
                color: effectiveTextColor,
                fontWeight: FontWeight.w500,
                fontSize: 18,
              ),
        systemOverlayStyle: SystemUiOverlayStyle(
          statusBarColor: effectiveBackgroundColor,
          statusBarIconBrightness: isLight ? Brightness.dark : Brightness.light,
          statusBarBrightness: isLight ? Brightness.light : Brightness.dark,
          systemNavigationBarColor: effectiveBackgroundColor,
          systemNavigationBarIconBrightness: isLight
              ? Brightness.dark
              : Brightness.light,
        ),
      ),
      bottomNavigationBarTheme: BottomNavigationBarThemeData(
        backgroundColor: effectiveBackgroundColor,
        selectedItemColor: colorScheme.primary,
        unselectedItemColor: colorScheme.primary.withValues(alpha: 0.5),
        type: BottomNavigationBarType.fixed,
        showSelectedLabels: true,
        showUnselectedLabels: true,
      ),
      cardTheme: CardThemeData(
        color: isLight ? const Color(0xFFFFFFFF) : const Color(0xFF141A18),
        elevation: 0,
        margin: const EdgeInsets.all(8),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(
            color: isLight ? const Color(0x14000000) : const Color(0x1FFFFFFF),
            width: 0.8,
          ),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: effectiveBackgroundColor,
        indicatorColor: colorScheme.primary,
        labelTextStyle: WidgetStatePropertyAll(
          (languageCode == 'ur')
              ? TextStyle(
                  fontFamily: urduFontFamily,
                  color: effectiveTextColor,
                  fontWeight: FontWeight.w500,
                  height: 1.5,
                )
              : TextStyle(
                  fontFamily: 'Urbanist',
                  color: effectiveTextColor,
                  fontWeight: FontWeight.w500,
                ),
        ),
      ),
      listTileTheme: ListTileThemeData(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        titleTextStyle: (languageCode == 'ur')
            ? TextStyle(
                fontFamily: urduFontFamily,
                color: effectiveTextColor,
                fontWeight: FontWeight.w600,
                fontSize: 15,
                height: 1.55,
              )
            : TextStyle(
                fontFamily: 'Urbanist',
                color: effectiveTextColor,
                fontSize: 15,
              ),
        subtitleTextStyle: (languageCode == 'ur')
            ? TextStyle(
                fontFamily: urduFontFamily,
                color: effectiveTextColor,
                fontSize: 12,
                height: 1.55,
              )
            : TextStyle(
                fontFamily: 'Urbanist',
                color: effectiveTextColor,
                fontSize: 12,
              ),
        iconColor: colorScheme.primary,
        textColor: effectiveTextColor,
        tileColor: Colors.transparent,
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: colorScheme.primary,
        foregroundColor: colorScheme.onPrimary,
      ),
      radioTheme: RadioThemeData(
        fillColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return colorScheme.primary;
          }
          return colorScheme.primary.withValues(alpha: 0.5);
        }),
      ),
      tabBarTheme: TabBarThemeData(
        labelColor: colorScheme.primary,
        unselectedLabelColor: colorScheme.primary.withValues(alpha: 0.5),
        indicatorColor: colorScheme.primary,
        dividerColor: Colors.transparent,
      ),
      pageTransitionsTheme: PageTransitionsTheme(
        builders: {
          TargetPlatform.android: PredictiveBackPageTransitionsBuilder(
            fallbackColor: isLight
                ? const Color(0xFFF8FAF8)
                : const Color(0xFF090E0C),
          ),
          TargetPlatform.iOS: const CupertinoPageTransitionsBuilder(),
          TargetPlatform.windows: const FadeUpwardsPageTransitionsBuilder(),
          TargetPlatform.macOS: const CupertinoPageTransitionsBuilder(),
          TargetPlatform.linux: const FadeUpwardsPageTransitionsBuilder(),
        },
      ),
      extensions: [hubTheme],
    );

    final baseTextTheme = (languageCode == 'ur')
        ? themeData.textTheme.apply(fontFamily: urduFontFamily)
        : themeData.textTheme.apply(fontFamily: 'Urbanist');

    return themeData.copyWith(
      textTheme: baseTextTheme.copyWith(
        bodyMedium: baseTextTheme.bodyMedium?.copyWith(
          color: effectiveTextColor,
        ),
        titleMedium: baseTextTheme.titleMedium?.copyWith(
          color: colorScheme.primary, // Titles in Accent/Primary
        ),
        titleLarge: baseTextTheme.titleLarge?.copyWith(
          color: colorScheme.primary,
        ),
      ),
    );
  }
}

class HubTheme extends ThemeExtension<HubTheme> {
  final Color bgColor;
  final Color primaryColor;
  final Color secondaryColor;
  final Color textColor;

  const HubTheme({
    required this.bgColor,
    required this.primaryColor,
    required this.secondaryColor,
    required this.textColor,
  });

  @override
  ThemeExtension<HubTheme> copyWith({
    Color? bgColor,
    Color? primaryColor,
    Color? secondaryColor,
    Color? textColor,
  }) {
    return HubTheme(
      bgColor: bgColor ?? this.bgColor,
      primaryColor: primaryColor ?? this.primaryColor,
      secondaryColor: secondaryColor ?? this.secondaryColor,
      textColor: textColor ?? this.textColor,
    );
  }

  @override
  ThemeExtension<HubTheme> lerp(
    ThemeExtension<HubTheme>? other,
    double t,
  ) {
    if (other is! HubTheme) {
      return this;
    }
    return HubTheme(
      bgColor: Color.lerp(bgColor, other.bgColor, t)!,
      primaryColor: Color.lerp(primaryColor, other.primaryColor, t)!,
      secondaryColor: Color.lerp(secondaryColor, other.secondaryColor, t)!,
      textColor: Color.lerp(textColor, other.textColor, t)!,
    );
  }
}

extension HubThemeX on BuildContext {
  HubTheme get hubTheme => Theme.of(this).extension<HubTheme>()!;
  HubTheme get mainTheme => hubTheme;
}

typedef MuslimHubTheme = HubTheme;
