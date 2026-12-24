import 'package:adhan/adhan.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:muslim_hub/core/theme/app_colors.dart';
import 'package:muslim_hub/core/theme/day_light.dart';

void main() {
  PrayerTimes timesOn(DateTime date) => PrayerTimes(
    Coordinates(33.6844, 73.0479),
    DateComponents(date.year, date.month, date.day),
    CalculationMethod.karachi.getParameters(),
  );

  group('DayLight.phaseForPrayer maps the countdown target', () {
    test('every prayer resolves to the window we are standing in', () {
      expect(DayLight.phaseForPrayer(Prayer.fajr), DayPhase.night);
      expect(DayLight.phaseForPrayer(Prayer.sunrise), DayPhase.fajr);
      expect(DayLight.phaseForPrayer(Prayer.dhuhr), DayPhase.morning);
      expect(DayLight.phaseForPrayer(Prayer.asr), DayPhase.afternoon);
      expect(DayLight.phaseForPrayer(Prayer.maghrib), DayPhase.evening);
      expect(DayLight.phaseForPrayer(Prayer.isha), DayPhase.evening);
      expect(DayLight.phaseForPrayer(Prayer.none), DayPhase.night);
    });
  });

  group('DayLight.phaseFor follows the real prayer boundaries', () {
    final times = timesOn(DateTime(2026, 11, 11));

    test('before Fajr is night', () {
      final before = times.fajr.subtract(const Duration(minutes: 30));
      expect(DayLight.phaseFor(times, before), DayPhase.night);
    });

    test('Fajr until sunrise is the dawn window', () {
      final during = times.fajr.add(const Duration(minutes: 20));
      expect(DayLight.phaseFor(times, during), DayPhase.fajr);
    });

    test('sunrise until Dhuhr is morning', () {
      final during = times.sunrise.add(const Duration(minutes: 30));
      expect(DayLight.phaseFor(times, during), DayPhase.morning);
    });

    test('Dhuhr until Asr is afternoon', () {
      final during = times.dhuhr.add(const Duration(minutes: 30));
      expect(DayLight.phaseFor(times, during), DayPhase.afternoon);
    });

    test('Asr until Isha is evening', () {
      final during = times.asr.add(const Duration(minutes: 30));
      expect(DayLight.phaseFor(times, during), DayPhase.evening);
      final afterMaghrib = times.maghrib.add(const Duration(minutes: 10));
      expect(DayLight.phaseFor(times, afterMaghrib), DayPhase.evening);
    });

    test('after Isha is night again', () {
      final during = times.isha.add(const Duration(hours: 1));
      expect(DayLight.phaseFor(times, during), DayPhase.night);
    });
  });

  group('phaseFromClock fallback when no location is set', () {
    test('maps each hour band', () {
      expect(DayLight.phaseFromClock(DateTime(2026, 1, 1, 4, 30)), DayPhase.fajr);
      expect(DayLight.phaseFromClock(DateTime(2026, 1, 1, 9, 0)), DayPhase.morning);
      expect(
        DayLight.phaseFromClock(DateTime(2026, 1, 1, 13, 0)),
        DayPhase.afternoon,
      );
      expect(
        DayLight.phaseFromClock(DateTime(2026, 1, 1, 17, 0)),
        DayPhase.evening,
      );
      expect(DayLight.phaseFromClock(DateTime(2026, 1, 1, 23, 0)), DayPhase.night);
      expect(DayLight.phaseFromClock(DateTime(2026, 1, 1, 2, 0)), DayPhase.night);
    });
  });

  group('DayLight.copy', () {
    test('every phase has both greetings and a shipped asset', () {
      for (final phase in DayPhase.values) {
        final light = DayLight.forPhase(phase, isDark: true);
        expect(light.phase, phase);
        expect(light.greetingEn, isNotEmpty);
        expect(light.greetingUr, isNotEmpty);
        expect(light.heroAsset, startsWith('assets/images/'));
        expect(light.heroAsset, endsWith('.webp'));
      }
    });

    test('warmth peaks at evening and bottoms out at night', () {
      final evening = DayLight.forPhase(DayPhase.evening, isDark: true);
      final night = DayLight.forPhase(DayPhase.night, isDark: true);
      expect(evening.warmth, 1.0);
      expect(night.warmth, lessThan(evening.warmth));
      for (final phase in DayPhase.values) {
        final light = DayLight.forPhase(phase, isDark: true);
        expect(light.warmth, inInclusiveRange(0.0, 1.0));
      }
    });

    test('night phases are flagged, daylight phases are not', () {
      expect(DayLight.forPhase(DayPhase.night, isDark: true).isNight, isTrue);
      expect(DayLight.forPhase(DayPhase.fajr, isDark: true).isNight, isTrue);
      for (final phase in [
        DayPhase.morning,
        DayPhase.afternoon,
        DayPhase.evening,
      ]) {
        expect(DayLight.forPhase(phase, isDark: true).isNight, isFalse);
      }
    });
  });

  group('heroGradient keeps the painter on a stable luminance band', () {
    test('provides exactly three stops in both brightnesses', () {
      for (final phase in DayPhase.values) {
        final dark = DayLight.forPhase(phase, isDark: true).heroGradient(true);
        final light = DayLight.forPhase(phase, isDark: true).heroGradient(false);
        expect(dark.length, 3, reason: 'dark $phase');
        expect(light.length, 3, reason: 'light $phase');
      }
    });

    test('dark gradients stay dark enough for the white countdown numerals', () {
      double luminanceOf(Color c) => c.computeLuminance();
      for (final phase in DayPhase.values) {
        final stops = DayLight.forPhase(phase, isDark: true).heroGradient(true);
        for (final stop in stops) {
          expect(
            luminanceOf(stop),
            lessThan(0.05),
            reason: '$phase dark stop ${stop.toARGB32().toRadixString(16)}',
          );
        }
      }
    });

    test('light gradients stay bright enough for the ink headline', () {
      for (final phase in DayPhase.values) {
        final stops = DayLight.forPhase(phase, isDark: true).heroGradient(false);
        for (final stop in stops) {
          expect(
            stop.computeLuminance(),
            greaterThan(0.75),
            reason: '$phase light stop',
          );
        }
      }
    });

    test('the three phases differ from one another in dark mode', () {
      final gradients = {
        for (final phase in DayPhase.values)
          phase: DayLight.forPhase(phase, isDark: true).heroGradient(true).first,
      };
      expect(gradients.values.toSet().length, DayPhase.values.length);
    });
  });

  group('DayLight.resolve', () {
    test('falls back to the clock when prayer times are unavailable', () {
      final light = DayLight.resolve(
        today: null,
        now: DateTime(2026, 1, 1, 17, 0),
        isDark: true,
      );
      expect(light.phase, DayPhase.evening);
    });

    test('uses real boundaries when prayer times exist', () {
      final times = timesOn(DateTime(2026, 11, 11));
      final light = DayLight.resolve(
        today: times,
        now: times.maghrib.add(const Duration(minutes: 5)),
        isDark: false,
      );
      expect(light.phase, DayPhase.evening);
      expect(light.accent, const Color(0xFF8C661F));
    });
  });

  group('skyTint stays a whisper so it cannot shift text contrast', () {
    test('every tint is at most 12% alpha', () {
      for (final phase in DayPhase.values) {
        for (final isDark in [true, false]) {
          final tint = DayLight.forPhase(phase, isDark: isDark).skyTint;
          expect(
            tint.a,
            lessThanOrEqualTo(0.12),
            reason: '$phase isDark=$isDark',
          );
        }
      }
    });
  });

  group('accents never fall back to a raw text colour', () {
    test('dark accents are legible tokens, not pure black or white', () {
      for (final phase in DayPhase.values) {
        final accent = DayLight.forPhase(phase, isDark: true).accent;
        expect(accent, isNot(HubColors.offBlack));
        expect(accent, isNot(Colors.white));
        expect(accent.computeLuminance(), greaterThan(0.2));
      }
    });
  });
}