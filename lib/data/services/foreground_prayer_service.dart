import 'dart:io';

import 'package:adhan/adhan.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:muslim_hub/core/providers/app_settings_notifier.dart';
import 'package:muslim_hub/data/services/native_adhan_bridge.dart';
import 'package:muslim_hub/features/prayer_times/application/prayer_times_provider.dart';
import 'package:muslim_hub/features/prayer_times/application/prayer_notification_content.dart';
import 'package:muslim_hub/features/prayer_times/application/prayer_times_settings.dart';
import 'package:muslim_hub/features/prayer_times/application/user_location_notifier.dart';

final foregroundPrayerServiceProvider = Provider<ForegroundPrayerService>((ref) {
  return ForegroundPrayerService(ref);
});

/// Coordinates the sticky live prayer countdown notification & Home Screen widget.
/// On Android runtime, delegates to native `PrayerCountdownNotifier` so the card
/// rolls forward offline with rich RemoteViews / Android 16 ProgressStyle even when closed.
class ForegroundPrayerService {
  final Ref _ref;
  final FlutterLocalNotificationsPlugin _plugin = FlutterLocalNotificationsPlugin();

  static const int ongoingNotificationId = 7777;
  static const String ongoingChannelId = 'prayer_ongoing_v4';

  ForegroundPrayerService(this._ref);

  Future<void> update() async {
    if (kIsWeb || !Platform.isAndroid) return;

    final settings = _ref.read(prayerTimesSettingsNotifierProvider);
    final isNativeRuntime = !Platform.environment.containsKey('FLUTTER_TEST');

    if (isNativeRuntime) {
      if (!settings.showOngoingPrayerNotification) {
        await _ref.read(nativeAdhanBridgeProvider).cancelCountdownNotification();
      } else {
        await _ref.read(nativeAdhanBridgeProvider).refreshCountdownNotification();
      }
      return;
    }

    if (!settings.showOngoingPrayerNotification) {
      await cancel();
      return;
    }

    final location = _ref.read(userLocationNotifierProvider);
    if (location == null) {
      await cancel();
      return;
    }

    final now = DateTime.now();
    final params = calculationParametersFor(settings.prayerCalcMethod)
      ..madhab = madhabFor(settings.asrCalculationMethod, settings.prayerCalcMethod)
      ..highLatitudeRule = highLatitudeRuleFor(settings.highLatitudeAdjustment)
      ..adjustments = PrayerAdjustments(
        fajr: settings.fajrOffset,
        sunrise: settings.sunriseOffset,
        dhuhr: settings.dhuhrOffset,
        asr: settings.asrOffset,
        maghrib: settings.maghribOffset,
        isha: settings.ishaOffset,
      );

    final prayerTimes = PrayerTimes(
      Coordinates(location.latitude, location.longitude),
      DateComponents(now.year, now.month, now.day),
      params,
    );

    final nextPrayer = prayerTimes.nextPrayer();
    DateTime nextTime;
    String prayerNameEn = 'Prayer';
    String prayerNameUr = 'نماز';

    switch (nextPrayer) {
      case Prayer.fajr:
        nextTime = prayerTimes.fajr;
        prayerNameEn = 'Fajr';
        prayerNameUr = 'فجر';
      case Prayer.sunrise:
        nextTime = prayerTimes.sunrise;
        prayerNameEn = 'Sunrise';
        prayerNameUr = 'طلوع آفتاب';
      case Prayer.dhuhr:
        nextTime = prayerTimes.dhuhr;
        prayerNameEn = now.weekday == DateTime.friday ? 'Jumma' : 'Dhuhr';
        prayerNameUr = now.weekday == DateTime.friday ? 'جمعہ' : 'ظہر';
      case Prayer.asr:
        nextTime = prayerTimes.asr;
        prayerNameEn = 'Asr';
        prayerNameUr = 'عصر';
      case Prayer.maghrib:
        nextTime = prayerTimes.maghrib;
        prayerNameEn = 'Maghrib';
        prayerNameUr = 'مغرب';
      case Prayer.isha:
        nextTime = prayerTimes.isha;
        prayerNameEn = 'Isha';
        prayerNameUr = 'عشاء';
      case Prayer.none:
        final tomorrow = now.add(const Duration(days: 1));
        final tomorrowTimes = PrayerTimes(
          Coordinates(location.latitude, location.longitude),
          DateComponents(tomorrow.year, tomorrow.month, tomorrow.day),
          params,
        );
        nextTime = tomorrowTimes.fajr;
        prayerNameEn = 'Fajr';
        prayerNameUr = 'فجر';
    }

    final isUrdu = _ref.read(appSettingsNotifierProvider).language == AppLanguage.ur;
    final timeStr = PrayerNotificationContent.formatTimeShort(
      nextTime,
      is24Hour: settings.timeFormat == TimeFormatOption.twentyFourHour,
    );

    final title = isUrdu
        ? 'مسلم ہب • اگلی نماز: $prayerNameUr ($timeStr)'
        : 'Muslim Hub • Next: $prayerNameEn ($timeStr)';

    final body = isUrdu
        ? 'وقت پر باجماعت نماز کی تیاری فرمائیں۔'
        : 'Prepare for prayer on time · Live countdown';

    final androidDetails = AndroidNotificationDetails(
      ongoingChannelId,
      'Live Prayer Status',
      channelDescription: 'Ongoing notification showing next prayer countdown',
      importance: Importance.low,
      priority: Priority.low,
      playSound: false,
      enableVibration: false,
      ongoing: true,
      autoCancel: false,
      silent: true,
      category: AndroidNotificationCategory.status,
      visibility: NotificationVisibility.public,
      color: const Color(0xFF055C43),
      icon: 'ic_stat_muslim_hub',
      showWhen: true,
      when: nextTime.millisecondsSinceEpoch,
      usesChronometer: true,
      chronometerCountDown: true,
    );

    try {
      await _plugin.show(
        id: ongoingNotificationId,
        title: title,
        body: body,
        notificationDetails: NotificationDetails(android: androidDetails),
      );
    } catch (e) {
      debugPrint('[ForegroundPrayerService] Show error: $e');
    }
  }

  Future<void> cancel() async {
    if (kIsWeb || !Platform.isAndroid) return;
    if (!Platform.environment.containsKey('FLUTTER_TEST')) {
      await _ref.read(nativeAdhanBridgeProvider).cancelCountdownNotification();
      return;
    }
    try {
      await _plugin.cancel(id: ongoingNotificationId);
    } catch (e) {
      debugPrint('[ForegroundPrayerService] Cancel error: $e');
    }
  }
}
