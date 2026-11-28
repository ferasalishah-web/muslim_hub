import 'package:flutter_test/flutter_test.dart';
import 'package:hijri/hijri_calendar.dart';
import 'package:muslim_hub/core/providers/app_settings_notifier.dart';
import 'package:muslim_hub/features/home/presentation/widgets/home_event_dialog.dart';

void main() {
  group('24-Hour Event Window Tests (Friday & Eid)', () {
    final regularHijri = HijriCalendar()
      ..hYear = 1446
      ..hMonth = 5
      ..hDay = 15;

    test('Friday 12:00 AM (midnight) triggers Jumuah event', () {
      // 2026-11-06 was a Friday
      final fridayMidnight = DateTime(2026, 11, 6, 0, 0);
      expect(fridayMidnight.weekday, DateTime.friday);

      final events = homeEventsOn(fridayMidnight, regularHijri, {});
      expect(events.any((e) => e.event == HomeEvent.friday), isTrue);
    });

    test('Friday afternoon (e.g. 2:30 PM) triggers Jumuah event', () {
      final fridayAfternoon = DateTime(2026, 11, 6, 14, 30);
      final events = homeEventsOn(fridayAfternoon, regularHijri, {});
      expect(events.any((e) => e.event == HomeEvent.friday), isTrue);
    });

    test('Friday 11:59 PM triggers Jumuah event', () {
      final fridayNight = DateTime(2026, 11, 6, 23, 59);
      final events = homeEventsOn(fridayNight, regularHijri, {});
      expect(events.any((e) => e.event == HomeEvent.friday), isTrue);
    });

    test('Saturday 12:00 AM (midnight) ends Jumuah event immediately', () {
      final saturdayMidnight = DateTime(2026, 11, 7, 0, 0);
      expect(saturdayMidnight.weekday, DateTime.saturday);

      final events = homeEventsOn(saturdayMidnight, regularHijri, {});
      expect(events.any((e) => e.event == HomeEvent.friday), isFalse);
    });

    test('Thursday 11:59 PM does NOT trigger Jumuah event', () {
      final thursdayNight = DateTime(2026, 11, 5, 23, 59);
      expect(thursdayNight.weekday, DateTime.thursday);

      final events = homeEventsOn(thursdayNight, regularHijri, {});
      expect(events.any((e) => e.event == HomeEvent.friday), isFalse);
    });

    test('Eid al-Fitr (1 Shawwal) is strictly 24 hours', () {
      final tuesday = DateTime(2026, 3, 20, 10, 0);
      final eidFitr = HijriCalendar()
        ..hYear = 1447
        ..hMonth = 10
        ..hDay = 1;
      final dayAfterEid = HijriCalendar()
        ..hYear = 1447
        ..hMonth = 10
        ..hDay = 2;

      expect(
        homeEventsOn(tuesday, eidFitr, {}).any((e) => e.event == HomeEvent.eid),
        isTrue,
      );
      expect(
        homeEventsOn(tuesday, dayAfterEid, {})
            .any((e) => e.event == HomeEvent.eid),
        isFalse,
      );
    });

    test('Eid al-Adha (10 Dhul Hijjah) is strictly 24 hours', () {
      final tuesday = DateTime(2026, 5, 27, 10, 0);
      final eidAdha = HijriCalendar()
        ..hYear = 1447
        ..hMonth = 12
        ..hDay = 10;
      final dayAfterEid = HijriCalendar()
        ..hYear = 1447
        ..hMonth = 12
        ..hDay = 11;

      expect(
        homeEventsOn(tuesday, eidAdha, {})
            .any((e) => e.event == HomeEvent.eid),
        isTrue,
      );
      expect(
        homeEventsOn(tuesday, dayAfterEid, {})
            .any((e) => e.event == HomeEvent.eid),
        isFalse,
      );
    });
  });
}

