import 'dart:math' as math;

import 'package:adhan/adhan.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:intl/intl.dart' as intl;
import 'package:muslim_hub/core/components/hub_card.dart';
import 'package:muslim_hub/core/components/hub_horological_countdown.dart';
import 'package:muslim_hub/core/components/motion/hub_gold_sheen.dart';
import 'package:muslim_hub/core/navigation/app_routes.dart';
import 'package:muslim_hub/core/providers/app_settings_notifier.dart';
import 'package:muslim_hub/core/providers/current_day_provider.dart';
import 'package:muslim_hub/core/theme/app_colors.dart';
import 'package:muslim_hub/core/theme/hub_spacing.dart';
import 'package:muslim_hub/core/typography/localized_font.dart';
import 'package:muslim_hub/core/typography/runtime_clock_font_loader.dart';
import 'package:muslim_hub/core/utils/test_environment.dart';
import 'package:muslim_hub/data/models/hijri_correction.dart';
import 'package:muslim_hub/data/repositories/fasting_repository.dart';
import 'package:muslim_hub/features/calendar/domain/hijri_calendar_events.dart';
import 'package:muslim_hub/features/home/application/day_light_provider.dart';
import 'package:muslim_hub/features/home/application/home_provider.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';

/// Live Ramadan companion card with 3 graceful lifecycle states:
/// 1. Within 60 days before Ramadan (Rajab & Shaban): Illuminated upcoming
///    countdown (`Days · Hr · Min`) with subtle celestial backdrop.
/// 2. During Ramadan (Days 1–30, with elevated glow on Last 10 Nights 21–30):
///    Live Suhoor / Iftar countdown, 30-day golden progress bar, celebratory
///    1-tap Fast (روزہ) toggle, and direct Ramadan Calendar link.
/// 3. After Ramadan (Shawwal onward, > 60 days away): cleanly hidden.
class HomeRamadanCard extends ConsumerWidget {
  const HomeRamadanCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isRamadan = ref.watch(isRamadanProvider);
    final previewOverride = kReleaseMode
        ? RamadanPreviewOverride.auto
        : ref.watch(ramadanPreviewOverrideProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isUrdu = Localizations.localeOf(context).languageCode == 'ur';
    // Watch at 1-minute granularity so the outer card + backdrop never
    // rebuild 60x/min. During Ramadan, only the leaf countdown ticks 1s.
    final minuteBucket = ref.watch(
      homeLiveTimeProvider.select(
        (v) => (v.value ?? DateTime.now()).millisecondsSinceEpoch ~/ 60000,
      ),
    );
    final now = DateTime.fromMillisecondsSinceEpoch(minuteBucket * 60000);
    final correction = ref.watch(
      appSettingsNotifierProvider.select((s) => s.hijriCorrection),
    );
    final today = ref.watch(currentDayProvider);
    final hijri = correctedHijriForGregorian(today, correction);

    if (!isRamadan) {
      final previews = ref.watch(
        appSettingsNotifierProvider.select((s) => s.eventPreviews),
      );
      return _UpcomingRamadanCountdownCard(
        now: now,
        hijriYear: hijri.hMonth < 9 ? hijri.hYear : hijri.hYear + 1,
        correction: correction,
        isDark: isDark,
        isUrdu: isUrdu,
        forceVisible:
            previews.isNotEmpty ||
            previewOverride == RamadanPreviewOverride.upcoming,
      );
    }

    final snapshot = ref.watch(homePrayerSnapshotProvider);
    if (snapshot == null) return const SizedBox.shrink();

    // Determine accurate target:
    // - Before Fajr: counting down to today's Suhoor end (today.fajr)
    // - Between Fajr & Maghrib: counting down to today's Iftar (today.maghrib)
    // - After Maghrib: counting down to tomorrow's Suhoor end (tomorrow.fajr)
    final beforeFajr = now.isBefore(snapshot.today.fajr);
    final beforeIftar = !beforeFajr && now.isBefore(snapshot.today.maghrib);
    final nextSuhoorTarget = beforeFajr
        ? snapshot.today.fajr
        : (snapshot.nextPrayer == Prayer.fajr
              ? snapshot.nextPrayerTime
              : snapshot.today.fajr.add(const Duration(days: 1)));
    final target = beforeIftar ? snapshot.today.maghrib : nextSuhoorTarget;

    // Resolve Ramadan day (respecting Developer Panel preview overrides)
    final int ramadanDay;
    if (!kReleaseMode &&
        previewOverride == RamadanPreviewOverride.lastTenNights) {
      ramadanDay = 27;
    } else if (!kReleaseMode &&
        previewOverride == RamadanPreviewOverride.duringRamadan) {
      ramadanDay = 12;
    } else if (hijri.hMonth == 9) {
      ramadanDay = hijri.hDay.clamp(1, 30);
    } else {
      ramadanDay = 12;
    }

    final isLastTenNights = ramadanDay >= 21;

    final fastingStatus =
        ref.watch(fastingStatusProvider(today)).value ?? FastingStatus.none;
    final isFasting = fastingStatus == FastingStatus.fasting;

    return _ActiveRamadanCompanionCard(
      ramadanDay: ramadanDay,
      isLastTenNights: isLastTenNights,
      beforeIftar: beforeIftar,
      target: target,
      isFasting: isFasting,
      isDark: isDark,
      isUrdu: isUrdu,
      onToggleFast: () {
        if (!isTestBinding) HapticFeedback.lightImpact();
        ref
            .read(fastingRepositoryProvider)
            .setStatus(
              today,
              isFasting ? FastingStatus.none : FastingStatus.fasting,
            );
      },
      onOpenCalendar: () {
        if (!isTestBinding) HapticFeedback.selectionClick();
        Navigator.of(context).pushNamed(AppRoutes.ramadanCalendar);
      },
    );
  }
}

/// Active Ramadan sanctuary card (Days 1–30, with elevated golden aura on
/// Last 10 Nights 21–30).
class _ActiveRamadanCompanionCard extends StatelessWidget {
  const _ActiveRamadanCompanionCard({
    required this.ramadanDay,
    required this.isLastTenNights,
    required this.beforeIftar,
    required this.target,
    required this.isFasting,
    required this.isDark,
    required this.isUrdu,
    required this.onToggleFast,
    required this.onOpenCalendar,
  });

  final int ramadanDay;
  final bool isLastTenNights;
  final bool beforeIftar;
  final DateTime target;
  final bool isFasting;
  final bool isDark;
  final bool isUrdu;
  final VoidCallback onToggleFast;
  final VoidCallback onOpenCalendar;

  @override
  Widget build(BuildContext context) {
    final fontFamily = localizedFontFamily(context);
    final goldText = isDark ? HubColors.goldSoft : const Color(0xFF8C661F);
    final subtleText = HubColors.textSecondary(isDark);
    final progress = (ramadanDay / 30.0).clamp(0.03, 1.0);

    final badgeLabel = isLastTenNights
        ? (isUrdu ? 'آخری عشرہ · شبِ قدر' : 'Last 10 Nights')
        : (isUrdu ? 'رمضان المبارک' : 'Ramadan Mubarak');

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: HubSpacing.lg),
      child: HubGoldSheen(
        borderRadius: HubSpacing.radiusHero,
        intensity: isLastTenNights ? 0.14 : 0.09,
        child: HubCard(
          key: const ValueKey('home-ramadan-active'),
          borderRadius: HubSpacing.radiusHero,
          padding: EdgeInsets.zero,
          backgroundColor: isDark
              ? (isLastTenNights
                    ? const Color(0xFF1A150B)
                    : const Color(0xFF16130C))
              : const Color(0xFFFDFAF1),
          borderColor: HubColors.goldAccent.withValues(
            alpha: isLastTenNights
                ? (isDark ? 0.45 : 0.36)
                : (isDark ? 0.28 : 0.22),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(HubSpacing.radiusHero),
            child: Stack(
              children: [
                Positioned.fill(
                  child: _RamadanCelestialBackdrop(
                    isDark: isDark,
                    isUrdu: isUrdu,
                    elevatedGlow: isLastTenNights,
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 14, 16, 13),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // 1. Header Row: Refined Natural-Case Badge + Day X of 30
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: HubColors.goldAccent.withValues(
                                alpha: isLastTenNights
                                    ? (isDark ? 0.22 : 0.16)
                                    : (isDark ? 0.14 : 0.11),
                              ),
                              borderRadius: BorderRadius.circular(999),
                              border: Border.all(
                                color: HubColors.goldAccent.withValues(
                                  alpha: isLastTenNights ? 0.42 : 0.22,
                                ),
                                width: 0.75,
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                PhosphorIcon(
                                  isLastTenNights
                                      ? PhosphorIcons.sparkleFill
                                      : PhosphorIcons.moonStarsFill,
                                  size: 12,
                                  color: goldText,
                                ),
                                const SizedBox(width: 5),
                                Text(
                                  badgeLabel,
                                  style: TextStyle(
                                    fontFamily: fontFamily,
                                    fontSize: isUrdu ? 11 : 11,
                                    fontWeight: FontWeight.w700,
                                    height: isUrdu ? 1.4 : 1.15,
                                    color: goldText,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const Spacer(),
                          Text(
                            isUrdu
                                ? 'دن $ramadanDay / 30'
                                : 'Day $ramadanDay of 30',
                            style: TextStyle(
                              fontFamily: fontFamily,
                              fontSize: 11.5,
                              fontWeight: FontWeight.w600,
                              height: isUrdu ? 1.4 : 1.2,
                              color: subtleText,
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 11),

                      // 2. Live Suhoor / Iftar Countdown + Celebratory Fast Toggle
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  beforeIftar
                                      ? (isUrdu ? 'افطار میں باقی' : 'Iftar in')
                                      : (isUrdu
                                            ? 'سحری میں باقی'
                                            : 'Suhoor in'),
                                  style: TextStyle(
                                    fontFamily: fontFamily,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    height: isUrdu ? 1.45 : 1.2,
                                    color: subtleText,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                FittedBox(
                                  fit: BoxFit.scaleDown,
                                  alignment: AlignmentDirectional.centerStart,
                                  child: _LiveRamadanCountdown(
                                    target: target,
                                    isDark: isDark,
                                    isUrdu: isUrdu,
                                    goldText: goldText,
                                    subtleText: subtleText,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 10),
                          _RozaToggle(
                            isDark: isDark,
                            isUrdu: isUrdu,
                            isFasting: isFasting,
                            onTap: onToggleFast,
                          ),
                        ],
                      ),

                      const SizedBox(height: 12),

                      // 3. 30-Day Golden Progress Bar
                      ClipRRect(
                        borderRadius: BorderRadius.circular(999),
                        child: Container(
                          height: 4,
                          width: double.infinity,
                          color: HubColors.goldAccent.withValues(
                            alpha: isDark ? 0.14 : 0.12,
                          ),
                          alignment: isUrdu
                              ? Alignment.centerRight
                              : Alignment.centerLeft,
                          child: FractionallySizedBox(
                            widthFactor: progress,
                            child: Container(
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(999),
                                gradient: LinearGradient(
                                  colors: isLastTenNights
                                      ? const [
                                          Color(0xFFD4AF37),
                                          Color(0xFFF6E2A8),
                                        ]
                                      : [
                                          HubColors.goldAccent,
                                          HubColors.goldSoft,
                                        ],
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(height: 10),

                      // 4. Footer Link -> Ramadan Calendar
                      InkWell(
                        onTap: onOpenCalendar,
                        borderRadius: BorderRadius.circular(10),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 2),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                isUrdu
                                    ? 'رمضان کیلنڈر کھولیں'
                                    : 'Open Ramadan calendar',
                                style: TextStyle(
                                  fontFamily: fontFamily,
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w700,
                                  height: isUrdu ? 1.45 : 1.2,
                                  color: goldText,
                                ),
                              ),
                              const SizedBox(width: 3),
                              PhosphorIcon(
                                isUrdu
                                    ? PhosphorIcons.caretLeft
                                    : PhosphorIcons.caretRight,
                                size: 12,
                                color: goldText,
                              ),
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
        ),
      ),
    );
  }
}

/// Humanized 1-tap Fast (روزہ) toggle with tactile spring press & golden
/// micro-sparkle burst when logged.
class _RozaToggle extends StatefulWidget {
  const _RozaToggle({
    required this.isDark,
    required this.isUrdu,
    required this.isFasting,
    required this.onTap,
  });

  final bool isDark;
  final bool isUrdu;
  final bool isFasting;
  final VoidCallback onTap;

  @override
  State<_RozaToggle> createState() => _RozaToggleState();
}

class _RozaToggleState extends State<_RozaToggle>
    with SingleTickerProviderStateMixin {
  late final AnimationController _burstController;
  bool _pressed = false;

  @override
  void initState() {
    super.initState();
    _burstController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 620),
    );
  }

  @override
  void didUpdateWidget(covariant _RozaToggle oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!oldWidget.isFasting && widget.isFasting && !isTestBinding) {
      _burstController.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _burstController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final active = widget.isDark
        ? const Color(0xFFE7CE8E)
        : const Color(0xFF9A6B14);

    return Semantics(
      button: true,
      toggled: widget.isFasting,
      label: widget.isUrdu ? 'آج کا روزہ' : "Today's fast",
      excludeSemantics: true,
      child: GestureDetector(
        onTapDown: (_) => setState(() => _pressed = true),
        onTapCancel: () => setState(() => _pressed = false),
        onTapUp: (_) => setState(() => _pressed = false),
        onTap: widget.onTap,
        child: AnimatedScale(
          scale: _pressed ? 0.92 : 1.0,
          duration: const Duration(milliseconds: 110),
          curve: Curves.easeOutCubic,
          child: Stack(
            clipBehavior: Clip.none,
            alignment: Alignment.center,
            children: [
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
                        painter: _RozaSparklePainter(
                          progress: _burstController.value,
                        ),
                      );
                    },
                  ),
                ),
              ),
              AnimatedContainer(
                duration: MediaQuery.disableAnimationsOf(context)
                    ? Duration.zero
                    : const Duration(milliseconds: 220),
                curve: Curves.easeOutCubic,
                padding: const EdgeInsets.symmetric(
                  horizontal: 13,
                  vertical: 9,
                ),
                decoration: BoxDecoration(
                  color: widget.isFasting
                      ? active.withValues(alpha: widget.isDark ? 0.20 : 0.14)
                      : HubColors.goldAccent.withValues(
                          alpha: widget.isDark ? 0.09 : 0.07,
                        ),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: widget.isFasting
                        ? active.withValues(alpha: 0.52)
                        : HubColors.goldAccent.withValues(
                            alpha: widget.isDark ? 0.26 : 0.22,
                          ),
                    width: 0.9,
                  ),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    AnimatedSwitcher(
                      duration: const Duration(milliseconds: 240),
                      switchInCurve: Curves.easeOutBack,
                      child: PhosphorIcon(
                        widget.isFasting
                            ? PhosphorIcons.checkCircleFill
                            : PhosphorIcons.moonStars,
                        key: ValueKey<bool>(widget.isFasting),
                        size: 19,
                        color: widget.isFasting
                            ? active
                            : active.withValues(alpha: 0.78),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      widget.isFasting
                          ? (widget.isUrdu ? 'روزہ رکھا' : 'Fasting')
                          : (widget.isUrdu ? 'روزہ' : 'Fast'),
                      style: TextStyle(
                        fontFamily: localizedFontFamily(context),
                        fontSize: 10.5,
                        fontWeight: FontWeight.w700,
                        height: widget.isUrdu ? 1.4 : 1.15,
                        color: widget.isFasting
                            ? active
                            : HubColors.textSecondary(widget.isDark),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Year-round serene Ramadan Countdown card showing exact Days · Hr · Min
/// remaining until 1 Ramadan (synced with the user's Hijri correction).
class _UpcomingRamadanCountdownCard extends StatelessWidget {
  const _UpcomingRamadanCountdownCard({
    required this.now,
    required this.hijriYear,
    required this.correction,
    required this.isDark,
    required this.isUrdu,
    this.forceVisible = false,
  });

  final DateTime now;
  final int hijriYear;
  final HijriCorrection correction;
  final bool isDark;
  final bool isUrdu;
  final bool forceVisible;

  @override
  Widget build(BuildContext context) {
    final targetDate = gregorianForCorrectedHijri(hijriYear, 9, 1, correction);
    final diff = targetDate.difference(now);
    final safe = diff.isNegative ? Duration.zero : diff;
    final days = safe.inDays;
    // Show upcoming Ramadan countdown strictly within 60 days (Rajab & Shaban);
    // once Ramadan ends (Shawwal onward), hide cleanly until next season.
    if (!forceVisible && days > 60) {
      return const SizedBox.shrink();
    }
    final hours = safe.inHours.remainder(24);
    final mins = safe.inMinutes.remainder(60);

    final gold = isDark ? HubColors.goldSoft : const Color(0xFF9A6B14);
    final dateStr = intl.DateFormat('d MMM yyyy', 'en').format(targetDate);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: HubSpacing.lg),
      child: HubGoldSheen(
        borderRadius: 16,
        intensity: 0.10,
        child: HubCard(
          key: const ValueKey('home-ramadan-countdown'),
          onTap: () {
            if (!isTestBinding) HapticFeedback.selectionClick();
            Navigator.of(context).pushNamed(AppRoutes.ramadanCalendar);
          },
          borderRadius: 16,
          padding: EdgeInsets.zero,
          backgroundColor: isDark
              ? const Color(0xFF16130C)
              : const Color(0xFFFDFAF1),
          borderColor: HubColors.goldAccent.withValues(
            alpha: isDark ? 0.30 : 0.25,
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: Stack(
              children: [
                Positioned.fill(
                  child: _RamadanCelestialBackdrop(
                    isDark: isDark,
                    isUrdu: isUrdu,
                    elevatedGlow: false,
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 12,
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                          color: HubColors.goldAccent.withValues(
                            alpha: isDark ? 0.16 : 0.12,
                          ),
                          borderRadius: BorderRadius.circular(11),
                          border: Border.all(
                            color: HubColors.goldAccent.withValues(
                              alpha: isDark ? 0.28 : 0.22,
                            ),
                            width: 0.8,
                          ),
                        ),
                        alignment: Alignment.center,
                        child: Icon(
                          PhosphorIcons.moonStarsFill,
                          size: 18,
                          color: gold,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              isUrdu
                                  ? 'رمضان المبارک $hijriYear'
                                  : 'Ramadan $hijriYear',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontFamily: localizedFontFamily(context),
                                fontSize: 13.5,
                                fontWeight: FontWeight.w700,
                                height: isUrdu ? 1.4 : 1.2,
                                color: HubColors.textPrimary(isDark),
                              ),
                            ),
                            const SizedBox(height: 2),
                            FittedBox(
                              fit: BoxFit.scaleDown,
                              alignment: AlignmentDirectional.centerStart,
                              child: Text(
                                isUrdu
                                    ? 'متوقع آغاز · \u2066$dateStr\u2069'
                                    : 'Expected · $dateStr',
                                maxLines: 1,
                                style: TextStyle(
                                  fontFamily: localizedFontFamily(context),
                                  fontSize: 11.2,
                                  height: isUrdu ? 1.35 : 1.2,
                                  color: HubColors.textSecondary(isDark),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      Directionality(
                        textDirection: TextDirection.ltr,
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            _CountdownUnitPill(
                              value: '$days',
                              unit: isUrdu ? 'دن' : 'Days',
                              gold: gold,
                              isDark: isDark,
                              isUrdu: isUrdu,
                            ),
                            const SizedBox(width: 4),
                            _CountdownUnitPill(
                              value: hours.toString().padLeft(2, '0'),
                              unit: isUrdu ? 'گھنٹے' : 'Hr',
                              gold: gold,
                              isDark: isDark,
                              isUrdu: isUrdu,
                            ),
                            const SizedBox(width: 4),
                            _CountdownUnitPill(
                              value: mins.toString().padLeft(2, '0'),
                              unit: isUrdu ? 'منٹ' : 'Min',
                              gold: gold,
                              isDark: isDark,
                              isUrdu: isUrdu,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _CountdownUnitPill extends StatelessWidget {
  const _CountdownUnitPill({
    required this.value,
    required this.unit,
    required this.gold,
    required this.isDark,
    required this.isUrdu,
  });

  final String value;
  final String unit;
  final Color gold;
  final bool isDark;
  final bool isUrdu;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minWidth: 35),
      padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 5),
      decoration: BoxDecoration(
        color: HubColors.goldAccent.withValues(alpha: isDark ? 0.14 : 0.10),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: HubColors.goldAccent.withValues(alpha: isDark ? 0.28 : 0.20),
          width: 0.75,
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 280),
            switchInCurve: Curves.easeOutCubic,
            switchOutCurve: Curves.easeInCubic,
            transitionBuilder: (child, anim) => FadeTransition(
              opacity: anim,
              child: SlideTransition(
                position: Tween<Offset>(
                  begin: const Offset(0, 0.28),
                  end: Offset.zero,
                ).animate(anim),
                child: child,
              ),
            ),
            child: ValueListenableBuilder<bool>(
              key: ValueKey<String>(value),
              valueListenable: RuntimeClockFontLoader.isLoaded,
              builder: (context, outfitReady, _) => Text(
                value,
                style: TextStyle(
                  fontFamily: isUrdu
                      ? urduFontFamily
                      : (outfitReady
                            ? RuntimeClockFontLoader.family
                            : 'Urbanist'),
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  fontVariations: (!isUrdu && outfitReady)
                      ? const [FontVariation('wght', 700)]
                      : null,
                  color: gold,
                  height: 1.1,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ),
          ),
          const SizedBox(height: 1),
          Text(
            unit,
            style: TextStyle(
              fontFamily: isUrdu ? urduFontFamily : 'Urbanist',
              fontSize: isUrdu ? 9.5 : 9,
              fontWeight: FontWeight.w600,
              color: HubColors.textSecondary(isDark),
              height: isUrdu ? 1.25 : 1.1,
            ),
          ),
        ],
      ),
    );
  }
}

class _LiveRamadanCountdown extends ConsumerWidget {
  const _LiveRamadanCountdown({
    required this.target,
    required this.isDark,
    required this.isUrdu,
    required this.goldText,
    required this.subtleText,
  });

  final DateTime target;
  final bool isDark;
  final bool isUrdu;
  final Color goldText;
  final Color subtleText;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final now = ref.watch(homeLiveTimeProvider).value ?? DateTime.now();
    final remaining = target.difference(now);
    final safe = remaining.isNegative ? Duration.zero : remaining;

    return RepaintBoundary(
      child: HubHorologicalCountdown(
        hours: safe.inHours,
        mins: safe.inMinutes % 60,
        secs: safe.inSeconds % 60,
        isDark: isDark,
        isUrdu: isUrdu,
        digitColor: HubColors.textPrimary(isDark),
        accentColor: goldText,
        mutedColor: subtleText,
        digitSize: 28,
        hourDigitSize: 24,
      ),
    );
  }
}

/// Subtle, living celestial backdrop painted inside Ramadan cards (breathing
/// golden glow + twinkling micro-stars + soft crescent watermark).
class _RamadanCelestialBackdrop extends StatefulWidget {
  const _RamadanCelestialBackdrop({
    required this.isDark,
    required this.isUrdu,
    required this.elevatedGlow,
  });

  final bool isDark;
  final bool isUrdu;
  final bool elevatedGlow;

  @override
  State<_RamadanCelestialBackdrop> createState() =>
      _RamadanCelestialBackdropState();
}

class _RamadanCelestialBackdropState extends State<_RamadanCelestialBackdrop>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 6),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (isTestBinding || MediaQuery.disableAnimationsOf(context)) {
      if (_controller.isAnimating) _controller.stop(canceled: false);
      return;
    }
    final active = TickerMode.valuesOf(context).enabled;
    if (active) {
      if (!_controller.isAnimating) _controller.repeat();
    } else if (_controller.isAnimating) {
      _controller.stop(canceled: false);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: RepaintBoundary(
        child: AnimatedBuilder(
          animation: _controller,
          builder: (context, _) => CustomPaint(
            painter: _RamadanCelestialPainter(
              phase: _controller.value,
              isDark: widget.isDark,
              isRtl: widget.isUrdu,
              elevatedGlow: widget.elevatedGlow,
            ),
          ),
        ),
      ),
    );
  }
}

class _RamadanCelestialPainter extends CustomPainter {
  const _RamadanCelestialPainter({
    required this.phase,
    required this.isDark,
    required this.isRtl,
    required this.elevatedGlow,
  });

  final double phase;
  final bool isDark;
  final bool isRtl;
  final bool elevatedGlow;

  @override
  void paint(Canvas canvas, Size size) {
    final breath = 0.84 + 0.16 * math.sin(phase * 2 * math.pi);
    final gold = isDark ? const Color(0xFFE7CE8E) : const Color(0xFFB5862A);
    final glowCenter = Offset(
      isRtl ? size.width * 0.16 : size.width * 0.84,
      size.height * 0.32,
    );
    final glowRadius = size.width * (elevatedGlow ? 0.44 : 0.36);

    // 1. Soft breathing radial golden aura
    canvas.drawCircle(
      glowCenter,
      glowRadius,
      Paint()
        ..shader = RadialGradient(
          colors: [
            gold.withValues(
              alpha:
                  (elevatedGlow
                      ? (isDark ? 0.18 : 0.12)
                      : (isDark ? 0.11 : 0.08)) *
                  breath,
            ),
            Colors.transparent,
          ],
        ).createShader(Rect.fromCircle(center: glowCenter, radius: glowRadius)),
    );

    // 2. Delicate twinkling micro-stars
    final stars = [
      Offset(size.width * 0.52, size.height * 0.22),
      Offset(size.width * 0.68, size.height * 0.18),
      Offset(size.width * 0.88, size.height * 0.24),
      Offset(size.width * 0.62, size.height * 0.78),
    ];
    for (var i = 0; i < stars.length; i++) {
      final twinkle = 0.5 + 0.5 * math.sin((phase * 2 * math.pi) + i * 1.4);
      final alpha = (isDark ? 0.42 : 0.28) * twinkle;
      final pt = stars[i];
      canvas.drawCircle(pt, 1.1, Paint()..color = gold.withValues(alpha: alpha));
      if (isDark && i.isEven) {
        final rayPaint = Paint()
          ..color = gold.withValues(alpha: alpha * 0.65)
          ..strokeWidth = 0.7
          ..strokeCap = StrokeCap.round;
        canvas.drawLine(
          Offset(pt.dx - 2.6, pt.dy),
          Offset(pt.dx + 2.6, pt.dy),
          rayPaint,
        );
        canvas.drawLine(
          Offset(pt.dx, pt.dy - 2.6),
          Offset(pt.dx, pt.dy + 2.6),
          rayPaint,
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant _RamadanCelestialPainter oldDelegate) =>
      oldDelegate.phase != phase ||
      oldDelegate.isDark != isDark ||
      oldDelegate.isRtl != isRtl ||
      oldDelegate.elevatedGlow != elevatedGlow;
}

class _RozaSparklePainter extends CustomPainter {
  const _RozaSparklePainter({required this.progress});

  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    if (progress <= 0 || progress >= 1) return;
    final eased = Curves.easeOutCubic.transform(progress);
    final fade = (1.0 - progress).clamp(0.0, 1.0);
    final center = Offset(size.width / 2, size.height / 2);

    const angles = [-2.4, -1.5, -0.6, 0.3, 1.4, 2.5];
    for (var i = 0; i < angles.length; i++) {
      final dist = (18.0 + (i % 2) * 8.0) * eased;
      final pt = Offset(
        center.dx + math.cos(angles[i]) * dist,
        center.dy + math.sin(angles[i]) * dist,
      );
      final color = i.isEven
          ? const Color(0xFFFFF0C2).withValues(alpha: 0.9 * fade)
          : const Color(0xFFE7CE8E).withValues(alpha: 0.78 * fade);
      canvas.drawCircle(
        pt,
        (1.6 - 0.6 * progress).clamp(0.5, 2.0),
        Paint()..color = color,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _RozaSparklePainter oldDelegate) =>
      oldDelegate.progress != progress;
}
