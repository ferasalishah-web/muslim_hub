import 'dart:convert';
import 'dart:io';

import 'package:adhan/adhan.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:hijri/hijri_calendar.dart';
import 'package:muslim_hub/core/providers/app_settings_notifier.dart';
import 'package:muslim_hub/data/models/hijri_correction.dart';
import 'package:muslim_hub/features/prayer_times/application/prayer_times_provider.dart';
import 'package:muslim_hub/features/prayer_times/application/prayer_notification_content.dart';
import 'package:muslim_hub/features/prayer_times/application/prayer_times_settings.dart';
import 'package:muslim_hub/features/quran/hafizi_quran/data/hafizi_page_cache_manager.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;
import 'package:workmanager/workmanager.dart';

/// Top-level headless Dart background isolate entry point for WorkManager.
/// Must be annotated with `@pragma('vm:entry-point')` so ProGuard/R8 doesn't strip it.
@pragma('vm:entry-point')
void callbackDispatcher() {
  Workmanager().executeTask((taskName, inputData) async {
    try {
      if (kDebugMode) {
        debugPrint('[WorkManager] ⚡ Background isolate woke up for task: $taskName');
      }
      if (taskName == BackgroundPrayerWorker.quran16LineDownloadTask) {
        return await BackgroundPrayerWorker.performBackgroundMushafDownload();
      }
      final success = await BackgroundPrayerWorker.performBackgroundReschedule();
      return success;
    } catch (e, stack) {
      debugPrint('[WorkManager] ❌ Background isolate error: $e\n$stack');
      return false;
    }
  });
}

/// Service that schedules and replenishes exact Adhan alarms in the background,
/// guaranteeing on-time notifications even if the app has not been opened for 7+ days.
class BackgroundPrayerWorker {
  BackgroundPrayerWorker._();

  static const String taskName = 'com.smartailabs.muslim.hub.prayer_reschedule';
  static const String uniqueWorkName = 'prayer_periodic_reschedule_work';
  static const String quran16LineDownloadTask =
      'com.smartailabs.muslim.hub.16_line_download';
  static const String quran16LineWorkName =
      'quran_16_line_offline_download_work';
  static const String quranDownloadPausedPrefKey = 'sixteen_line_download_paused';

  /// Initializes WorkManager and registers a periodic background reschedule job (every 6 hours).
  static Future<void> initialize() async {
    if (kIsWeb || !Platform.isAndroid) return;

    try {
      await Workmanager().initialize(
        callbackDispatcher,
      );

      // Register periodic task every 6 hours (well above Android's 15-minute minimum).
      // Survives reboots and OEM battery kills.
      await Workmanager().registerPeriodicTask(
        uniqueWorkName,
        taskName,
        frequency: const Duration(hours: 6),
        existingWorkPolicy: ExistingPeriodicWorkPolicy.update,
        constraints: Constraints(
          networkType: NetworkType.notRequired,
          requiresBatteryNotLow: false,
          requiresCharging: false,
          requiresDeviceIdle: false,
          requiresStorageNotLow: false,
        ),
        backoffPolicy: BackoffPolicy.linear,
        backoffPolicyDelay: const Duration(minutes: 15),
      );

      if (kDebugMode) {
        debugPrint('[WorkManager] ✅ Background periodic reschedule registered successfully.');
      }
    } catch (e) {
      debugPrint('[WorkManager] ⚠️ Failed to initialize WorkManager: $e');
    }
  }

  /// Triggers a one-off immediate background reschedule if needed.
  static Future<void> triggerImmediateReschedule() async {
    if (kIsWeb || !Platform.isAndroid) return;
    try {
      await Workmanager().registerOneOffTask(
        'immediate_reschedule_${DateTime.now().millisecondsSinceEpoch}',
        taskName,
        constraints: Constraints(
          networkType: NetworkType.notRequired,
        ),
      );
    } catch (e) {
      debugPrint('[WorkManager] One-off task trigger error: $e');
    }
  }

  /// Registers a background WorkManager task to continue downloading missing
  /// 16-Line Mushaf pages if the user leaves or backgrounds the app.
  static Future<void> scheduleMushafOfflineDownload() async {
    if (kIsWeb ||
        !Platform.isAndroid ||
        Platform.environment.containsKey('FLUTTER_TEST')) {
      return;
    }
    try {
      await Workmanager().registerOneOffTask(
        quran16LineWorkName,
        quran16LineDownloadTask,
        existingWorkPolicy: ExistingWorkPolicy.keep,
        constraints: Constraints(
          networkType: NetworkType.connected,
        ),
        backoffPolicy: BackoffPolicy.exponential,
        backoffPolicyDelay: const Duration(seconds: 30),
      );
    } catch (e) {
      debugPrint('[WorkManager] Mushaf download schedule error: $e');
    }
  }

  /// Cancels any queued background 16-Line Mushaf download task.
  static Future<void> cancelMushafOfflineDownload() async {
    if (kIsWeb ||
        !Platform.isAndroid ||
        Platform.environment.containsKey('FLUTTER_TEST')) {
      return;
    }
    try {
      await Workmanager().cancelByUniqueName(quran16LineWorkName);
    } catch (e) {
      debugPrint('[WorkManager] Mushaf download cancel error: $e');
    }
  }

  /// Headless background download loop for 16-Line Mushaf pages (`2..549`).
  static Future<bool> performBackgroundMushafDownload() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      if (prefs.getBool(quranDownloadPausedPrefKey) ?? false) {
        return true;
      }

      const concurrency = 3;
      for (int p = HafiziPageCacheManager.minPageNumber;
          p <= HafiziPageCacheManager.maxPageNumber;
          p += concurrency) {
        await prefs.reload();
        if (prefs.getBool(quranDownloadPausedPrefKey) ?? false) {
          return true;
        }
        final batchEnd = (p + concurrency - 1)
            .clamp(p, HafiziPageCacheManager.maxPageNumber);
        final batch = <int>[
          for (int k = p; k <= batchEnd; k++) k,
        ];
        await Future.wait(
          batch.map((pageNum) async {
            try {
              await HafiziPageCacheManager.getOrDownloadPage(pageNum);
            } catch (_) {
              // Individual page retry will occur on next WorkManager run if needed.
            }
          }),
        );
      }

      final status = await HafiziPageCacheManager.getOfflineStatus();
      return status.isComplete;
    } catch (e) {
      debugPrint('[WorkManager] Mushaf background download error: $e');
      return false;
    }
  }

  /// The self-contained rescheduling routine that runs inside the headless isolate.
  /// No UI or Riverpod dependency is required.
  static Future<bool> performBackgroundReschedule() async {
    // On Android, native AdhanAlarmScheduler, AdhanAlarmReceiver (directBootAware),
    // OfflinePrayerCalculator, and AdhanHealthWorker maintain rolling exact
    // setAlarmClock() schedules and countdown cards without booting a Dart isolate.
    if (!kIsWeb && Platform.isAndroid) {
      return true;
    }
    WidgetsFlutterBinding.ensureInitialized();

    // 1. Configure local timezones
    try {
      tz.initializeTimeZones();
      final timeZoneInfo = await FlutterTimezone.getLocalTimezone();
      tz.setLocalLocation(tz.getLocation(timeZoneInfo.identifier));
    } catch (_) {
      try {
        tz.setLocalLocation(tz.getLocation('Asia/Karachi'));
      } catch (_) {
        tz.setLocalLocation(tz.UTC);
      }
    }

    // 2. Read SharedPreferences
    final prefs = await SharedPreferences.getInstance();

    final locationStr = prefs.getString("prayer_times.last_schedule_location");
    if (locationStr == null || locationStr.isEmpty) {
      return true; // No location saved yet, nothing to schedule
    }

    double? lat;
    double? lng;
    try {
      final locMap = jsonDecode(locationStr) as Map<String, dynamic>;
      lat = (locMap['lat'] as num?)?.toDouble();
      lng = (locMap['lng'] as num?)?.toDouble();
    } catch (_) {
      return true;
    }

    if (lat == null || lng == null) return true;
    final coordinates = Coordinates(lat, lng);

    // 3. Read PrayerTimesSettings
    PrayerTimesSettings settings = PrayerTimesSettings.defaultSettings;
    final settingsStr = prefs.getString("prayer_times_settings");
    if (settingsStr != null && settingsStr.isNotEmpty) {
      try {
        settings = PrayerTimesSettings.fromMap(
          jsonDecode(settingsStr) as Map<String, dynamic>,
        );
      } catch (_) {}
    }

    final anyNotificationEnabled = settings.notificationSettings.values.any((e) => e);
    if (!anyNotificationEnabled) {
      return true;
    }

    // 4. Read Language & Hijri Correction
    AppLanguage language = AppLanguage.en;
    HijriCorrection hijriCorrection = HijriCorrection.none;
    final appSettingsStr = prefs.getString("app_settings");
    if (appSettingsStr != null && appSettingsStr.isNotEmpty) {
      try {
        final appSettings = AppSettings.fromSharedPrefsString(appSettingsStr);
        language = appSettings.language;
        hijriCorrection = appSettings.hijriCorrection;
      } catch (_) {}
    }

    // 5. Initialize FlutterLocalNotificationsPlugin in headless mode
    final localNotifications = FlutterLocalNotificationsPlugin();
    const androidInit = AndroidInitializationSettings('ic_stat_muslim_hub');
    await localNotifications.initialize(
      settings: const InitializationSettings(android: androidInit),
    );

    final androidImpl = localNotifications.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();

    if (androidImpl == null) return true;

    // Verify exact alarm permission before scheduling
    final canExact = await androidImpl.canScheduleExactNotifications() ?? false;
    final scheduleMode = canExact
        ? AndroidScheduleMode.alarmClock
        : AndroidScheduleMode.exactAllowWhileIdle;

    // Ensure channels exist
    await _ensureChannelsExist(androidImpl);

    // 6. Schedule for next 14 days in advance (resilient against extended offline / airplane mode)
    const daysToSchedule = 14;
    final now = DateTime.now();

    final params = calculationParametersFor(settings.prayerCalcMethod);
    params.madhab = madhabFor(
      settings.asrCalculationMethod,
      settings.prayerCalcMethod,
    );
    params.highLatitudeRule = highLatitudeRuleFor(
      settings.highLatitudeAdjustment,
    );
    params.adjustments = PrayerAdjustments(
      fajr: settings.fajrOffset,
      sunrise: settings.sunriseOffset,
      dhuhr: settings.dhuhrOffset,
      asr: settings.asrOffset,
      maghrib: settings.maghribOffset,
      isha: settings.ishaOffset,
    );

    for (int i = 0; i < daysToSchedule; i++) {
      final date = now.add(Duration(days: i));
      final prayerTimes = PrayerTimes(
        coordinates,
        DateComponents(date.year, date.month, date.day),
        params,
      );

      final hijriDate = HijriCalendar.fromDate(
        date.getAdjusted(hijriCorrection),
      );
      final isRamadan = hijriDate.hMonth == 9;

      if (isRamadan) {
        await _scheduleKey(
          localNotifications: localNotifications,
          time: _adjustTime(prayerTimes.fajr, settings),
          key: PrayerNotifKey.suhoor,
          settings: settings,
          language: language,
          dayOffset: i,
          scheduleMode: scheduleMode,
          timeoutDuration: const Duration(minutes: 90),
        );
        await _scheduleKey(
          localNotifications: localNotifications,
          time: _adjustTime(prayerTimes.maghrib, settings),
          key: PrayerNotifKey.iftar,
          settings: settings,
          language: language,
          dayOffset: i,
          scheduleMode: scheduleMode,
          timeoutDuration: const Duration(hours: 2),
        );
      }

      await _scheduleKey(
        localNotifications: localNotifications,
        time: _adjustTime(prayerTimes.fajr, settings),
        key: PrayerNotifKey.fajr,
        settings: settings,
        language: language,
        dayOffset: i,
        scheduleMode: scheduleMode,
        timeoutDuration: prayerTimes.sunrise.difference(prayerTimes.fajr),
      );

      await _scheduleKey(
        localNotifications: localNotifications,
        time: _adjustTime(prayerTimes.sunrise, settings),
        key: PrayerNotifKey.sunrise,
        settings: settings,
        language: language,
        dayOffset: i,
        scheduleMode: scheduleMode,
        timeoutDuration: const Duration(minutes: 45),
      );

      await _scheduleKey(
        localNotifications: localNotifications,
        time: _adjustTime(prayerTimes.dhuhr, settings),
        key: PrayerNotifKey.dhuhr,
        settings: settings,
        language: language,
        dayOffset: i,
        scheduleMode: scheduleMode,
        timeoutDuration: prayerTimes.asr.difference(prayerTimes.dhuhr),
      );

      await _scheduleKey(
        localNotifications: localNotifications,
        time: _adjustTime(prayerTimes.asr, settings),
        key: PrayerNotifKey.asr,
        settings: settings,
        language: language,
        dayOffset: i,
        scheduleMode: scheduleMode,
        timeoutDuration: prayerTimes.maghrib.difference(prayerTimes.asr),
      );

      await _scheduleKey(
        localNotifications: localNotifications,
        time: _adjustTime(prayerTimes.maghrib, settings),
        key: PrayerNotifKey.maghrib,
        settings: settings,
        language: language,
        dayOffset: i,
        scheduleMode: scheduleMode,
        timeoutDuration: prayerTimes.isha.difference(prayerTimes.maghrib),
      );

      await _scheduleKey(
        localNotifications: localNotifications,
        time: _adjustTime(prayerTimes.isha, settings),
        key: PrayerNotifKey.isha,
        settings: settings,
        language: language,
        dayOffset: i,
        scheduleMode: scheduleMode,
        timeoutDuration: const Duration(hours: 4),
      );
    }

    return true;
  }

  static DateTime _adjustTime(DateTime time, PrayerTimesSettings settings) {
    return time.subtract(
      Duration(minutes: settings.notificationTiming.minutesEarlier),
    );
  }

  static Future<void> _scheduleKey({
    required FlutterLocalNotificationsPlugin localNotifications,
    required DateTime time,
    required PrayerNotifKey key,
    required PrayerTimesSettings settings,
    required AppLanguage language,
    required int dayOffset,
    required AndroidScheduleMode scheduleMode,
    Duration? timeoutDuration,
  }) async {
    // ANTI-BURST SAFEGUARD:
    // Never schedule an alarm whose time has already elapsed.
    // This prevents Android from dumping all missed notifications at once when waking up.
    if (time.isBefore(DateTime.now())) {
      return;
    }

    if (settings.notificationSettings[key] != true) {
      return;
    }

    final id = dayOffset * 10 + key.index;
    final title = PrayerNotificationContent.getTitle(key, language, time: time);
    final body = PrayerNotificationContent.getBody(key, language, time: time);

    final sound = settings.getSound(key);
    final assetPath = sound.getAssetPath();

    String? soundForNotification;
    if (sound == NotificationSound.silent) {
      soundForNotification = null;
    } else if (sound == NotificationSound.default_) {
      soundForNotification = '';
    } else {
      soundForNotification = assetPath;
    }

    String? volumeType;
    if (sound == NotificationSound.falahSound) {
      volumeType = settings.getVolumeType(key).name;
    }

    final details = _buildNotificationDetails(
      soundForNotification,
      body,
      volumeType,
      timeoutAfter: timeoutDuration?.inMilliseconds,
    );

    try {
      await localNotifications.zonedSchedule(
        id: id,
        title: title,
        body: body,
        scheduledDate: tz.TZDateTime.from(time, tz.local),
        notificationDetails: details,
        androidScheduleMode: scheduleMode,
        payload: jsonEncode({'route': '/prayer-times/solace', 'prayer': key.name}),
      );
    } catch (e) {
      debugPrint('[WorkManager] Failed to schedule notification id=$id: $e');
    }
  }

  static NotificationDetails _buildNotificationDetails(
    String? soundAsset,
    String body,
    String? volumeType, {
    int? timeoutAfter,
  }) {
    String? androidSound;
    bool playSound = true;
    bool isSilent = false;
    String channelId;
    String channelName;
    AudioAttributesUsage audioAttributesUsage = AudioAttributesUsage.notification;

    if (soundAsset == null) {
      playSound = false;
      isSilent = true;
      androidSound = null;
      channelId = 'prayer_silent_v4';
      channelName = 'Prayer Times - Silent';
    } else if (soundAsset.isEmpty) {
      playSound = true;
      isSilent = false;
      androidSound = null;
      channelId = 'prayer_default_v4';
      channelName = 'Prayer Times - Default';
    } else {
      playSound = true;
      isSilent = false;
      final fileName = soundAsset.split('/').last;
      androidSound = fileName.replaceAll('.mp3', '');
      final volumeSuffix = volumeType == 'alarm' ? '_alarm' : '_notif';
      channelId = 'prayer_adhan_${androidSound}_v4$volumeSuffix';
      channelName = volumeType == 'alarm'
          ? 'Prayer Times - Adhan (Alarm Volume)'
          : 'Prayer Times - Adhan (Notification Volume)';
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
        enableVibration: playSound,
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
    );
  }

  static Future<void> _ensureChannelsExist(
    AndroidFlutterLocalNotificationsPlugin androidImpl,
  ) async {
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
}
