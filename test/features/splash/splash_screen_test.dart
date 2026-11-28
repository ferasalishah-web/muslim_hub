import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:muslim_hub/data/providers/shared_prefs_provider.dart';
import 'package:muslim_hub/features/onboarding/presentation/screens/onboarding_screen.dart';
import 'package:muslim_hub/features/splash/presentation/screens/splash_screen.dart';
import 'package:muslim_hub/l10n/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('SplashScreen stays visible until 1200ms and navigates smoothly', (
    tester,
  ) async {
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

    await tester.pump(const Duration(milliseconds: 1100));
    expect(find.byType(SplashScreen), findsOneWidget);
    expect(find.byType(OnboardingScreen), findsNothing);

    await tester.pump(const Duration(milliseconds: 100));
    await tester.pumpAndSettle();
    expect(find.byType(OnboardingScreen), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}

