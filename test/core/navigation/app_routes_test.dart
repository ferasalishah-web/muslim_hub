import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:muslim_hub/core/navigation/analytics_screen_names.dart';
import 'package:muslim_hub/core/navigation/app_routes.dart';
import 'package:muslim_hub/features/app_shell/presentation/screens/app_shell_screen.dart';
import 'package:muslim_hub/features/duas/presentation/screens/duas_hub_screen.dart';
import 'package:muslim_hub/features/settings/presentation/screens/settings_screen.dart';
import 'package:muslim_hub/features/settings/presentation/screens/theme_screen.dart';
import 'package:muslim_hub/features/settings/presentation/screens/language_screen.dart';
import 'package:muslim_hub/features/prayer_times/presentation/screens/prayer_times_screen.dart';
import 'package:muslim_hub/features/qibla/presentation/screens/qibla_screen.dart';
import 'package:muslim_hub/features/onboarding/presentation/screens/onboarding_screen.dart';

void main() {
  group('AppRoutes Comprehensive Route Resolution Tests', () {
    test('Resolves Home Screen across multiple encoded and standard variants', () {
      final variants = [
        '/',
        '/home',
        'Home Screen',
        'Home%20Screen',
        'HomeScreen',
        AnalyticsScreenNames.home,
        AppRoutes.root,
        AppRoutes.home,
      ];

      for (final variant in variants) {
        final route = AppRoutes.onGenerateRoute(RouteSettings(name: variant))
            as MaterialPageRoute;
        final widget = route.builder(_MockBuildContext());
        expect(widget, isA<AppShellScreen>(),
            reason: 'Variant "$variant" must resolve to AppShellScreen');
      }
    });

    test('Resolves Duas Hub route', () {
      final route = AppRoutes.onGenerateRoute(
              const RouteSettings(name: AppRoutes.duas))
          as MaterialPageRoute;
      final widget = route.builder(_MockBuildContext());
      expect(widget, isA<DuasHubScreen>());
    });

    test('Resolves Settings Screen by route and screen name', () {
      for (final name in [AppRoutes.settings, 'Settings Screen', 'Settings%20Screen']) {
        final route = AppRoutes.onGenerateRoute(RouteSettings(name: name))
            as MaterialPageRoute;
        final widget = route.builder(_MockBuildContext());
        expect(widget, isA<SettingsScreen>());
      }
    });

    test('Resolves Theme Screen by route and screen name', () {
      for (final name in [AppRoutes.theme, '/theme', 'Theme Screen', 'Theme%20Screen']) {
        final route = AppRoutes.onGenerateRoute(RouteSettings(name: name))
            as MaterialPageRoute;
        final widget = route.builder(_MockBuildContext());
        expect(widget, isA<ThemeScreen>());
      }
    });

    test('Resolves Language Screen by route and screen name', () {
      for (final name in [AppRoutes.language, '/language', 'Language Screen', 'Language%20Screen']) {
        final route = AppRoutes.onGenerateRoute(RouteSettings(name: name))
            as MaterialPageRoute;
        final widget = route.builder(_MockBuildContext());
        expect(widget, isA<LanguageScreen>());
      }
    });

    test('Resolves Prayer Times Screen', () {
      final route = AppRoutes.onGenerateRoute(
              const RouteSettings(name: AppRoutes.prayerTimes))
          as MaterialPageRoute;
      final widget = route.builder(_MockBuildContext());
      expect(widget, isA<PrayerTimesScreen>());
    });

    test('Resolves Qibla Screen', () {
      final route = AppRoutes.onGenerateRoute(
              const RouteSettings(name: AppRoutes.qibla))
          as MaterialPageRoute;
      final widget = route.builder(_MockBuildContext());
      expect(widget, isA<QiblaScreen>());
    });

    test('Resolves Onboarding Screen', () {
      for (final name in [AppRoutes.onboarding, 'Onboarding Screen', 'Onboarding%20Screen']) {
        final route = AppRoutes.onGenerateRoute(RouteSettings(name: name))
            as MaterialPageRoute;
        final widget = route.builder(_MockBuildContext());
        expect(widget, isA<OnboardingScreen>());
      }
    });

    test('Gracefully falls back to AppShellScreen for unknown routes instead of crashing', () {
      final unknownRoutes = [
        '',
        '/unknown-non-existent-route',
        'random_string_12345',
        'Some%20Random%20Page',
      ];

      for (final name in unknownRoutes) {
        final route = AppRoutes.onGenerateRoute(RouteSettings(name: name))
            as MaterialPageRoute;
        final widget = route.builder(_MockBuildContext());
        expect(widget, isA<AppShellScreen>(),
            reason: 'Unknown route "$name" should gracefully load AppShellScreen');
      }
    });
  });
}

class _MockBuildContext implements BuildContext {
  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}
