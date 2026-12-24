import 'package:flutter/material.dart';
import 'package:muslim_hub/features/sacred_share_studio/presentation/widgets/templates/sacred_template_data.dart';

/// Template 4: **Golden Fajr (Madinah Dawn)**
///
/// Cinematic golden-hour composite blending our bundled twilight artwork
/// (`assets/images/maghrib.webp`) softly into a rich warm amber-dusk to
/// charcoal obsidian vignette, with a fine golden horizon silhouette seated
/// strictly below the safe text zone.
class MadinahDawnTemplate extends StatelessWidget {
  const MadinahDawnTemplate({super.key, required this.data});

  final SacredTemplateData data;

  @override
  Widget build(BuildContext context) {
    const amberGold = Color(0xFFF0D796);

    return DecoratedBox(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          stops: [0.0, 0.55, 1.0],
          colors: [Color(0xFF231A15), Color(0xFF312217), Color(0xFF12100E)],
        ),
      ),
      child: Stack(
        fit: StackFit.expand,
        children: [
          // Softly blended golden twilight photograph
          Positioned.fill(
            child: Opacity(
              opacity: 0.28,
              child: Image.asset(
                'assets/images/maghrib.webp',
                fit: BoxFit.cover,
                filterQuality: FilterQuality.high,
                errorBuilder: (_, _, _) => const SizedBox.shrink(),
              ),
            ),
          ),
          // Warm golden-hour atmospheric vignette
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  stops: const [0.0, 0.52, 1.0],
                  colors: [
                    const Color(0xFF1A1411).withValues(alpha: 0.68),
                    const Color(0xFF221812).withValues(alpha: 0.64),
                    const Color(0xFF0E0C0A).withValues(alpha: 0.92),
                  ],
                ),
              ),
            ),
          ),
          // Subtle golden horizon rim glow
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  center: const Alignment(0, 0.80),
                  radius: 0.72,
                  colors: [
                    const Color(0xFFE09F43).withValues(alpha: 0.20),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          ),
          // Minimalist golden-rimmed skyline strictly in bottom 44px strip
          const Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            height: 44,
            child: CustomPaint(painter: _GoldenHorizonPainter()),
          ),
          // Strict non-overlapping safe layout with clearance above skyline
          Padding(
            padding: const EdgeInsets.fromLTRB(28, 22, 28, 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: SacredReferenceBadge(
                    label: data.referenceLabel,
                    textColor: amberGold,
                    backgroundColor: amberGold.withValues(alpha: 0.14),
                    borderColor: amberGold.withValues(alpha: 0.34),
                    urduMode: data.urduMode,
                  ),
                ),
                const SizedBox(height: 10),
                Expanded(
                  child: SacredTemplateBody(
                    data: data,
                    arabicColor: const Color(0xFFFFFBF2),
                    translationColor: const Color(0xFFEAE1D2),
                    loadingColor: amberGold,
                  ),
                ),
                const SizedBox(height: 22),
                SacredFooterColophon(
                  label: data.watermarkLabel,
                  color: amberGold,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _GoldenHorizonPainter extends CustomPainter {
  const _GoldenHorizonPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final path = Path()
      ..moveTo(0, h)
      ..lineTo(0, h * 0.62)
      ..lineTo(w * 0.14, h * 0.62)
      ..lineTo(w * 0.146, h * 0.20)
      ..lineTo(w * 0.16, h * 0.08)
      ..lineTo(w * 0.174, h * 0.20)
      ..lineTo(w * 0.18, h * 0.62)
      ..lineTo(w * 0.34, h * 0.62)
      ..quadraticBezierTo(w * 0.42, h * 0.10, w * 0.50, h * 0.06)
      ..quadraticBezierTo(w * 0.58, h * 0.10, w * 0.66, h * 0.62)
      ..lineTo(w * 0.82, h * 0.62)
      ..lineTo(w * 0.826, h * 0.20)
      ..lineTo(w * 0.84, h * 0.08)
      ..lineTo(w * 0.854, h * 0.20)
      ..lineTo(w * 0.86, h * 0.62)
      ..lineTo(w, h * 0.62)
      ..lineTo(w, h)
      ..close();

    canvas.drawPath(
      path,
      Paint()..color = const Color(0xFF0C0B09).withValues(alpha: 0.84),
    );
    canvas.drawPath(
      path,
      Paint()
        ..color = const Color(0xFFE7CE8E).withValues(alpha: 0.34)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.9,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
