import 'package:flutter/material.dart';
import 'package:flutter_islamic_icons/flutter_islamic_icons.dart';
import 'package:muslim_hub/core/components/hub_touch_feedback.dart';
import 'package:muslim_hub/core/design_system/hub_design_tokens.dart';
import 'package:muslim_hub/core/theme/app_colors.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';

/// Curated warm solid editorial tones (zero loud gradients, zero stark white).
enum HubEditorialTone {
  /// Warm Ivory Parchment (`#F4EFE6` light / `#15201D` dark)
  parchment,

  /// Soft Sage Mist (`#EDF3F0` light / `#131F1C` dark)
  sageMist,
}

/// Minimalist isolated spot-art emblems that sit in their own dedicated
/// right-hand zone and NEVER touch or overlap card typography.
enum HubEditorialArt {
  lantern,
  mushaf,
  crescent,
  gift,
}

/// Canonical Product-Designer Asymmetric Editorial Card for Muslim Hub.
///
/// Enforces a calm, tactile warm-solid surface with a crisp 1px border, zero
/// heavy gradients, zero shimmer, and a strict 2-Zone split:
/// - **Left Zone (`Expanded`):** Clean left-aligned typography & CTA.
/// - **Right Zone (Isolated `76×76` medallion):** Bespoke minimalist emblem
///   that is mathematically isolated from all text.
class HubEditorialCard extends StatelessWidget {
  const HubEditorialCard({
    super.key,
    required this.child,
    this.art,
    this.trailing,
    this.tone = HubEditorialTone.parchment,
    this.padding = const EdgeInsets.fromLTRB(18, 18, 16, 18),
    this.borderRadius = 20,
    this.onTap,
  });

  final Widget child;
  final HubEditorialArt? art;
  final Widget? trailing;
  final HubEditorialTone tone;
  final EdgeInsetsGeometry padding;
  final double borderRadius;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bg = tone == HubEditorialTone.parchment
        ? HubDesignTokens.parchmentSurface(isDark)
        : HubDesignTokens.sageMistSurface(isDark);
    final border = tone == HubEditorialTone.parchment
        ? HubDesignTokens.parchmentBorder(isDark)
        : HubDesignTokens.sageMistBorder(isDark);
    final recess = tone == HubEditorialTone.parchment
        ? HubDesignTokens.parchmentRecess(isDark)
        : HubDesignTokens.sageMistRecess(isDark);

    final rightVisual = trailing ??
        (art != null
            ? _EditorialSpotEmblem(
                art: art!,
                isDark: isDark,
                recessColor: recess,
                borderColor: border,
              )
            : null);

    final card = Container(
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(borderRadius),
        border: Border.all(color: border, width: 1),
      ),
      padding: padding,
      child: rightVisual == null
          ? child
          : Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(child: child),
                const SizedBox(width: 14),
                rightVisual,
              ],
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

class _EditorialSpotEmblem extends StatelessWidget {
  const _EditorialSpotEmblem({
    required this.art,
    required this.isDark,
    required this.recessColor,
    required this.borderColor,
  });

  final HubEditorialArt art;
  final bool isDark;
  final Color recessColor;
  final Color borderColor;

  @override
  Widget build(BuildContext context) {
    final goldTint = HubDesignTokens.iconForeground(isDark);
    final inkTint = HubColors.textPrimary(isDark);

    final (IconData icon, Color tint) = switch (art) {
      HubEditorialArt.lantern => (FlutterIslamicIcons.lantern, goldTint),
      HubEditorialArt.mushaf => (FlutterIslamicIcons.quran, inkTint),
      HubEditorialArt.crescent => (PhosphorIcons.moonStars, goldTint),
      HubEditorialArt.gift => (PhosphorIcons.heart, inkTint),
    };

    return Container(
      width: 68,
      height: 68,
      decoration: BoxDecoration(
        color: recessColor,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: borderColor.withValues(alpha: 0.85),
          width: 0.9,
        ),
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Subtle inner hairline frame for editorial craft
          Container(
            width: 54,
            height: 54,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(13),
              border: Border.all(
                color: tint.withValues(alpha: isDark ? 0.16 : 0.14),
                width: 0.8,
              ),
            ),
          ),
          Icon(icon, size: 28, color: tint),
        ],
      ),
    );
  }
}

