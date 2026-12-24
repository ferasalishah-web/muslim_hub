import 'package:flutter/widgets.dart';
import 'package:flutter_islamic_icons/flutter_islamic_icons.dart';
import 'package:muslim_hub/core/typography/localized_font.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';

/// Single Source of Truth for Muslim Hub's unified icon catalog.
///
/// Enforces one cohesive stroke weight across the entire app:
/// - **Islamic Concepts:** `FlutterIslamicIcons` Outline (`quran`, `kaaba`, `prayer`)
/// - **General UI & Navigation:** `PhosphorIcons` Regular (Outline)
///
/// Swap any icon here once to update every screen that uses it.
abstract final class HubIcons {
  // --- Sacred Islamic Symbols (Unified FlutterIslamicIcons Outline Family) ---
  static const IconData quran = FlutterIslamicIcons.quran;
  static const IconData mushaf = PhosphorIcons.bookOpenText;
  static const IconData mosque = FlutterIslamicIcons.mosque;
  static const IconData duas = FlutterIslamicIcons.prayer;
  static const IconData kaaba = FlutterIslamicIcons.kaaba;
  static const IconData sajadah = FlutterIslamicIcons.sajadah;
  static const IconData qibla = FlutterIslamicIcons.qibla2;
  static const IconData tasbeeh = FlutterIslamicIcons.tasbih2;
  static const IconData namesOfAllah = FlutterIslamicIcons.allah99;
  static const IconData islamicCalendar = FlutterIslamicIcons.calendar;
  static const IconData ramadan = FlutterIslamicIcons.crescentMoon;
  static const IconData zakat = FlutterIslamicIcons.zakat;

  // --- Prayer & Time ---
  static const IconData timings = PhosphorIcons.clock;
  static const IconData calculationMethod = PhosphorIcons.compass;
  static const IconData calendar = PhosphorIcons.calendarBlank;
  static const IconData notifications = PhosphorIcons.bellRinging;

  // --- General Settings & Utility ---
  static const IconData language = PhosphorIcons.translate;
  static const IconData location = PhosphorIcons.mapPin;
  static const IconData theme = PhosphorIcons.palette;
  static const IconData haptics = PhosphorIcons.handTap;
  static const IconData clearCache = PhosphorIcons.broom;
  static const IconData feedback = PhosphorIcons.envelopeSimple;
  static const IconData privacy = PhosphorIcons.shieldCheck;
  static const IconData rate = PhosphorIcons.star;
  static const IconData credits = PhosphorIcons.heart;
  static const IconData version = PhosphorIcons.info;
  static const IconData download = PhosphorIcons.cloudArrowDown;
  static const IconData downloading = PhosphorIcons.arrowCircleDown;
  static const IconData close = PhosphorIcons.x;
  static const IconData reset = PhosphorIcons.arrowCounterClockwise;
  static const IconData bookmark = PhosphorIcons.bookmarkSimple;
  static const IconData bookmarkFilled = PhosphorIcons.bookmarkSimpleFill;

  // --- Locale-Aware Directional Navigation ---
  static IconData back(BuildContext context) =>
      isUrduLocale(context) ? PhosphorIcons.arrowRight : PhosphorIcons.arrowLeft;

  static IconData chevron(BuildContext context) =>
      isUrduLocale(context) ? PhosphorIcons.caretLeft : PhosphorIcons.caretRight;
}

