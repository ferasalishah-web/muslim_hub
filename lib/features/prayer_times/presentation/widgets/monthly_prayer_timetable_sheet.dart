import 'package:adhan/adhan.dart';
import 'package:flutter/material.dart';
import 'package:muslim_hub/data/models/user_location.dart';
import 'package:muslim_hub/features/prayer_times/presentation/screens/monthly_prayer_timetable_screen.dart';

export 'package:muslim_hub/features/prayer_times/presentation/screens/monthly_prayer_timetable_screen.dart';

/// Opens the dedicated Monthly Prayer Timetable Sub-Page.
void showMonthlyPrayerTimetableSheet(
  BuildContext context, {
  required UserLocation location,
  DateTime? initialDate,
  Prayer? initialPrayer = Prayer.fajr,
}) {
  Navigator.of(context).push(
    MaterialPageRoute(
      builder: (context) => MonthlyPrayerTimetableScreen(
        location: location,
        initialDate: initialDate ?? DateTime.now(),
        initialPrayer: initialPrayer,
      ),
    ),
  );
}

/// Backwards compatibility wrapper for MonthlyPrayerTimetableSheet.
/// Renders the new full MonthlyPrayerTimetableScreen.
class MonthlyPrayerTimetableSheet extends StatelessWidget {
  final UserLocation location;
  final DateTime initialDate;
  final Prayer? initialPrayer;

  const MonthlyPrayerTimetableSheet({
    super.key,
    required this.location,
    required this.initialDate,
    this.initialPrayer,
  });

  @override
  Widget build(BuildContext context) {
    return MonthlyPrayerTimetableScreen(
      location: location,
      initialDate: initialDate,
      initialPrayer: initialPrayer,
    );
  }
}
