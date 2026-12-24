import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:muslim_hub/core/components/sheets/battery_optimization_guide_sheet.dart';
import 'package:muslim_hub/data/services/battery_optimization_service.dart';
import 'package:muslim_hub/data/services/native_adhan_bridge.dart';

class _MockBatteryOptimizationService extends BatteryOptimizationService {
  _MockBatteryOptimizationService({this.status = false});

  bool status;
  bool openAutoStartCalled = false;

  @override
  Future<bool> isIgnoringBatteryOptimizations() async => status;

  @override
  Future<bool> requestIgnoreBatteryOptimizations() async {
    status = true;
    return true;
  }

  @override
  Future<bool> openOemAutoStartSettings() async {
    openAutoStartCalled = true;
    return true;
  }

  @override
  Future<bool> openAppDetails() async => true;

  @override
  Future<bool> openBatterySettings() async => true;
}

class _MockNativeAdhanBridge extends NativeAdhanBridge {
  _MockNativeAdhanBridge({this.manufacturer = 'Xiaomi'});

  final String manufacturer;

  @override
  Future<AdhanReliabilityDiagnostics?> getReliabilityDiagnostics() async {
    return AdhanReliabilityDiagnostics(
      notificationsEnabled: true,
      exactAlarmsGranted: true,
      batteryUnrestricted: false,
      fullScreenIntentGranted: true,
      promotedLiveUpdatesSupported: false,
      promotedLiveUpdatesGranted: false,
      manufacturer: manufacturer,
      sdkInt: 34,
      nextMutedOnce: false,
      hasNativeOfflineConfig: true,
    );
  }
}

Widget _sheet({
  required BatteryOptimizationService service,
  required NativeAdhanBridge bridge,
}) {
  return ProviderScope(
    overrides: [
      batteryOptimizationServiceProvider.overrideWithValue(service),
      nativeAdhanBridgeProvider.overrideWithValue(bridge),
    ],
    child: const MaterialApp(
      home: Scaffold(body: BatteryOptimizationGuideSheet()),
    ),
  );
}

void main() {
  group('BatteryOptimizationGuideSheet Widget Tests', () {
    testWidgets('un-whitelisted device shows the battery step and opens the '
        'exemption request', (tester) async {
      final service = _MockBatteryOptimizationService(status: false);

      await tester.pumpWidget(
        _sheet(service: service, bridge: _MockNativeAdhanBridge()),
      );
      await tester.pumpAndSettle();

      expect(find.text('Background Adhan'), findsOneWidget);
      expect(find.text('Step 1 of 2'), findsOneWidget);
      expect(find.text('1. Allow Background Battery'), findsOneWidget);

      expect(find.text('2. Turn On Auto-Start'), findsNothing);
      expect(find.byIcon(Icons.verified_rounded), findsNothing);

      await tester.tap(find.text('Allow Background'));
      await tester.pumpAndSettle();

      expect(service.status, isTrue);
      expect(tester.takeException(), isNull);
    });

    testWidgets('whitelisted OEM device shows the auto-start step with the '
        'device-specific hint, then confirms into the protected state', (
      tester,
    ) async {
      final service = _MockBatteryOptimizationService(status: true);

      await tester.pumpWidget(
        _sheet(service: service, bridge: _MockNativeAdhanBridge()),
      );
      await tester.pumpAndSettle();

      expect(find.text('1. Allow Background Battery'), findsNothing);
      expect(find.text('2. Turn On Auto-Start'), findsOneWidget);
      expect(
        find.text('Find "Muslim Hub" & switch it ON'),
        findsOneWidget,
      );
      expect(
        find.text('On the next screen, turn ON Autostart for "Muslim Hub".'),
        findsOneWidget,
      );

      await tester.tap(find.text('Open Auto-Start'));
      await tester.pumpAndSettle();
      expect(service.openAutoStartCalled, isTrue);

      await tester.tap(find.text("I've Enabled Auto-Start"));
      await tester.pumpAndSettle();

      // All steps cleared -> protected state.
      expect(find.byIcon(Icons.verified_rounded), findsOneWidget);
      expect(find.text('All set for on-time Adhan'), findsOneWidget);
      expect(find.textContaining('Adhan is protected!'), findsOneWidget);
      expect(find.text('Done'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('whitelisted non-OEM device goes straight to protected state', (
      tester,
    ) async {
      final service = _MockBatteryOptimizationService(status: true);

      await tester.pumpWidget(
        _sheet(
          service: service,
          bridge: _MockNativeAdhanBridge(manufacturer: 'Samsung'),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('All set for on-time Adhan'), findsOneWidget);
      expect(find.textContaining('Adhan is protected!'), findsOneWidget);
      expect(find.text('2. Turn On Auto-Start'), findsNothing);
      expect(find.text('Done'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });
}