import 'package:flutter/material.dart';
import 'package:muslim_hub/core/components/hub_touch_feedback.dart';
import 'package:muslim_hub/core/components/motion/hub_gold_sheen.dart';
import 'package:muslim_hub/core/design_system/hub_design_tokens.dart';

/// Canonical Royal Emerald & Illuminated Warm Gold Sanctuary Card for Muslim Hub.
///
/// Reused across high-emotion editorial moments (Sadaqah Jariyah, Jumu'ah,
/// Ramadan, Eid banners, and Asma ul Husna detail hero) so the entire app
/// shares one cohesive luxury card language with zero mint-green gradients or
/// cartoon backgrounds.
class HubSanctuaryCard extends StatelessWidget {
  const HubSanctuaryCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.fromLTRB(18, 18, 18, 18),
    this.borderRadius = HubDesignTokens.cardRadiusLarge,
    this.onTap,
    this.sheenIntensity = 0.08,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final double borderRadius;
  final VoidCallback? onTap;
  final double sheenIntensity;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final gradient = isDark
        ? const [Color(0xFF092A22), Color(0xFF051A15)]
        : const [Color(0xFF035248), Color(0xFF02352F)];

    final card = HubGoldSheen(
      borderRadius: borderRadius,
      intensity: sheenIntensity,
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(borderRadius),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: gradient,
          ),
          border: Border.all(
            color: const Color(0xFFEBD190).withValues(alpha: isDark ? 0.24 : 0.28),
            width: 0.9,
          ),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF02352F).withValues(alpha: isDark ? 0.28 : 0.16),
              blurRadius: 18,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(borderRadius),
          child: CustomPaint(
            painter: _SanctuaryFiligreePainter(isDark: isDark),
            child: Padding(
              padding: padding,
              child: child,
            ),
          ),
        ),
      ),
    );

    if (onTap == null) return card;

    return HubTouchFeedback(
      onTap: onTap!,
      borderRadius: BorderRadius.circular(borderRadius),
      scaleFactor: 0.985,
      child: card,
    );
  }
}

/// Paints subtle concentric Warm Gold architectural arcs in the top-end corner
/// to give every Sanctuary Card quiet depth without visual clutter.
class _SanctuaryFiligreePainter extends CustomPainter {
  const _SanctuaryFiligreePainter({required this.isDark});

  final bool isDark;

  @override
  void paint(Canvas canvas, Size size) {
    final arcPaint = Paint()
      ..color = const Color(0xFFEBD190).withValues(alpha: isDark ? 0.08 : 0.10)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.9;

    final origin = Offset(size.width - 12, 12);
    for (final radius in const [42.0, 68.0, 96.0]) {
      canvas.drawCircle(origin, radius, arcPaint);
    }

    // Soft top-center warm ambient radial glow
    final glowPaint = Paint()
      ..shader = RadialGradient(
        center: const Alignment(0, -1.1),
        radius: 1.05,
        colors: [
          const Color(0xFFEBD190).withValues(alpha: isDark ? 0.07 : 0.09),
          Colors.transparent,
        ],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));
    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, size.height), glowPaint);
  }

  @override
  bool shouldRepaint(covariant _SanctuaryFiligreePainter oldDelegate) =>
      oldDelegate.isDark != isDark;
}

