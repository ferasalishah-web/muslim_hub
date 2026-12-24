import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:muslim_hub/features/sacred_share_studio/presentation/widgets/templates/sacred_template_data.dart';

/// Template 2: **Ottoman Tezhip Manuscript**
///
/// Museum-grade handmade rag-paper folio with soft aged-parchment edge depth,
/// delicate Tezhip scalloped corner flourishes, a subtle illuminated lotus
/// watermark, and crisp Warm Obsidian Ink calligraphy.
class IlluminatedParchmentTemplate extends StatelessWidget {
  const IlluminatedParchmentTemplate({super.key, required this.data});

  final SacredTemplateData data;

  @override
  Widget build(BuildContext context) {
    const gold = Color(0xFF9A762A);

    return DecoratedBox(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFFCF8EF), Color(0xFFF5ECD9), Color(0xFFEBE0C8)],
        ),
      ),
      child: Stack(
        fit: StackFit.expand,
        children: [
          // Soft warm museum paper edge vignette
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  center: Alignment.center,
                  radius: 0.85,
                  colors: [
                    Colors.white.withValues(alpha: 0.35),
                    const Color(0xFFB59657).withValues(alpha: 0.12),
                  ],
                ),
              ),
            ),
          ),
          // Tezhip scalloped corner flourishes + nested folio hairline frame
          const Positioned.fill(
            child: CustomPaint(painter: _TezhipManuscriptPainter()),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(32, 26, 32, 22),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: SacredReferenceBadge(
                    label: data.referenceLabel,
                    textColor: const Color(0xFF6E5118),
                    backgroundColor: gold.withValues(alpha: 0.11),
                    borderColor: gold.withValues(alpha: 0.34),
                    urduMode: data.urduMode,
                  ),
                ),
                const SizedBox(height: 10),
                Expanded(
                  child: SacredTemplateBody(
                    data: data,
                    arabicColor: const Color(0xFF1C1A17),
                    translationColor: const Color(0xFF4A443A),
                    loadingColor: gold,
                  ),
                ),
                const SizedBox(height: 10),
                SacredFooterColophon(
                  label: data.watermarkLabel,
                  color: const Color(0xFF7D5D1E),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _TezhipManuscriptPainter extends CustomPainter {
  const _TezhipManuscriptPainter();

  @override
  void paint(Canvas canvas, Size size) {
    const gold = Color(0xFF9A762A);
    const bronze = Color(0xFF7C5D20);

    // Subtle recessed 8-petal Tezhip rosette watermark at center
    final center = Offset(size.width / 2, size.height / 2);
    final r = math.min(size.width, size.height) * 0.30;
    final watermarkPaint = Paint()
      ..color = gold.withValues(alpha: 0.065)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.9;
    canvas.drawCircle(center, r, watermarkPaint);
    for (var i = 0; i < 8; i++) {
      final angle = (i * math.pi) / 4;
      final petalCenter = Offset(
        center.dx + math.cos(angle) * (r * 0.45),
        center.dy + math.sin(angle) * (r * 0.45),
      );
      canvas.drawCircle(petalCenter, r * 0.45, watermarkPaint);
    }

    // Outer & inner folio frames
    final outer = Rect.fromLTWH(10, 10, size.width - 20, size.height - 20);
    final inner = Rect.fromLTWH(16, 16, size.width - 32, size.height - 32);

    canvas.drawRRect(
      RRect.fromRectAndRadius(outer, const Radius.circular(12)),
      Paint()
        ..color = gold.withValues(alpha: 0.42)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(inner, const Radius.circular(8)),
      Paint()
        ..color = bronze.withValues(alpha: 0.22)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.75,
    );

    // Tezhip quarter-arc corner flourishes strictly in the 4 corners
    final flourishPaint = Paint()
      ..color = gold.withValues(alpha: 0.36)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0;

    canvas.drawArc(
      Rect.fromCircle(center: Offset(inner.left, inner.top), radius: 14),
      0,
      math.pi / 2,
      false,
      flourishPaint,
    );
    canvas.drawArc(
      Rect.fromCircle(center: Offset(inner.right, inner.top), radius: 14),
      math.pi / 2,
      math.pi / 2,
      false,
      flourishPaint,
    );
    canvas.drawArc(
      Rect.fromCircle(center: Offset(inner.left, inner.bottom), radius: 14),
      -math.pi / 2,
      math.pi / 2,
      false,
      flourishPaint,
    );
    canvas.drawArc(
      Rect.fromCircle(center: Offset(inner.right, inner.bottom), radius: 14),
      math.pi,
      math.pi / 2,
      false,
      flourishPaint,
    );

    // Corner gold diamonds
    final diamondFill = Paint()..color = gold.withValues(alpha: 0.55);
    for (final pt in [
      Offset(inner.left, inner.top),
      Offset(inner.right, inner.top),
      Offset(inner.left, inner.bottom),
      Offset(inner.right, inner.bottom),
    ]) {
      final d = Path()
        ..moveTo(pt.dx, pt.dy - 3.4)
        ..lineTo(pt.dx + 3.4, pt.dy)
        ..lineTo(pt.dx, pt.dy + 3.4)
        ..lineTo(pt.dx - 3.4, pt.dy)
        ..close();
      canvas.drawPath(d, diamondFill);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
