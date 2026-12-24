import 'package:adhan/adhan.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:muslim_hub/core/providers/current_day_provider.dart';
import 'package:muslim_hub/data/models/user_location.dart';
import 'package:muslim_hub/features/prayer_times/application/prayer_times_settings.dart';

final prayerTimesProvider = Provider.family
    .autoDispose<PrayerTimes, UserLocation>((ref, location) {
      final settings = ref.watch(prayerTimesSettingsNotifierProvider);
      final parameters = calculationParametersFor(settings.prayerCalcMethod)
        ..madhab = madhabFor(
          settings.asrCalculationMethod,
          settings.prayerCalcMethod,
        );
      parameters.highLatitudeRule = _safeHighLatitudeRule(
        settings.highLatitudeAdjustment,
        parameters,
      );
      parameters.adjustments = PrayerAdjustments(
          fajr: settings.fajrOffset,
          sunrise: settings.sunriseOffset,
          dhuhr: settings.dhuhrOffset,
          asr: settings.asrOffset,
          maghrib: settings.maghribOffset,
          isha: settings.ishaOffset,
        );
      final today = ref.watch(currentDayProvider);
      return PrayerTimes(
        Coordinates(location.latitude, location.longitude),
        DateComponents(today.year, today.month, today.day),
        parameters,
      );
    });

final prayerTimesForDateProvider = Provider.family
    .autoDispose<PrayerTimes, (UserLocation, DateTime)>((ref, args) {
      final (location, date) = args;
      final settings = ref.watch(prayerTimesSettingsNotifierProvider);
      final parameters = calculationParametersFor(settings.prayerCalcMethod)
        ..madhab = madhabFor(
          settings.asrCalculationMethod,
          settings.prayerCalcMethod,
        );
      parameters.highLatitudeRule = _safeHighLatitudeRule(
        settings.highLatitudeAdjustment,
        parameters,
      );
      parameters.adjustments = PrayerAdjustments(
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
        parameters,
      );
    });

HighLatitudeRule _safeHighLatitudeRule(
  HLAdjustment method,
  CalculationParameters params,
) {
  final rule = highLatitudeRuleFor(method);
  // Interval-based methods (Umm al-Qura, Qatar) have no ishaAngle; `adhan`'s
  // twilight_angle throws FormatException when ishaAngle is undefined.
  if (rule == HighLatitudeRule.twilight_angle && params.ishaInterval > 0) {
    return HighLatitudeRule.middle_of_the_night;
  }
  return rule;
}

HighLatitudeRule highLatitudeRuleFor(HLAdjustment method) {
  return switch (method) {
    HLAdjustment.angleBased => HighLatitudeRule.twilight_angle,
    HLAdjustment.middleOfTheNight => HighLatitudeRule.middle_of_the_night,
    HLAdjustment.oneSeventh => HighLatitudeRule.seventh_of_the_night,
  };
}

Madhab madhabFor(
  AsrCalculationMethod method,
  PrayerCalcMethod calculationMethod,
) {
  if (calculationMethod == PrayerCalcMethod.jafari) return Madhab.shafi;
  return switch (method) {
    AsrCalculationMethod.hanafi => Madhab.hanafi,
    AsrCalculationMethod.others => Madhab.shafi,
  };
}

CalculationParameters calculationParametersFor(PrayerCalcMethod method) {
  return switch (method) {
    PrayerCalcMethod.muslim_world_league =>
      CalculationMethod.muslim_world_league.getParameters(),
    PrayerCalcMethod.egyptian => CalculationMethod.egyptian.getParameters(),
    PrayerCalcMethod.karachi => CalculationMethod.karachi.getParameters(),
    PrayerCalcMethod.umm_al_qura =>
      CalculationMethod.umm_al_qura.getParameters(),
    PrayerCalcMethod.dubai => CalculationMethod.dubai.getParameters(),
    PrayerCalcMethod.moon_sighting_committee =>
      CalculationMethod.moon_sighting_committee.getParameters(),
    PrayerCalcMethod.north_america =>
      CalculationMethod.north_america.getParameters(),
    PrayerCalcMethod.kuwait => CalculationMethod.kuwait.getParameters(),
    PrayerCalcMethod.qatar => CalculationMethod.qatar.getParameters(),
    PrayerCalcMethod.singapore => CalculationMethod.singapore.getParameters(),
    PrayerCalcMethod.turkey => CalculationMethod.turkey.getParameters(),
    PrayerCalcMethod.tehran => CalculationMethod.tehran.getParameters(),
    PrayerCalcMethod.jafari => CalculationParameters(
      fajrAngle: 16,
      ishaAngle: 14,
      maghribAngle: 4,
      method: CalculationMethod.other,
    ),
  };
}
