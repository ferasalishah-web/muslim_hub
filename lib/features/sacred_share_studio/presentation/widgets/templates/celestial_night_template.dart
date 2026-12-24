import 'package:flutter/material.dart';
import 'package:muslim_hub/features/sacred_share_studio/presentation/widgets/templates/sacred_template_data.dart';

/// Template 3: **Starlit Sanctuary (Celestial Nocturne)**
///
/// Photoshop-style atmospheric composite blending our bundled starlit night
/// photograph (`assets/images/isha.webp`) softly beneath a sculpted midnight
/// obsidian vignette, topped with a translucent sanctuary panel and luminous
/// ivory calligraphy.
class CelestialNightTemplate extends StatelessWidget {
  const CelestialNightTemplate({super.key, required this.data});

  final SacredTemplateData data;

  @override
  Widget build(BuildContext context) {
    const champagne = Color(0xFFE7CE8E);

    return DecoratedBox(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF101726), Color(0xFF0A0E17), Color(0xFF06080E)],
        ),
      ),
      child: Stack(
        fit: StackFit.expand,
        children: [
          // Softly blended atmospheric night photograph
          Positioned.fill(
            child: Opacity(
              opacity: 0.24,
              child: Image.asset(
                'assets/images/isha.webp',
                fit: BoxFit.cover,
                filterQuality: FilterQuality.high,
                errorBuilder: (_, _, _) => const SizedBox.shrink(),
              ),
            ),
          ),
          // Sculpted midnight vignette for crisp legibility
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  stops: const [0.0, 0.45, 1.0],
                  colors: [
                    const Color(0xFF0B101C).withValues(alpha: 0.62),
                    const Color(0xFF0A0D14).withValues(alpha: 0.72),
                    const Color(0xFF06080D).withValues(alpha: 0.90),
                  ],
                ),
              ),
            ),
          ),
          // Subtle starlight accents confined strictly to outer margin
          const Positioned.fill(
            child: CustomPaint(painter: _StarlightBorderPainter()),
          ),
          // Strict non-overlapping layout
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.nights_stay_outlined,
                      size: 13,
                      color: champagne.withValues(alpha: 0.88),
                    ),
                    const SizedBox(width: 6),
                    Flexible(
                      child: Text(
                        data.referenceLabel,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: champagne.withValues(alpha: 0.94),
                          fontFamily:
                              data.urduMode ? 'IBMPlexSansArabic' : 'Urbanist',
                          fontSize: 10.5,
                          fontWeight: FontWeight.w700,
                          letterSpacing: data.urduMode ? 0 : 0.45,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                // Translucent Sanctuary Panel
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 16,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFF0E131F).withValues(alpha: 0.62),
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(
                        color: champagne.withValues(alpha: 0.28),
                        width: 0.95,
                      ),
                    ),
                    child: SacredTemplateBody(
                      data: data,
                      arabicColor: const Color(0xFFFAFBFD),
                      translationColor: const Color(0xFFD5DCE8),
                      loadingColor: champagne,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                SacredFooterColophon(
                  label: data.watermarkLabel,
                  color: champagne,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _StarlightBorderPainter extends CustomPainter {
  const _StarlightBorderPainter();

  static const _stars = [
    Offset(0.08, 0.07),
    Offset(0.19, 0.045),
    Offset(0.81, 0.055),
    Offset(0.91, 0.095),
    Offset(0.11, 0.94),
    Offset(0.89, 0.93),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFFE7CE8E).withValues(alpha: 0.45);
    for (var i = 0; i < _stars.length; i++) {
      final pt = Offset(_stars[i].dx * size.width, _stars[i].dy * size.height);
      canvas.drawCircle(pt, i.isEven ? 1.5 : 1.0, paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
