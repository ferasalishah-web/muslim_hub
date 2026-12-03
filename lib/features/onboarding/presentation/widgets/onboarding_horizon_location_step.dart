import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:muslim_hub/core/components/scrollable_column.dart';
import 'package:muslim_hub/core/theme/hub_physics.dart';
import 'package:muslim_hub/core/typography/localized_font.dart';
import 'package:muslim_hub/data/models/user_location.dart';
import 'package:muslim_hub/features/prayer_times/application/user_location_notifier.dart';
import 'package:muslim_hub/features/settings/presentation/widgets/settings_palette.dart';

class OnboardingLocationStep extends ConsumerStatefulWidget {
  final SettingsPalette palette;
  final bool isDark;
  final bool isUrdu;
  final bool updatingLocation;
  final String? city;
  final String? country;
  final VoidCallback onUseAutomaticLocation;
  final VoidCallback onChooseCountry;

  const OnboardingLocationStep({
    super.key,
    required this.palette,
    required this.isDark,
    required this.isUrdu,
    required this.updatingLocation,
    required this.city,
    required this.country,
    required this.onUseAutomaticLocation,
    required this.onChooseCountry,
  });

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
    final hasLocation = location != null;
    final isAuto = location?.source == UserLocationSource.automatic;
    final isDark = widget.isDark;
    final isUrdu = widget.isUrdu;
    final palette = widget.palette;
    final accent = isDark ? const Color(0xFF34D399) : const Color(0xFF047857);

    final locationLabel = hasLocation
        ? '${location.city ?? ''}${location.country != null ? ', ${location.country}' : ''}'
        : (isUrdu ? 'اپنا شہر منتخب کریں' : 'Your local sky');

    return ScrollableColumn(
      key: const ValueKey('step_location'),
      padding: const EdgeInsets.fromLTRB(24, 8, 24, 16),
      physics: kHubScrollPhysics,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Upper Hero Stage: Pillars-inspired Prayer Horizon Arc
        SizedBox(
          height: 196,
          child: Stack(
            alignment: Alignment.center,
            children: [
              AnimatedBuilder(
                animation: _arcController,
                builder: (_, _) => CustomPaint(
                  size: const Size(280, 150),
                  painter: _HorizonArcPainter(
                    progress: 0.25 + (_arcController.value * 0.50),
                    accent: accent,
                    isDark: isDark,
                  ),
                ),
              ),
              Positioned(
                bottom: 14,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 9,
                  ),
                  decoration: BoxDecoration(
                    color: isDark ? const Color(0xFF14241E) : Colors.white,
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(
                      color: accent.withValues(alpha: 0.35),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(
                          alpha: isDark ? 0.40 : 0.08,
                        ),
                        blurRadius: 16,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.location_on_rounded,
                        size: 16,
                        color: accent,
                      ),
                      const SizedBox(width: 6),
                      ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 210),
                        child: Text(
                          locationLabel,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontFamily: localizedFontFamily(context),
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: palette.title,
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
        const SizedBox(height: 14),

        // Editorial Lower Copy
        Text(
          isUrdu ? 'آپ کے آسمان کے مطابق اوقات' : 'Accurate times for your sky',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: palette.title,
            fontFamily: localizedFontFamily(context),
            fontSize: 24,
            fontWeight: FontWeight.w800,
            height: isUrdu ? 1.45 : 1.15,
            letterSpacing: isUrdu ? 0 : -0.4,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          isUrdu
              ? 'نماز کے اوقات اور قبلہ رخ کے لیے اپنا مقام منتخب کریں۔'
              : 'Know when the next prayer begins — wherever you are.',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: palette.subtitle,
            fontFamily: localizedFontFamily(context),
            fontSize: 14,
            height: isUrdu ? 1.6 : 1.45,
          ),
        ),
        const SizedBox(height: 22),

        // Clean Tactile Action Tiles (no heavy radio circles)
        _LocationOptionTile(
          key: const ValueKey('loc_auto'),
          icon: Icons.my_location_rounded,
          title: isUrdu ? 'خودکار GPS مقام' : 'Use My Location',
          subtitle: isUrdu
              ? 'فوری اور عین درست اوقات'
              : 'Instant astronomical accuracy',
          selected: !hasLocation || isAuto,
          loading: widget.updatingLocation,
          isDark: isDark,
          accent: accent,
          palette: palette,
          onTap: widget.updatingLocation ? null : widget.onUseAutomaticLocation,
        ),
        const SizedBox(height: 10),
        _LocationOptionTile(
          key: const ValueKey('loc_manual'),
          icon: Icons.travel_explore_rounded,
          title: isUrdu ? 'شہر خود منتخب کریں' : 'Pick a City',
          subtitle: (hasLocation && !isAuto)
              ? locationLabel
              : (isUrdu
                  ? 'دنیا بھر کے 10,000+ شہر'
                  : 'Search 10,000+ cities worldwide'),
          selected: hasLocation && !isAuto,
          loading: false,
          isDark: isDark,
          accent: accent,
          palette: palette,
          onTap: widget.onChooseCountry,
        ),
      ],
    );
  }
}

class _LocationOptionTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final bool selected;
  final bool loading;
  final bool isDark;
  final Color accent;
  final SettingsPalette palette;
  final VoidCallback? onTap;

  const _LocationOptionTile({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.selected,
    required this.loading,
    required this.isDark,
    required this.accent,
    required this.palette,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final bg = selected
        ? (isDark ? const Color(0xFF13261F) : Colors.white)
        : (isDark
            ? Colors.white.withValues(alpha: 0.04)
            : Colors.white.withValues(alpha: 0.65));

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
          decoration: BoxDecoration(
            color: bg,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: selected
                  ? accent.withValues(alpha: 0.6)
                  : (isDark
                      ? Colors.white.withValues(alpha: 0.08)
                      : Colors.black.withValues(alpha: 0.07)),
              width: selected ? 1.4 : 1,
            ),
            boxShadow: selected && !isDark
                ? [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.05),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ]
                : const [],
          ),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: accent.withValues(alpha: selected ? 0.16 : 0.08),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: loading
                    ? Padding(
                        padding: const EdgeInsets.all(10),
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: accent,
                        ),
                      )
                    : Icon(icon, size: 20, color: accent),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontFamily: localizedFontFamily(context),
                        fontSize: 14.5,
                        fontWeight: FontWeight.w700,
                        color: selected ? accent : palette.title,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontFamily: localizedFontFamily(context),
                        fontSize: 12,
                        color: palette.subtitle,
                      ),
                    ),
                  ],
                ),
              ),
              if (selected)
                Icon(Icons.check_circle_rounded, size: 20, color: accent)
              else
                Icon(
                  Icons.chevron_right_rounded,
                  size: 20,
                  color: palette.subtitle,
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _HorizonArcPainter extends CustomPainter {
  final double progress;
  final Color accent;
  final bool isDark;

  const _HorizonArcPainter({
    required this.progress,
    required this.accent,
    required this.isDark,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height * 0.88);
    final radius = size.width * 0.42;
    final rect = Rect.fromCircle(center: center, radius: radius);

    // Subtle horizon baseline
    final basePaint = Paint()
      ..color = accent.withValues(alpha: isDark ? 0.18 : 0.14)
      ..strokeWidth = 1.2;
    canvas.drawLine(
      Offset(center.dx - radius - 14, center.dy),
      Offset(center.dx + radius + 14, center.dy),
      basePaint,
    );

    // Dashed/soft full arc track
    final trackPaint = Paint()
      ..color = accent.withValues(alpha: isDark ? 0.22 : 0.16)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.2
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(rect, math.pi, math.pi, false, trackPaint);

    // Active progress arc
    final activePaint = Paint()
      ..color = accent
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.2
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(rect, math.pi, math.pi * progress, false, activePaint);

    // Glowing Sun/Orb along the arc
    final angle = math.pi + (math.pi * progress);
    final orbPos = Offset(
      center.dx + radius * math.cos(angle),
      center.dy + radius * math.sin(angle),
    );
    canvas.drawCircle(
      orbPos,
      14,
      Paint()..color = accent.withValues(alpha: 0.22),
    );
    canvas.drawCircle(
      orbPos,
      6.5,
      Paint()..color = accent,
    );
  }

  @override
  bool shouldRepaint(_HorizonArcPainter oldDelegate) =>
      oldDelegate.progress != progress || oldDelegate.isDark != isDark;
}
