import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:muslim_hub/core/components/sheets/battery_optimization_guide_sheet.dart';
import 'package:muslim_hub/data/services/battery_optimization_service.dart';
import 'package:muslim_hub/data/services/native_adhan_bridge.dart';

class _MockBatteryOptimizationService extends BatteryOptimizationService {
  final bool initialStatus;
  bool openBatteryCalled = false;
  bool openDetailsCalled = false;
  bool openAutoStartCalled = false;

  _MockBatteryOptimizationService({this.initialStatus = false});

  @override
  Future<bool> isIgnoringBatteryOptimizations() async => initialStatus;

  @override
  Future<bool> openBatterySettings() async {
    openBatteryCalled = true;
    return true;
  }

  @override
  Future<bool> openAppDetails() async {
    openDetailsCalled = true;
    return true;
  }

  @override
  Future<bool> openOemAutoStartSettings() async {
    openAutoStartCalled = true;
    return true;
  }
}

class _MockNativeAdhanBridge extends NativeAdhanBridge {
  @override
  Future<AdhanReliabilityDiagnostics?> getReliabilityDiagnostics() async {
    return const AdhanReliabilityDiagnostics(
      notificationsEnabled: true,
      exactAlarmsGranted: true,
      batteryUnrestricted: false,
      fullScreenIntentGranted: true,
      promotedLiveUpdatesSupported: false,
      promotedLiveUpdatesGranted: false,
      manufacturer: 'Xiaomi',
      sdkInt: 34,
      nextMutedOnce: false,
      hasNativeOfflineConfig: true,
    );
  }
}

void main() {
  group('BatteryOptimizationGuideSheet Widget Tests', () {
    testWidgets('renders un-whitelisted state with OEM auto-start & battery steps', (
      tester,
    ) async {
      final mockService = _MockBatteryOptimizationService(initialStatus: false);

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            batteryOptimizationServiceProvider.overrideWithValue(mockService),
            nativeAdhanBridgeProvider.overrideWithValue(_MockNativeAdhanBridge()),
          ],
          child: const MaterialApp(
            home: Scaffold(
              body: BatteryOptimizationGuideSheet(),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Background Adhan & Battery'), findsOneWidget);
      expect(find.byIcon(Icons.warning_amber_rounded), findsOneWidget);

      expect(find.text('Direct App Info (Recommended)'), findsOneWidget);
      expect(find.text('Open Muslim Hub App Info'), findsOneWidget);

      expect(find.text('Device Auto-Start Manager'), findsOneWidget);
      expect(find.text('Open Auto-Start / Background'), findsOneWidget);
      expect(find.textContaining('Xiaomi / Redmi'), findsOneWidget);

      expect(find.text('System Battery Optimization List'), findsOneWidget);
      expect(find.byIcon(Icons.help_outline_rounded), findsOneWidget);

      await tester.tap(find.text('Open Auto-Start / Background'));
      await tester.pump();
      expect(mockService.openAutoStartCalled, isTrue);
    });

    testWidgets('renders whitelisted protected state with OEM check tip', (tester) async {
      final mockService = _MockBatteryOptimizationService(initialStatus: true);

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            batteryOptimizationServiceProvider.overrideWithValue(mockService),
            nativeAdhanBridgeProvider.overrideWithValue(_MockNativeAdhanBridge()),
          ],
          child: const MaterialApp(
            home: Scaffold(
              body: BatteryOptimizationGuideSheet(),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byIcon(Icons.verified_user_rounded), findsOneWidget);
      expect(find.text('0-delay Adhan alerts guaranteed'), findsOneWidget);
      expect(find.text('Check OEM Auto-Start Settings'), findsOneWidget);
    });
  });
}
