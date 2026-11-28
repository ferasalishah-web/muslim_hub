import 'dart:io' show Platform;
import 'dart:math' as math;

import 'package:adhan/adhan.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:intl/intl.dart' hide TextDirection;
import 'package:muslim_hub/core/components/artwork/hub_illustrated_hero.dart';
import 'package:muslim_hub/core/components/hub_badge.dart';
import 'package:muslim_hub/core/components/hub_horological_countdown.dart';
import 'package:muslim_hub/core/components/hub_status_beacon.dart';
import 'package:muslim_hub/core/components/hub_touch_feedback.dart';
import 'package:muslim_hub/core/components/sheets/battery_optimization_guide_sheet.dart';
import 'package:muslim_hub/core/theme/app_colors.dart';
import 'package:muslim_hub/core/theme/hub_spacing.dart';
import 'package:muslim_hub/core/typography/localized_font.dart';
import 'package:muslim_hub/features/home/application/home_logic.dart';
import 'package:muslim_hub/features/home/application/home_provider.dart';
import 'package:muslim_hub/features/prayer_times/application/prayer_reliability_provider.dart';
import 'package:muslim_hub/features/prayer_times/application/prayer_times_settings.dart';
import 'package:muslim_hub/features/settings/presentation/widgets/settings_palette.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';

/// Bespoke, humanized Adhan Observatory & Protection Hero card for
/// [PrayerNotificationSettingsScreen].
///
/// Reuses the core design system primitives ([HubHeroPalette], [HubBadge],
/// [HubStatusBeacon], [HubHorologicalCountdown], [HubTouchFeedback]) paired
/// with a living acoustic sanctuary CustomPainter backdrop.
class AdhanStatusHeroCard extends ConsumerStatefulWidget {
  const AdhanStatusHeroCard({
    super.key,
    required this.palette,
    required this.isUrdu,
  });

  final SettingsPalette palette;
  final bool isUrdu;

  @override
  ConsumerState<AdhanStatusHeroCard> createState() =>
      _AdhanStatusHeroCardState();
}

class _AdhanStatusHeroCardState extends ConsumerState<AdhanStatusHeroCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ambientController;

  bool get _isTestBinding =>
      WidgetsBinding.instance.runtimeType.toString().contains('Test');

  @override
  void initState() {
    super.initState();
    _ambientController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 12),
    );
    if (!_isTestBinding && !Platform.environment.containsKey('FLUTTER_TEST')) {
      _ambientController.repeat();
    }
  }

  @override
  void dispose() {
    _ambientController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final heroPalette = HubHeroPalette.of(context);
    final isDark = heroPalette.isDark;
    final snapshot = ref.watch(homePrayerSnapshotProvider);
    final now = ref.watch(homeLiveTimeProvider).value ?? DateTime.now();
    final timeFormat = ref.watch(
      prayerTimesSettingsNotifierProvider.select((s) => s.timeFormat),
    );
    final reliability = ref.watch(adhanReliabilityProvider);
    final reliabilityNotifier = ref.read(adhanReliabilityProvider.notifier);

    final passed = reliability.passedCount;
    final isHealthy = reliability.coreHealthy;
    final allFourPassed = reliability.allCorePassed;
    final statusAccent = allFourPassed
        ? (isDark ? const Color(0xFF34D399) : HubColors.sagePrimary)
        : (isDark ? const Color(0xFFFBBF24) : const Color(0xFFB45309));

    String formatPrayerTime(DateTime t) =>
        timeFormat == TimeFormatOption.twentyFourHour
        ? DateFormat('HH:mm').format(t)
        : DateFormat('h:mm a').format(t);

    int hours = 0;
    int mins = 0;
    int secs = 0;
    String nextName = widget.isUrdu ? 'اگلی نماز' : 'Next Prayer';
    String nextArabic = '';
    String? nextTimeStr;

    if (snapshot != null) {
      final isFriday = now.weekday == DateTime.friday;
      nextName = widget.isUrdu
          ? HomeLogics.getLocalizedPrayerName(
              context,
              snapshot.nextPrayer,
              isFriday: isFriday,
            )
          : HomeLogics.getPrayerDisplayName(
              snapshot.nextPrayer,
              isFriday: isFriday,
            );
      nextArabic = switch (snapshot.nextPrayer) {
        Prayer.fajr => 'الفجر',
        Prayer.sunrise => 'الشروق',
        Prayer.dhuhr => isFriday ? 'الجمعة' : 'الظهر',
        Prayer.asr => 'العصر',
        Prayer.maghrib => 'المغرب',
        Prayer.isha => 'العشاء',
        Prayer.none => '',
      };
      nextTimeStr = formatPrayerTime(snapshot.nextPrayerTime);
      final diff = snapshot.nextPrayerTime.difference(now);
      final safe = diff.isNegative ? Duration.zero : diff;
      hours = safe.inHours;
      mins = safe.inMinutes % 60;
      secs = safe.inSeconds % 60;
    }

    final missingSteps = (4 - passed).clamp(0, 4);
    final reassurance = isHealthy
        ? (widget.isUrdu
              ? 'آف لائن بھی عین وقت پر اذان — فون مکمل محفوظ ہے۔'
              : 'Armed offline — Adhan will wake your device right on time.')
        : (widget.isUrdu
              ? 'اذان میں تاخیر سے بچنے کیلئے $missingSteps قدم باقی ہیں۔'
              : '$missingSteps system safeguard${missingSteps == 1 ? '' : 's'} left so your phone never delays salah.');

    final surfaceColors = isDark
        ? (allFourPassed
              ? const [Color(0xFF0E261E), Color(0xFF071611), Color(0xFF050E0B)]
              : const [Color(0xFF1F190C), Color(0xFF111411), Color(0xFF080D0B)])
        : (allFourPassed
              ? const [Color(0xFFFFFFFF), Color(0xFFF3F8F5), Color(0xFFE9F3ED)]
              : const [Color(0xFFFFFDF9), Color(0xFFFCF6EB), Color(0xFFF5ECE0)]);

    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: surfaceColors,
        ),
        borderRadius: BorderRadius.circular(HubSpacing.radiusHero),
        border: Border.all(
          color: statusAccent.withValues(alpha: isDark ? 0.30 : 0.22),
          width: 0.9,
        ),
        boxShadow: [
          BoxShadow(
            color: (allFourPassed
                    ? const Color(0xFF043B2B)
                    : const Color(0xFF92400E))
                .withValues(alpha: isDark ? 0.34 : 0.07),
            blurRadius: 22,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          // 1. Acoustic Adhan Sanctuary & Sacred Resonance Artwork
          Positioned.fill(
            child: RepaintBoundary(
              child: AnimatedBuilder(
                animation: _ambientController,
                builder: (_, _) => CustomPaint(
                  painter: _AdhanSanctuaryBackdropPainter(
                    animValue: _ambientController.value,
                    accentColor: statusAccent,
                    goldColor: heroPalette.gold,
                    isDark: isDark,
                    isHealthy: isHealthy,
                    isRtl: Directionality.of(context) == TextDirection.rtl,
                  ),
                ),
              ),
            ),
          ),

          // 2. Editorial Protection & Live Call Panel
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 15, 16, 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header: Live Pulse Beacon + Human Status + HubBadge Readiness
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(top: 5),
                      child: HubStatusBeacon(
                        color: statusAccent,
                        size: 9.0,
                        active: isHealthy,
                        animation: _ambientController,
                        cycleMultiplier: 4.0,
                      ),
                    ),
                    const SizedBox(width: 9),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            isHealthy
                                ? (widget.isUrdu
                                      ? 'اذان اور نوٹیفکیشن فعال ہیں'
                                      : 'Adhan & Alarms Active')
                                : (widget.isUrdu
                                      ? 'اجازت درکار ہے (الارم سیٹ کریں)'
                                      : 'Action Needed: Enable Exact Alarms'),
                            style: TextStyle(
                              color: heroPalette.primary,
                              fontFamily: localizedFontFamily(context),
                              fontSize: 15,
                              fontWeight: FontWeight.w800,
                              letterSpacing: widget.isUrdu ? 0 : -0.2,
                              height: widget.isUrdu ? 1.4 : 1.15,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            reassurance,
                            style: TextStyle(
                              color: heroPalette.secondary,
                              fontFamily: localizedFontFamily(context),
                              fontSize: 11.5,
                              fontWeight: FontWeight.w500,
                              height: widget.isUrdu ? 1.5 : 1.3,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        HubBadge(
                          label: widget.isUrdu
                              ? '$passed/4 محفوظ'
                              : '$passed/4 Ready',
                          type: allFourPassed
                              ? HubBadgeType.success
                              : HubBadgeType.warning,
                          icon: allFourPassed
                              ? PhosphorIcons.shieldCheck
                              : PhosphorIcons.shieldWarning,
                          fontSize: 10.5,
                        ),
                        if (!allFourPassed) ...[
                          const SizedBox(height: 6),
                          HubTouchFeedback(
                            onTap: () {
                              HapticFeedback.lightImpact();
                              reliabilityNotifier.fixNextMissingStep(context);
                            },
                            borderRadius: BorderRadius.circular(10),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 5,
                              ),
                              decoration: BoxDecoration(
                                color: statusAccent,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Text(
                                widget.isUrdu ? 'درست کریں' : 'Fix Now',
                                style: TextStyle(
                                  color: isDark
                                      ? const Color(0xFF0A1412)
                                      : Colors.white,
                                  fontFamily: localizedFontFamily(context),
                                  fontSize: 11,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ],
                ),

                const SizedBox(height: 14),

                // Middle Sanctuary Well: Next Sacred Call + Interactive Quick Mute + Mechanical Countdown
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 13,
                    vertical: 11,
                  ),
                  decoration: BoxDecoration(
                    color: heroPalette.innerBoxBg,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: heroPalette.innerBoxBorder,
                      width: 0.75,
                    ),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Row(
                              children: [
                                PhosphorIcon(
                                  PhosphorIcons.bellRinging,
                                  size: 12,
                                  color: heroPalette.gold,
                                ),
                                const SizedBox(width: 5),
                                Flexible(
                                  child: Text(
                                    widget.isUrdu
                                        ? 'اگلی اذان · $nextName'
                                        : 'Next Adhan · $nextName',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      color: heroPalette.secondary,
                                      fontFamily: localizedFontFamily(context),
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            FittedBox(
                              fit: BoxFit.scaleDown,
                              alignment: AlignmentDirectional.centerStart,
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                crossAxisAlignment: CrossAxisAlignment.center,
                                children: [
                                  if (nextTimeStr != null)
                                    Text(
                                      nextTimeStr,
                                      style: TextStyle(
                                        color: heroPalette.primary,
                                        fontFamily: 'Urbanist',
                                        fontSize: 16,
                                        fontWeight: FontWeight.w800,
                                        fontFeatures: const [
                                          FontFeature.tabularFigures(),
                                        ],
                                      ),
                                    ),
                                  if (!widget.isUrdu &&
                                      nextArabic.isNotEmpty) ...[
                                    const SizedBox(width: 7),
                                    Text(
                                      nextArabic,
                                      style: TextStyle(
                                        color: heroPalette.gold,
                                        fontFamily: arabicFontFamily,
                                        fontSize: 15,
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                            if (!Platform.environment.containsKey('FLUTTER_TEST') &&
                                Platform.isAndroid) ...[
                              const SizedBox(height: 6),
                              _QuickMuteNextPill(
                                muted: reliability.nextMutedOnce,
                                isUrdu: widget.isUrdu,
                                accent: widget.palette.accent,
                                onTap: () {
                                  HapticFeedback.selectionClick();
                                  reliabilityNotifier.toggleMuteNext();
                                },
                              ),
                            ],
                          ],
                        ),
                      ),
                      const SizedBox(width: 10),
                      if (snapshot != null)
                        HubHorologicalCountdown(
                          hours: hours,
                          mins: mins,
                          secs: secs,
                          isDark: isDark,
                          isUrdu: widget.isUrdu,
                          digitColor: heroPalette.primary,
                          accentColor: heroPalette.gold,
                          mutedColor: heroPalette.secondary,
                          digitSize: 22.0,
                          hourDigitSize: 20.0,
                          captionSize: 7.5,
                          separatorSpacing: 3.0,
                        )
                      else
                        Text(
                          '--:--',
                          style: TextStyle(
                            color: heroPalette.secondary,
                            fontFamily: 'Urbanist',
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                    ],
                  ),
                ),

                const SizedBox(height: 12),

                // Bottom Safeguard Shield Strip (Borderless Uniform Capsules)
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    _SafeguardShieldChip(
                      label: widget.isUrdu ? 'نوٹیفکیشن' : 'Alerts',
                      ok: reliability.notificationsEnabled,
                      palette: widget.palette,
                      isDark: isDark,
                      onTap: reliabilityNotifier.requestNotifications,
                    ),
                    _SafeguardShieldChip(
                      label: widget.isUrdu ? 'عین وقت الارم' : 'Exact Alarm',
                      ok: reliability.exactAlarmsGranted,
                      palette: widget.palette,
                      isDark: isDark,
                      onTap: reliabilityNotifier.requestExactAlarms,
                    ),
                    _SafeguardShieldChip(
                      label: widget.isUrdu ? 'بیٹری آزاد' : 'Battery',
                      ok: reliability.batteryUnrestricted,
                      palette: widget.palette,
                      isDark: isDark,
                      onTap: () => showBatteryOptimizationGuideSheet(context),
                    ),
                    _SafeguardShieldChip(
                      label: widget.isUrdu ? 'لاک اسکرین' : 'Lock Screen',
                      ok: reliability.fullScreenIntentGranted,
                      palette: widget.palette,
                      isDark: isDark,
                      onTap: reliabilityNotifier.requestFullScreenIntent,
                    ),
                    if (reliability.promotedLiveUpdatesSupported)
                      _SafeguardShieldChip(
                        label: widget.isUrdu ? 'لائیو چِپ 16' : 'Live Chip',
                        ok: reliability.promotedLiveUpdatesGranted,
                        palette: widget.palette,
                        isDark: isDark,
                        onTap: reliabilityNotifier.openPromotedSettings,
                      ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _QuickMuteNextPill extends StatelessWidget {
  const _QuickMuteNextPill({
    required this.muted,
    required this.isUrdu,
    required this.accent,
    required this.onTap,
  });

  final bool muted;
  final bool isUrdu;
  final Color accent;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final tint = muted ? const Color(0xFFD97706) : accent;
    return HubTouchFeedback(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3.5),
        decoration: BoxDecoration(
          color: tint.withValues(alpha: 0.13),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            PhosphorIcon(
              muted ? PhosphorIcons.bellSlash : PhosphorIcons.speakerSlash,
              size: 11.5,
              color: tint,
            ),
            const SizedBox(width: 4),
            Text(
              muted
                  ? (isUrdu ? 'خاموش (بحال)' : 'Muted')
                  : (isUrdu ? 'اگلی خاموش' : 'Skip Next'),
              style: TextStyle(
                color: tint,
                fontFamily: localizedFontFamily(context),
                fontSize: 10.5,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SafeguardShieldChip extends StatelessWidget {
  const _SafeguardShieldChip({
    required this.label,
    required this.ok,
    required this.palette,
    required this.isDark,
    required this.onTap,
  });

  final String label;
  final bool ok;
  final SettingsPalette palette;
  final bool isDark;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final okColor = isDark ? const Color(0xFF34D399) : const Color(0xFF047857);
    final warnColor =
        isDark ? const Color(0xFFFBBF24) : const Color(0xFFB45309);
    final color = ok ? okColor : warnColor;

    return HubTouchFeedback(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8.5, vertical: 4.5),
        decoration: BoxDecoration(
          color: color.withValues(alpha: ok ? (isDark ? 0.11 : 0.08) : 0.14),
          borderRadius: BorderRadius.circular(10),
          border: ok
              ? null
              : Border.all(color: color.withValues(alpha: 0.35), width: 0.8),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            PhosphorIcon(
              ok ? PhosphorIcons.checkCircle : PhosphorIcons.warningCircle,
              size: 12.5,
              color: color,
            ),
            const SizedBox(width: 4.5),
            Text(
              label,
              style: TextStyle(
                color: ok ? palette.title : color,
                fontFamily: localizedFontFamily(context),
                fontSize: 11,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// CustomPainter drawing subtle radiating acoustic Adhan resonance waves,
/// top specular sapphire sheen, and ambient dawn/emerald glow behind [AdhanStatusHeroCard].
class _AdhanSanctuaryBackdropPainter extends CustomPainter {
  const _AdhanSanctuaryBackdropPainter({
    required this.animValue,
    required this.accentColor,
    required this.goldColor,
    required this.isDark,
    required this.isHealthy,
    required this.isRtl,
  });

  final double animValue;
  final Color accentColor;
  final Color goldColor;
  final bool isDark;
  final bool isHealthy;
  final bool isRtl;

  @override
  void paint(Canvas canvas, Size size) {
    final phase = animValue * 2 * math.pi;
    final fx = isRtl ? size.width * 0.16 : size.width * 0.84;
    final fy = size.height * 0.24;
    final focal = Offset(fx, fy);

    // 1. Soft atmospheric radial aura
    final auraR = size.width * 0.45;
    canvas.drawCircle(
      focal,
      auraR,
      Paint()
        ..shader = RadialGradient(
          colors: [
            accentColor.withValues(alpha: isDark ? 0.18 : 0.11),
            accentColor.withValues(alpha: 0),
          ],
        ).createShader(Rect.fromCircle(center: focal, radius: auraR)),
    );

    // 2. Whispered concentric Adhan acoustic resonance waves
    if (isHealthy) {
      final wavePaint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.85;
      for (int i = 0; i < 3; i++) {
        final t = (animValue + i * 0.33) % 1.0;
        final radius = 22.0 + t * (size.width * 0.38);
        final alpha = (1.0 - t) * (isDark ? 0.16 : 0.12);
        wavePaint.color = goldColor.withValues(alpha: alpha);
        canvas.drawCircle(focal, radius, wavePaint);
      }
    }

    // 3. Delicate static architectural crescent-star mark subtly anchored at focal point
    final markBreath = 0.85 + 0.15 * math.sin(phase);
    canvas.drawCircle(
      focal,
      2.2 * markBreath,
      Paint()
        ..color = goldColor.withValues(alpha: isDark ? 0.24 : 0.20),
    );

    // 4. Machined sapphire-glass top specular edge highlight
    canvas.drawLine(
      Offset(size.width * 0.10, 0.8),
      Offset(size.width * 0.90, 0.8),
      Paint()
        ..strokeWidth = 0.9
        ..shader = LinearGradient(
          colors: [
            Colors.transparent,
            (isDark ? Colors.white : accentColor)
                .withValues(alpha: isDark ? 0.14 : 0.10),
            Colors.transparent,
          ],
        ).createShader(Rect.fromLTWH(0, 0, size.width, 2)),
    );
  }

  @override
  bool shouldRepaint(covariant _AdhanSanctuaryBackdropPainter oldDelegate) =>
      oldDelegate.animValue != animValue ||
      oldDelegate.accentColor != accentColor ||
      oldDelegate.goldColor != goldColor ||
      oldDelegate.isDark != isDark ||
      oldDelegate.isHealthy != isHealthy ||
      oldDelegate.isRtl != isRtl;
}

