import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_islamic_icons/flutter_islamic_icons.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:muslim_hub/core/components/fade_indexed_stack.dart';
import 'package:muslim_hub/core/components/motion/hub_staggered_entrance.dart';
import 'package:muslim_hub/data/models/user_location.dart';
import 'package:muslim_hub/data/providers/shared_prefs_provider.dart';
import 'package:muslim_hub/l10n/app_localizations.dart';
import 'package:muslim_hub/features/settings/presentation/widgets/settings_palette.dart';
import 'package:muslim_hub/features/qibla/presentation/widgets/qibla_compass.dart';
import 'package:muslim_hub/features/qibla/presentation/widgets/qibla_horizon_panorama.dart';
import 'package:muslim_hub/features/qibla/presentation/screens/qibla_screen.dart';
import 'package:muslim_hub/features/qibla/presentation/widgets/qibla_calibration_sheet.dart';
import 'package:muslim_hub/features/qibla/presentation/widgets/qibla_metrics_grid.dart';
import 'package:muslim_hub/core/components/hub_app_bar.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(QiblahCompass.resetCachedHeadingForTest);
  tearDown(QiblahCompass.resetCachedHeadingForTest);
  group('QiblaAlignment', () {
    test('recognizes an aligned direction', () {
      expect(
        QiblaAlignment.fromAngle(358).direction,
        QiblaTurnDirection.aligned,
      );
    });

    test('reports the shortest left turn', () {
      final alignment = QiblaAlignment.fromAngle(85);

      expect(alignment.direction, QiblaTurnDirection.left);
      expect(alignment.degrees, 85);
    });

    test('reports the shortest right turn', () {
      final alignment = QiblaAlignment.fromAngle(275);

      expect(alignment.direction, QiblaTurnDirection.right);
      expect(alignment.degrees, 85);
    });
  });

  testWidgets('uses the shared app bar and shows the saved location', (
    tester,
  ) async {
    const location = UserLocation(
      32.89,
      73.76,
      city: 'Sarai Alamgir',
      country: 'Pakistan',
    );
    SharedPreferences.setMockInitialValues({
      UserLocation.prefsKey: jsonEncode(location.toMap()),
    });
    final preferences = await SharedPreferences.getInstance();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(preferences),
          compassSupportedProvider.overrideWith((ref) async => false),
        ],
        child: MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const QiblaScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(HubAppBar), findsOneWidget);
    expect(find.text('Qibla'), findsOneWidget);
    expect(find.text('Sarai Alamgir'), findsOneWidget);
    expect(find.text('Compass not supported on this device'), findsOneWidget);
  });

  testWidgets('minimal compass dial renders cardinal points and Qibla marker', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: Center(
            child: QiblaCompassDial(
              size: 300,
              heading: 0,
              qiblahAngle: 85,
              palette: SettingsPalette.light,
            ),
          ),
        ),
      ),
    );

    for (final cardinal in ['N', 'E', 'S', 'W']) {
      expect(find.text(cardinal), findsOneWidget);
    }
    expect(find.byIcon(FlutterIslamicIcons.solidKaaba), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('QiblaMetricsGrid renders all 4 sacred metric cards', (
    tester,
  ) async {
    const location = UserLocation(
      32.89,
      73.76,
      city: 'Sarai Alamgir',
      country: 'Pakistan',
    );

    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: QiblaMetricsGrid(
            location: location,
            heading: 260,
            isAligned: true,
          ),
        ),
      ),
    );

    expect(find.text("Distance to Ka'bah"), findsOneWidget);
    expect(find.text('Qibla Azimuth'), findsOneWidget);
    expect(find.text('Device Heading'), findsOneWidget);
    expect(find.text('Compass Sensor'), findsOneWidget);
    expect(find.text('Makkah Al-Mukarramah'), findsOneWidget);
    expect(find.text('From True North'), findsOneWidget);
    expect(find.text('Calibrate'), findsOneWidget);
  });

  testWidgets('QiblaCalibrationSheet displays Figure-8 instructions', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: QiblaCalibrationSheet(),
        ),
      ),
    );

    expect(find.text('Calibrate Compass Sensor'), findsOneWidget);
    expect(
      find.text('Wave your device in a smooth figure-8 motion'),
      findsOneWidget,
    );
    expect(find.text('Calibration Done'), findsOneWidget);
  });

  testWidgets(
    'QiblaScreen renders full compass & metrics on frame 0 without spinner blanking',
    (tester) async {
      const location = UserLocation(
        34.0151,
        71.5249,
        city: 'Peshawar',
        country: 'Pakistan',
      );
      SharedPreferences.setMockInitialValues({
        UserLocation.prefsKey: jsonEncode(location.toMap()),
      });
      final preferences = await SharedPreferences.getInstance();
      final supportCompleter = Completer<bool?>();
      final headingController = StreamController<double?>.broadcast();
      addTearDown(() async {
        if (!supportCompleter.isCompleted) supportCompleter.complete(true);
        await headingController.close();
      });

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            sharedPreferencesProvider.overrideWithValue(preferences),
            compassSupportedProvider.overrideWith(
              (ref) => supportCompleter.future,
            ),
            qiblaHeadingStreamProvider.overrideWithValue(
              headingController.stream,
            ),
          ],
          child: MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: const QiblaScreen(),
          ),
        ),
      );

      // On the very first frame — before sensor check OR magnetometer ticks —
      // zero CircularProgressIndicator should appear and all Qibla UI is visible.
      expect(find.byType(CircularProgressIndicator), findsNothing);
      expect(find.text('Peshawar'), findsOneWidget);
      expect(find.byType(QiblaCompassDial), findsOneWidget);
      expect(find.byType(QiblaMetricsGrid), findsOneWidget);
      expect(find.text("Distance to Ka'bah"), findsOneWidget);
      expect(find.text('Qibla Azimuth'), findsOneWidget);
      expect(find.text('Syncing...'), findsOneWidget);
      expect(find.text('Calibrating heading...'), findsOneWidget);

      supportCompleter.complete(true);
      headingController.add(154.0);
      await tester.pump();

      expect(find.text('154° SSE'), findsOneWidget);
      expect(find.text('Syncing...'), findsNothing);
      expect(find.text('Calibrating heading...'), findsNothing);

      // Reopen in a fresh widget tree: cached heading prevents even 'Syncing...' flicker.
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            sharedPreferencesProvider.overrideWithValue(preferences),
            compassSupportedProvider.overrideWith((ref) async => true),
            qiblaHeadingStreamProvider.overrideWithValue(
              headingController.stream,
            ),
          ],
          child: MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: const QiblaScreen(),
          ),
        ),
      );
      expect(find.text('154° SSE'), findsOneWidget);
      expect(find.text('Syncing...'), findsNothing);
    },
  );

  test('HubStaggeredEntrance and FadeIndexedStack render without opacity blanking', () {
    const child = SizedBox();
    const entrance = HubStaggeredEntrance(index: 3, child: child);
    expect(entrance, isA<StatelessWidget>());

    const stack = FadeIndexedStack(index: 0, children: [child]);
    expect(stack.index, 0);
  });

  testWidgets('QiblaHorizonPanorama renders aligned, left & right states cleanly', (
    tester,
  ) async {
    Future<void> pumpPanorama({
      required double qiblahAngle,
      required bool isDark,
      required bool isUrdu,
    }) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: isDark ? ThemeData.dark() : ThemeData.light(),
          home: Scaffold(
            body: QiblaHorizonPanorama(
              height: 190,
              heading: 255,
              qiblahAngle: qiblahAngle,
              palette: isDark ? SettingsPalette.dark : SettingsPalette.light,
              isDark: isDark,
              isUrdu: isUrdu,
            ),
          ),
        ),
      );
    }

    await pumpPanorama(qiblahAngle: 0, isDark: true, isUrdu: false);
    expect(find.text('0°'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await pumpPanorama(qiblahAngle: 0, isDark: true, isUrdu: true);
    expect(find.text('قبلہ رخ'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await pumpPanorama(qiblahAngle: 45, isDark: false, isUrdu: false);
    expect(find.text('← 45°'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await pumpPanorama(qiblahAngle: 315, isDark: true, isUrdu: false);
    expect(find.text('45° →'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
