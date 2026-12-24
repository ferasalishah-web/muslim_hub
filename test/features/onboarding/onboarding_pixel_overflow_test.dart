import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:muslim_hub/core/providers/app_settings_notifier.dart';
import 'package:muslim_hub/data/models/user_location.dart';
import 'package:muslim_hub/data/providers/shared_prefs_provider.dart';
import 'package:muslim_hub/data/services/notification_service.dart';
import 'package:muslim_hub/features/onboarding/presentation/screens/onboarding_screen.dart';
import 'package:muslim_hub/features/prayer_times/application/user_location_notifier.dart';
import 'package:muslim_hub/l10n/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _TestNotificationService extends NotificationService {
  @override
  Future<void> init() async {}
  @override
  Future<bool?> requestPermissions() async => true;
}

class _TestLocationNotifier extends UserLocationNotifier {
  @override
  build() => null;
  @override
  Future<bool> updateUserLocation() async {
    state = const UserLocation(34.0, 71.5, city: 'Peshawar', country: 'Pakistan', source: UserLocationSource.automatic);
    return true;
  }
  @override
  Future<void> autoRequestLocationIfNeeded() async {
    state = const UserLocation(34.0, 71.5, city: 'Peshawar', country: 'Pakistan', source: UserLocationSource.automatic);
  }
}

@immutable
class _AdditiveTextScaler extends TextScaler {
  const _AdditiveTextScaler(this.base, this.additionalPixels);

  final TextScaler base;
  final double additionalPixels;

  @override
  double scale(double fontSize) =>
      base.scale(fontSize) + additionalPixels;

  @override
  double get textScaleFactor => 1;
}

void main() {
  testWidgets('checks for pixel overflow with additive text scaler and varying widths', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final preferences = await SharedPreferences.getInstance();

    final widths = [320.0, 360.0, 375.0, 390.0, 412.0];

    for (final width in widths) {
      tester.view.physicalSize = Size(width, 700) * 2.0;
      tester.view.devicePixelRatio = 2.0;

      for (final isUrdu in [false, true]) {
        final lang = isUrdu ? AppLanguage.ur : AppLanguage.en;
        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              sharedPreferencesProvider.overrideWithValue(preferences),
              notificationServiceProvider.overrideWithValue(_TestNotificationService()),
              userLocationNotifierProvider.overrideWith(_TestLocationNotifier.new),
            ],
            child: Builder(
              builder: (context) {
                final mediaQuery = MediaQueryData.fromView(tester.view);
                final textScaler = isUrdu
                    ? _AdditiveTextScaler(mediaQuery.textScaler, 6)
                    : mediaQuery.textScaler;

                return MediaQuery(
                  data: mediaQuery.copyWith(textScaler: textScaler),
                  child: MaterialApp(
                    locale: Locale(lang.languageCode),
                    localizationsDelegates: AppLocalizations.localizationsDelegates,
                    supportedLocales: AppLocalizations.supportedLocales,
                    home: OnboardingScreen(key: UniqueKey()),
                  ),
                );
              },
            ),
          ),
        );
        await tester.pump(const Duration(milliseconds: 350));

        // If Urdu, scroll and tap Urdu card
        if (isUrdu) {
          await tester.scrollUntilVisible(
            find.byKey(const ValueKey('onboarding_lang_ur')),
            50,
          );
          await tester.tap(find.byKey(const ValueKey('onboarding_lang_ur')));
          await tester.pump(const Duration(milliseconds: 350));
        }

        // Check Step 1
        expect(tester.takeException(), isNull, reason: 'Step 1 overflow at width $width isUrdu=$isUrdu');

        // Tap Continue to Step 2 (Features)
        await tester.tap(find.text(isUrdu ? 'آگے بڑھیں' : 'Continue'));
        await tester.pump(const Duration(milliseconds: 350));
        expect(tester.takeException(), isNull, reason: 'Step 2 overflow at width $width isUrdu=$isUrdu');

        // Tap Continue to Step 3 (Location)
        await tester.tap(find.text(isUrdu ? 'آگے بڑھیں' : 'Continue'));
        await tester.pump(const Duration(milliseconds: 350));
        expect(tester.takeException(), isNull, reason: 'Step 3 overflow at width $width isUrdu=$isUrdu');

        // Tap Continue to Step 4 (Notifications)
        await tester.tap(find.text(isUrdu ? 'آگے بڑھیں' : 'Continue'));
        await tester.pump(const Duration(milliseconds: 350));
        expect(tester.takeException(), isNull, reason: 'Step 4 overflow at width $width isUrdu=$isUrdu');
      }
    }
  });
}
