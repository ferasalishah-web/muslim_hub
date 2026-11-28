import 'dart:io' show Platform;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:muslim_hub/core/components/sheets/battery_optimization_guide_sheet.dart';
import 'package:muslim_hub/data/services/battery_optimization_service.dart';
import 'package:muslim_hub/data/services/native_adhan_bridge.dart';
import 'package:muslim_hub/data/services/notification_service.dart';
import 'package:muslim_hub/features/prayer_times/application/prayer_notification_manager.dart';

@immutable
class AdhanReliabilityState {
  const AdhanReliabilityState({
    this.notificationsEnabled = true,
    this.exactAlarmsGranted = true,
    this.batteryUnrestricted = true,
    this.fullScreenIntentGranted = true,
    this.promotedLiveUpdatesSupported = false,
    this.promotedLiveUpdatesGranted = false,
    this.manufacturer = '',
    this.sdkInt = 0,
    this.nextMutedOnce = false,
  });

  final bool notificationsEnabled;
  final bool exactAlarmsGranted;
  final bool batteryUnrestricted;
  final bool fullScreenIntentGranted;
  final bool promotedLiveUpdatesSupported;
  final bool promotedLiveUpdatesGranted;
  final String manufacturer;
  final int sdkInt;
  final bool nextMutedOnce;

  int get passedCount =>
      (notificationsEnabled ? 1 : 0) +
      (exactAlarmsGranted ? 1 : 0) +
      (batteryUnrestricted ? 1 : 0) +
      (fullScreenIntentGranted ? 1 : 0);

  bool get allCorePassed => passedCount == 4;
  bool get coreHealthy => notificationsEnabled && exactAlarmsGranted;

  AdhanReliabilityState copyWith({
    bool? notificationsEnabled,
    bool? exactAlarmsGranted,
    bool? batteryUnrestricted,
    bool? fullScreenIntentGranted,
    bool? promotedLiveUpdatesSupported,
    bool? promotedLiveUpdatesGranted,
    String? manufacturer,
    int? sdkInt,
    bool? nextMutedOnce,
  }) {
    return AdhanReliabilityState(
      notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
      exactAlarmsGranted: exactAlarmsGranted ?? this.exactAlarmsGranted,
      batteryUnrestricted: batteryUnrestricted ?? this.batteryUnrestricted,
      fullScreenIntentGranted:
          fullScreenIntentGranted ?? this.fullScreenIntentGranted,
      promotedLiveUpdatesSupported:
          promotedLiveUpdatesSupported ?? this.promotedLiveUpdatesSupported,
      promotedLiveUpdatesGranted:
          promotedLiveUpdatesGranted ?? this.promotedLiveUpdatesGranted,
      manufacturer: manufacturer ?? this.manufacturer,
      sdkInt: sdkInt ?? this.sdkInt,
      nextMutedOnce: nextMutedOnce ?? this.nextMutedOnce,
    );
  }
}

final adhanReliabilityProvider =
    NotifierProvider<AdhanReliabilityNotifier, AdhanReliabilityState>(
      AdhanReliabilityNotifier.new,
    );

class AdhanReliabilityNotifier extends Notifier<AdhanReliabilityState>
    with WidgetsBindingObserver {
  @override
  AdhanReliabilityState build() {
    final batteryUnrestricted = ref.watch(isBatteryOptimizationIgnoredProvider);
    WidgetsBinding.instance.addObserver(this);
    ref.onDispose(() {
      WidgetsBinding.instance.removeObserver(this);
    });
    Future.microtask(refresh);
    return AdhanReliabilityState(batteryUnrestricted: batteryUnrestricted);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      refresh();
    }
  }

  Future<void> refresh() async {
    final service = ref.read(notificationServiceProvider);
    final bridge = ref.read(nativeAdhanBridgeProvider);
    final diag = await bridge.getReliabilityDiagnostics();
    final isAndroidRuntime =
        !kIsWeb &&
        Platform.isAndroid &&
        !Platform.environment.containsKey('FLUTTER_TEST');

    bool notif = state.notificationsEnabled;
    bool exact = state.exactAlarmsGranted;
    if (diag != null) {
      notif = diag.notificationsEnabled;
      exact = diag.exactAlarmsGranted;
    } else if (isAndroidRuntime) {
      notif = await service.hasPermission();
      exact = await service.hasExactAlarmPermission();
    }

    if (!ref.mounted) return;
    final battery = ref.read(isBatteryOptimizationIgnoredProvider);
    state = state.copyWith(
      notificationsEnabled: notif,
      exactAlarmsGranted: exact,
      batteryUnrestricted: diag?.batteryUnrestricted ?? battery,
      fullScreenIntentGranted: diag?.fullScreenIntentGranted ?? true,
      promotedLiveUpdatesSupported:
          diag?.promotedLiveUpdatesSupported ?? false,
      promotedLiveUpdatesGranted: diag?.promotedLiveUpdatesGranted ?? false,
      manufacturer: diag?.manufacturer ?? '',
      sdkInt: diag?.sdkInt ?? 0,
      nextMutedOnce: diag?.nextMutedOnce ?? false,
    );
  }

  Future<void> fixNextMissingStep(BuildContext context) async {
    final service = ref.read(notificationServiceProvider);
    final bridge = ref.read(nativeAdhanBridgeProvider);
    if (!state.notificationsEnabled) {
      await service.requestPermissions();
    } else if (!state.exactAlarmsGranted) {
      await bridge.requestExactAlarmPermission();
    } else if (!state.batteryUnrestricted) {
      if (context.mounted) showBatteryOptimizationGuideSheet(context);
      return;
    } else if (!state.fullScreenIntentGranted) {
      await bridge.requestFullScreenIntentPermission();
    }
    await refresh();
    await ref
        .read(prayerNotificationManagerProvider)
        .scheduleNotifications(force: true);
  }

  Future<void> requestNotifications() async {
    await ref.read(notificationServiceProvider).requestPermissions();
    await refresh();
  }

  Future<void> requestExactAlarms() async {
    await ref.read(nativeAdhanBridgeProvider).requestExactAlarmPermission();
    await refresh();
  }

  Future<void> requestFullScreenIntent() async {
    await ref
        .read(nativeAdhanBridgeProvider)
        .requestFullScreenIntentPermission();
    await refresh();
  }

  Future<void> openPromotedSettings() async {
    await ref
        .read(nativeAdhanBridgeProvider)
        .openPromotedNotificationSettings();
    await refresh();
  }

  Future<void> toggleMuteNext() async {
    final muted = await ref
        .read(nativeAdhanBridgeProvider)
        .toggleMuteNextPrayer();
    if (!ref.mounted || muted == null) return;
    state = state.copyWith(nextMutedOnce: muted);
  }
}

