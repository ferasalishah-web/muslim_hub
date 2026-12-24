import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:muslim_hub/features/sacred_share_studio/presentation/widgets/templates/sacred_template_data.dart';

/// Template 1: **Royal Kiswah Foil (Obsidian Gold)**
///
/// Canva/Photoshop-grade luxury poster inspired by Kiswah gold-thread
/// embroidery on matte black velvet silk:
/// - Sculpted overhead warm rim lighting + center lantern aura
/// - Embossed 12-petal Islamic Shamsa mandala subtly recessed in the background
/// - Real metallic gold-foil gradient double border with stepped Kiswah corners
/// - Strict non-overlapping Header / Sacred Body / Footer safe zones
class ObsidianGoldTemplate extends StatelessWidget {
  const ObsidianGoldTemplate({super.key, required this.data});

  final SacredTemplateData data;

  @override
  Widget build(BuildContext context) {
    const gold = Color(0xFFEBD292);

    return DecoratedBox(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          stops: [0.0, 0.45, 1.0],
          colors: [Color(0xFF1F1B15), Color(0xFF110F0C), Color(0xFF080706)],
        ),
      ),
      child: Stack(
        fit: StackFit.expand,
        children: [
          // Sculpted overhead studio rim light
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  center: const Alignment(0, -0.75),
                  radius: 0.95,
                  colors: [
                    const Color(0xFFE7CE8E).withValues(alpha: 0.14),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          ),
          // Soft warm lantern aura behind the calligraphy
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  center: const Alignment(0, 0.0),
                  radius: 0.62,
                  colors: [
                    const Color(0xFFC59B38).withValues(alpha: 0.11),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          ),
          // Embossed 12-petal Shamsa geometric rosette + metallic gold-foil frame
          const Positioned.fill(
            child: CustomPaint(painter: _KiswahFoilPainter()),
          ),
          // Strict non-overlapping safe layout inside the inner Kiswah border
          Padding(
            padding: const EdgeInsets.fromLTRB(30, 26, 30, 22),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: SacredReferenceBadge(
                    label: data.referenceLabel,
                    textColor: const Color(0xFFF6E2A9),
                    backgroundColor: const Color(0xFFC59B38).withValues(
                      alpha: 0.14,
                    ),
                    borderColor: gold.withValues(alpha: 0.36),
                    urduMode: data.urduMode,
                  ),
                ),
                const SizedBox(height: 10),
                Expanded(
                  child: SacredTemplateBody(
                    data: data,
                    arabicColor: const Color(0xFFFFFBF2),
                    translationColor: const Color(0xFFDCD4C5),
                    loadingColor: gold,
                  ),
                ),
                const SizedBox(height: 10),
                SacredFooterColophon(
                  label: data.watermarkLabel,
                  color: gold,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _KiswahFoilPainter extends CustomPainter {
  const _KiswahFoilPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final fullRect = Offset.zero & size;
    final foilShader = const LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [
        Color(0xFFF9E7B2),
        Color(0xFFC99E3D),
        Color(0xFF9A762A),
        Color(0xFFEED596),
      ],
    ).createShader(fullRect);

    // 1. Subtle embossed 12-petal Shamsa medallion centered in the background
    final center = Offset(size.width / 2, size.height / 2);
    final shamsaRadius = math.min(size.width, size.height) * 0.34;
    final shamsaPaint = Paint()
      ..color = const Color(0xFFE7CE8E).withValues(alpha: 0.055)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.85;

    canvas.drawCircle(center, shamsaRadius, shamsaPaint);
    canvas.drawCircle(center, shamsaRadius * 0.78, shamsaPaint);

    const petals = 12;
    final starPath = Path();
    for (var i = 0; i < petals * 2; i++) {
      final angle = (i * math.pi) / petals;
      final r = i.isEven ? shamsaRadius : shamsaRadius * 0.84;
      final pt = Offset(
        center.dx + math.cos(angle) * r,
        center.dy + math.sin(angle) * r,
      );
      if (i == 0) {
        starPath.moveTo(pt.dx, pt.dy);
      } else {
        starPath.lineTo(pt.dx, pt.dy);
      }
    }
    starPath.close();
    canvas.drawPath(starPath, shamsaPaint);

    // 2. Metallic gold-foil outer hairline frame
    final outer = RRect.fromRectAndRadius(
      Rect.fromLTWH(11, 11, size.width - 22, size.height - 22),
      const Radius.circular(14),
    );
    canvas.drawRRect(
      outer,
      Paint()
        ..shader = foilShader
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.25,
    );

    // 3. Delicate inner hairline border
    final inner = RRect.fromRectAndRadius(
      Rect.fromLTWH(16.5, 16.5, size.width - 33, size.height - 33),
      const Radius.circular(10),
    );
    canvas.drawRRect(
      inner,
      Paint()
        ..color = const Color(0xFFE7CE8E).withValues(alpha: 0.22)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.7,
    );

    // 4. Stepped Kiswah corner brackets + 8-point foil stars
    final bracketPaint = Paint()
      ..shader = foilShader
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6
      ..strokeCap = StrokeCap.round;

    const len = 14.0;
    const inset = 11.0;
    // Top-left
    canvas.drawLine(const Offset(inset, inset + len), const Offset(inset, inset + 4), bracketPaint);
    canvas.drawLine(const Offset(inset + 4, inset), const Offset(inset + len, inset), bracketPaint);
    // Top-right
    canvas.drawLine(Offset(size.width - inset, inset + len), Offset(size.width - inset, inset + 4), bracketPaint);
    canvas.drawLine(Offset(size.width - inset - 4, inset), Offset(size.width - inset - len, inset), bracketPaint);
    // Bottom-left
    canvas.drawLine(Offset(inset, size.height - inset - len), Offset(inset, size.height - inset - 4), bracketPaint);
    canvas.drawLine(Offset(inset + 4, size.height - inset), Offset(inset + len, size.height - inset), bracketPaint);
    // Bottom-right
    canvas.drawLine(Offset(size.width - inset, size.height - inset - len), Offset(size.width - inset, size.height - inset - 4), bracketPaint);
    canvas.drawLine(Offset(size.width - inset - 4, size.height - inset), Offset(size.width - inset - len, size.height - inset), bracketPaint);

    final starFill = Paint()
      ..shader = foilShader
      ..style = PaintingStyle.fill;
    for (final c in [
      const Offset(16.5, 16.5),
      Offset(size.width - 16.5, 16.5),
      Offset(16.5, size.height - 16.5),
      Offset(size.width - 16.5, size.height - 16.5),
    ]) {
      _drawStar(canvas, c, 3.6, starFill);
    }
  }

  void _drawStar(Canvas canvas, Offset center, double r, Paint paint) {
    final path = Path();
    for (var i = 0; i < 8; i++) {
      final angle = (i * math.pi) / 4;
      final radius = i.isEven ? r : r * 0.42;
      final pt = Offset(
        center.dx + math.cos(angle) * radius,
        center.dy + math.sin(angle) * radius,
      );
      if (i == 0) {
        path.moveTo(pt.dx, pt.dy);
      } else {
        path.lineTo(pt.dx, pt.dy);
      }
    }
    path.close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
