import 'package:flutter/material.dart';
import '../hub_art_primitives.dart';

/// Scene 3: Sacred Tree of Endless Reward (Shajarat al-Khayr)
/// Purpose: Designed exclusively for Sadaqah Jariyah & Sharing the App.
/// Concept: Direct visual translation of Surah Ibrahim (14:24):
/// "A good word is like a good tree, whose root is firmly fixed and its branches reach to the sky."
/// Featuring a sacred fruitful tree with floating, ascending golden Noor embers dispersing into heaven.
/// Completely free of mosque silhouettes or hanging lanterns.
class SadaqahTreeOfRewardScene {
  const SadaqahTreeOfRewardScene._();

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

    // 1. Gentle Earth Mound at base (anchoring the tree)
    final earthMound = Path()
      ..moveTo(w * 0.58, h)
      ..quadraticBezierTo(w * 0.82, h * 0.84, w, h * 0.88)
      ..lineTo(w, h)
      ..close();
    canvas.drawPath(earthMound, Paint()..color = softFill);

    // 2. The Sacred Tree of Goodness (Shajarat al-Khayr)
    // Rooted on the right side of the card
    final treeBase = Offset(w * 0.82, h * 0.88);
    HubArtPrimitives.drawTreeOfGoodness(
      canvas,
      treeBase,
      h * 0.62,
      primary,
      gold,
    );

    // 3. Ascending Stream of Golden Noor Embers (Charity Multiplying)
    // Emanating from tree branches and drifting upward toward the upper right & center
    final streamPoints = [
      Offset(w * 0.70, h * 0.38),
      Offset(w * 0.64, h * 0.28),
      Offset(w * 0.76, h * 0.22),
      Offset(w * 0.86, h * 0.16),
      Offset(w * 0.94, h * 0.26),
      Offset(w * 0.58, h * 0.20),
    ];

    for (int i = 0; i < streamPoints.length; i++) {
      final pt = streamPoints[i];
      final r = (i % 2 == 0) ? 2.6 : 1.8;
      HubArtPrimitives.drawSparkle(canvas, pt, r, gold);
    }

    // 4. Subtle Barakah Crescent Moon high in the sky
    HubArtPrimitives.drawCrescentWithGlow(
      canvas,
      Offset(w * 0.60, h * 0.15),
      11.0,
      gold,
      isDark: isDark,
    );

    // 5. Radiating blessing lines in the sky
    final blessingPaint = Paint()
      ..color = gold.withValues(alpha: isDark ? 0.20 : 0.12)
      ..strokeWidth = 0.8
      ..strokeCap = StrokeCap.round;

    canvas.drawLine(Offset(w * 0.82, h * 0.10), Offset(w * 0.82, h * 0.04), blessingPaint);
    canvas.drawLine(Offset(w * 0.87, h * 0.12), Offset(w * 0.92, h * 0.07), blessingPaint);
  }
}

