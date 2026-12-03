import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:muslim_hub/core/components/scrollable_column.dart';
import 'package:muslim_hub/core/theme/hub_physics.dart';
import 'package:muslim_hub/core/typography/localized_font.dart';
import 'package:muslim_hub/features/settings/presentation/widgets/settings_palette.dart';

class OnboardingFeaturesStep extends StatefulWidget {
  final SettingsPalette palette;
  final bool isDark;
  final bool isUrdu;

  const OnboardingFeaturesStep({
    super.key,
    required this.palette,
    required this.isDark,
    required this.isUrdu,
  });

  @override
  State<OnboardingFeaturesStep> createState() => _OnboardingFeaturesStepState();
}

class _OnboardingFeaturesStepState extends State<OnboardingFeaturesStep>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2800),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = widget.isDark;
    final isUrdu = widget.isUrdu;
    final palette = widget.palette;
    final accent = isDark ? const Color(0xFF34D399) : const Color(0xFF047857);
    final paperBg = isDark ? const Color(0xFF111C17) : const Color(0xFFFFFCF5);
    final goldBorder = isDark
        ? const Color(0xFFD4AF37).withValues(alpha: 0.28)
        : const Color(0xFFB48A2C).withValues(alpha: 0.30);

    return ScrollableColumn(
      key: const ValueKey('step_features'),
      padding: const EdgeInsets.fromLTRB(24, 10, 24, 16),
      physics: kHubScrollPhysics,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 8),
        // Upper Hero Stage: Floating 3D-tilted Mushaf Page + Overlapping Reciter Pill
        SizedBox(
          height: 268,
          child: Stack(
            alignment: Alignment.topCenter,
            clipBehavior: Clip.none,
            children: [
              // Soft ambient glow behind the Mushaf
              Positioned(
                top: 16,
                child: Container(
                  width: 220,
                  height: 190,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      colors: [
                        accent.withValues(alpha: isDark ? 0.22 : 0.14),
                        accent.withValues(alpha: 0.0),
                      ],
                    ),
                  ),
                ),
              ),

              // Floating Cream Mushaf Card
              Positioned(
                top: 10,
                left: 12,
                right: 12,
                child: Transform.rotate(
                  angle: -0.022,
                  child: Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: paperBg,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: goldBorder, width: 1.2),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(
                            alpha: isDark ? 0.45 : 0.10,
                          ),
                          blurRadius: 28,
                          offset: const Offset(0, 14),
                        ),
                      ],
                    ),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 14,
                      ),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: goldBorder.withValues(alpha: 0.55),
                          width: 0.9,
                        ),
                      ),
                      child: Column(
                        children: [
                          Text(
                            'سُورَةُ الْفَاتِحَةِ',
                            textDirection: TextDirection.rtl,
                            style: TextStyle(
                              fontFamily: 'Kitab',
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: accent,
                            ),
                          ),
                          const SizedBox(height: 10),
                          AnimatedBuilder(
                            animation: _controller,
                            builder: (_, _) {
                              final glow = 0.08 +
                                  (math.sin(_controller.value * 2 * math.pi) +
                                          1) *
                                      0.05;
                              return Container(
                                width: double.infinity,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 8,
                                ),
                                decoration: BoxDecoration(
                                  color: accent.withValues(alpha: glow),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Text(
                                  'بِسْمِ اللَّهِ الرَّحْمَٰنِ الرَّحِيمِ',
                                  textAlign: TextAlign.center,
                                  textDirection: TextDirection.rtl,
                                  style: TextStyle(
                                    fontFamily: 'Kitab',
                                    fontSize: 20,
                                    fontWeight: FontWeight.w700,
                                    color: palette.title,
                                  ),
                                ),
                              );
                            },
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'الْحَمْدُ لِلَّهِ رَبِّ الْعَالَمِينَ ۝ الرَّحْمَٰنِ الرَّحِيمِ',
                            textAlign: TextAlign.center,
                            textDirection: TextDirection.rtl,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontFamily: 'Kitab',
                              fontSize: 16,
                              height: 1.65,
                              color: palette.subtitle,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),

              // Overlapping Floating Reciter Audio Pill
              Positioned(
                bottom: 8,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 10,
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
                          alpha: isDark ? 0.45 : 0.10,
                        ),
                        blurRadius: 18,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 26,
                        height: 26,
                        decoration: BoxDecoration(
                          color: accent.withValues(alpha: 0.16),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.graphic_eq_rounded,
                          size: 15,
                          color: accent,
                        ),
                      ),
                      const SizedBox(width: 9),
                      Text(
                        isUrdu ? 'مشاري العفاسي' : 'Mishary Al-Afasy',
                        style: TextStyle(
                          fontFamily: localizedFontFamily(context),
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700,
                          color: palette.title,
                        ),
                      ),
                      const SizedBox(width: 10),
                      AnimatedBuilder(
                        animation: _controller,
                        builder: (_, _) => _MiniWaveform(
                          progress: _controller.value,
                          color: accent,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),

        // Editorial Lower Copy (1 headline + 1 calm line)
        Text(
          isUrdu
              ? 'اصل مصحف کی طرح پڑھیں اور سنیں'
              : 'Read & listen like a real Mushaf',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: palette.title,
            fontFamily: localizedFontFamily(context),
            fontSize: 25,
            fontWeight: FontWeight.w800,
            height: isUrdu ? 1.45 : 1.15,
            letterSpacing: isUrdu ? 0 : -0.45,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          isUrdu
              ? '15 سطری حفاظی قرآن، عالمی قراء کی تلاوت اور 3D صفحہ پلٹنے کا احساس۔'
              : '15-line Hafizi pages, world-renowned reciters, and tactile 3D page turns.',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: palette.subtitle,
            fontFamily: localizedFontFamily(context),
            fontSize: 14.5,
            height: isUrdu ? 1.6 : 1.45,
          ),
        ),
      ],
    );
  }
}

class _MiniWaveform extends StatelessWidget {
  final double progress;
  final Color color;

  const _MiniWaveform({required this.progress, required this.color});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: List.generate(4, (i) {
        final wave = math.sin((progress * 2 * math.pi) + (i * 0.95));
        final h = 5.0 + ((wave + 1) * 0.5) * 9.0;
        return Container(
          width: 2.5,
          height: h,
          margin: const EdgeInsets.only(left: 2.5),
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(2),
          ),
        );
      }),
    );
  }
}
