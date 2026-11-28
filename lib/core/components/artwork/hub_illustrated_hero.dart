import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:muslim_hub/core/theme/app_colors.dart';
import 'scenes/asma_shamsa_mandala_scene.dart';
import 'scenes/daily_dua_oasis_scene.dart';
import 'scenes/eid_festive_burst_scene.dart';
import 'scenes/juma_noor_facade_scene.dart';
import 'scenes/onboarding_adhan_tasbih_scene.dart';
import 'scenes/onboarding_astrolabe_qibla_scene.dart';
import 'scenes/onboarding_sanctuary_scene.dart';
import 'scenes/prayer_reflection_horizon_scene.dart';
import 'scenes/ramadan_iftar_oasis_scene.dart';
import 'scenes/sadaqah_tree_of_reward_scene.dart';
import 'scenes/surah_mushaf_tezhip_scene.dart';

/// Style variants for Muslim Hub bespoke vector illustration scenes.
/// Each scene features a radically unique, purposeful graphic concept matching its specific spiritual function.
enum HubSceneType {
  /// Morning / Daily Supplications: Desert oasis with date palms, sand dunes, and resting candlelit Fanous
  dailyDua,

  /// Sadaqah / Ongoing Charity: The Sacred Tree of Good Deeds (Surah Ibrahim: 24) with floating Noor embers
  sadaqahJariyah,

  /// Prayer / Reflection: Tranquil mosque horizon mirrored in an ablution courtyard pool (Hauz)
  prayerReflection,

  /// Quran / Surah Header: Imperial manuscript frontispiece (Unwan & Shamsa Tezhip) — no outdoor mosques or lanterns
  surahHeader,

  /// 99 Divine Names: 16-point sacred geometric solar mandala (Shamsa / Khatim Sulayman)
  asmaUlHusna,

  /// Jumu'ah Mubarak: Grand symmetrical mosque facade with vertical descending pillar of Divine Light (Al-Kahf Hadith)
  jumaMubarak,

  /// Eid: Festive multi-tier starburst fireworks (Fawwara), celebration ribbons, and charm crescent
  eidCelebration,

  /// Onboarding Step 1: Bab al-Salam arch, open wooden Rehal radiating dawn light & morning swallows
  onboardingWelcome,

  /// Onboarding Step 2: Astronomical Astrolabe dial, 5-prayer sun path arc & Holy Ka'bah silhouette
  onboardingLocationPrayer,

  /// Onboarding Step 3: Twilight minaret balcony, 3 acoustic Adhan soundwaves & cascading 33-bead Tasbih
  onboardingNotification,

  /// Ramadan: Ramadan Hilal with star, fresh dates (Tamr) plate, water ewer (Aftaba) & Cairo Fanous
  ramadanFasting,
}

/// Adaptive typography & surface tokens for [HubIllustratedHero] across Light
/// (Pearl-Sage Botanical) and Dark (Deep Medina Night Emerald) modes.
@immutable
class HubHeroPalette {
  const HubHeroPalette({
    required this.isDark,
    required this.primary,
    required this.arabic,
    required this.secondary,
    required this.gold,
    required this.badgeBg,
    required this.badgeBorder,
    required this.subtleChipBg,
    required this.innerBoxBg,
    required this.innerBoxBorder,
    required this.ctaBg,
    required this.ctaText,
  });

  factory HubHeroPalette.of(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    if (isDark) {
      return const HubHeroPalette(
        isDark: true,
        primary: Color(0xFFFAFBF9),
        arabic: Color(0xFFFEF3C7),
        secondary: Color(0xFFB5DDD0),
        gold: Color(0xFFE2C98C),
        badgeBg: Color(0x28E2C98C),
        badgeBorder: Color(0x48E2C98C),
        subtleChipBg: Color(0x1FFFFFFF),
        innerBoxBg: Color(0x3D021912),
        innerBoxBorder: Color(0x3DE2C98C),
        ctaBg: Color(0xFFE2C98C),
        ctaText: Color(0xFF042B20),
      );
    }
    return const HubHeroPalette(
      isDark: false,
      primary: Color(0xFF0B3B2E),
      arabic: Color(0xFF0B3B2E),
      secondary: Color(0xFF3E685B),
      gold: Color(0xFF8F6B24),
      badgeBg: Color(0x14016257),
      badgeBorder: Color(0x2E016257),
      subtleChipBg: Color(0x12016257),
      innerBoxBg: Color(0x99FFFFFF),
      innerBoxBorder: Color(0x24016257),
      ctaBg: HubColors.sagePrimary,
      ctaText: Color(0xFFFAFBF9),
    );
  }

  final bool isDark;
  final Color primary;
  final Color arabic;
  final Color secondary;
  final Color gold;
  final Color badgeBg;
  final Color badgeBorder;
  final Color subtleChipBg;
  final Color innerBoxBg;
  final Color innerBoxBorder;
  final Color ctaBg;
  final Color ctaText;
}

/// A quiet-luxury, humanized illustrated hero card designed exclusively for Muslim Hub.
/// Renders deterministic, Skia/Impeller hardware-accelerated Islamic vector artwork.
class HubIllustratedHero extends StatelessWidget {
  final Widget child;
  final HubSceneType sceneType;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;
  final double borderRadius;
  final double illustrationOpacity;
  final bool emeraldSignature;

  const HubIllustratedHero({
    super.key,
    required this.child,
    this.sceneType = HubSceneType.dailyDua,
    this.padding = const EdgeInsets.all(16),
    this.onTap,
    this.borderRadius = 18.0,
    this.illustrationOpacity = 1.0,
    this.emeraldSignature = false,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    // Premium quiet-luxury background canvas gradient
    final bgColors = emeraldSignature
        ? (isDark
            ? const [
                Color(0xFF0B241C),
                Color(0xFF061913),
                Color(0xFF030F0B),
              ]
            : const [
                Color(0xFFFCFDFD),
                Color(0xFFF1F7F4),
                Color(0xFFE3F0EA),
              ])
        : (isDark
            ? const [
                Color(0xFF141A18), // Obsidian surface
                Color(0xFF101614), // Deep surface
              ]
            : const [
                Color(0xFFFCFDFD), // Clean Pearl White
                Color(0xFFF2F8F5), // Soft Sage Cream Wash
              ]);

    final borderColor = emeraldSignature
        ? (isDark
            ? const Color(0x42C5A059)
            : HubColors.sagePrimary.withValues(alpha: 0.16))
        : (isDark
            ? HubColors.darkBorderSubtle
            : HubColors.sagePrimary.withValues(alpha: 0.18));

    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: bgColors,
        ),
        borderRadius: BorderRadius.circular(borderRadius),
        border: Border.all(color: borderColor, width: 0.9),
        boxShadow: emeraldSignature
            ? [
                BoxShadow(
                  color: const Color(0xFF043B2B)
                      .withValues(alpha: isDark ? 0.35 : 0.08),
                  blurRadius: 20,
                  offset: const Offset(0, 8),
                ),
              ]
            : (isDark
                ? null
                : [
                    BoxShadow(
                      color: const Color(0xFF047857).withValues(alpha: 0.05),
                      blurRadius: 18,
                      offset: const Offset(0, 5),
                    ),
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.02),
                      blurRadius: 6,
                      offset: const Offset(0, 2),
                    ),
                  ]),
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(borderRadius),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(borderRadius),
          child: Stack(
            children: [
              // 1. Bespoke Islamic Vector Artwork Layer
              Positioned.fill(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(borderRadius),
                  child: Opacity(
                    opacity: (emeraldSignature && !isDark)
                        ? (illustrationOpacity * 0.58)
                        : illustrationOpacity,
                    child: RepaintBoundary(
                      child: emeraldSignature
                          ? _EmeraldSignatureBackdrop(
                              sceneType: sceneType,
                              isDark: isDark,
                            )
                          : CustomPaint(
                              painter: _HubArtCustomPainter(
                                sceneType: sceneType,
                                isDark: isDark,
                              ),
                            ),
                    ),
                  ),
                ),
              ),

              // 2. High-Readability Spiritual Content Layer
              Padding(
                padding: padding,
                child: SizedBox(
                  width: double.infinity,
                  child: child,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Dispatches canvas rendering to dedicated modular scene files.
class _HubArtCustomPainter extends CustomPainter {
  final HubSceneType sceneType;
  final bool isDark;

  const _HubArtCustomPainter({
    required this.sceneType,
    required this.isDark,
  });

  @override
  void paint(Canvas canvas, Size size) {
    // Brand Palette: Royal Emerald & Warm Gold with high readability opacities
    final primarySilhouette = isDark
        ? const Color(0xFF34D399).withValues(alpha: 0.09)
        : const Color(0xFF047857).withValues(alpha: 0.075);

    final secondarySilhouette = isDark
        ? const Color(0xFF10B981).withValues(alpha: 0.055)
        : const Color(0xFF065F46).withValues(alpha: 0.04);

    final accentGold = isDark
        ? const Color(0xFFFDE68A).withValues(alpha: 0.28)
        : const Color(0xFFD97706).withValues(alpha: 0.20);

    final softFill = isDark
        ? const Color(0xFF1E2B25).withValues(alpha: 0.32)
        : const Color(0xFFE2EFE7).withValues(alpha: 0.25);

    switch (sceneType) {
      case HubSceneType.dailyDua:
        DailyDuaOasisScene.paint(
          canvas,
          size,
          isDark: isDark,
          primary: primarySilhouette,
          secondary: secondarySilhouette,
          gold: accentGold,
          softFill: softFill,
        );
      case HubSceneType.sadaqahJariyah:
        SadaqahTreeOfRewardScene.paint(
          canvas,
          size,
          isDark: isDark,
          primary: primarySilhouette,
          secondary: secondarySilhouette,
          gold: accentGold,
          softFill: softFill,
        );
      case HubSceneType.prayerReflection:
        PrayerReflectionHorizonScene.paint(
          canvas,
          size,
          isDark: isDark,
          primary: primarySilhouette,
          secondary: secondarySilhouette,
          gold: accentGold,
          softFill: softFill,
        );
      case HubSceneType.surahHeader:
        SurahMushafTezhipScene.paint(
          canvas,
          size,
          isDark: isDark,
          primary: primarySilhouette,
          secondary: secondarySilhouette,
          gold: accentGold,
          softFill: softFill,
        );
      case HubSceneType.asmaUlHusna:
        AsmaShamsaMandalaScene.paint(
          canvas,
          size,
          isDark: isDark,
          primary: primarySilhouette,
          secondary: secondarySilhouette,
          gold: accentGold,
          softFill: softFill,
        );
      case HubSceneType.jumaMubarak:
        JumaNoorFacadeScene.paint(
          canvas,
          size,
          isDark: isDark,
          primary: primarySilhouette,
          secondary: secondarySilhouette,
          gold: accentGold,
          softFill: softFill,
        );
      case HubSceneType.eidCelebration:
        EidFestiveBurstScene.paint(
          canvas,
          size,
          isDark: isDark,
          primary: primarySilhouette,
          secondary: secondarySilhouette,
          gold: accentGold,
          softFill: softFill,
        );
      case HubSceneType.onboardingWelcome:
        OnboardingSanctuaryScene.paint(
          canvas,
          size,
          isDark: isDark,
          primary: primarySilhouette,
          secondary: secondarySilhouette,
          gold: accentGold,
          softFill: softFill,
        );
      case HubSceneType.onboardingLocationPrayer:
        OnboardingAstrolabeQiblaScene.paint(
          canvas,
          size,
          isDark: isDark,
          primary: primarySilhouette,
          secondary: secondarySilhouette,
          gold: accentGold,
          softFill: softFill,
        );
      case HubSceneType.onboardingNotification:
        OnboardingAdhanTasbihScene.paint(
          canvas,
          size,
          isDark: isDark,
          primary: primarySilhouette,
          secondary: secondarySilhouette,
          gold: accentGold,
          softFill: softFill,
        );
      case HubSceneType.ramadanFasting:
        RamadanIftarOasisScene.paint(
          canvas,
          size,
          isDark: isDark,
          primary: primarySilhouette,
          secondary: secondarySilhouette,
          gold: accentGold,
          softFill: softFill,
        );
    }
  }

  @override
  bool shouldRepaint(covariant _HubArtCustomPainter oldDelegate) {
    return oldDelegate.sceneType != sceneType || oldDelegate.isDark != isDark;
  }
}

class _EmeraldSignatureBackdrop extends StatefulWidget {
  const _EmeraldSignatureBackdrop({
    required this.sceneType,
    required this.isDark,
  });

  final HubSceneType sceneType;
  final bool isDark;

  @override
  State<_EmeraldSignatureBackdrop> createState() =>
      _EmeraldSignatureBackdropState();
}

class _EmeraldSignatureBackdropState extends State<_EmeraldSignatureBackdrop>
    with SingleTickerProviderStateMixin, WidgetsBindingObserver {
  late final AnimationController _controller;
  bool _isResumed = true;

  bool get _isTestBinding =>
      WidgetsBinding.instance.runtimeType.toString().contains('Test');

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 14),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _syncTicker();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _isResumed = state == AppLifecycleState.resumed;
    if (mounted) _syncTicker();
  }

  void _syncTicker() {
    if (_isTestBinding || !mounted) return;
    final tickerEnabled = TickerMode.valuesOf(context).enabled &&
        !MediaQuery.disableAnimationsOf(context);
    if (_isResumed && tickerEnabled) {
      if (!_controller.isAnimating) {
        _controller.repeat();
      }
    } else if (_controller.isAnimating) {
      _controller.stop(canceled: false);
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (_, _) => CustomPaint(
        painter: _EmeraldSignaturePainter(
          sceneType: widget.sceneType,
          isDark: widget.isDark,
          animValue: _controller.value,
        ),
      ),
    );
  }
}

class _EmeraldSignaturePainter extends CustomPainter {
  const _EmeraldSignaturePainter({
    required this.sceneType,
    required this.isDark,
    required this.animValue,
  });

  final HubSceneType sceneType;
  final bool isDark;
  final double animValue;

  @override
  void paint(Canvas canvas, Size size) {
    final phase = animValue * 2 * math.pi;
    final gold = isDark ? const Color(0xFFE2C98C) : const Color(0xFF016257);
    final goldBright =
        isDark ? const Color(0xFFFEF3C7) : const Color(0xFFB48A3B);

    // 1. Soft volumetric Noor ambient glow
    final glowCenter = sceneType == HubSceneType.asmaUlHusna
        ? Offset(size.width * 0.50, size.height * 0.50)
        : Offset(size.width * 0.80, size.height * 0.48);
    canvas.drawCircle(
      glowCenter,
      size.height * 0.68,
      Paint()
        ..shader = RadialGradient(
          colors: [
            const Color(0x28E2C98C),
            const Color(0x00C5A059),
          ],
        ).createShader(
          Rect.fromCircle(center: glowCenter, radius: size.height * 0.68),
        ),
    );

    // 2. Scene-specific rich architectural & oasis landscape (matching Home Hero craft)
    switch (sceneType) {
      case HubSceneType.asmaUlHusna:
        _drawAsmaSanctuaryScene(canvas, size, phase, gold, goldBright);
        _drawNoorMotes(canvas, size, goldBright);
      case HubSceneType.surahHeader:
        _drawOasisSanctuaryHorizon(
          canvas,
          size,
          phase,
          gold,
          goldBright,
          cxFrac: 0.80,
          showCrescent: false,
        );
        _drawNoorMotes(canvas, size, goldBright);
      case HubSceneType.dailyDua:
        _drawOasisSanctuaryHorizon(
          canvas,
          size,
          phase,
          gold,
          goldBright,
          cxFrac: 0.80,
          showCrescent: true,
        );
        _drawNoorMotes(canvas, size, goldBright);
      case HubSceneType.sadaqahJariyah:
        _drawSadaqahOasisScene(canvas, size, phase, gold, goldBright);
        _drawNoorMotes(canvas, size, goldBright);
      default:
        _drawOasisSanctuaryHorizon(
          canvas,
          size,
          phase,
          gold,
          goldBright,
          cxFrac: 0.80,
          showCrescent: true,
        );
    }
  }

  void _drawAsmaSanctuaryScene(
    Canvas canvas,
    Size size,
    double phase,
    Color gold,
    Color goldBright,
  ) {
    // Twinkling stars in upper sky
    const stars = [
      (0.14, 0.20, 0.0),
      (0.24, 0.14, 1.2),
      (0.76, 0.16, 2.3),
      (0.86, 0.24, 0.7),
      (0.90, 0.42, 3.1),
      (0.10, 0.40, 1.9),
    ];
    for (final (xf, yf, offset) in stars) {
      final twinkle = 0.28 + 0.55 * (0.5 + 0.5 * math.sin(phase * 2 + offset));
      canvas.drawCircle(
        Offset(size.width * xf, size.height * yf),
        1.25,
        Paint()..color = goldBright.withValues(alpha: twinkle),
      );
    }

    // Crescent moon in upper-right corner
    final moonPos = Offset(size.width * 0.86, size.height * 0.19);
    final full = Path()..addOval(Rect.fromCircle(center: moonPos, radius: 8.5));
    final cut = Path()
      ..addOval(
        Rect.fromCircle(
          center: Offset(moonPos.dx + 3.8, moonPos.dy - 2.2),
          radius: 7.5,
        ),
      );
    canvas.drawPath(
      Path.combine(PathOperation.difference, full, cut),
      Paint()..color = goldBright.withValues(alpha: 0.88),
    );

    // Far & mid rolling dunes at bottom (leaving center crisp for calligraphy)
    final farDune = Path()
      ..moveTo(0, size.height * 0.84)
      ..cubicTo(
        size.width * 0.25,
        size.height * 0.76,
        size.width * 0.65,
        size.height * 0.90,
        size.width,
        size.height * 0.79,
      )
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(
      farDune,
      Paint()..color = const Color(0xFF0A6A4E).withValues(alpha: 0.35),
    );

    // Flanking Masjid Nabawi twin minarets on far-left & far-right edges
    const bodyColor = Color(0xFF02261C);
    const rimColor = Color(0xFF1A7A5E);
    final base = size.height * 0.92;
    for (final mx in [size.width * 0.11, size.width * 0.89]) {
      canvas.drawRect(
        Rect.fromLTRB(mx - 2.8, base - 56, mx + 2.8, base),
        Paint()..color = bodyColor.withValues(alpha: 0.75),
      );
      canvas.drawRect(
        Rect.fromLTRB(mx - 4.4, base - 42, mx + 4.4, base - 39.5),
        Paint()..color = rimColor.withValues(alpha: 0.85),
      );
      canvas.drawRect(
        Rect.fromLTRB(mx - 4.2, base - 57, mx + 4.2, base - 54.5),
        Paint()..color = rimColor.withValues(alpha: 0.85),
      );
      final cap = Path()
        ..moveTo(mx - 2.8, base - 57)
        ..quadraticBezierTo(mx, base - 65, mx + 2.8, base - 57)
        ..close();
      canvas.drawPath(cap, Paint()..color = bodyColor.withValues(alpha: 0.75));
      canvas.drawLine(
        Offset(mx, base - 62),
        Offset(mx, base - 68),
        Paint()
          ..color = gold.withValues(alpha: 0.85)
          ..strokeWidth = 1.2
          ..strokeCap = StrokeCap.round,
      );
    }

    // Swaying oasis palms near outer flanks
    final sway = math.sin(phase) * 2.0;
    _drawPalmSilhouette(
      canvas,
      base: Offset(size.width * 0.04, size.height * 0.93),
      height: 36,
      sway: sway,
      lean: 3,
    );
    _drawPalmSilhouette(
      canvas,
      base: Offset(size.width * 0.96, size.height * 0.93),
      height: 34,
      sway: -sway,
      lean: -3,
    );

    // Foreground dune
    final nearDune = Path()
      ..moveTo(0, size.height * 0.92)
      ..cubicTo(
        size.width * 0.30,
        size.height * 0.86,
        size.width * 0.70,
        size.height * 0.95,
        size.width,
        size.height * 0.89,
      )
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(
      nearDune,
      Paint()..color = const Color(0xFF033627).withValues(alpha: 0.90),
    );
  }

  void _drawOasisSanctuaryHorizon(
    Canvas canvas,
    Size size,
    double phase,
    Color gold,
    Color goldBright, {
    required double cxFrac,
    required bool showCrescent,
  }) {
    final cx = size.width * cxFrac;

    // Twinkling stars
    const stars = [
      (0.58, 0.16, 0.0),
      (0.68, 0.12, 1.4),
      (0.92, 0.17, 2.5),
      (0.89, 0.34, 0.9),
    ];
    for (final (xf, yf, offset) in stars) {
      final twinkle = 0.25 + 0.55 * (0.5 + 0.5 * math.sin(phase * 2 + offset));
      canvas.drawCircle(
        Offset(size.width * xf, size.height * yf),
        1.2,
        Paint()..color = goldBright.withValues(alpha: twinkle),
      );
    }

    // Celestial Orb
    final orbPos = Offset(size.width * 0.88, size.height * 0.22);
    if (showCrescent) {
      final full = Path()..addOval(Rect.fromCircle(center: orbPos, radius: 8.5));
      final cut = Path()
        ..addOval(
          Rect.fromCircle(
            center: Offset(orbPos.dx + 3.8, orbPos.dy - 2.2),
            radius: 7.5,
          ),
        );
      canvas.drawPath(
        Path.combine(PathOperation.difference, full, cut),
        Paint()..color = goldBright.withValues(alpha: 0.90),
      );
    } else {
      canvas.drawCircle(
        orbPos,
        16,
        Paint()
          ..shader = RadialGradient(
            colors: [
              goldBright.withValues(alpha: 0.35),
              goldBright.withValues(alpha: 0.0),
            ],
          ).createShader(Rect.fromCircle(center: orbPos, radius: 16)),
      );
      canvas.drawCircle(orbPos, 7.5, Paint()..color = gold);
    }

    // Far dune
    final farDune = Path()
      ..moveTo(0, size.height * 0.86)
      ..cubicTo(
        size.width * 0.30,
        size.height * 0.79,
        size.width * 0.56,
        size.height * 0.90,
        size.width,
        size.height * 0.81,
      )
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(
      farDune,
      Paint()..color = const Color(0xFF0A6A4E).withValues(alpha: 0.35),
    );

    // Swaying palms
    final sway = math.sin(phase) * 2.0;
    _drawPalmSilhouette(
      canvas,
      base: Offset(cx - 42, size.height * 0.91),
      height: 36,
      sway: sway,
      lean: -3,
    );
    _drawPalmSilhouette(
      canvas,
      base: Offset(cx + 42, size.height * 0.90),
      height: 32,
      sway: -sway * 0.8,
      lean: 3,
    );

    // Shaded 3D Mosque & Lit Mihrab Arches
    final base = size.height * 0.91;
    const bodyColor = Color(0xFF02261C);
    const rimColor = Color(0xFF1A7A5E);

    canvas.drawRect(
      Rect.fromLTRB(cx - 30, base - 16, cx + 30, base),
      Paint()..color = bodyColor.withValues(alpha: 0.85),
    );
    final mainDome = Path()
      ..moveTo(cx - 14, base - 16)
      ..cubicTo(cx - 14, base - 32, cx - 3, base - 37, cx, base - 41)
      ..cubicTo(cx + 3, base - 37, cx + 14, base - 32, cx + 14, base - 16)
      ..close();
    canvas.drawPath(
      mainDome,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF157357), Color(0xFF043D2D), Color(0xFF02261C)],
        ).createShader(Rect.fromLTRB(cx - 14, base - 41, cx + 14, base - 16)),
    );
    canvas.drawLine(
      Offset(cx, base - 41),
      Offset(cx, base - 47),
      Paint()
        ..color = gold
        ..strokeWidth = 1.2
        ..strokeCap = StrokeCap.round,
    );

    // Twin minarets
    for (final (dx, h) in [(-32.0, 38.0), (32.0, 48.0)]) {
      canvas.drawRect(
        Rect.fromLTRB(cx + dx - 2.4, base - h, cx + dx + 2.4, base),
        Paint()..color = bodyColor.withValues(alpha: 0.85),
      );
      canvas.drawRect(
        Rect.fromLTRB(cx + dx - 3.8, base - h - 1, cx + dx + 3.8, base - h + 1.5),
        Paint()..color = rimColor,
      );
      final cap = Path()
        ..moveTo(cx + dx - 2.4, base - h - 1)
        ..lineTo(cx + dx, base - h - 8)
        ..lineTo(cx + dx + 2.4, base - h - 1)
        ..close();
      canvas.drawPath(cap, Paint()..color = bodyColor.withValues(alpha: 0.85));
    }

    // Lit Mihrab arches
    final glow = 0.65 + 0.25 * math.sin(phase);
    final winPaint = Paint()..color = goldBright.withValues(alpha: glow);
    for (final dx in [-14.0, 0.0, 14.0]) {
      final w = dx == 0.0 ? 5.2 : 3.6;
      final h = dx == 0.0 ? 9.5 : 7.0;
      final arch = Path()
        ..moveTo(cx + dx - w / 2, base)
        ..lineTo(cx + dx - w / 2, base - h * 0.58)
        ..quadraticBezierTo(cx + dx, base - h, cx + dx + w / 2, base - h * 0.58)
        ..lineTo(cx + dx + w / 2, base)
        ..close();
      canvas.drawPath(arch, winPaint);
    }

    // Foreground dune
    final nearDune = Path()
      ..moveTo(0, size.height * 0.92)
      ..cubicTo(
        size.width * 0.28,
        size.height * 0.87,
        size.width * 0.58,
        size.height * 0.95,
        size.width,
        size.height * 0.90,
      )
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(
      nearDune,
      Paint()..color = const Color(0xFF033627).withValues(alpha: 0.92),
    );
  }

  void _drawSadaqahOasisScene(
    Canvas canvas,
    Size size,
    double phase,
    Color gold,
    Color goldBright,
  ) {
    // Twinkling stars + rolling oasis dunes + swaying palm grove
    final farDune = Path()
      ..moveTo(0, size.height * 0.85)
      ..cubicTo(
        size.width * 0.30,
        size.height * 0.78,
        size.width * 0.62,
        size.height * 0.90,
        size.width,
        size.height * 0.82,
      )
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(
      farDune,
      Paint()..color = const Color(0xFF0A6A4E).withValues(alpha: 0.35),
    );

    final sway = math.sin(phase) * 2.4;
    _drawPalmSilhouette(
      canvas,
      base: Offset(size.width * 0.84, size.height * 0.91),
      height: 56,
      sway: sway,
      lean: -4,
    );
    _drawPalmSilhouette(
      canvas,
      base: Offset(size.width * 0.92, size.height * 0.92),
      height: 44,
      sway: -sway * 0.8,
      lean: 3,
    );
    _drawPalmSilhouette(
      canvas,
      base: Offset(size.width * 0.10, size.height * 0.92),
      height: 40,
      sway: sway * 0.7,
      lean: 3,
    );

    final nearDune = Path()
      ..moveTo(0, size.height * 0.92)
      ..cubicTo(
        size.width * 0.32,
        size.height * 0.87,
        size.width * 0.68,
        size.height * 0.95,
        size.width,
        size.height * 0.90,
      )
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(
      nearDune,
      Paint()..color = const Color(0xFF033627).withValues(alpha: 0.90),
    );
  }

  void _drawPalmSilhouette(
    Canvas canvas, {
    required Offset base,
    required double height,
    required double sway,
    required double lean,
  }) {
    final silhouette = const Color(0xFF02261C).withValues(alpha: 0.82);
    final top = Offset(base.dx + lean + sway, base.dy - height);

    final trunk = Path()
      ..moveTo(base.dx - 1.6, base.dy)
      ..quadraticBezierTo(
        base.dx + lean * 0.4,
        base.dy - height * 0.5,
        top.dx - 0.6,
        top.dy,
      )
      ..lineTo(top.dx + 0.6, top.dy)
      ..quadraticBezierTo(
        base.dx + lean * 0.4 + 1.8,
        base.dy - height * 0.5,
        base.dx + 1.6,
        base.dy,
      )
      ..close();
    canvas.drawPath(trunk, Paint()..color = silhouette);

    final frondPaint = Paint()
      ..color = silhouette
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5
      ..strokeCap = StrokeCap.round;

    for (final a in [-2.5, -1.9, -1.2, -0.5, 0.2]) {
      final end = Offset(
        top.dx + math.cos(a) * 13 + sway * 0.5,
        top.dy + math.sin(a) * 10 + 3.5,
      );
      final ctrl = Offset(
        top.dx + math.cos(a) * 7.5,
        top.dy + math.sin(a) * 9 - 2.5,
      );
      canvas.drawPath(
        Path()
          ..moveTo(top.dx, top.dy)
          ..quadraticBezierTo(ctrl.dx, ctrl.dy, end.dx, end.dy),
        frondPaint,
      );
    }
  }

  void _drawNoorMotes(Canvas canvas, Size size, Color color) {
    const motes = [
      (0.66, 0.78, 0.0, 1.4),
      (0.76, 0.64, 0.35, 1.2),
      (0.88, 0.72, 0.62, 1.5),
      (0.92, 0.54, 0.84, 1.1),
    ];
    for (final (xf, yBase, offset, r) in motes) {
      final t = (animValue + offset) % 1.0;
      final y = size.height * (yBase - t * 0.28);
      final x = size.width * xf + math.sin(t * math.pi * 2) * 4;
      final fade = math.sin(t * math.pi);
      canvas.drawCircle(
        Offset(x, y),
        r,
        Paint()..color = color.withValues(alpha: fade * 0.55),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _EmeraldSignaturePainter oldDelegate) {
    return oldDelegate.sceneType != sceneType ||
        oldDelegate.isDark != isDark ||
        (oldDelegate.animValue - animValue).abs() > 0.001;
  }
}

