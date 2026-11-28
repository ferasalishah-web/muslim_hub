import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

final batteryOptimizationServiceProvider = Provider<BatteryOptimizationService>((ref) {
  return const BatteryOptimizationService();
});

/// Riverpod provider for reactive battery optimization whitelist status.
final isBatteryOptimizationIgnoredProvider =
    NotifierProvider<BatteryOptimizationNotifier, bool>(
  BatteryOptimizationNotifier.new,
);

class BatteryOptimizationNotifier extends Notifier<bool> with WidgetsBindingObserver {
  @override
  bool build() {
    WidgetsBinding.instance.addObserver(this);
    ref.onDispose(() {
      WidgetsBinding.instance.removeObserver(this);
    });
    checkStatus();
    return false;
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      checkStatus();
    }
  }

  Future<void> checkStatus() async {
    final service = ref.read(batteryOptimizationServiceProvider);
    final status = await service.isIgnoringBatteryOptimizations();
    state = status;
  }

  Future<bool> requestExemption() async {
    final service = ref.read(batteryOptimizationServiceProvider);
    final success = await service.requestIgnoreBatteryOptimizations();
    await checkStatus();
    return success;
  }

  Future<bool> openAppDetails() async {
    final service = ref.read(batteryOptimizationServiceProvider);
    final success = await service.openAppDetails();
    await checkStatus();
    return success;
  }

  Future<bool> openBatterySettings() async {
    final service = ref.read(batteryOptimizationServiceProvider);
    final success = await service.openBatterySettings();
    await checkStatus();
    return success;
  }

  Future<bool> openOemAutoStartSettings() async {
    final service = ref.read(batteryOptimizationServiceProvider);
    final success = await service.openOemAutoStartSettings();
    await checkStatus();
    return success;
  }
}

class BatteryOptimizationService {
  static const MethodChannel _channel =
      MethodChannel('com.smartailabs.muslim.hub/battery_optimization');

  const BatteryOptimizationService();

  /// Returns true if Muslim Hub is already exempt from battery optimization
  /// (i.e. already in the 'Not Optimized' whitelist).
  Future<bool> isIgnoringBatteryOptimizations() async {
    if (kIsWeb || !Platform.isAndroid) return true;
    try {
      final result = await _channel.invokeMethod<bool>('isIgnoringBatteryOptimizations');
      return result ?? false;
    } on PlatformException catch (e) {
      debugPrint('[BatteryOpt] isIgnoringBatteryOptimizations error: $e');
      return false;
    } catch (_) {
      return false;
    }
  }

  /// Opens the Android Battery Optimization settings list.
  Future<bool> requestIgnoreBatteryOptimizations() async {
    if (kIsWeb || !Platform.isAndroid) return true;
    try {
      final result = await _channel.invokeMethod<bool>('requestIgnoreBatteryOptimizations');
      return result ?? false;
    } on PlatformException catch (e) {
      debugPrint('[BatteryOpt] requestIgnoreBatteryOptimizations error: $e');
      return false;
    } catch (_) {
      return false;
    }
  }

  /// Opens Muslim Hub's App Info directly (Settings -> App Info -> Muslim Hub).
  Future<bool> openAppDetails() async {
    if (kIsWeb || !Platform.isAndroid) return false;
    try {
      final result = await _channel.invokeMethod<bool>('openAppDetails');
      return result ?? false;
    } on PlatformException catch (e) {
      debugPrint('[BatteryOpt] openAppDetails error: $e');
      return false;
    } catch (_) {
      return false;
    }
  }

  /// Opens OEM Auto-Start / Background App Manager (Xiaomi, Oppo, Vivo, Samsung, Huawei, Transsion),
  /// falling back to App Info when unavailable.
  Future<bool> openOemAutoStartSettings() async {
    if (kIsWeb || !Platform.isAndroid) return false;
    try {
      final result = await _channel.invokeMethod<bool>('openOemAutoStartSettings');
      return result ?? false;
    } on PlatformException catch (e) {
      debugPrint('[BatteryOpt] openOemAutoStartSettings error: $e');
      return false;
    } catch (_) {
      return false;
    }
  }

  /// Opens the generic system battery optimization list as an alternative.
  Future<bool> openBatterySettings() async {
    if (kIsWeb || !Platform.isAndroid) return false;
    try {
      final result = await _channel.invokeMethod<bool>('openBatterySettings');
      return result ?? false;
    } on PlatformException catch (e) {
      debugPrint('[BatteryOpt] openBatterySettings error: $e');
      return false;
    } catch (_) {
      return false;
    }
  }
}
