import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:hijri/hijri_calendar.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:muslim_hub/core/navigation/hub_page_route.dart';
import 'package:muslim_hub/core/providers/app_settings_notifier.dart';
import 'package:muslim_hub/core/utils/test_environment.dart';
import 'package:muslim_hub/data/providers/shared_prefs_provider.dart';
import 'package:muslim_hub/features/home/presentation/screens/eid_celebration_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Distinguishes Eid al-Fitr (1–3 Shawwal) from Eid al-Adha (10–13 Dhul-Hijjah).
enum EidKind { fitr, adha }

/// Resolves which Eid is active (or nearest for preview) from a corrected Hijri date.
EidKind resolveEidKind(HijriCalendar hijri) {
  if (hijri.hMonth == 12 && hijri.hDay >= 10 && hijri.hDay <= 13) {
    return EidKind.adha;
  }
  if (hijri.hMonth == 10 && hijri.hDay >= 1 && hijri.hDay <= 3) {
    return EidKind.fitr;
  }
  // Outside actual Eid days (e.g. Developer preview): pick the upcoming Eid.
  return (hijri.hMonth >= 10 && hijri.hMonth <= 12) ? EidKind.adha : EidKind.fitr;
}

/// Returns true when [hijri] falls on an actual Eid day (1–3 Shawwal or 10–13 Dhul-Hijjah).
bool isActualEidDay(HijriCalendar hijri) {
  final isFitr = hijri.hMonth == 10 && hijri.hDay >= 1 && hijri.hDay <= 3;
  final isAdha = hijri.hMonth == 12 && hijri.hDay >= 10 && hijri.hDay <= 13;
  return isFitr || isAdha;
}

/// One occurrence of an event: a particular Friday, this year's Ramadan or
/// this year's Eid. The greeting opens once per occurrence.
class HomeEventOccurrence {
  const HomeEventOccurrence(this.event, this.id);

  final HomeEvent event;
  final String id;
}

/// The events to greet the user with today: real ones from the Hijri calendar
/// plus any turned on in the developer panel.
/// Priority order: Eid > Ramadan > Friday.
List<HomeEventOccurrence> homeEventsOn(
  DateTime now,
  HijriCalendar hijri,
  Set<HomeEvent> previews,
) {
  final isEid = isActualEidDay(hijri);
  final isFridayWindow = now.weekday == DateTime.friday;

  return [
    if (isEid || previews.contains(HomeEvent.eid))
      HomeEventOccurrence(
        HomeEvent.eid,
        'eid-${hijri.hYear}-${hijri.hMonth}-${hijri.hDay}',
      ),
    if (hijri.hMonth == 9 || previews.contains(HomeEvent.ramadan))
      HomeEventOccurrence(HomeEvent.ramadan, 'ramadan-${hijri.hYear}'),
    if (isFridayWindow || previews.contains(HomeEvent.friday))
      HomeEventOccurrence(
        HomeEvent.friday,
        'friday-${now.year}-${now.month}-${now.day}',
      ),
  ];
}

/// Remembers which event greetings the user has already seen for an occurrence.
class HomeEventDialogTracker {
  const HomeEventDialogTracker(this._preferences);

  final SharedPreferences _preferences;

  static String _key(HomeEvent event) => 'home_event_dialog_seen_${event.name}';

  bool wasSeen(HomeEventOccurrence occurrence) =>
      _preferences.getString(_key(occurrence.event)) == occurrence.id;

  Future<void> markSeen(HomeEventOccurrence occurrence) =>
      _preferences.setString(_key(occurrence.event), occurrence.id);

  Future<void> reset(HomeEvent event) => _preferences.remove(_key(event));
}

final homeEventDialogTrackerProvider = Provider<HomeEventDialogTracker>(
  (ref) => HomeEventDialogTracker(ref.watch(sharedPreferencesProvider)),
);

/// Opens the full-page [EidCelebrationScreen] sub-page (replaces the legacy
/// modal bottom sheet while keeping all existing callers compatible).
Future<void> showEidCelebrationSheet(
  BuildContext context, {
  required EidKind kind,
}) {
  if (!isTestBinding) {
    HapticFeedback.lightImpact();
  }
  return Navigator.of(context).push<void>(
    HubPageRoute<void>(
      builder: (_) => EidCelebrationScreen(kind: kind),
    ),
  );
}
