import 'package:flutter/material.dart';
import '../hub_art_primitives.dart';

/// Scene 7: Twilight Minaret, Concentric Adhan Soundwaves & Cascading Tasbih
/// Purpose: Designed exclusively for Onboarding Step 3 (Notifications, Adhan & Dhikr).
/// Concept: The acoustic beauty of the Adhan resonating into the quiet night,
/// combined with the tactile devotion of prayer beads (Tasbih) for remembrance.
class OnboardingAdhanTasbihScene {
  const OnboardingAdhanTasbihScene._();

  static void paint(
    Canvas canvas,
    Size size, {
    required bool isDark,
    required Color primary,
    required Color secondary,
    required Color gold,
    required Color softFill,
  }) {
    final w = size.width;
    final h = size.height;

    // 1. Minaret Balcony (Muezzin Sherefe) on right
    final minaretX = w * 0.90;
    HubArtPrimitives.drawMinaret(
      canvas,
      minaretX,
      h * 0.94,
      h * 0.22,
      9.0,
      primary,
      gold,
    );

    // 2. Concentric Acoustic Adhan Soundwaves (Sound of the Mu'adhin radiating outward)
    final soundOrigin = Offset(minaretX, h * 0.36);
    HubArtPrimitives.drawAdhanWaves(canvas, soundOrigin, gold);

    // 3. Tactile 33-Bead Tasbih Garland cascading across the lower right quadrant
    final tasbihStart = Offset(w * 0.65, h * 0.68);
    HubArtPrimitives.drawTasbih(canvas, tasbihStart, secondary, gold);

    // 4. Luminous Evening Crescent Moon
    HubArtPrimitives.drawCrescentWithGlow(
      canvas,
      Offset(w * 0.62, h * 0.22),
      12.0,
      gold,
      isDark: isDark,
    );

    // 5. Celestial Sparkles
    HubArtPrimitives.drawSparkle(canvas, Offset(w * 0.50, h * 0.16), 2.8, gold);
    HubArtPrimitives.drawSparkle(canvas, Offset(w * 0.76, h * 0.14), 2.2, gold);
    HubArtPrimitives.drawSparkle(canvas, Offset(w * 0.56, h * 0.44), 1.8, gold);
  }
}

