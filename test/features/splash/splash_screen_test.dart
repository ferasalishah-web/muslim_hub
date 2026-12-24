import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:muslim_hub/data/providers/shared_prefs_provider.dart';
import 'package:muslim_hub/features/onboarding/presentation/screens/onboarding_screen.dart';
import 'package:muslim_hub/features/splash/presentation/screens/splash_screen.dart';
import 'package:muslim_hub/features/splash/presentation/widgets/splash_emblem_halo.dart';
import 'package:muslim_hub/l10n/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets(
    'SplashScreen renders Illuminated Halo without generic progress bar and navigates after displayDuration',
    (tester) async {
      SharedPreferences.setMockInitialValues({'onboarding_completed_v2': false});
      final prefs = await SharedPreferences.getInstance();

      await tester.pumpWidget(
        ProviderScope(
          overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
          child: const MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: SplashScreen(),
          ),
        ),
      );

      expect(find.byType(SplashEmblemHalo), findsOneWidget);
      expect(find.text('Muslim Hub'), findsOneWidget);
      expect(find.text('بِسْمِ اللّٰهِ'), findsOneWidget);
      expect(find.byType(LinearProgressIndicator), findsNothing);

      await tester.pump(const Duration(milliseconds: 750));
      expect(find.byType(SplashScreen), findsOneWidget);
      expect(find.byType(OnboardingScreen), findsNothing);

      await tester.pump(const Duration(milliseconds: 150));
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.byType(OnboardingScreen), findsOneWidget);
      expect(find.byType(SplashScreen), findsNothing);
      expect(tester.takeException(), isNull);
    },
  );
}
