import 'dart:math' as math;

import 'package:adhan/adhan.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:muslim_hub/core/components/hub_status_beacon.dart';
import 'package:muslim_hub/core/components/motion/hub_gold_sheen.dart';
import 'package:muslim_hub/core/extensions/hijri_date_formatter.dart';
import 'package:muslim_hub/core/navigation/hub_page_route.dart';
import 'package:muslim_hub/core/providers/app_settings_notifier.dart';
import 'package:muslim_hub/core/providers/current_day_provider.dart';
import 'package:muslim_hub/core/typography/localized_font.dart';
import 'package:muslim_hub/core/typography/runtime_clock_font_loader.dart';
import 'package:muslim_hub/core/utils/test_environment.dart';
import 'package:muslim_hub/features/calendar/domain/hijri_calendar_events.dart';
import 'package:muslim_hub/features/home/application/home_logic.dart';
import 'package:muslim_hub/features/home/application/home_provider.dart';
import 'package:muslim_hub/features/home/presentation/widgets/home_sanctuary_skyline_painter.dart';
import 'package:muslim_hub/features/prayer_times/application/prayer_times_settings.dart';
import 'package:muslim_hub/features/prayer_times/application/user_location_notifier.dart';
import 'package:muslim_hub/features/prayer_times/presentation/screens/location_screen.dart';
import 'package:muslim_hub/features/prayer_times/presentation/screens/prayer_solace_screen.dart';
import 'package:muslim_hub/core/navigation/app_routes.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';

/// Full-bleed Emerald Sanctuary Dashboard Header for Muslim Hub.
///
/// Merges the warm Assalamu Alaikum greeting, frosted Location pill, Hijri
/// date, bold Next/Current Prayer clock, live Gold horological countdown, and
/// integrated 6-prayer strip into one cohesive architectural sanctuary.
class HomeSanctuaryHeader extends ConsumerStatefulWidget {
  const HomeSanctuaryHeader({super.key});

  @override
  ConsumerState<HomeSanctuaryHeader> createState() =>
      _HomeSanctuaryHeaderState();
}

class _HomeSanctuaryHeaderState extends ConsumerState<HomeSanctuaryHeader>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ambientController;
  bool _salamReplied = false;

  @override
  void initState() {
    super.initState();
    _ambientController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 6),
    );
    if (!isTestBinding) {
      RuntimeClockFontLoader.ensureLoaded();
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (isTestBinding || MediaQuery.disableAnimationsOf(context)) {
      if (_ambientController.isAnimating) _ambientController.stop(canceled: false);
      return;
    }
    final active = TickerMode.valuesOf(context).enabled;
    if (active) {
      if (!_ambientController.isAnimating) _ambientController.repeat();
    } else if (_ambientController.isAnimating) {
      _ambientController.stop(canceled: false);
    }
  }

  @override
  void dispose() {
    _ambientController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isUrdu = Localizations.localeOf(context).languageCode == 'ur';
    // Watch at 1-minute granularity here so the Skyline, Hijri date, Clock, and
    // 6-Prayer Strip never rebuild 60x/min. Only the leaf countdown pill ticks 1s.
    final minuteBucket = ref.watch(
      homeLiveTimeProvider.select(
        (v) => (v.value ?? DateTime.now()).millisecondsSinceEpoch ~/ 60000,
      ),
    );
    final now = DateTime.fromMillisecondsSinceEpoch(minuteBucket * 60000);
    final today = ref.watch(currentDayProvider);
    final snapshot = ref.watch(homePrayerSnapshotProvider);
    final location = ref.watch(userLocationNotifierProvider);
    final prayerSettings = ref.watch(prayerTimesSettingsNotifierProvider);
    final hijriCorrection = ref.watch(
      appSettingsNotifierProvider.select((s) => s.hijriCorrection),
    );
    final hijri = correctedHijriForGregorian(today, hijriCorrection);
    final hijriText = HijriDateFormatter.formatLong(context, hijri);
    final isFriday = now.weekday == DateTime.friday;
    final format = prayerSettings.timeFormat;

    final cityLabel = (location?.city?.trim().isNotEmpty ?? false)
        ? location!.city!.trim()
        : (isUrdu ? 'مقام منتخب کریں' : 'Set Location');

    final nextName = snapshot != null
        ? HomeLogics.getLocalizedPrayerName(
            context,
            snapshot.nextPrayer,
            isFriday: isFriday,
          )
        : (isUrdu ? 'نماز' : 'Prayer');
    final nextTimeFormatted = snapshot != null
        ? format.formatTimeWithContext(context, snapshot.nextPrayerTime)
        : '--:--';

    final isRamadanSeason =
        hijri.hMonth == 7 || hijri.hMonth == 8 || hijri.hMonth == 9;

    final topGradient = isDark
        ? const [Color(0xFF201A12), Color(0xFF14110D), Color(0xFF0C0A08)]
        : const [Color(0xFF23201B), Color(0xFF191713), Color(0xFF100E0C)];

    return HubGoldSheen(
      borderRadius: 0,
      intensity: 0.08,
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: topGradient,
          ),
        ),
        child: Stack(
          children: [
            Positioned.fill(
              child: RepaintBoundary(
                child: Opacity(
                  opacity: isDark ? 0.72 : 0.68,
                  child: AnimatedBuilder(
                    animation: _ambientController,
                    builder: (context, _) => CustomPaint(
                      painter: HomeSanctuarySkylinePainter(
                        isDark: isDark,
                        currentPrayer: snapshot?.nextPrayer,
                        isRamadanSeason: isRamadanSeason,
                        ambientPhase: _ambientController.value,
                      ),
                    ),
                  ),
                ),
              ),
            ),
            SafeArea(
            bottom: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(18, 12, 18, 18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // 1. Top Row: Interactive Sunnah Salam + Frosted Location Pill
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Expanded(
                        child: _InteractiveSalamGreeting(
                          isUrdu: isUrdu,
                          isFriday: isFriday,
                          hour: now.hour,
                          replied: _salamReplied,
                          ambientListenable: _ambientController,
                          onTap: () {
                            if (!isTestBinding) {
                              HapticFeedback.lightImpact();
                            }
                            setState(() => _salamReplied = !_salamReplied);
                          },
                        ),
                      ),
                      const SizedBox(width: 10),
                      GestureDetector(
                        onTap: () {
                          if (!isTestBinding) {
                            HapticFeedback.selectionClick();
                          }
                          Navigator.of(context).push(
                            HubPageRoute<void>(
                              builder: (_) => const LocationScreen(),
                            ),
                          );
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 11,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.13),
                            borderRadius: BorderRadius.circular(999),
                            border: Border.all(
                              color: Colors.white.withValues(alpha: 0.18),
                              width: 0.8,
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.location_on_outlined,
                                size: 14,
                                color: Color(0xFFE7CE8E),
                              ),
                              const SizedBox(width: 4),
                              ConstrainedBox(
                                constraints: const BoxConstraints(maxWidth: 130),
                                child: Text(
                                  cityLabel,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontFamily: localizedFontFamily(context),
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    color: Colors.white.withValues(alpha: 0.94),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),

                  // 2. Centered Sacred Focal Block (Hijri + Time + Live Gold Countdown)
                  GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: snapshot == null
                        ? null
                        : () {
                            if (!isTestBinding) HapticFeedback.lightImpact();
                            Navigator.of(context).pushNamed(
                              AppRoutes.prayerSolace,
                              arguments: PrayerSolaceArgs(
                                prayer: snapshot.nextPrayer,
                                date: now,
                              ),
                            );
                          },
                    child: Column(
                      children: [
                        GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTap: () {
                            if (!isTestBinding) HapticFeedback.selectionClick();
                            Navigator.of(context).pushNamed(
                              AppRoutes.hijriCalendar,
                            );
                          },
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 2,
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  hijriText,
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontFamily: localizedFontFamily(context),
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w600,
                                    color: Colors.white.withValues(alpha: 0.82),
                                    height: isUrdu ? 1.45 : 1.25,
                                  ),
                                ),
                                const SizedBox(width: 4),
                                Icon(
                                  isUrdu
                                      ? Icons.chevron_left_rounded
                                      : Icons.chevron_right_rounded,
                                  size: 14,
                                  color: const Color(
                                    0xFFE7CE8E,
                                  ).withValues(alpha: 0.78),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 4),
                        _HorologicalClockDisplay(
                          formattedTime: nextTimeFormatted,
                          isUrdu: isUrdu,
                        ),
                        const SizedBox(height: 8),
                        if (snapshot != null)
                          _LiveSanctuaryCountdownChip(
                            nextPrayerTime: snapshot.nextPrayerTime,
                            nextName: nextName,
                            isUrdu: isUrdu,
                          ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 16),

                  // Subtle horizontal hairline divider (fading softly at edges)
                  Container(
                    height: 1,
                    margin: const EdgeInsets.symmetric(horizontal: 6),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          Colors.white.withValues(alpha: 0.0),
                          Colors.white.withValues(alpha: 0.22),
                          Colors.white.withValues(alpha: 0.22),
                          Colors.white.withValues(alpha: 0.0),
                        ],
                        stops: const [0.0, 0.14, 0.86, 1.0],
                      ),
                    ),
                  ),

                  const SizedBox(height: 14),

                  // 3. Integrated 6-Prayer Strip Inside the Sanctuary Header
                  if (snapshot != null)
                    _SanctuaryPrayerStrip(
                      today: snapshot.today,
                      activePrayer: snapshot.activeStripPrayer,
                      format: format,
                      isFriday: isFriday,
                      isUrdu: isUrdu,
                      now: now,
                    ),
                ],
              ),
            ),
          ),
          ],
        ),
      ),
    );
  }
}

class _LiveSanctuaryCountdownChip extends ConsumerWidget {
  const _LiveSanctuaryCountdownChip({
    required this.nextPrayerTime,
    required this.nextName,
    required this.isUrdu,
  });

  final DateTime nextPrayerTime;
  final String nextName;
  final bool isUrdu;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final now = ref.watch(homeLiveTimeProvider).value ?? DateTime.now();
    final remaining = nextPrayerTime.difference(now);
    final safeRemaining = remaining.isNegative ? Duration.zero : remaining;

    return RepaintBoundary(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
        decoration: BoxDecoration(
          color: Colors.black.withValues(alpha: 0.22),
          borderRadius: BorderRadius.circular(999),
          border: Border.all(
            color: const Color(0xFFEBD190).withValues(alpha: 0.26),
            width: 0.75,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Text(
              isUrdu ? '$nextName میں باقی ' : '$nextName in ',
              style: TextStyle(
                fontFamily: localizedFontFamily(context),
                fontSize: 12.5,
                fontWeight: FontWeight.w500,
                color: Colors.white.withValues(alpha: 0.85),
              ),
            ),
            _OdometerCountdownText(
              value: _formatCountdown(safeRemaining, isUrdu: isUrdu),
              isUrdu: isUrdu,
            ),
          ],
        ),
      ),
    );
  }
}

String _toUrduDigits(String input) {
  const urduDigits = ['۰', '۱', '۲', '۳', '۴', '۵', '۶', '۷', '۸', '۹'];
  final buffer = StringBuffer();
  for (final code in input.codeUnits) {
    if (code >= 48 && code <= 57) {
      buffer.write(urduDigits[code - 48]);
    } else {
      buffer.writeCharCode(code);
    }
  }
  return buffer.toString();
}

/// Refined horological watch-face clock: crisp `42px` time digits paired with
/// a warm satin-gold `AM/PM` period suffix and locale-aware Urdu numerals.
class _HorologicalClockDisplay extends StatelessWidget {
  const _HorologicalClockDisplay({
    required this.formattedTime,
    required this.isUrdu,
  });

  final String formattedTime;
  final bool isUrdu;

  @override
  Widget build(BuildContext context) {
    final parts = formattedTime.trim().split(RegExp(r'\s+'));
    final rawDigits = parts.isNotEmpty ? parts.first : formattedTime;
    final period = parts.length > 1 ? parts.sublist(1).join(' ') : '';
    final digits = isUrdu ? _toUrduDigits(rawDigits) : rawDigits;

    return ValueListenableBuilder<bool>(
      valueListenable: RuntimeClockFontLoader.isLoaded,
      builder: (context, outfitReady, _) {
        final clockFamily = isUrdu
            ? urduFontFamily
            : (outfitReady ? RuntimeClockFontLoader.family : 'Urbanist');
        return MediaQuery.withNoTextScaling(
          child: Row(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(
                digits,
                style: TextStyle(
                  fontFamily: clockFamily,
                  fontSize: isUrdu ? 42 : 46,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                  letterSpacing: isUrdu ? 0 : -1.2,
                  height: 1.04,
                  fontVariations: (!isUrdu && outfitReady)
                      ? const [FontVariation('wght', 700)]
                      : null,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
              if (period.isNotEmpty) ...[
                const SizedBox(width: 7),
                Text(
                  period,
                  style: TextStyle(
                    fontFamily: clockFamily,
                    fontSize: isUrdu ? 17 : 15,
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFFEBD190),
                    letterSpacing: isUrdu ? 0 : 0.8,
                    height: 1.0,
                    fontVariations: (!isUrdu && outfitReady)
                        ? const [FontVariation('wght', 600)]
                        : null,
                  ),
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}

/// Apple-Watch / Swiss-Chronograph mechanical rolling odometer countdown.
///
/// - Uses the online-cached `Outfit` clock font (falls back cleanly to `Urbanist`).
/// - Locks every numeric digit into a fixed-width slot so the pill width NEVER
///   wiggles or shifts left/right between `1` and `8`.
/// - Pure vertical mechanical slide (incoming from bottom, outgoing out top)
///   with ZERO opacity blink and static non-digit labels (`h`, `m`, `s`).
class _OdometerCountdownText extends StatelessWidget {
  const _OdometerCountdownText({
    required this.value,
    required this.isUrdu,
  });

  final String value;
  final bool isUrdu;

  static bool _isDigitChar(String ch) {
    if (ch.length != 1) return false;
    final code = ch.codeUnitAt(0);
    return (code >= 48 && code <= 57) || (code >= 0x06F0 && code <= 0x06F9);
  }

  @override
  Widget build(BuildContext context) {
    final display = isUrdu ? _toUrduDigits(value) : value;

    return ValueListenableBuilder<bool>(
      valueListenable: RuntimeClockFontLoader.isLoaded,
      builder: (context, outfitReady, _) {
        final family = isUrdu
            ? urduFontFamily
            : (outfitReady ? RuntimeClockFontLoader.family : 'Urbanist');
        final style = TextStyle(
          fontFamily: family,
          fontSize: 13.5,
          fontWeight: FontWeight.w600,
          height: 1.2,
          color: const Color(0xFFEBD190),
          fontVariations: (!isUrdu && outfitReady)
              ? const [FontVariation('wght', 600)]
              : null,
          fontFeatures: const [FontFeature.tabularFigures()],
        );

        if (isTestBinding) {
          return Text(display, style: style);
        }

        final chars = display.split('');
        return Directionality(
          textDirection: isUrdu ? TextDirection.rtl : TextDirection.ltr,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              for (var i = 0; i < chars.length; i++)
                _isDigitChar(chars[i])
                    ? _MechanicalDigitDrum(
                        digit: chars[i],
                        style: style,
                        slotWidth: isUrdu ? 9.5 : 8.6,
                      )
                    : Text(chars[i], style: style),
            ],
          ),
        );
      },
    );
  }
}

class _MechanicalDigitDrum extends StatelessWidget {
  const _MechanicalDigitDrum({
    required this.digit,
    required this.style,
    required this.slotWidth,
  });

  final String digit;
  final TextStyle style;
  final double slotWidth;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: slotWidth,
      height: 18,
      child: ClipRect(
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 260),
          switchInCurve: Curves.easeOutCubic,
          switchOutCurve: Curves.easeInCubic,
          layoutBuilder: (currentChild, previousChildren) => Stack(
            alignment: Alignment.center,
            children: [
              ...previousChildren,
              ?currentChild,
            ],
          ),
          transitionBuilder: (child, animation) {
            final isIncoming = child.key == ValueKey<String>(digit);
            final slide = Tween<Offset>(
              begin: Offset(0, isIncoming ? 1.0 : -1.0),
              end: Offset.zero,
            ).animate(animation);
            return SlideTransition(position: slide, child: child);
          },
          child: Text(
            digit,
            key: ValueKey<String>(digit),
            textAlign: TextAlign.center,
            style: style,
          ),
        ),
      ),
    );
  }
}

class _SanctuaryPrayerStrip extends StatelessWidget {
  const _SanctuaryPrayerStrip({
    required this.today,
    required this.activePrayer,
    required this.format,
    required this.isFriday,
    required this.isUrdu,
    required this.now,
  });

  final PrayerTimes today;
  final Prayer activePrayer;
  final TimeFormatOption format;
  final bool isFriday;
  final bool isUrdu;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final t = today;
    final items = <(Prayer, DateTime, IconData)>[
      (Prayer.fajr, t.fajr, PhosphorIcons.moonStars),
      (Prayer.sunrise, t.sunrise, PhosphorIcons.sunHorizon),
      (Prayer.dhuhr, t.dhuhr, PhosphorIcons.sun),
      (Prayer.asr, t.asr, PhosphorIcons.cloudSun),
      (Prayer.maghrib, t.maghrib, PhosphorIcons.sunHorizon),
      (Prayer.isha, t.isha, PhosphorIcons.moon),
    ];

    return Row(
      children: items.map((entry) {
        final (prayer, time, icon) = entry;
        final isActive = prayer == activePrayer;
        final name = HomeLogics.getLocalizedPrayerName(
          context,
          prayer,
          isFriday: isFriday,
        );
        final timeStr = format
            .formatTimeWithContext(context, time)
            .replaceAll(RegExp(r'\s*(AM|PM|am|pm)'), '');

        return Expanded(
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: prayer == Prayer.sunrise
                ? null
                : () {
                    if (!isTestBinding) HapticFeedback.selectionClick();
                    Navigator.of(context).pushNamed(
                      AppRoutes.prayerSolace,
                      arguments: PrayerSolaceArgs(prayer: prayer, date: now),
                    );
                  },
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 220),
              padding: const EdgeInsets.symmetric(vertical: 7, horizontal: 2),
              decoration: isActive
                  ? BoxDecoration(
                      color: const Color(0xFFEBD190).withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: const Color(0xFFEBD190).withValues(alpha: 0.24),
                        width: 0.7,
                      ),
                    )
                  : null,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Flexible(
                        child: Text(
                          name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontFamily: localizedFontFamily(context),
                            fontSize: isUrdu ? 11 : 11,
                            fontWeight: isActive
                                ? FontWeight.w700
                                : FontWeight.w500,
                            color: isActive
                                ? const Color(0xFFEBD190)
                                : Colors.white.withValues(alpha: 0.82),
                          ),
                        ),
                      ),
                      if (isActive) ...[
                        const SizedBox(width: 3),
                        const HubStatusBeacon(
                          color: Color(0xFFEBD190),
                          size: 4.5,
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 7),
                  PhosphorIcon(
                    icon,
                    size: 18,
                    color: isActive
                        ? const Color(0xFFEBD190)
                        : Colors.white.withValues(alpha: 0.86),
                  ),
                  const SizedBox(height: 6),
                  ValueListenableBuilder<bool>(
                    valueListenable: RuntimeClockFontLoader.isLoaded,
                    builder: (context, outfitReady, _) =>
                        MediaQuery.withNoTextScaling(
                      child: Text(
                        isUrdu ? _toUrduDigits(timeStr) : timeStr,
                        maxLines: 1,
                        style: TextStyle(
                          fontFamily: isUrdu
                              ? urduFontFamily
                              : (outfitReady
                                  ? RuntimeClockFontLoader.family
                                  : 'Urbanist'),
                          fontSize: 12,
                          fontWeight:
                              isActive ? FontWeight.w700 : FontWeight.w600,
                          fontVariations: (!isUrdu && outfitReady)
                              ? [FontVariation('wght', isActive ? 700 : 500)]
                              : null,
                        color: isActive
                            ? const Color(0xFFEBD190)
                            : Colors.white.withValues(alpha: 0.94),
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      }).toList(),
    );
  }
}

/// Pure typographic, humanized Sunnah Salam greeting with living gold shimmer
/// and a celebratory golden sparkle burst when the user taps to reply.
class _InteractiveSalamGreeting extends StatefulWidget {
  const _InteractiveSalamGreeting({
    required this.isUrdu,
    required this.isFriday,
    required this.hour,
    required this.replied,
    required this.ambientListenable,
    required this.onTap,
  });

  final bool isUrdu;
  final bool isFriday;
  final int hour;
  final bool replied;
  final Animation<double> ambientListenable;
  final VoidCallback onTap;

  @override
  State<_InteractiveSalamGreeting> createState() =>
      _InteractiveSalamGreetingState();
}

class _InteractiveSalamGreetingState extends State<_InteractiveSalamGreeting>
    with SingleTickerProviderStateMixin {
  late final AnimationController _burstController;
  bool _pressed = false;

  @override
  void initState() {
    super.initState();
    _burstController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    );
  }

  @override
  void didUpdateWidget(covariant _InteractiveSalamGreeting oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!oldWidget.replied && widget.replied && !isTestBinding) {
      _burstController.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _burstController.dispose();
    super.dispose();
  }

  String _warmDua() {
    if (widget.isFriday) {
      return widget.isUrdu
          ? 'جمعہ مبارک، اللہ برکت عطا فرمائے'
          : 'May your Jumu\'ah be filled with light';
    }
    if (widget.hour < 12) {
      return widget.isUrdu
          ? 'اللہ آپ کے دن میں برکت عطا فرمائے'
          : 'May Allah bless the day ahead';
    }
    if (widget.hour < 18) {
      return widget.isUrdu
          ? 'اللہ آپ کے دل کو سکون عطا فرمائے'
          : 'May peace stay with your heart today';
    }
    return widget.isUrdu
        ? 'اللہ آپ کی رات پُرسکون بنائے'
        : 'May Allah grant you a restful night';
  }

  @override
  Widget build(BuildContext context) {
    final fontFamily = localizedFontFamily(context);
    final isUrdu = widget.isUrdu;
    final replied = widget.replied;
    final title = replied
        ? (isUrdu ? 'وعلیکم السلام!' : 'Wa Alaikum Assalam!')
        : (isUrdu ? 'السلام علیکم!' : 'Assalamu Alaikum!');
    final subtitle = replied
        ? _warmDua()
        : (isUrdu ? 'جواب دیں · وعلیکم السلام!' : 'Tap to reply');

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: (_) => setState(() => _pressed = true),
      onTapCancel: () => setState(() => _pressed = false),
      onTapUp: (_) => setState(() => _pressed = false),
      onTap: widget.onTap,
      child: AnimatedScale(
        scale: _pressed ? 0.96 : 1.0,
        duration: const Duration(milliseconds: 120),
        curve: Curves.easeOutCubic,
        alignment: isUrdu ? Alignment.centerRight : Alignment.centerLeft,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            // Celebratory golden micro-sparkle burst on reply
            Positioned.fill(
              child: IgnorePointer(
                child: AnimatedBuilder(
                  animation: _burstController,
                  builder: (context, _) {
                    if (!_burstController.isAnimating &&
                        _burstController.value == 0) {
                      return const SizedBox.shrink();
                    }
                    return CustomPaint(
                      painter: _SalamSparkleBurstPainter(
                        progress: _burstController.value,
                        isRtl: isUrdu,
                      ),
                    );
                  },
                ),
              ),
            ),
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 420),
              switchInCurve: Curves.easeOutCubic,
              switchOutCurve: Curves.easeInCubic,
              layoutBuilder: (currentChild, previousChildren) => Stack(
                alignment:
                    isUrdu ? Alignment.centerRight : Alignment.centerLeft,
                children: [
                  ...previousChildren,
                  ?currentChild,
                ],
              ),
              transitionBuilder: (child, animation) {
                final slide = Tween<Offset>(
                  begin: const Offset(0, 0.22),
                  end: Offset.zero,
                ).animate(animation);
                final scale = Tween<double>(begin: 0.97, end: 1.0).animate(
                  animation,
                );
                return FadeTransition(
                  opacity: animation,
                  child: SlideTransition(
                    position: slide,
                    child: ScaleTransition(
                      scale: scale,
                      alignment: isUrdu
                          ? Alignment.centerRight
                          : Alignment.centerLeft,
                      child: child,
                    ),
                  ),
                );
              },
              child: Column(
                key: ValueKey<bool>(replied),
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  AnimatedBuilder(
                    animation: widget.ambientListenable,
                    builder: (context, child) {
                      final phase = widget.ambientListenable.value;
                      // Smooth sweeping highlight position across the greeting
                      final sweep = -0.6 + phase * 2.2;
                      final baseColor = replied
                          ? const Color(0xFFE7CE8E)
                          : const Color(0xFFF6F0E4);
                      final gleamColor = replied
                          ? const Color(0xFFFFF6D6)
                          : const Color(0xFFEAD193);
                      return ShaderMask(
                        blendMode: BlendMode.srcIn,
                        shaderCallback: (bounds) => LinearGradient(
                          begin: Alignment(sweep - 0.35, -0.2),
                          end: Alignment(sweep + 0.35, 0.2),
                          colors: [baseColor, gleamColor, baseColor],
                          stops: const [0.0, 0.5, 1.0],
                        ).createShader(bounds),
                        child: child,
                      );
                    },
                    child: Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontFamily: fontFamily,
                        fontSize: isUrdu ? 17.5 : 16.8,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                        letterSpacing: isUrdu ? 0 : -0.25,
                        height: isUrdu ? 1.38 : 1.15,
                      ),
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontFamily: fontFamily,
                      fontSize: isUrdu ? 11.5 : 11.2,
                      fontWeight: FontWeight.w500,
                      color: replied
                          ? const Color(0xFFF6F0E4).withValues(alpha: 0.78)
                          : const Color(0xFFE7CE8E).withValues(alpha: 0.74),
                      letterSpacing: isUrdu ? 0 : 0.05,
                      height: isUrdu ? 1.35 : 1.15,
                    ),
                  ),
                  const SizedBox(height: 4),
                  // Delicate illuminated gold horizon accent bar that blooms on reply
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 420),
                    curve: Curves.easeOutCubic,
                    height: 1.5,
                    width: replied ? 42 : 16,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(999),
                      gradient: LinearGradient(
                        colors: replied
                            ? const [
                                Color(0xFFF6E2A8),
                                Color(0xFFD4AF37),
                                Color(0x00D4AF37),
                              ]
                            : [
                                const Color(0xFFE7CE8E).withValues(alpha: 0.55),
                                const Color(0x00E7CE8E),
                              ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Delicate radiating antique-gold micro-sparkles painted on Salam reply.
class _SalamSparkleBurstPainter extends CustomPainter {
  const _SalamSparkleBurstPainter({
    required this.progress,
    required this.isRtl,
  });

  final double progress;
  final bool isRtl;

  @override
  void paint(Canvas canvas, Size size) {
    if (progress <= 0 || progress >= 1) return;
    final eased = Curves.easeOutCubic.transform(progress);
    final fade = (1.0 - progress).clamp(0.0, 1.0);
    final origin = Offset(
      isRtl ? size.width * 0.72 : size.width * 0.28,
      size.height * 0.36,
    );

    const angles = [-2.55, -1.85, -1.15, -0.45, 0.35, 2.35];
    const radii = [22.0, 28.0, 26.0, 32.0, 24.0, 20.0];

    for (var i = 0; i < angles.length; i++) {
      final dist = radii[i] * eased;
      final pt = Offset(
        origin.dx + math.cos(angles[i]) * dist,
        origin.dy + math.sin(angles[i]) * dist,
      );
      final dotR = (1.6 - 0.7 * progress).clamp(0.4, 2.0);
      final color = i.isEven
          ? const Color(0xFFFFF0C2).withValues(alpha: 0.85 * fade)
          : const Color(0xFFE7CE8E).withValues(alpha: 0.75 * fade);

      if (i.isEven) {
        final ray = 3.2 * (1.0 - 0.4 * progress);
        final p = Paint()
          ..color = color
          ..strokeWidth = 0.85
          ..strokeCap = StrokeCap.round;
        canvas.drawLine(Offset(pt.dx - ray, pt.dy), Offset(pt.dx + ray, pt.dy), p);
        canvas.drawLine(Offset(pt.dx, pt.dy - ray), Offset(pt.dx, pt.dy + ray), p);
      } else {
        canvas.drawCircle(pt, dotR, Paint()..color = color);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _SalamSparkleBurstPainter oldDelegate) =>
      oldDelegate.progress != progress || oldDelegate.isRtl != isRtl;
}

String _formatCountdown(Duration d, {required bool isUrdu}) {
  final h = d.inHours;
  final m = d.inMinutes % 60;
  final s = d.inSeconds % 60;
  final mm = m.toString().padLeft(2, '0');
  final ss = s.toString().padLeft(2, '0');
  if (h > 0) {
    return isUrdu ? '$hگھنٹے $mmمنٹ $ssس' : '${h}h ${mm}m ${ss}s';
  }
  return isUrdu ? '$mmمنٹ $ssس' : '${mm}m ${ss}s';
}
