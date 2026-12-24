import 'package:flutter/material.dart';
import 'package:muslim_hub/core/typography/app_typography.dart';
import 'package:muslim_hub/core/typography/localized_font.dart';
import 'package:muslim_hub/features/sacred_share_studio/presentation/widgets/templates/sacred_template_data.dart';

/// Template 5: **Gallery Monograph (Swiss Editorial)**
///
/// Luxury art-book editorial poster on crisp Warm Gallery Paper with an
/// oversized recessed ghost-gold calligraphy watermark in the corner, a
/// signature Antique Gold vertical spine with diamond finials, and generous
/// museum negative space.
class SwissEditorialTemplate extends StatelessWidget {
  const SwissEditorialTemplate({super.key, required this.data});

  final SacredTemplateData data;

  @override
  Widget build(BuildContext context) {
    const gold = Color(0xFF9A762A);
    const ink = Color(0xFF1C1A17);

    return DecoratedBox(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFFDFCF9), Color(0xFFF7F2E7)],
        ),
      ),
      child: Stack(
        fit: StackFit.expand,
        children: [
          // Oversized recessed ghost-gold calligraphy watermark (pure atmosphere)
          if (data.hasArabic)
            Positioned(
              right: -12,
              bottom: -18,
              child: IgnorePointer(
                child: Opacity(
                  opacity: 0.045,
                  child: Directionality(
                    textDirection: TextDirection.rtl,
                    child: Text(
                      data.arabicText.split(' ').first,
                      maxLines: 1,
                      style: const TextStyle(
                        fontFamily: arabicFontFamily,
                        fontFamilyFallback: HubTypography.arabicFontFallback,
                        fontSize: 112,
                        color: gold,
                        height: 1.1,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          // Signature Antique Gold vertical spine with diamond finials
          const Positioned(
            left: 16,
            top: 22,
            bottom: 22,
            width: 10,
            child: CustomPaint(painter: _EditorialSpinePainter()),
          ),
          // Crisp museum safe content area to the right of the spine
          Padding(
            padding: const EdgeInsets.fromLTRB(34, 24, 24, 22),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: Text(
                    data.referenceLabel.toUpperCase(),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: gold,
                      fontFamily:
                          data.urduMode ? 'IBMPlexSansArabic' : 'Urbanist',
                      fontSize: 10.5,
                      fontWeight: FontWeight.w700,
                      letterSpacing: data.urduMode ? 0 : 1.15,
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                Expanded(
                  child: SacredTemplateBody(
                    data: data,
                    arabicColor: ink,
                    translationColor: const Color(0xFF4F493F),
                    loadingColor: gold,
                    arabicAlign: TextAlign.right,
                    translationAlign:
                        data.translationIsRtl ? TextAlign.right : TextAlign.left,
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Container(
                      width: 14,
                      height: 1,
                      color: gold.withValues(alpha: 0.55),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      data.watermarkLabel,
                      style: TextStyle(
                        color: ink.withValues(alpha: 0.52),
                        fontFamily: 'Urbanist',
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1.1,
                      ),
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

class _EditorialSpinePainter extends CustomPainter {
  const _EditorialSpinePainter();

  @override
  void paint(Canvas canvas, Size size) {
    const gold = Color(0xFF9A762A);
    final cx = size.width / 2;

    canvas.drawLine(
      Offset(cx, 6),
      Offset(cx, size.height - 6),
      Paint()
        ..color = gold.withValues(alpha: 0.68)
        ..strokeWidth = 2.0
        ..strokeCap = StrokeCap.round,
    );

    final diamondPaint = Paint()..color = gold;
    for (final cy in [3.2, size.height - 3.2]) {
      final path = Path()
        ..moveTo(cx, cy - 3.2)
        ..lineTo(cx + 3.2, cy)
        ..lineTo(cx, cy + 3.2)
        ..lineTo(cx - 3.2, cy)
        ..close();
      canvas.drawPath(path, diamondPaint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
