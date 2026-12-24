import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;

import 'package:adhan/adhan.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:hijri/hijri_calendar.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:muslim_hub/core/providers/app_settings_notifier.dart';
import 'package:muslim_hub/core/storage/app_prefs.dart';
import 'package:muslim_hub/data/models/hijri_correction.dart';
import 'package:muslim_hub/data/models/user_location.dart';
import 'package:muslim_hub/data/providers/shared_prefs_provider.dart';
import 'package:muslim_hub/data/services/foreground_prayer_service.dart';
import 'package:muslim_hub/data/services/native_adhan_bridge.dart';
import 'package:muslim_hub/data/services/notification_service.dart';
import 'package:muslim_hub/features/prayer_times/application/prayer_times_provider.dart';
import 'package:muslim_hub/features/prayer_times/application/prayer_notification_content.dart';
import 'package:muslim_hub/features/prayer_times/application/prayer_times_settings.dart';
import 'package:muslim_hub/features/prayer_times/application/user_location_notifier.dart';

const bool _kDebugNotifs = false;

void _logNotif(String message) {
  if (_kDebugNotifs && kDebugMode) {
    debugPrint(message);
  }
}

final prayerNotificationManagerProvider = Provider<PrayerNotificationManager>((
  ref,
) {
  final manager = PrayerNotificationManager(ref);
  ref.onDispose(manager.dispose);
  return manager;
});

class PrayerNotificationManager with WidgetsBindingObserver {
  final Ref _ref;
  @visibleForTesting
  bool? overrideNativeAndroidForTest;

  bool get _isAndroidRuntime =>
      overrideNativeAndroidForTest ??
      (!kIsWeb &&
          Platform.isAndroid &&
          !Platform.environment.containsKey('FLUTTER_TEST'));

  static const double _significantLocationChangeKm = 5.0; // 5km threshold
  static const String _legacyNotifCleanedKey =
      'prayer_times.native_adhan_migrated_v1';

  Future<void>? _activeScheduleFuture;
  bool _queuedReschedule = false;
  bool _queuedForce = false;
  bool _isDisposed = false;

  PrayerNotificationManager(this._ref) {
    WidgetsBinding.instance.addObserver(this);
    _registerListeners();
    _init();
  }

  void dispose() {
    _isDisposed = true;
    WidgetsBinding.instance.removeObserver(this);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (_isDisposed || !_ref.mounted) return;
    if (state == AppLifecycleState.resumed) {
      _cleanUpStaleNotifications();
      scheduleNotificationsIfNeeded();
      _ref.read(foregroundPrayerServiceProvider).update();
    }
  }

  void _registerListeners() {
    _ref.listen<UserLocation?>(userLocationNotifierProvider, (previous, next) {
      if (_isDisposed || !_ref.mounted) return;
      if (next != null) {
        _handleLocationChange(previous, next);
        _ref.read(foregroundPrayerServiceProvider).update();
      }
    });

    _ref.listen<PrayerTimesSettings>(prayerTimesSettingsNotifierProvider, (
      previous,
      next,
    ) {
      if (_isDisposed || !_ref.mounted) return;
      final timingOrDisplayChanged =
          previous?.showOngoingPrayerNotification !=
              next.showOngoingPrayerNotification ||
          previous?.timeFormat != next.timeFormat ||
          previous?.prayerCalcMethod != next.prayerCalcMethod ||
          previous?.asrCalculationMethod != next.asrCalculationMethod ||
          previous?.highLatitudeAdjustment != next.highLatitudeAdjustment ||
          previous?.fajrOffset != next.fajrOffset ||
          previous?.sunriseOffset != next.sunriseOffset ||
          previous?.dhuhrOffset != next.dhuhrOffset ||
          previous?.asrOffset != next.asrOffset ||
          previous?.maghribOffset != next.maghribOffset ||
          previous?.ishaOffset != next.ishaOffset;
      scheduleNotifications(force: true).then((_) {
        if (!_isDisposed && _ref.mounted && timingOrDisplayChanged) {
          // Run after native sync so NativePrayerConfigStore already holds updated settings.
          _ref.read(foregroundPrayerServiceProvider).update();
        }
      });
    });

    _ref.listen<AppSettings>(appSettingsNotifierProvider, (previous, next) {
      if (_isDisposed || !_ref.mounted) return;
      if (previous?.language != next.language ||
          previous?.hijriCorrection != next.hijriCorrection) {
        _ref.read(foregroundPrayerServiceProvider).update();
        scheduleNotifications(force: true);
      }
    });
  }

  Future<void> _init() async {
    await Future<void>.delayed(Duration.zero);
    if (_isDisposed || !_ref.mounted) return;
    final loc = _ref.read(userLocationNotifierProvider);
    if (loc != null) {
      _ref
          .read(prayerTimesSettingsNotifierProvider.notifier)
          .syncCountryDefaultsIfNeeded(
            country: loc.country,
            countryCode: loc.countryCode,
          );
    }
    final notificationService = _ref.read(notificationServiceProvider);
    await notificationService.init();
    if (_isDisposed || !_ref.mounted) return;
    await _cleanUpStaleNotifications();
    if (_isDisposed || !_ref.mounted) return;
    await scheduleNotificationsIfNeeded();
    if (_isDisposed || !_ref.mounted) return;
    await _ref.read(foregroundPrayerServiceProvider).update();
  }

  /// Checks if location change is significant enough to reschedule notifications
  void _handleLocationChange(UserLocation? previous, UserLocation next) {
    _ref
        .read(prayerTimesSettingsNotifierProvider.notifier)
        .syncCountryDefaultsIfNeeded(
          country: next.country,
          countryCode: next.countryCode,
        );
    if (previous == null) {
      _logNotif('[Notif] 📍 First location set — scheduling notifications');
      scheduleNotifications(force: true);
      return;
    }

    final labelChanged =
        previous.city != next.city || previous.country != next.country;
    final distance = _calculateDistance(previous, next);
    if (labelChanged || distance >= _significantLocationChangeKm) {
      _logNotif(
        '[Notif] 📍 Location updated (${distance.toStringAsFixed(2)}km) — rescheduling',
      );
      scheduleNotifications(force: true);
    } else {
      _logNotif(
        '[Notif] 📍 Minor location change: ${distance.toStringAsFixed(2)}km — skipping reschedule',
      );
    }
  }

  double _calculateDistance(UserLocation loc1, UserLocation loc2) {
    const double earthRadiusKm = 6371.0;
    final double lat1Rad = loc1.latitude * (math.pi / 180);
    final double lat2Rad = loc2.latitude * (math.pi / 180);
    final double deltaLatRad =
        (loc2.latitude - loc1.latitude) * (math.pi / 180);
    final double deltaLonRad =
        (loc2.longitude - loc1.longitude) * (math.pi / 180);

    final double a =
        math.sin(deltaLatRad / 2) * math.sin(deltaLatRad / 2) +
        math.cos(lat1Rad) *
            math.cos(lat2Rad) *
            math.sin(deltaLonRad / 2) *
            math.sin(deltaLonRad / 2);
    final double c = 2 * math.asin(math.sqrt(a));

    return earthRadiusKm * c;
  }

  Future<String> _generatePrayerTimesSignature(
    UserLocation location,
    PrayerTimesSettings settings,
  ) async {
    final now = DateTime.now();
    final todayPrayerTimes = _calculatePrayerTimes(now, location, settings);
    final canExact = await _ref
        .read(notificationServiceProvider)
        .hasExactAlarmPermission();
    final appSettings = _ref.read(appSettingsNotifierProvider);

    final isNativeAndroid = _isAndroidRuntime;
    final signatureData = {
      'engine': isNativeAndroid ? 'native_adhan_v6' : 'fln_v1',
      'exactAlarm': canExact,
      'location': {
        'lat': location.latitude,
        'lng': location.longitude,
        'city': location.city,
        'country': location.country,
      },
      'settings': {
        'method': settings.prayerCalcMethod.index,
        'madhab': settings.asrCalculationMethod.index,
        'highLat': settings.highLatitudeAdjustment.index,
        'timeFormat': settings.timeFormat.name,
        'ongoing': settings.showOngoingPrayerNotification,
        'notificationTiming': settings.notificationTiming.name,
        'language': appSettings.language.name,
        'hijriCorrection': appSettings.hijriCorrection.index,
        'offsets': [
          settings.fajrOffset,
          settings.sunriseOffset,
          settings.dhuhrOffset,
          settings.asrOffset,
          settings.maghribOffset,
          settings.ishaOffset,
        ],
        'enabled': {
          for (final entry in settings.notificationSettings.entries)
            entry.key.name: entry.value,
        },
        'sounds': {
          for (final key in PrayerNotifKey.values)
            key.name: settings.getSound(key).name,
        },
        'volumes': {
          for (final key in PrayerNotifKey.values)
            key.name: settings.getVolumeType(key).name,
        },
      },
      'prayerTimes': {
        'fajr': todayPrayerTimes.fajr.millisecondsSinceEpoch,
        'sunrise': todayPrayerTimes.sunrise.millisecondsSinceEpoch,
        'dhuhr': todayPrayerTimes.dhuhr.millisecondsSinceEpoch,
        'asr': todayPrayerTimes.asr.millisecondsSinceEpoch,
        'maghrib': todayPrayerTimes.maghrib.millisecondsSinceEpoch,
        'isha': todayPrayerTimes.isha.millisecondsSinceEpoch,
      },
      'date': now.toIso8601String().split('T')[0],
    };

    return jsonEncode(signatureData);
  }

  Future<bool> _shouldReschedule(
    UserLocation location,
    PrayerTimesSettings settings,
  ) async {
    final prefs = _ref.read(prefsProvider);
    final currentSignature = await _generatePrayerTimesSignature(
      location,
      settings,
    );
    final lastSignature = prefs.getLastPrayerTimesSignature();

    if (lastSignature == null) {
      _logNotif('[Notif] 🆕 No previous schedule found — needs scheduling');
      return true;
    }

    if (currentSignature != lastSignature) {
      _logNotif(
        '[Notif] 🔄 Prayer times signature changed — needs rescheduling',
      );
      return true;
    }

    _logNotif('[Notif] ✓ Prayer times unchanged — skipping reschedule');
    return false;
  }

  Future<void> _saveScheduleSignature(
    UserLocation location,
    PrayerTimesSettings settings,
  ) async {
    final prefs = _ref.read(prefsProvider);
    final signature = await _generatePrayerTimesSignature(location, settings);
    await prefs.setLastPrayerTimesSignature(signature);

    final locationData = {
      'lat': location.latitude,
      'lng': location.longitude,
      'city': location.city,
      'country': location.country,
    };
    await prefs.setLastScheduleLocation(jsonEncode(locationData));
  }

  /// Main entry point for scheduling notifications.
  /// Serialized via single-flight queue so concurrent lifecycle/settings updates
  /// never overlap or cancel each other's alarms.
  Future<void> scheduleNotifications({bool force = false}) {
    if (_activeScheduleFuture != null) {
      _queuedReschedule = true;
      if (force) _queuedForce = true;
      return _activeScheduleFuture!;
    }

    final completer = Completer<void>();
    _activeScheduleFuture = completer.future;

    () async {
      try {
        var nextForce = force;
        while (true) {
          _queuedReschedule = false;
          _queuedForce = false;
          await _runScheduleOnce(force: nextForce);
          if (!_queuedReschedule) break;
          nextForce = _queuedForce;
        }
      } finally {
        _activeScheduleFuture = null;
        if (!completer.isCompleted) {
          completer.complete();
        }
      }
    }();

    return completer.future;
  }

  Future<void> _runScheduleOnce({required bool force}) async {
    if (_isDisposed || !_ref.mounted) return;
    final location = _ref.read(userLocationNotifierProvider);
    final settings = _ref.read(prayerTimesSettingsNotifierProvider);

    if (location == null) {
      _logNotif(
        '[Notif] ⚠️ No location set — skipping notification scheduling',
      );
      await _ref.read(foregroundPrayerServiceProvider).update();
      return;
    }

    if (!force) {
      final shouldSchedule = await _shouldReschedule(location, settings);
      if (!shouldSchedule) {
        if (_isAndroidRuntime) {
          final healthy = await _ref
              .read(nativeAdhanBridgeProvider)
              .ensureHealthySchedule();
          if (!healthy) {
            _logNotif('[Notif] ⚠️ Native schedule missing — repairing offline config');
            await _performScheduling(location, settings);
            return;
          }
        }
        _logNotif(
          '[Notif] ⏭️ No changes detected — skipping notification scheduling',
        );
        return;
      }
    }

    _logNotif('[Notif] 🔄 Scheduling notifications (force=$force)');
    final success = await _performScheduling(location, settings);

    if (success) {
      await _saveScheduleSignature(location, settings);
      _logNotif('[Notif] ✅ Scheduling complete and signature saved');
    }
  }

  Future<void> scheduleNotificationsIfNeeded() async {
    await scheduleNotifications(force: false);
  }

  /// Builds the full offline native engine config payload so Kotlin handles
  /// infinite astronomical calculation, rolling 48h alarms, Direct Boot, and countdown cards.
  static NativePrayerConfigPayload buildNativeConfig({
    required UserLocation location,
    required PrayerTimesSettings settings,
    required AppLanguage language,
    required HijriCorrection hijriCorrection,
  }) {
    final correctionDays = switch (hijriCorrection) {
      HijriCorrection.minus2Days => -2,
      HijriCorrection.minus1Day => -1,
      HijriCorrection.none => 0,
      HijriCorrection.plus1Day => 1,
      HijriCorrection.plus2Days => 2,
    };

    final rules = <String, NativePrayerRulePayload>{};
    for (final key in PrayerNotifKey.values) {
      final sound = settings.getSound(key);
      final soundMode = switch (sound) {
        NotificationSound.silent => 'silent',
        NotificationSound.default_ => 'default',
        NotificationSound.falahSound => 'adhan',
      };
      final volumeType = sound == NotificationSound.falahSound
          ? settings.getVolumeType(key).name
          : 'notification';
      rules[key.name] = NativePrayerRulePayload(
        enabled: settings.notificationSettings[key] == true,
        soundMode: soundMode,
        volumeType: volumeType,
      );
    }

    return NativePrayerConfigPayload(
      hasLocation: true,
      latitude: location.latitude,
      longitude: location.longitude,
      city: location.city ?? '',
      country: location.country ?? '',
      calcMethod: settings.prayerCalcMethod.name,
      madhab: settings.asrCalculationMethod.name,
      highLatRule: settings.highLatitudeAdjustment.name,
      notificationTimingMinutes: settings.notificationTiming.minutesEarlier,
      hijriCorrectionDays: correctionDays,
      language: language.languageCode,
      is24Hour: settings.timeFormat == TimeFormatOption.twentyFourHour,
      showOngoingNotification: settings.showOngoingPrayerNotification,
      rules: rules,
      fajrOffset: settings.fajrOffset,
      sunriseOffset: settings.sunriseOffset,
      dhuhrOffset: settings.dhuhrOffset,
      asrOffset: settings.asrOffset,
      maghribOffset: settings.maghribOffset,
      ishaOffset: settings.ishaOffset,
    );
  }

  Future<bool> _performScheduling(
    UserLocation location,
    PrayerTimesSettings settings,
  ) async {
    final appSettings = _ref.read(appSettingsNotifierProvider);
    final language = appSettings.language;
    final hijriCorrection = appSettings.hijriCorrection;
    final notificationService = _ref.read(notificationServiceProvider);
    final nativeBridge = _ref.read(nativeAdhanBridgeProvider);
    final useNativeAndroid = _isAndroidRuntime;

    // Sync offline engine config on Android even when notifications permission is pending,
    // so countdown card & home widget metadata remain accurate.
    if (useNativeAndroid) {
      final config = buildNativeConfig(
        location: location,
        settings: settings,
        language: language,
        hijriCorrection: hijriCorrection,
      );
      await nativeBridge.syncNativeConfig(config);
    }

    final anyNotificationEnabled = settings.notificationSettings.values.any(
      (enabled) => enabled,
    );

    if (!anyNotificationEnabled) {
      _logNotif('[Notif] 🔕 All prayer notifications disabled — clearing prayer alarms only');
      if (useNativeAndroid) {
        await nativeBridge.cancelAllAlarms();
        await _ref.read(foregroundPrayerServiceProvider).update();
      } else {
        await notificationService.cancelStalePrayerNotifications(
          List<int>.generate(100, (index) => index),
        );
      }
      return true;
    }

    bool hasPermission = await notificationService.hasPermission();
    if (!hasPermission) {
      _logNotif('[Notif] ⚠️ No permission — skipping scheduling');
      return false;
    }

    if (useNativeAndroid) {
      try {
        final rawPrefs = _ref.read(sharedPreferencesProvider);
        if (rawPrefs.getBool(_legacyNotifCleanedKey) != true) {
          await notificationService.cancelStalePrayerNotifications(
            List<int>.generate(140, (index) => index),
          );
          await rawPrefs.setBool(_legacyNotifCleanedKey, true);
        }
      } catch (_) {}
      // Native Kotlin AdhanAlarmScheduler already synced & scheduled rolling 48h exact alarms
      return true;
    }

    // Non-Android / FLUTTER_TEST path (iOS 10-day window & unit tests)
    await notificationService.cancelStalePrayerNotifications(
      List<int>.generate(100, (index) => index),
    );

    final daysToSchedule = Platform.isIOS ? 10 : 14;
    final now = DateTime.now();

    for (int i = 0; i < daysToSchedule; i++) {
      final date = now.add(Duration(days: i));
      final prayerTimes = _calculatePrayerTimes(date, location, settings);

      final hijriDate = HijriCalendar.fromDate(
        date.getAdjusted(hijriCorrection),
      );
      final isRamadan = hijriDate.hMonth == 9;
      final showEidNotification =
          (isRamadan && (hijriDate.hDay == 29 || hijriDate.hDay == 30)) ||
          (hijriDate.hMonth == 10 && hijriDate.hDay == 1);

      // On iOS/FLUTTER_TEST avoid simultaneous Ramadan Suhoor+Fajr or Iftar+Maghrib duplicate notifications
      final fajrEnabled = settings.notificationSettings[PrayerNotifKey.fajr] == true;
      final maghribEnabled = settings.notificationSettings[PrayerNotifKey.maghrib] == true;

      if (isRamadan && !fajrEnabled) {
        await _scheduleByKey(
          notificationService,
          _adjustNotificationTime(prayerTimes.fajr, settings),
          PrayerNotifKey.suhoor,
          settings,
          language,
          i,
          timeoutDuration: const Duration(minutes: 90),
        );
      }
      if (isRamadan && !maghribEnabled) {
        await _scheduleByKey(
          notificationService,
          _adjustNotificationTime(prayerTimes.maghrib, settings),
          PrayerNotifKey.iftar,
          settings,
          language,
          i,
          timeoutDuration: const Duration(hours: 2),
        );
      }

      await _scheduleByKey(
        notificationService,
        _adjustNotificationTime(prayerTimes.fajr, settings),
        PrayerNotifKey.fajr,
        settings,
        language,
        i,
        timeoutDuration: prayerTimes.sunrise.difference(prayerTimes.fajr),
      );
      await _scheduleByKey(
        notificationService,
        _adjustNotificationTime(prayerTimes.sunrise, settings),
        PrayerNotifKey.sunrise,
        settings,
        language,
        i,
        timeoutDuration: const Duration(minutes: 45),
      );
      await _scheduleByKey(
        notificationService,
        _adjustNotificationTime(prayerTimes.dhuhr, settings),
        PrayerNotifKey.dhuhr,
        settings,
        language,
        i,
        timeoutDuration: prayerTimes.asr.difference(prayerTimes.dhuhr),
      );
      await _scheduleByKey(
        notificationService,
        _adjustNotificationTime(prayerTimes.asr, settings),
        PrayerNotifKey.asr,
        settings,
        language,
        i,
        timeoutDuration: prayerTimes.maghrib.difference(prayerTimes.asr),
      );
      await _scheduleByKey(
        notificationService,
        _adjustNotificationTime(prayerTimes.maghrib, settings),
        PrayerNotifKey.maghrib,
        settings,
        language,
        i,
        timeoutDuration: prayerTimes.isha.difference(prayerTimes.maghrib),
      );
      await _scheduleByKey(
        notificationService,
        _adjustNotificationTime(prayerTimes.isha, settings),
        PrayerNotifKey.isha,
        settings,
        language,
        i,
        timeoutDuration: const Duration(hours: 4),
      );

      if (showEidNotification) {
        final eidPrayerTime = prayerTimes.sunrise.add(
          const Duration(minutes: 30),
        );
        await _scheduleByKey(
          notificationService,
          _adjustNotificationTime(eidPrayerTime, settings),
          PrayerNotifKey.eid,
          settings,
          language,
          i,
          timeoutDuration: const Duration(hours: 3),
        );
      }
    }

    _logNotif('[Notif] ✅ Scheduling complete');
    return true;
  }

  Future<void> _cleanUpStaleNotifications() async {
    final location = _ref.read(userLocationNotifierProvider);
    final settings = _ref.read(prayerTimesSettingsNotifierProvider);
    if (location == null) return;

    final now = DateTime.now();
    final todayTimes = _calculatePrayerTimes(now, location, settings);
    final notificationService = _ref.read(notificationServiceProvider);

    final staleKeys = <PrayerNotifKey>[];
    if (now.isAfter(todayTimes.sunrise)) staleKeys.add(PrayerNotifKey.fajr);
    if (now.isAfter(todayTimes.dhuhr)) staleKeys.add(PrayerNotifKey.sunrise);
    if (now.isAfter(todayTimes.asr)) staleKeys.add(PrayerNotifKey.dhuhr);
    if (now.isAfter(todayTimes.maghrib)) staleKeys.add(PrayerNotifKey.asr);
    if (now.isAfter(todayTimes.isha)) staleKeys.add(PrayerNotifKey.maghrib);

    final staleIds = staleKeys.map((k) => k.index).toList();
    if (staleIds.isNotEmpty) {
      await notificationService.cancelStalePrayerNotifications(staleIds);
    }
  }

  Future<void> _scheduleByKey(
    NotificationService service,
    DateTime time,
    PrayerNotifKey key,
    PrayerTimesSettings settings,
    AppLanguage language,
    int dayOffset, {
    Duration? timeoutDuration,
  }) async {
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
      final volumeTypeSetting = settings.getVolumeType(key);
      volumeType = volumeTypeSetting.name;
    }

    await service.scheduleNotification(
      id: id,
      title: title,
      body: body,
      scheduledDate: time,
      soundAsset: soundForNotification,
      volumeType: volumeType,
      timeoutAfter: timeoutDuration?.inMilliseconds,
      payload: jsonEncode({'route': '/prayer-times/solace', 'prayer': key.name}),
    );
  }

  DateTime _adjustNotificationTime(
    DateTime time,
    PrayerTimesSettings settings,
  ) {
    return time.subtract(
      Duration(minutes: settings.notificationTiming.minutesEarlier),
    );
  }

  PrayerTimes _calculatePrayerTimes(
    DateTime date,
    UserLocation location,
    PrayerTimesSettings settings,
  ) {
    final CalculationParameters params = calculationParametersFor(
      settings.prayerCalcMethod,
    );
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

    return PrayerTimes(
      Coordinates(location.latitude, location.longitude),
      DateComponents(date.year, date.month, date.day),
      params,
    );
  }
}
