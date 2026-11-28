import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:muslim_hub/core/navigation/app_router.dart';
import 'package:muslim_hub/core/navigation/app_routes.dart';
import 'package:muslim_hub/data/services/native_adhan_bridge.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

final notificationServiceProvider = Provider<NotificationService>((ref) {
  return NotificationService();
});

class NotificationService {
  final FlutterLocalNotificationsPlugin _flutterLocalNotificationsPlugin =
      FlutterLocalNotificationsPlugin();

  bool _isInitialized = false;

  Future<void> init() async {
    if (_isInitialized || kIsWeb) return;

    await _configureLocalTimeZone();

    const AndroidInitializationSettings initializationSettingsAndroid =
        AndroidInitializationSettings('ic_stat_muslim_hub');

    final DarwinInitializationSettings initializationSettingsDarwin =
        DarwinInitializationSettings(
          requestAlertPermission: false,
          requestBadgePermission: false,
          requestSoundPermission: false,
        );

    final InitializationSettings initializationSettings =
        InitializationSettings(
          android: initializationSettingsAndroid,
          iOS: initializationSettingsDarwin,
          macOS: initializationSettingsDarwin,
        );

    await _flutterLocalNotificationsPlugin.initialize(
      settings: initializationSettings,
      onDidReceiveNotificationResponse: (details) {
        final payload = details.payload;
        if (payload != null && payload.isNotEmpty) {
          try {
            final data = jsonDecode(payload);
            if (data is Map && data['route'] != null) {
              navigatorKey.currentState?.pushNamed(
                data['route'] as String,
                arguments: data['args'],
              );
              return;
            }
          } catch (_) {}
        }
        navigatorKey.currentState?.pushNamed(AppRoutes.prayerSolace);
      },
    );

    if (Platform.isAndroid) {
      await _createNotificationChannels();
    }

    _isInitialized = true;
  }

  Future<void> _createNotificationChannels() async {
    final androidImpl = _flutterLocalNotificationsPlugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();
    if (androidImpl == null) return;

    final channels = <AndroidNotificationChannel>[
      const AndroidNotificationChannel(
        'prayer_adhan_azan1_v4_alarm',
        'Prayer Times - Adhan (Alarm Volume)',
        description: 'Full Adhan alarm notification for prayer times',
        importance: Importance.max,
        playSound: true,
        sound: RawResourceAndroidNotificationSound('azan1'),
        audioAttributesUsage: AudioAttributesUsage.alarm,
        enableVibration: true,
      ),
      const AndroidNotificationChannel(
        'prayer_adhan_azan1_v4_notif',
        'Prayer Times - Adhan (Notification Volume)',
        description: 'Adhan notification for prayer times',
        importance: Importance.max,
        playSound: true,
        sound: RawResourceAndroidNotificationSound('azan1'),
        audioAttributesUsage: AudioAttributesUsage.notification,
        enableVibration: true,
      ),
      const AndroidNotificationChannel(
        'prayer_default_v4',
        'Prayer Times - Default',
        description: 'Default sound notification for prayer times',
        importance: Importance.max,
        playSound: true,
        enableVibration: true,
      ),
      const AndroidNotificationChannel(
        'prayer_silent_v4',
        'Prayer Times - Silent',
        description: 'Silent notification for prayer times',
        importance: Importance.low,
        playSound: false,
        enableVibration: false,
      ),
    ];

    for (final channel in channels) {
      await androidImpl.createNotificationChannel(channel);
    }
  }

  Future<void> _configureLocalTimeZone() async {
    if (kIsWeb) return;
    try {
      tz.initializeTimeZones();
      final timeZoneInfo = await FlutterTimezone.getLocalTimezone();
      final String timeZoneName = timeZoneInfo.identifier;
      try {
        tz.setLocalLocation(tz.getLocation(timeZoneName));
        return;
      } catch (locErr) {
        debugPrint('[Notif] tz.getLocation($timeZoneName) failed: $locErr');
      }
    } catch (e) {
      debugPrint('[Notif] Timezone config fallback: $e');
    }

    // Offline / Fallback Resolution:
    // Match the device's actual current local offset against tz database
    try {
      final currentOffset = DateTime.now().timeZoneOffset;
      for (final loc in tz.timeZoneDatabase.locations.values) {
        if (loc.currentTimeZone.offset == currentOffset) {
          tz.setLocalLocation(loc);
          debugPrint('[Notif] Matched local timezone by offset: ${loc.name} ($currentOffset)');
          return;
        }
      }
    } catch (_) {}

    // Final failsafe
    try {
      tz.setLocalLocation(tz.getLocation('Asia/Karachi'));
    } catch (_) {
      tz.setLocalLocation(tz.UTC);
    }
  }

  Future<bool?> requestPermissions() async {
    if (kIsWeb) return false;
    if (Platform.isIOS || Platform.isMacOS) {
      return await _flutterLocalNotificationsPlugin
          .resolvePlatformSpecificImplementation<
            IOSFlutterLocalNotificationsPlugin
          >()
          ?.requestPermissions(alert: true, badge: true, sound: true);
    } else if (Platform.isAndroid) {
      final AndroidFlutterLocalNotificationsPlugin? androidImplementation =
          _flutterLocalNotificationsPlugin
              .resolvePlatformSpecificImplementation<
                AndroidFlutterLocalNotificationsPlugin
              >();

      // Request notification permission
      final granted = await androidImplementation
          ?.requestNotificationsPermission();

      // Also request exact alarm permission (required on Android 12+)
      await androidImplementation?.requestExactAlarmsPermission();

      return granted;
    }
    return false;
  }

  Future<bool> hasExactAlarmPermission() async {
    if (kIsWeb) return false;
    try {
      if (Platform.isAndroid) {
        return await _flutterLocalNotificationsPlugin
                .resolvePlatformSpecificImplementation<
                  AndroidFlutterLocalNotificationsPlugin
                >()
                ?.canScheduleExactNotifications() ??
            false;
      }
      return true; // Not required on iOS/macOS
    } catch (_) {
      return false;
    }
  }

  Future<void> requestExactAlarmPermission() async {
    if (kIsWeb || !Platform.isAndroid) return;
    try {
      final androidImpl = _flutterLocalNotificationsPlugin
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >();
      await androidImpl?.requestExactAlarmsPermission();
    } catch (e) {
      debugPrint('[Notif] requestExactAlarmsPermission error: $e');
    }
  }

  Future<bool> hasPermission() async {
    try {
      if (Platform.isIOS || Platform.isMacOS) {
        final settings = await _flutterLocalNotificationsPlugin
            .resolvePlatformSpecificImplementation<
              IOSFlutterLocalNotificationsPlugin
            >()
            ?.checkPermissions();
        return settings?.isEnabled ?? false;
      } else if (Platform.isAndroid) {
        return await _flutterLocalNotificationsPlugin
                .resolvePlatformSpecificImplementation<
                  AndroidFlutterLocalNotificationsPlugin
                >()
                ?.areNotificationsEnabled() ??
            false;
      }
    } catch (_) {}
    return false;
  }

  Future<void> scheduleNotification({
    required int id,
    required String title,
    required String body,
    required DateTime scheduledDate,
    String? payload,
    String? soundAsset,
    String? volumeType,
    int? timeoutAfter,
  }) async {
    // Determine the schedule mode — prioritize alarmClock on Android so alarms
    // wake the device from Doze, survive airplane mode, and bypass manufacturer throttling.
    var scheduleMode = AndroidScheduleMode.exactAllowWhileIdle;

    if (Platform.isAndroid) {
      final androidImpl = _flutterLocalNotificationsPlugin
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >();
      final canScheduleExact =
          await androidImpl?.canScheduleExactNotifications() ?? false;
      if (canScheduleExact) {
        scheduleMode = AndroidScheduleMode.alarmClock;
      } else {
        // Failsafe: exactAllowWhileIdle fallback when SCHEDULE_EXACT_ALARM is not granted.
        scheduleMode = AndroidScheduleMode.exactAllowWhileIdle;
      }
    }

    // Build notification details based on sound type and volume type
    final notificationDetails = _buildNotificationDetails(
      soundAsset,
      body,
      volumeType,
      timeoutAfter: timeoutAfter,
    );

    try {
      await _flutterLocalNotificationsPlugin.zonedSchedule(
        id: id,
        title: title,
        body: body,
        scheduledDate: tz.TZDateTime.from(scheduledDate, tz.local),
        notificationDetails: notificationDetails,
        androidScheduleMode: scheduleMode,
        payload: payload,
      );
    } catch (e) {
      debugPrint('[Notif] zonedSchedule ($scheduleMode) failed: $e, falling back to exactAllowWhileIdle/inexact');
      try {
        await _flutterLocalNotificationsPlugin.zonedSchedule(
          id: id,
          title: title,
          body: body,
          scheduledDate: tz.TZDateTime.from(scheduledDate, tz.local),
          notificationDetails: notificationDetails,
          androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
          payload: payload,
        );
      } catch (_) {
        await _flutterLocalNotificationsPlugin.zonedSchedule(
          id: id,
          title: title,
          body: body,
          scheduledDate: tz.TZDateTime.from(scheduledDate, tz.local),
          notificationDetails: notificationDetails,
          androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
          payload: payload,
        );
      }
    }
  }

  /// Build notification details with appropriate channel for each sound type
  NotificationDetails _buildNotificationDetails(
    String? soundAsset,
    String body,
    String? volumeType, {
    int? timeoutAfter,
  }) {
    // Determine sound configuration
    String? androidSound;
    bool playSound = true;
    bool isSilent = false;
    String channelId;
    String channelName;
    AudioAttributesUsage audioAttributesUsage =
        AudioAttributesUsage.notification;

    if (soundAsset == null) {
      // Silent mode - respects device silent/do not disturb
      playSound = false;
      isSilent = true;
      androidSound = null;
      channelId = 'prayer_silent_v4';
      channelName = 'Prayer Times - Silent';
    } else if (soundAsset.isEmpty) {
      // Default sound - uses system default notification sound
      playSound = true;
      isSilent = false;
      androidSound = null;
      channelId = 'prayer_default_v4';
      channelName = 'Prayer Times - Default';
    } else {
      // Custom sound (Salah Sound / Adhan)
      playSound = true;
      isSilent = false;
      final fileName = soundAsset.split('/').last;
      androidSound = fileName.replaceAll('.mp3', '');
      // Include volume type in channel ID to separate notification and alarm channels
      final volumeSuffix = volumeType == 'alarm' ? '_alarm' : '_notif';
      channelId = 'prayer_adhan_${androidSound}_v4$volumeSuffix';
      channelName = volumeType == 'alarm'
          ? 'Prayer Times - Adhan (Alarm Volume)'
          : 'Prayer Times - Adhan (Notification Volume)';
      // Use specified volume type or default to alarm volume for Adhan
      audioAttributesUsage = volumeType == 'notification'
          ? AudioAttributesUsage.notification
          : AudioAttributesUsage.alarm;
    }

    final hasAdhanSound = soundAsset != null && soundAsset.isNotEmpty;

    return NotificationDetails(
      android: AndroidNotificationDetails(
        channelId,
        channelName,
        channelDescription: 'Notifications for prayer times',
        importance: Importance.max,
        priority: Priority.max,
        playSound: playSound,
        silent: isSilent,
        sound: androidSound != null
            ? RawResourceAndroidNotificationSound(androidSound)
            : null,
        enableVibration: playSound, // Vibrate only when sound is enabled
        audioAttributesUsage: audioAttributesUsage,
        category: AndroidNotificationCategory.alarm,
        visibility: NotificationVisibility.public,
        fullScreenIntent: hasAdhanSound,
        actions: hasAdhanSound
            ? [
                const AndroidNotificationAction(
                  'stop_adhan',
                  'Stop Adhan',
                  cancelNotification: true,
                  showsUserInterface: true,
                ),
              ]
            : null,
        color: const Color(0xFF055C43),
        icon: 'ic_stat_muslim_hub',
        largeIcon: const DrawableResourceAndroidBitmap('@mipmap/ic_launcher'),
        ticker: 'Prayer Time',
        channelAction: AndroidNotificationChannelAction.createIfNotExists,
        styleInformation: BigTextStyleInformation(body),
        timeoutAfter: timeoutAfter,
      ),
      iOS: DarwinNotificationDetails(
        presentSound: playSound,
        sound: soundAsset != null && soundAsset.isNotEmpty
            ? soundAsset.split('/').last
            : null,
      ),
    );
  }

  Future<void> showNotification({
    required int id,
    required String title,
    required String body,
    String? soundAsset,
    String? volumeType,
  }) async {
    // Build notification details with appropriate channel for each sound type
    final notificationDetails = _buildNotificationDetails(
      soundAsset,
      body,
      volumeType,
    );

    await _flutterLocalNotificationsPlugin.show(
      id: id,
      title: title,
      body: body,
      notificationDetails: notificationDetails,
    );
  }

  /// Schedules a test notification to ring after [delaySeconds] (defaults to 5 seconds).
  /// Uses the exact background [zonedSchedule] pipeline to verify Adhan audio playback.
  Future<void> scheduleTestNotification({
    required String prayerName,
    String? soundAsset,
    String? volumeType,
    int delaySeconds = 5,
  }) async {
    final now = DateTime.now();
    final testDate = now.add(Duration(seconds: delaySeconds));

    if (!kIsWeb &&
        Platform.isAndroid &&
        !Platform.environment.containsKey('FLUTTER_TEST')) {
      final soundMode = soundAsset == null
          ? 'silent'
          : (soundAsset.isEmpty ? 'default' : 'adhan');
      final handled = await NativeAdhanBridge().scheduleTestAlarm(
        NativeAdhanAlarmPayload(
          id: 9999,
          triggerAtMillis: testDate.millisecondsSinceEpoch,
          title: 'Adhan Test: $prayerName',
          body: 'Allahu Akbar Allahu Akbar — Exact Adhan is working!',
          soundMode: soundMode,
          volumeType: volumeType ?? 'alarm',
        ),
      );
      if (handled) return;
    }

    var scheduleMode = AndroidScheduleMode.exactAllowWhileIdle;
    if (Platform.isAndroid) {
      final androidImpl = _flutterLocalNotificationsPlugin
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >();
      final canScheduleExact =
          await androidImpl?.canScheduleExactNotifications() ?? false;
      if (canScheduleExact) {
        scheduleMode = AndroidScheduleMode.alarmClock;
      } else {
        scheduleMode = AndroidScheduleMode.exactAllowWhileIdle;
      }
    }

    final notificationDetails = _buildNotificationDetails(
      soundAsset ?? 'assets/sounds/azan1.mp3',
      'Test notification for $prayerName — Adhan audio test.',
      volumeType ?? 'alarm',
      timeoutAfter: 300000, // 5 minutes timeout for test notification
    );

    await _flutterLocalNotificationsPlugin.zonedSchedule(
      id: 9999,
      title: 'Adhan Test: $prayerName',
      body: 'Allahu Akbar Allahu Akbar — Adhan is working!',
      scheduledDate: tz.TZDateTime.from(testDate, tz.local),
      notificationDetails: notificationDetails,
      androidScheduleMode: scheduleMode,
    );
  }

  /// Cancels a list of stale notification IDs from the tray.
  Future<void> cancelStalePrayerNotifications(List<int> ids) async {
    for (final id in ids) {
      await cancel(id);
    }
  }

  Future<void> cancelAll() async {
    try {
      await _flutterLocalNotificationsPlugin.cancelAll();
    } catch (e) {
      debugPrint('[Notif] cancelAll skipped or failed: $e');
    }
  }

  Future<void> cancel(int id) async {
    try {
      await _flutterLocalNotificationsPlugin.cancel(id: id);
    } catch (e) {
      debugPrint('[Notif] cancel skipped or failed: $e');
    }
  }
}
