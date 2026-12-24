import 'package:flutter/material.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';

/// The celestial and time-of-day category for prayer thumbnails.
enum PrayerThumbnailType {
  fajr,
  sunrise,
  dhuhr,
  asr,
  maghrib,
  isha,
  tahajjud,
  noon,
  sunset,
}

/// A humanized, quiet-luxury celestial artwork thumbnail for prayer cards.
/// Integrates authentic curated photography with celestial atmospheric grading,
/// subtle rim illumination, and a frosted-glass micro-lens housing refined
/// Phosphor iconography. Completely replaces primitive geometric clip-art with
/// a world-class branded aesthetic.
class PrayerThumbnailArtwork extends StatelessWidget {
  final PrayerThumbnailType type;
  final double size;
  final double borderRadius;

  const PrayerThumbnailArtwork({
    super.key,
    required this.type,
    this.size = 48.0,
    this.borderRadius = 14.0,
  });

  /// Factory constructor to derive the thumbnail directly from any prayer or window name
  /// supporting English, Arabic, and Urdu strings.
  factory PrayerThumbnailArtwork.fromPrayerName(
    String name, {
    double size = 48.0,
    double borderRadius = 14.0,
  }) {
    final lower = name.trim().toLowerCase();
    final PrayerThumbnailType type;

    if (lower.contains('fajr') || lower.contains('فجر')) {
      type = PrayerThumbnailType.fajr;
    } else if (lower.contains('sunrise') ||
        lower.contains('shuruq') ||
        lower.contains('ishraq') ||
        lower.contains('طلوع') ||
        lower.contains('اشراق')) {
      type = PrayerThumbnailType.sunrise;
    } else if (lower.contains('noon') ||
        lower.contains('zawal') ||
        lower.contains('زوال')) {
      type = PrayerThumbnailType.noon;
    } else if (lower.contains('sunset') || lower.contains('غروب')) {
      type = PrayerThumbnailType.sunset;
    } else if (lower.contains('dhuhr') ||
        lower.contains('zuhr') ||
        lower.contains('jumu') ||
        lower.contains('ظہر') ||
        lower.contains('ظهر')) {
      type = PrayerThumbnailType.dhuhr;
    } else if (lower.contains('asr') || lower.contains('عصر')) {
      type = PrayerThumbnailType.asr;
    } else if (lower.contains('maghrib') || lower.contains('مغرب')) {
      type = PrayerThumbnailType.maghrib;
    } else if (lower.contains('tahajjud') ||
        lower.contains('qiyam') ||
        lower.contains('تہجد') ||
        lower.contains('قیام')) {
      type = PrayerThumbnailType.tahajjud;
    } else {
      type = PrayerThumbnailType.isha;
    }

    return PrayerThumbnailArtwork(
      type: type,
      size: size,
      borderRadius: borderRadius,
    );
  }

  static String _getAssetPath(PrayerThumbnailType type) {
    return switch (type) {
      PrayerThumbnailType.fajr => 'assets/images/fajr.webp',
      PrayerThumbnailType.sunrise => 'assets/images/fajr.webp',
      PrayerThumbnailType.noon => 'assets/images/dhuhr.webp',
      PrayerThumbnailType.dhuhr => 'assets/images/dhuhr.webp',
      PrayerThumbnailType.asr => 'assets/images/asr.webp',
      PrayerThumbnailType.sunset => 'assets/images/maghrib.webp',
      PrayerThumbnailType.maghrib => 'assets/images/maghrib.webp',
      PrayerThumbnailType.isha => 'assets/images/isha.webp',
      PrayerThumbnailType.tahajjud => 'assets/images/isha.webp',
    };
  }

  static Alignment _getAssetAlignment(PrayerThumbnailType type) {
    return switch (type) {
      PrayerThumbnailType.fajr => Alignment.center,
      PrayerThumbnailType.sunrise => Alignment.bottomCenter,
      PrayerThumbnailType.noon => Alignment.topCenter,
      PrayerThumbnailType.dhuhr => Alignment.center,
      PrayerThumbnailType.asr => Alignment.center,
      PrayerThumbnailType.sunset => Alignment.bottomCenter,
      PrayerThumbnailType.maghrib => Alignment.center,
      PrayerThumbnailType.isha => Alignment.topCenter,
      PrayerThumbnailType.tahajjud => Alignment.center,
    };
  }

  static IconData _getIconData(PrayerThumbnailType type) {
    return switch (type) {
      PrayerThumbnailType.fajr => PhosphorIcons.moonStarsFill,
      PrayerThumbnailType.sunrise => PhosphorIcons.sunHorizonFill,
      PrayerThumbnailType.noon => PhosphorIcons.sunDimFill,
      PrayerThumbnailType.dhuhr => PhosphorIcons.sunFill,
      PrayerThumbnailType.asr => PhosphorIcons.cloudSunFill,
      PrayerThumbnailType.sunset => PhosphorIcons.sunHorizonFill,
      PrayerThumbnailType.maghrib => PhosphorIcons.sunHorizonFill,
      PrayerThumbnailType.isha => PhosphorIcons.moonFill,
      PrayerThumbnailType.tahajjud => PhosphorIcons.moonStarsFill,
    };
  }

  static Color _getAccentTint(PrayerThumbnailType type) {
    return switch (type) {
      PrayerThumbnailType.fajr => const Color(0xFF059669),
      PrayerThumbnailType.sunrise => const Color(0xFFD97706),
      PrayerThumbnailType.noon => const Color(0xFF0284C7),
      PrayerThumbnailType.dhuhr => const Color(0xFF0284C7),
      PrayerThumbnailType.asr => const Color(0xFFD97706),
      PrayerThumbnailType.sunset => const Color(0xFFEA580C),
      PrayerThumbnailType.maghrib => const Color(0xFFE11D48),
      PrayerThumbnailType.isha => const Color(0xFF6366F1),
      PrayerThumbnailType.tahajjud => const Color(0xFF8B5CF6),
    };
  }

  static Color _getPrimaryColor(PrayerThumbnailType type) {
    return switch (type) {
      PrayerThumbnailType.fajr => const Color(0xFF047857),
      PrayerThumbnailType.sunrise => const Color(0xFFB45309),
      PrayerThumbnailType.noon => const Color(0xFF0369A1),
      PrayerThumbnailType.dhuhr => const Color(0xFF0284C7),
      PrayerThumbnailType.asr => const Color(0xFFB45309),
      PrayerThumbnailType.sunset => const Color(0xFFC2410C),
      PrayerThumbnailType.maghrib => const Color(0xFFBE123C),
      PrayerThumbnailType.isha => const Color(0xFF4338CA),
      PrayerThumbnailType.tahajjud => const Color(0xFF6D28D9),
    };
  }

  static Color _getRimColor(PrayerThumbnailType type, bool isDark) {
    if (isDark) {
      return switch (type) {
        PrayerThumbnailType.fajr => const Color(0x6634D399),
        PrayerThumbnailType.sunrise => const Color(0x66FBBF24),
        PrayerThumbnailType.noon => const Color(0x6638BDF8),
        PrayerThumbnailType.dhuhr => const Color(0x6638BDF8),
        PrayerThumbnailType.asr => const Color(0x66F59E0B),
        PrayerThumbnailType.sunset => const Color(0x66FB923C),
        PrayerThumbnailType.maghrib => const Color(0x66FB7185),
        PrayerThumbnailType.isha => const Color(0x66818CF8),
        PrayerThumbnailType.tahajjud => const Color(0x66A78BFA),
      };
    } else {
      return switch (type) {
        PrayerThumbnailType.fajr => const Color(0x4410B981),
        PrayerThumbnailType.sunrise => const Color(0x44F59E0B),
        PrayerThumbnailType.noon => const Color(0x440EA5E9),
        PrayerThumbnailType.dhuhr => const Color(0x440284C7),
        PrayerThumbnailType.asr => const Color(0x44D97706),
        PrayerThumbnailType.sunset => const Color(0x44EA580C),
        PrayerThumbnailType.maghrib => const Color(0x44E11D48),
        PrayerThumbnailType.isha => const Color(0x446366F1),
        PrayerThumbnailType.tahajjud => const Color(0x448B5CF6),
      };
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final rimColor = _getRimColor(type, isDark);
    final accentTint = _getAccentTint(type);
    final primaryColor = _getPrimaryColor(type);
    final assetPath = _getAssetPath(type);
    final alignment = _getAssetAlignment(type);
    final iconData = _getIconData(type);

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(borderRadius),
        border: Border.all(
          color: rimColor,
          width: 0.9,
        ),
        boxShadow: [
          BoxShadow(
            color: (isDark ? Colors.black : rimColor).withValues(
              alpha: isDark ? 0.35 : 0.12,
            ),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        fit: StackFit.expand,
        children: [
          // 1. Resilient multi-stop atmospheric gradient backdrop
          RepaintBoundary(
            child: CustomPaint(
              size: Size(size, size),
              painter: _AtmosphericBackdropPainter(
                type: type,
                isDark: isDark,
              ),
            ),
          ),

          // 2. High-resolution photographic atmospheric wallpaper
          Image.asset(
            assetPath,
            width: size,
            height: size,
            fit: BoxFit.cover,
            alignment: alignment,
            filterQuality: FilterQuality.medium,
            errorBuilder: (context, error, stackTrace) =>
                const SizedBox.shrink(),
          ),

          // 3. Cinematic mood grading & celestial vignette
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.black.withValues(alpha: isDark ? 0.12 : 0.04),
                  accentTint.withValues(alpha: isDark ? 0.26 : 0.14),
                  Colors.black.withValues(alpha: isDark ? 0.55 : 0.32),
                ],
                stops: const [0.0, 0.52, 1.0],
              ),
            ),
          ),

          // 4. Frosted-glass micro-lens housing the crisp Phosphor celestial icon
          Center(
            child: Container(
              width: size * 0.52,
              height: size * 0.52,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isDark
                    ? Colors.black.withValues(alpha: 0.38)
                    : Colors.white.withValues(alpha: 0.88),
                border: Border.all(
                  color: isDark
                      ? Colors.white.withValues(alpha: 0.28)
                      : Colors.white.withValues(alpha: 0.70),
                  width: 0.8,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: isDark ? 0.30 : 0.14),
                    blurRadius: 5,
                    offset: const Offset(0, 1.5),
                  ),
                ],
              ),
              child: Center(
                child: PhosphorIcon(
                  iconData,
                  size: size * 0.28,
                  color: isDark ? Colors.white : primaryColor,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// A multi-stop celestial atmospheric painter creating soft lighting blooms,
/// cosmic depth, and subtle particle glows.
class _AtmosphericBackdropPainter extends CustomPainter {
  final PrayerThumbnailType type;
  final bool isDark;

  const _AtmosphericBackdropPainter({
    required this.type,
    required this.isDark,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final center = Offset(size.width / 2, size.height / 2);

    final List<Color> colors;
    if (isDark) {
      colors = switch (type) {
        PrayerThumbnailType.fajr => const [
            Color(0xFF042017),
            Color(0xFF0B3B2B),
            Color(0xFF135D43),
            Color(0xFF34D399),
          ],
        PrayerThumbnailType.sunrise => const [
            Color(0xFF2E1906),
            Color(0xFF78350F),
            Color(0xFFB45309),
            Color(0xFFFBBF24),
          ],
        PrayerThumbnailType.noon => const [
            Color(0xFF042842),
            Color(0xFF0284C7),
            Color(0xFF38BDF8),
            Color(0xFFBAE6FD),
          ],
        PrayerThumbnailType.dhuhr => const [
            Color(0xFF032238),
            Color(0xFF075985),
            Color(0xFF0284C7),
            Color(0xFF38BDF8),
          ],
        PrayerThumbnailType.asr => const [
            Color(0xFF271704),
            Color(0xFF78350F),
            Color(0xFFD97706),
            Color(0xFFFDE68A),
          ],
        PrayerThumbnailType.sunset => const [
            Color(0xFF2B0E09),
            Color(0xFF7C2D12),
            Color(0xFFEA580C),
            Color(0xFFFED7AA),
          ],
        PrayerThumbnailType.maghrib => const [
            Color(0xFF230C0D),
            Color(0xFF881337),
            Color(0xFFBE123C),
            Color(0xFFFB7185),
          ],
        PrayerThumbnailType.isha => const [
            Color(0xFF090D1A),
            Color(0xFF1E1B4B),
            Color(0xFF312E81),
            Color(0xFF818CF8),
          ],
        PrayerThumbnailType.tahajjud => const [
            Color(0xFF080718),
            Color(0xFF1C1335),
            Color(0xFF3B1A5C),
            Color(0xFFA78BFA),
          ],
      };
    } else {
      colors = switch (type) {
        PrayerThumbnailType.fajr => const [
            Color(0xFFD1FAE5),
            Color(0xFFA7F3D0),
            Color(0xFF6EE7B7),
            Color(0xFF10B981),
          ],
        PrayerThumbnailType.sunrise => const [
            Color(0xFFFEF3C7),
            Color(0xFFFDE68A),
            Color(0xFFFCD34D),
            Color(0xFFF59E0B),
          ],
        PrayerThumbnailType.noon => const [
            Color(0xFFE0F2FE),
            Color(0xFFBAE6FD),
            Color(0xFF7DD3FC),
            Color(0xFF0EA5E9),
          ],
        PrayerThumbnailType.dhuhr => const [
            Color(0xFFE0F2FE),
            Color(0xFFBAE6FD),
            Color(0xFF7DD3FC),
            Color(0xFF0284C7),
          ],
        PrayerThumbnailType.asr => const [
            Color(0xFFFEF3C7),
            Color(0xFFFDE68A),
            Color(0xFFFBBF24),
            Color(0xFFD97706),
          ],
        PrayerThumbnailType.sunset => const [
            Color(0xFFFFEDD5),
            Color(0xFFFED7AA),
            Color(0xFFFDBA74),
            Color(0xFFEA580C),
          ],
        PrayerThumbnailType.maghrib => const [
            Color(0xFFFFE4E6),
            Color(0xFFFECDD3),
            Color(0xFFFDA4AF),
            Color(0xFFE11D48),
          ],
        PrayerThumbnailType.isha => const [
            Color(0xFFEEF2FF),
            Color(0xFFE0E7FF),
            Color(0xFFC7D2FE),
            Color(0xFF6366F1),
          ],
        PrayerThumbnailType.tahajjud => const [
            Color(0xFFF5F3FF),
            Color(0xFFEDE9FE),
            Color(0xFFDDD6FE),
            Color(0xFF8B5CF6),
          ],
      };
    }

    final gradientPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: colors,
      ).createShader(rect);

    canvas.drawRect(rect, gradientPaint);

    // Radiant celestial radial light wash
    final radialPaint = Paint()
      ..shader = RadialGradient(
        center: const Alignment(0, -0.2),
        radius: 0.8,
        colors: [
          colors.last.withValues(alpha: isDark ? 0.30 : 0.20),
          Colors.transparent,
        ],
      ).createShader(rect);

    canvas.drawCircle(center, size.width * 0.45, radialPaint);

    // Subtle celestial stars for night and dawn prayers
    if (type == PrayerThumbnailType.isha ||
        type == PrayerThumbnailType.tahajjud ||
        type == PrayerThumbnailType.fajr) {
      final starPaint = Paint()
        ..color = Colors.white.withValues(alpha: isDark ? 0.45 : 0.25)
        ..style = PaintingStyle.fill;

      canvas.drawCircle(
        Offset(size.width * 0.22, size.height * 0.25),
        0.9,
        starPaint,
      );
      canvas.drawCircle(
        Offset(size.width * 0.78, size.height * 0.32),
        1.1,
        starPaint,
      );
      canvas.drawCircle(
        Offset(size.width * 0.65, size.height * 0.75),
        0.8,
        starPaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _AtmosphericBackdropPainter oldDelegate) {
    return oldDelegate.type != type || oldDelegate.isDark != isDark;
  }
}
