import 'package:adhan/adhan.dart';
import 'package:clock/clock.dart';
import 'package:flutter/material.dart';
import 'package:muslim_hub/core/theme/app_colors.dart';

/// The five windows the Home experience shifts between across a day.
///
/// One design system, five moods. Nothing here replaces [HubColors] — every
/// value is a low-alpha overlay laid *behind* existing surfaces, so text
/// contrast ratios stay exactly where they were.
enum DayPhase {
  /// Pre-dawn, from Isha's end until sunrise.
  fajr,

  /// Sunrise until Dhuhr. Clear, light, awake.
  morning,

  /// Dhuhr until Asr. Brightest, most energetic window.
  afternoon,

  /// Asr until Isha — the gold peak around Maghrib.
  evening,

  /// Isha until the next Fajr. Deep, quiet, low light.
  night,
}

/// Palette + copy for one [DayPhase].
class DayLight {
  const DayLight({
    required this.phase,
    required this.warmth,
    required this.skyTint,
    required this.accent,
    required this.greetingEn,
    required this.greetingUr,
    required this.heroAsset,
  });

  final DayPhase phase;

  /// 0.0 = cool and dim, 1.0 = gold at its strongest.
  final double warmth;

  /// Low-alpha wash painted over the page background.
  final Color skyTint;

  /// Phase-specific accent used for hairline rules and the greeting's dot.
  final Color accent;

  final String greetingEn;
  final String greetingUr;

  /// Prayer artwork that already ships in `assets/images/`.
  final String heroAsset;

  bool get isNight => phase == DayPhase.night || phase == DayPhase.fajr;

  /// Hero-card backdrop for this phase.
  ///
  /// Each phase keeps the same three-stop structure so the astrolabe painter
  /// above it always has the same luminance band to sit on — only the hue
  /// drifts, never the depth. That is what keeps the countdown numerals legally
  /// contrast-safe at every hour of the day.
  List<Color> heroGradient(bool isDark) {
    if (isDark) {
      return switch (phase) {
        DayPhase.fajr => const [
            Color(0xFF0C1B22),
            Color(0xFF07131A),
            Color(0xFF040C11),
          ],
        DayPhase.morning => const [
            Color(0xFF0B2119),
            Color(0xFF061510),
            Color(0xFF030D0A),
          ],
        DayPhase.afternoon => const [
            Color(0xFF0D231C),
            Color(0xFF071611),
            Color(0xFF040D0A),
          ],
        DayPhase.evening => const [
            Color(0xFF20190E),
            Color(0xFF140F08),
            Color(0xFF0A0805),
          ],
        DayPhase.night => const [
            Color(0xFF08131E),
            Color(0xFF050C13),
            Color(0xFF030709),
          ],
      };
    }
    return switch (phase) {
      DayPhase.fajr => const [
          Color(0xFFF7FBFD),
          Color(0xFFEDF5F9),
          Color(0xFFE1EDF3),
        ],
      DayPhase.morning => const [
          Color(0xFFFFFFFF),
          Color(0xFFF3F8F5),
          Color(0xFFE7F2EC),
        ],
      DayPhase.afternoon => const [
          Color(0xFFFFFFFF),
          Color(0xFFF4F9F6),
          Color(0xFFE8F4EE),
        ],
      DayPhase.evening => const [
          Color(0xFFFFFDF8),
          Color(0xFFFDF7EA),
          Color(0xFFF7EDD8),
        ],
      DayPhase.night => const [
          Color(0xFFFAFCFE),
          Color(0xFFF1F6FA),
          Color(0xFFE5EEF5),
        ],
    };
  }

  // ---------------------------------------------------------------------------
  // Phase resolution
  // ---------------------------------------------------------------------------

  /// Maps "the prayer we are counting down to" onto the window we are inside.
  ///
  /// This is the cheapest correct source: the home snapshot already recomputes
  /// at every prayer boundary, so no extra clock work is needed.
  static DayPhase phaseForPrayer(Prayer next) {
    return switch (next) {
      Prayer.fajr => DayPhase.night,
      Prayer.sunrise => DayPhase.fajr,
      Prayer.dhuhr => DayPhase.morning,
      Prayer.asr => DayPhase.afternoon,
      Prayer.maghrib => DayPhase.evening,
      Prayer.isha => DayPhase.evening,
      Prayer.none => DayPhase.night,
    };
  }

  /// Picks the phase that contains [now] using today's prayer times.
  ///
  /// Deliberately ignores sunrise as a *phase boundary* for the night windows —
  /// Fajr runs until sunrise so the earliest prayer keeps its own dawn mood.
  static DayPhase phaseFor(PrayerTimes today, DateTime now) {
    final sunrise = today.sunrise;
    final fajr = today.fajr;
    final dhuhr = today.dhuhr;
    final asr = today.asr;
    final maghrib = today.maghrib;
    final isha = today.isha;

    if (now.isBefore(fajr)) return DayPhase.night;
    if (now.isBefore(sunrise)) return DayPhase.fajr;
    if (now.isBefore(dhuhr)) return DayPhase.morning;
    if (now.isBefore(asr)) return DayPhase.afternoon;
    if (now.isBefore(maghrib)) return DayPhase.evening;
    if (now.isBefore(isha)) return DayPhase.evening;
    return DayPhase.night;
  }

  /// Resolves the full palette for [now]. Returns the overnight [night] palette
  /// when prayer times are unavailable so callers never branch on null.
  static DayLight resolve({
    required PrayerTimes? today,
    required DateTime? now,
    required bool isDark,
  }) {
    final moment = now ?? clock.now();
    final phase = today == null
        ? phaseFromClock(moment)
        : phaseFor(today, moment);
    return forPhase(phase, isDark: isDark);
  }

  /// Fallback when no location is set yet: approximate from the wall clock.
  static DayPhase phaseFromClock(DateTime now) {
    final hour = now.hour;
    if (hour >= 4 && hour < 6) return DayPhase.fajr;
    if (hour >= 6 && hour < 12) return DayPhase.morning;
    if (hour >= 12 && hour < 16) return DayPhase.afternoon;
    if (hour >= 16 && hour < 20) return DayPhase.evening;
    return DayPhase.night;
  }

  static DayLight forPhase(DayPhase phase, {required bool isDark}) {
    return switch (phase) {
      DayPhase.fajr => DayLight(
          phase: phase,
          warmth: 0.35,
          skyTint: isDark
              ? const Color(0x141E3A46)
              : const Color(0x140E7A93),
          accent: isDark ? const Color(0xFF8FB6C4) : const Color(0xFF2C6B82),
          greetingEn: 'Fajr mubarak — the day begins',
          greetingUr: 'فجر مبارک — دن کی شروعات',
          heroAsset: 'assets/images/fajr.webp',
        ),
      DayPhase.morning => DayLight(
          phase: phase,
          warmth: 0.5,
          skyTint: isDark
              ? const Color(0x0F0E5C43)
              : const Color(0x0F0E9F6E),
          accent: isDark ? const Color(0xFF34D399) : HubColors.sagePrimary,
          greetingEn: 'Good morning — aaj kya plan hai?',
          greetingUr: 'صبح بخیر — آج کا کیا ارادہ ہے؟',
          heroAsset: 'assets/images/dhuhr.webp',
        ),
      DayPhase.afternoon => DayLight(
          phase: phase,
          warmth: 0.65,
          skyTint: isDark
              ? const Color(0x12156B4C)
              : const Color(0x12055C43),
          accent: isDark ? const Color(0xFF5EEAD4) : HubColors.sagePrimary,
          greetingEn: 'Aap ka din kaisa ja raha hai?',
          greetingUr: 'آپ کا دن کیسا جا رہا ہے؟',
          heroAsset: 'assets/images/dhuhr.webp',
        ),
      DayPhase.evening => DayLight(
          phase: phase,
          warmth: 1.0,
          skyTint: isDark
              ? const Color(0x1AC5A059)
              : const Color(0x16C58A32),
          accent: isDark ? HubColors.goldSoft : const Color(0xFF8C661F),
          greetingEn: 'Maghrib mubarak — a moment of shukr',
          greetingUr: 'مغرب مبارک — شکر کا وقت',
          heroAsset: 'assets/images/maghrib.webp',
        ),
      DayPhase.night => DayLight(
          phase: phase,
          warmth: 0.2,
          skyTint: isDark
              ? const Color(0x140A1F2E)
              : const Color(0x120B3A5C),
          accent: isDark ? const Color(0xFF9DBFD4) : const Color(0xFF2A5B78),
          greetingEn: 'Isha mubarak — ab aaram?',
          greetingUr: 'عشاء مبارک — اب آرام؟',
          heroAsset: 'assets/images/isha.webp',
        ),
    };
  }
}