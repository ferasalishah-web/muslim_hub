import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

final nativeAdhanBridgeProvider = Provider<NativeAdhanBridge>((ref) {
  return NativeAdhanBridge();
});

class NativeAdhanAlarmPayload {
  const NativeAdhanAlarmPayload({
    required this.id,
    required this.triggerAtMillis,
    required this.title,
    required this.body,
    required this.soundMode,
    required this.volumeType,
    this.prayerKey = '',
  });

  final int id;
  final int triggerAtMillis;
  final String title;
  final String body;
  final String soundMode; // 'adhan' | 'default' | 'silent'
  final String volumeType; // 'alarm' | 'notification'
  final String prayerKey;

  Map<String, dynamic> toMap() => {
    'id': id,
    'triggerAtMillis': triggerAtMillis,
    'title': title,
    'body': body,
    'soundMode': soundMode,
    'volumeType': volumeType,
    'prayerKey': prayerKey,
  };
}

class NativePrayerRulePayload {
  const NativePrayerRulePayload({
    required this.enabled,
    required this.soundMode,
    required this.volumeType,
  });

  final bool enabled;
  final String soundMode; // 'adhan' | 'default' | 'silent'
  final String volumeType; // 'alarm' | 'notification'

  Map<String, dynamic> toMap() => {
    'enabled': enabled,
    'soundMode': soundMode,
    'volumeType': volumeType,
  };
}

class NativePrayerConfigPayload {
  const NativePrayerConfigPayload({
    required this.hasLocation,
    required this.latitude,
    required this.longitude,
    required this.city,
    required this.country,
    required this.calcMethod,
    required this.madhab,
    required this.highLatRule,
    required this.notificationTimingMinutes,
    required this.hijriCorrectionDays,
    required this.language,
    required this.is24Hour,
    required this.showOngoingNotification,
    required this.rules,
    this.fajrOffset = 0,
    this.sunriseOffset = 0,
    this.dhuhrOffset = 0,
    this.asrOffset = 0,
    this.maghribOffset = 0,
    this.ishaOffset = 0,
  });

  final bool hasLocation;
  final double latitude;
  final double longitude;
  final String city;
  final String country;
  final String calcMethod;
  final String madhab;
  final String highLatRule;
  final int notificationTimingMinutes;
  final int hijriCorrectionDays;
  final String language; // 'en' | 'ur'
  final bool is24Hour;
  final bool showOngoingNotification;
  final Map<String, NativePrayerRulePayload> rules;
  final int fajrOffset;
  final int sunriseOffset;
  final int dhuhrOffset;
  final int asrOffset;
  final int maghribOffset;
  final int ishaOffset;

  Map<String, dynamic> toMap() => {
    'hasLocation': hasLocation,
    'latitude': latitude,
    'longitude': longitude,
    'city': city,
    'country': country,
    'calcMethod': calcMethod,
    'madhab': madhab,
    'highLatRule': highLatRule,
    'notificationTimingMinutes': notificationTimingMinutes,
    'hijriCorrectionDays': hijriCorrectionDays,
    'language': language,
    'is24Hour': is24Hour,
    'showOngoingNotification': showOngoingNotification,
    'fajrOffset': fajrOffset,
    'sunriseOffset': sunriseOffset,
    'dhuhrOffset': dhuhrOffset,
    'asrOffset': asrOffset,
    'maghribOffset': maghribOffset,
    'ishaOffset': ishaOffset,
    'rules': {
      for (final entry in rules.entries) entry.key: entry.value.toMap(),
    },
  };
}

class AdhanReliabilityDiagnostics {
  const AdhanReliabilityDiagnostics({
    required this.notificationsEnabled,
    required this.exactAlarmsGranted,
    required this.batteryUnrestricted,
    required this.fullScreenIntentGranted,
    required this.promotedLiveUpdatesSupported,
    required this.promotedLiveUpdatesGranted,
    required this.manufacturer,
    required this.sdkInt,
    required this.nextMutedOnce,
    required this.hasNativeOfflineConfig,
    this.activeAlarmCount = 0,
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
  final bool hasNativeOfflineConfig;
  final int activeAlarmCount;

  int get passedCount =>
      (notificationsEnabled ? 1 : 0) +
      (exactAlarmsGranted ? 1 : 0) +
      (batteryUnrestricted ? 1 : 0) +
      (fullScreenIntentGranted ? 1 : 0);

  int get totalChecks => 4;
  bool get allCoreChecksPassed => passedCount == totalChecks;

  factory AdhanReliabilityDiagnostics.fromMap(Map<String, dynamic> map) {
    return AdhanReliabilityDiagnostics(
      notificationsEnabled: map['notificationsEnabled'] == true,
      exactAlarmsGranted: map['exactAlarmsGranted'] == true,
      batteryUnrestricted: map['batteryUnrestricted'] == true,
      fullScreenIntentGranted: map['fullScreenIntentGranted'] == true,
      promotedLiveUpdatesSupported: map['promotedLiveUpdatesSupported'] == true,
      promotedLiveUpdatesGranted: map['promotedLiveUpdatesGranted'] == true,
      manufacturer: (map['manufacturer'] as String?) ?? '',
      sdkInt: (map['sdkInt'] as num?)?.toInt() ?? 0,
      nextMutedOnce: map['nextMutedOnce'] == true,
      hasNativeOfflineConfig: map['hasNativeOfflineConfig'] == true,
      activeAlarmCount: (map['activeAlarmCount'] as num?)?.toInt() ?? 0,
    );
  }
}

class NativeAdhanBridge {
  static const MethodChannel _channel = MethodChannel(
    'com.smartailabs.muslim.hub/adhan_alarms',
  );

  bool get _isSupported =>
      !kIsWeb &&
      Platform.isAndroid &&
      !Platform.environment.containsKey('FLUTTER_TEST');

  Future<bool> ensureHealthySchedule() async {
    if (!_isSupported) return false;
    try {
      final result = await _channel.invokeMethod<bool>('ensureHealthySchedule');
      return result ?? false;
    } catch (e) {
      debugPrint('[NativeAdhanBridge] ensureHealthySchedule error: $e');
      return false;
    }
  }

  Future<bool> syncNativeConfig(NativePrayerConfigPayload config) async {
    if (!_isSupported) return false;
    try {
      final result = await _channel.invokeMethod<bool>(
        'syncNativeConfig',
        config.toMap(),
      );
      return result ?? false;
    } catch (e) {
      debugPrint('[NativeAdhanBridge] syncNativeConfig error: $e');
      return false;
    }
  }

  Future<bool> refreshCountdownNotification() async {
    if (!_isSupported) return false;
    try {
      final result = await _channel.invokeMethod<bool>(
        'refreshCountdownNotification',
      );
      return result ?? false;
    } catch (e) {
      debugPrint('[NativeAdhanBridge] refreshCountdownNotification error: $e');
      return false;
    }
  }

  Future<bool> cancelCountdownNotification() async {
    if (!_isSupported) return false;
    try {
      final result = await _channel.invokeMethod<bool>(
        'cancelCountdownNotification',
      );
      return result ?? false;
    } catch (e) {
      debugPrint('[NativeAdhanBridge] cancelCountdownNotification error: $e');
      return false;
    }
  }

  Future<bool?> toggleMuteNextPrayer() async {
    if (!_isSupported) return null;
    try {
      return await _channel.invokeMethod<bool>('toggleMuteNextPrayer');
    } catch (e) {
      debugPrint('[NativeAdhanBridge] toggleMuteNextPrayer error: $e');
      return null;
    }
  }

  Future<AdhanReliabilityDiagnostics?> getReliabilityDiagnostics() async {
    if (!_isSupported) return null;
    try {
      final map = await _channel.invokeMapMethod<String, dynamic>(
        'getReliabilityDiagnostics',
      );
      if (map == null) return null;
      return AdhanReliabilityDiagnostics.fromMap(map);
    } catch (e) {
      debugPrint('[NativeAdhanBridge] getReliabilityDiagnostics error: $e');
      return null;
    }
  }

  Future<bool> requestExactAlarmPermission() async {
    if (!_isSupported) return false;
    try {
      return await _channel.invokeMethod<bool>('requestExactAlarmPermission') ??
          false;
    } catch (e) {
      debugPrint('[NativeAdhanBridge] requestExactAlarmPermission error: $e');
      return false;
    }
  }

  Future<bool> requestFullScreenIntentPermission() async {
    if (!_isSupported) return false;
    try {
      return await _channel.invokeMethod<bool>(
            'requestFullScreenIntentPermission',
          ) ??
          false;
    } catch (e) {
      debugPrint(
        '[NativeAdhanBridge] requestFullScreenIntentPermission error: $e',
      );
      return false;
    }
  }

  Future<bool> openPromotedNotificationSettings() async {
    if (!_isSupported) return false;
    try {
      return await _channel.invokeMethod<bool>(
            'openPromotedNotificationSettings',
          ) ??
          false;
    } catch (e) {
      debugPrint(
        '[NativeAdhanBridge] openPromotedNotificationSettings error: $e',
      );
      return false;
    }
  }

  Future<bool> scheduleAlarms(List<NativeAdhanAlarmPayload> alarms) async {
    if (!_isSupported) return false;
    try {
      final result = await _channel.invokeMethod<bool>(
        'scheduleAlarms',
        alarms.map((a) => a.toMap()).toList(growable: false),
      );
      return result ?? false;
    } catch (e) {
      debugPrint('[NativeAdhanBridge] scheduleAlarms error: $e');
      return false;
    }
  }

  Future<bool> cancelAllAlarms() async {
    if (!_isSupported) return false;
    try {
      final result = await _channel.invokeMethod<bool>('cancelAllAlarms');
      return result ?? false;
    } catch (e) {
      debugPrint('[NativeAdhanBridge] cancelAllAlarms error: $e');
      return false;
    }
  }

  Future<bool> stopAdhan() async {
    if (!_isSupported) return false;
    try {
      final result = await _channel.invokeMethod<bool>('stopAdhan');
      return result ?? false;
    } catch (e) {
      debugPrint('[NativeAdhanBridge] stopAdhan error: $e');
      return false;
    }
  }

  Future<Map<String, dynamic>?> getAdhanPlaybackState() async {
    if (!_isSupported) return null;
    try {
      final raw = await _channel.invokeMapMethod<String, dynamic>(
        'getAdhanPlaybackState',
      );
      return raw;
    } catch (e) {
      debugPrint('[NativeAdhanBridge] getAdhanPlaybackState error: $e');
      return null;
    }
  }

  Future<void> updateHomeWidget({
    required String prayerName,
    required String prayerTime,
    required String subtitle,
  }) async {
    if (!_isSupported) return;
    try {
      await _channel.invokeMethod<bool>('updateHomeWidget', {
        'prayerName': prayerName,
        'prayerTime': prayerTime,
        'subtitle': subtitle,
      });
    } catch (e) {
      debugPrint('[NativeAdhanBridge] updateHomeWidget error: $e');
    }
  }

  Future<bool> scheduleTestAlarm(NativeAdhanAlarmPayload alarm) async {
    if (!_isSupported) return false;
    try {
      final result = await _channel.invokeMethod<bool>(
        'scheduleTestAlarm',
        alarm.toMap(),
      );
      return result ?? false;
    } catch (e) {
      debugPrint('[NativeAdhanBridge] scheduleTestAlarm error: $e');
      return false;
    }
  }
}
