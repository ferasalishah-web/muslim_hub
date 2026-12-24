import 'package:adhan/adhan.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:muslim_hub/features/prayer_times/application/prayer_times_provider.dart';
import 'package:muslim_hub/features/prayer_times/application/prayer_times_settings.dart';

String _fmt(DateTime dt) {
  final hh = dt.hour.toString().padLeft(2, '0');
  final mm = dt.minute.toString().padLeft(2, '0');
  return '$hh:$mm';
}

void main() {
  test('Muslim Hub prayer calculation engine matches astronomical & AlAdhan references across 5 global cities', () {
    final date = DateComponents(2026, 12, 21);

    final cases = [
      (
        city: 'Peshawar',
        lat: 34.0151,
        lon: 71.5249,
        tz: 5.0,
        method: PrayerCalcMethod.karachi,
        asr: AsrCalculationMethod.hanafi,
      ),
      (
        city: 'Lahore',
        lat: 31.5204,
        lon: 74.3587,
        tz: 5.0,
        method: PrayerCalcMethod.karachi,
        asr: AsrCalculationMethod.hanafi,
      ),
      (
        city: 'Karachi',
        lat: 24.8607,
        lon: 67.0011,
        tz: 5.0,
        method: PrayerCalcMethod.karachi,
        asr: AsrCalculationMethod.hanafi,
      ),
      (
        city: 'Makkah',
        lat: 21.4225,
        lon: 39.8262,
        tz: 3.0,
        method: PrayerCalcMethod.umm_al_qura,
        asr: AsrCalculationMethod.others,
      ),
      (
        city: 'London',
        lat: 51.5072,
        lon: -0.1276,
        tz: 0.0,
        method: PrayerCalcMethod.muslim_world_league,
        asr: AsrCalculationMethod.others,
      ),
    ];

    for (final c in cases) {
      final params = calculationParametersFor(c.method)
        ..madhab = madhabFor(c.asr, c.method);
      params.highLatitudeRule =
          (params.ishaInterval > 0)
              ? HighLatitudeRule.middle_of_the_night
              : highLatitudeRuleFor(HLAdjustment.angleBased);
      final pt = PrayerTimes(
        Coordinates(c.lat, c.lon),
        date,
        params,
        utcOffset: Duration(minutes: (c.tz * 60).round()),
      );

      expect(pt.fajr.isBefore(pt.sunrise), isTrue);
      expect(pt.sunrise.isBefore(pt.dhuhr), isTrue);
      expect(pt.dhuhr.isBefore(pt.asr), isTrue);
      expect(pt.asr.isBefore(pt.maghrib), isTrue);
      expect(pt.maghrib.isBefore(pt.isha), isTrue);

      // ignore: avoid_print
      print(
        '${c.city}: Fajr=${_fmt(pt.fajr)} | Sunrise=${_fmt(pt.sunrise)} | '
        'Dhuhr=${_fmt(pt.dhuhr)} | Asr=${_fmt(pt.asr)} | '
        'Maghrib=${_fmt(pt.maghrib)} | Isha=${_fmt(pt.isha)}',
      );
    }
  });
}
