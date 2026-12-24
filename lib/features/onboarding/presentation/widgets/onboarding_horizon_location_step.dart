import 'dart:math' as math;

import 'package:adhan/adhan.dart';
import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:muslim_hub/core/components/scrollable_column.dart';
import 'package:muslim_hub/core/design_system/hub_design_system.dart';
import 'package:muslim_hub/core/theme/hub_physics.dart';
import 'package:muslim_hub/core/typography/localized_font.dart';
import 'package:muslim_hub/core/typography/runtime_clock_font_loader.dart';
import 'package:muslim_hub/features/prayer_times/application/prayer_times_provider.dart';
import 'package:muslim_hub/features/prayer_times/application/user_location_notifier.dart';
import 'package:muslim_hub/features/prayer_times/presentation/widgets/hub_location_setup_panel.dart';
import 'package:muslim_hub/features/settings/presentation/widgets/settings_palette.dart';

/// Step 3: Warm Obsidian & Illuminated Gold Solar Horizon + Shared Reusable
/// Village-First `HubLocationSetupPanel` + Instant Live 5-Prayer Preview Strip.
class OnboardingLocationStep extends ConsumerStatefulWidget {
  const OnboardingLocationStep({
    super.key,
    required this.palette,
    required this.isDark,
    required this.isUrdu,
  });

  final SettingsPalette palette;
  final bool isDark;
  final bool isUrdu;

  @override
  ConsumerState<OnboardingLocationStep> createState() =>
      _OnboardingLocationStepState();
}

class _OnboardingLocationStepState extends ConsumerState<OnboardingLocationStep>
    with SingleTickerProviderStateMixin {
  late final AnimationController _arcController;

  @override
  void initState() {
    super.initState();
    _arcController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 4200),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _arcController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final location = ref.watch(userLocationNotifierProvider);
    final todayPrayers =
        location != null ? ref.watch(prayerTimesProvider(location)) : null;
    final hasLocation = location != null;
    final isDark = widget.isDark;
    final isUrdu = widget.isUrdu;
    final fontFamily = localizedFontFamily(context);
    final gold = HubColors.goldIcon(isDark);

    final locationLabel = hasLocation
        ? [
            if (location.city != null && location.city!.trim().isNotEmpty)
              location.city!.trim(),
            if (location.country != null && location.country!.trim().isNotEmpty)
              location.country!.trim(),
          ].join(', ')
        : (isUrdu ? 'اپنا گاؤں یا شہر منتخب کریں' : 'Your local sky');

    return ScrollableColumn(
      key: const ValueKey('step_location'),
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 16),
      physics: kHubScrollPhysics,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // 1. Warm Obsidian & Antique Gold Solar Horizon Arc
        SizedBox(
          height: 152,
          child: Stack(
            alignment: Alignment.center,
            children: [
              AnimatedBuilder(
                animation: _arcController,
                builder: (_, _) => CustomPaint(
                  size: const Size(268, 128),
                  painter: _HorizonArcPainter(
                    progress: 0.25 + (_arcController.value * 0.50),
                    accent: gold,
                    isDark: isDark,
                  ),
                ),
              ),
              Positioned(
                bottom: 8,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: HubColors.surface(isDark),
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(
                      color: HubColors.goldBorder(isDark),
                      width: 1.0,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(
                          alpha: isDark ? 0.36 : 0.08,
                        ),
                        blurRadius: 14,
                        offset: const Offset(0, 5),
                      ),
                    ],
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.location_on_rounded,
                        size: 15.5,
                        color: gold,
                      ),
                      const SizedBox(width: 6),
                      ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 220),
                        child: Text(
                          locationLabel,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontFamily: fontFamily,
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: HubColors.textPrimary(isDark),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),

        // 2. Editorial Headline & Subcopy
        Text(
          isUrdu
              ? 'آپ کے گاؤں اور شہر کے درست اوقات'
              : 'Accurate times for your sky',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: HubColors.textPrimary(isDark),
            fontFamily: fontFamily,
            fontSize: 23,
            fontWeight: FontWeight.w800,
            height: isUrdu ? 1.45 : 1.15,
            letterSpacing: isUrdu ? 0 : -0.4,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          isUrdu
              ? 'آٹو GPS استعمال کریں یا دنیا کا کوئی بھی گاؤں، قصبہ یا شہر تلاش کریں'
              : 'Use GPS for exact village coordinates or search any village, town, or city.',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: HubColors.textSecondary(isDark),
            fontFamily: fontFamily,
            fontSize: 13,
            height: isUrdu ? 1.5 : 1.4,
          ),
        ),

        // 3. Instant Live Prayer Preview Strip (The "Aha!" Moment)
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 280),
          switchInCurve: Curves.easeOutCubic,
          child: hasLocation && todayPrayers != null
              ? Padding(
                  key: ValueKey(
                    'live_prayer_preview_${location.latitude}_${location.longitude}',
                  ),
                  padding: const EdgeInsets.only(top: 14),
                  child: _LivePrayerPreviewStrip(
                    today: todayPrayers,
                    isDark: isDark,
                    isUrdu: isUrdu,
                  ),
                )
              : const SizedBox.shrink(),
        ),

        const SizedBox(height: 16),

        // 4. Shared Reusable Village-First Auto & Manual Location Panel
        const HubLocationSetupPanel(),
      ],
    );
  }
}

class _LivePrayerPreviewStrip extends StatelessWidget {
  const _LivePrayerPreviewStrip({
    required this.today,
    required this.isDark,
    required this.isUrdu,
  });

  final PrayerTimes today;
  final bool isDark;
  final bool isUrdu;

  @override
  Widget build(BuildContext context) {
    final next = today.nextPrayer();
    final fmt = DateFormat('h:mm');
    final gold = HubColors.goldIcon(isDark);

    final items = <(Prayer, String, DateTime)>[
      (Prayer.fajr, isUrdu ? 'فجر' : 'Fajr', today.fajr),
      (Prayer.dhuhr, isUrdu ? 'ظہر' : 'Dhuhr', today.dhuhr),
      (Prayer.asr, isUrdu ? 'عصر' : 'Asr', today.asr),
      (Prayer.maghrib, isUrdu ? 'مغرب' : 'Maghrib', today.maghrib),
      (Prayer.isha, isUrdu ? 'عشاء' : 'Isha', today.isha),
    ];

    return HubCard(
      borderRadius: 16,
      borderColor: HubColors.goldBorder(isDark),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
      child: Row(
        children: [
          for (final item in items)
            Expanded(
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 5, horizontal: 2),
                decoration: item.$1 == next
                    ? BoxDecoration(
                        color: HubColors.goldSurface(isDark),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: HubColors.goldBorder(isDark),
                          width: 0.8,
                        ),
                      )
                    : null,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      item.$2,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontFamily: localizedFontFamily(context),
                        fontSize: 10.5,
                        fontWeight: item.$1 == next
                            ? FontWeight.w700
                            : FontWeight.w500,
                        color: item.$1 == next
                            ? gold
                            : HubColors.textMuted(isDark),
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      fmt.format(item.$3),
                      maxLines: 1,
                      style: TextStyle(
                        fontFamily: RuntimeClockFontLoader.family,
                        fontFamilyFallback: const ['Urbanist'],
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: item.$1 == next
                            ? HubColors.textPrimary(isDark)
                            : HubColors.textSecondary(isDark),
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _HorizonArcPainter extends CustomPainter {
  const _HorizonArcPainter({
    required this.progress,
    required this.accent,
    required this.isDark,
  });

  final double progress;
  final Color accent;
  final bool isDark;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height - 10);
    final radius = math.min(size.width * 0.42, size.height - 20);

    // Subtle horizon baseline
    final baselinePaint = Paint()
      ..color = accent.withValues(alpha: isDark ? 0.20 : 0.16)
      ..strokeWidth = 1;
    canvas.drawLine(
      Offset(center.dx - radius - 14, center.dy),
      Offset(center.dx + radius + 14, center.dy),
      baselinePaint,
    );

    // Dashed outer arc track
    final trackPaint = Paint()
      ..color = accent.withValues(alpha: isDark ? 0.22 : 0.18)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      math.pi,
      math.pi,
      false,
      trackPaint,
    );

    // Illuminated gold progress arc
    final activePaint = Paint()
      ..color = accent
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.6
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      math.pi,
      math.pi * progress,
      false,
      activePaint,
    );

    // Glowing solar orb along arc
    final theta = math.pi + (math.pi * progress);
    final orb = Offset(
      center.dx + radius * math.cos(theta),
      center.dy + radius * math.sin(theta),
    );
    canvas.drawCircle(
      orb,
      11,
      Paint()..color = accent.withValues(alpha: isDark ? 0.24 : 0.18),
    );
    canvas.drawCircle(orb, 5, Paint()..color = accent);
  }

  @override
  bool shouldRepaint(covariant _HorizonArcPainter oldDelegate) =>
      oldDelegate.progress != progress ||
      oldDelegate.accent != accent ||
      oldDelegate.isDark != isDark;
}
