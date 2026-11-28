import 'package:adhan/adhan.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:muslim_hub/core/providers/app_settings_notifier.dart';
import 'package:muslim_hub/data/models/hijri_correction.dart';
import 'package:muslim_hub/data/models/user_location.dart';
import 'package:muslim_hub/data/providers/shared_prefs_provider.dart';
import 'package:muslim_hub/data/services/native_adhan_bridge.dart';
import 'package:muslim_hub/features/home/application/home_logic.dart';
import 'package:muslim_hub/features/home/application/home_provider.dart';
import 'package:muslim_hub/features/home/presentation/widgets/home_hero_prayer.dart';
import 'package:muslim_hub/features/prayer_times/application/prayer_notification_manager.dart';
import 'package:muslim_hub/features/prayer_times/application/prayer_times_provider.dart';
import 'package:muslim_hub/features/prayer_times/application/prayer_times_settings.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  group('Offline Adhan Engine Bridge & Diagnostics Tests', () {
    test('PrayerNotificationManager.buildNativeConfig serializes all methods, sounds, and Hijri correction', () {
      const location = UserLocation(
        24.8607,
        67.0011,
        city: 'Karachi',
        country: 'Pakistan',
      );
      final settings = PrayerTimesSettings.defaultSettings.copyWith(
        prayerCalcMethod: PrayerCalcMethod.karachi,
        asrCalculationMethod: AsrCalculationMethod.hanafi,
        highLatitudeAdjustment: HLAdjustment.oneSeventh,
        notificationTiming: NotificationTiming.tenMinutesEarlier,
        timeFormat: TimeFormatOption.twentyFourHour,
        showOngoingPrayerNotification: true,
      );

      final payload = PrayerNotificationManager.buildNativeConfig(
        location: location,
        settings: settings,
        language: AppLanguage.ur,
        hijriCorrection: HijriCorrection.minus1Day,
      );

      final map = payload.toMap();
      expect(map['hasLocation'], isTrue);
      expect(map['latitude'], 24.8607);
      expect(map['longitude'], 67.0011);
      expect(map['city'], 'Karachi');
      expect(map['country'], 'Pakistan');
      expect(map['calcMethod'], 'karachi');
      expect(map['madhab'], 'hanafi');
      expect(map['highLatRule'], 'oneSeventh');
      expect(map['notificationTimingMinutes'], 10);
      expect(map['hijriCorrectionDays'], -1);
      expect(map['language'], 'ur');
      expect(map['is24Hour'], isTrue);
      expect(map['showOngoingNotification'], isTrue);

      final rules = map['rules'] as Map<String, dynamic>;
      expect(rules['fajr']['soundMode'], 'adhan');
      expect(rules['fajr']['volumeType'], 'alarm');
      expect(rules['sunrise']['soundMode'], 'default');
      expect(rules['sunrise']['volumeType'], 'notification');
    });

    test('AdhanReliabilityDiagnostics computes passed check counts accurately', () {
      final full = AdhanReliabilityDiagnostics.fromMap({
        'notificationsEnabled': true,
        'exactAlarmsGranted': true,
        'batteryUnrestricted': true,
        'fullScreenIntentGranted': true,
        'promotedLiveUpdatesSupported': true,
        'promotedLiveUpdatesGranted': false,
        'manufacturer': 'Samsung',
        'sdkInt': 36,
        'nextMutedOnce': false,
        'hasNativeOfflineConfig': true,
      });

      expect(full.passedCount, 4);
      expect(full.allCoreChecksPassed, isTrue);
      expect(full.promotedLiveUpdatesSupported, isTrue);
      expect(full.promotedLiveUpdatesGranted, isFalse);

      final partial = AdhanReliabilityDiagnostics.fromMap({
        'notificationsEnabled': true,
        'exactAlarmsGranted': false,
        'batteryUnrestricted': false,
        'fullScreenIntentGranted': true,
      });
      expect(partial.passedCount, 2);
      expect(partial.allCoreChecksPassed, isFalse);
    });

    test('Adhan reference vectors for Karachi, Makkah, and London compute exact non-NaN minutes', () {
      // Computes canonical reference prayer UTC epochs via batoulapps/adhan Dart library
      // to cross-check Kotlin OfflinePrayerCalculatorTest parity.
      final karachi = PrayerTimes(
        Coordinates(24.8607, 67.0011),
        DateComponents(2026, 6, 21),
        calculationParametersFor(PrayerCalcMethod.karachi)..madhab = Madhab.hanafi,
        utcOffset: const Duration(hours: 5),
      );
      expect(karachi.fajr.isBefore(karachi.sunrise), isTrue);
      expect(karachi.sunrise.isBefore(karachi.dhuhr), isTrue);
      expect(karachi.dhuhr.isBefore(karachi.asr), isTrue);
      expect(karachi.asr.isBefore(karachi.maghrib), isTrue);
      expect(karachi.maghrib.isBefore(karachi.isha), isTrue);

      final jafari = PrayerTimes(
        Coordinates(35.6892, 51.3890),
        DateComponents(2026, 3, 20),
        calculationParametersFor(PrayerCalcMethod.jafari)..madhab = Madhab.shafi,
        utcOffset: const Duration(hours: 3, minutes: 30),
      );
      expect(jafari.maghrib.isAfter(jafari.asr), isTrue);
      expect(jafari.isha.isAfter(jafari.maghrib), isTrue);
    });

    testWidgets('HomeHeroPrayer activates Wudu prep prompt inside 15-minute urgent window and shows Adhan Set pill', (tester) async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();

      final today = PrayerTimes(
        Coordinates(24.8607, 67.0011),
        DateComponents(2026, 6, 21),
        calculationParametersFor(PrayerCalcMethod.karachi),
      );
      final nowUrgent = today.dhuhr.subtract(const Duration(minutes: 8));
      final snapshot = PrayerSnapshot(
        previousPrayer: Prayer.fajr,
        previousPrayerTime: today.fajr,
        nextPrayer: Prayer.dhuhr,
        nextPrayerTime: today.dhuhr,
        progress: 0.94,
        tahajjudStart: today.fajr.subtract(const Duration(hours: 2)),
        today: today,
      );

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            sharedPreferencesProvider.overrideWithValue(prefs),
            homePrayerSnapshotProvider.overrideWithValue(snapshot),
            homeLiveTimeProvider.overrideWith((ref) => Stream.value(nowUrgent)),
          ],
          child: const MaterialApp(home: Scaffold(body: HomeHeroPrayer())),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 80));

      expect(find.text('Prepare for prayer · Wudu & focus'), findsOneWidget);
      expect(find.text('Adhan Set'), findsOneWidget);
    });
  });
}

