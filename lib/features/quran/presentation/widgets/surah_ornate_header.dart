import 'package:flutter/material.dart';
import 'package:muslim_hub/core/components/hub_touch_feedback.dart';
import 'package:muslim_hub/core/theme/app_colors.dart';
import 'package:muslim_hub/core/theme/hub_spacing.dart';
import 'package:muslim_hub/core/typography/localized_font.dart';
import 'package:muslim_hub/data/providers/surah_info_provider.dart';
import 'package:muslim_hub/features/quran/application/surah_names_provider.dart';
import 'package:muslim_hub/features/quran/domain/quran_arabic_normalizer.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';

/// Serene, open-canvas Surah Header featuring a bespoke Makki (Ka'bah) or
/// Madani (Masjid an-Nabawi) vector emblem, clean normalized Arabic & localized
/// titles, and a refined Play Audio pill — aligned with Muslim Hub's Warm
/// Obsidian Ink & Illuminated Antique Gold design language.
class SurahOrnateHeader extends StatelessWidget {
  const SurahOrnateHeader({
    super.key,
    required this.info,
    required this.onPlay,
    this.isPlaying = false,
  });

  final SurahInfo info;
  final VoidCallback onPlay;
  final bool isPlaying;

  static final String _normalizedBismillah =
      QuranArabicNormalizer.normalizeForIndoPak(
        'بِسْمِ ٱللَّهِ ٱلرَّحْمَٰنِ ٱلرَّحِيمِ',
      );

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isUrdu = Localizations.localeOf(context).languageCode == 'ur';
    final isMakki = info.revelationType.toLowerCase().contains('meccan');
    final isAtTawba = info.number == 9;
    final normalizedArabicTitle = QuranArabicNormalizer.normalizeForIndoPak(
      info.name,
    );

    final primaryTextColor = HubColors.textPrimary(isDark);
    final secondaryTextColor = HubColors.textSecondary(isDark);
    final activePillBg = isDark ? HubColors.goldSoft : HubColors.sagePrimary;
    final activePillFg = isDark ? HubColors.offBlack : HubColors.offWhite;
    final pillBg = isPlaying
        ? activePillBg
        : HubColors.surfaceElevated(isDark);
    final pillFg = isPlaying ? activePillFg : primaryTextColor;
    final pillIconColor = isPlaying
        ? activePillFg
        : HubColors.goldIcon(isDark);

    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 12, 8, 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // --- Centered Sanctuary Emblem (Ka'bah for Makki, Green Dome for Madani) ---
          Center(
            child: SizedBox(
              width: 216,
              height: 112,
              child: CustomPaint(
                painter: _SurahSanctuaryPainter(
                  isMakki: isMakki,
                  isDark: isDark,
                ),
              ),
            ),
          ),
          const SizedBox(height: 10),

          // --- Subtle Meaning Subtitle ---
          Text(
            isUrdu
                ? SurahNamesProvider.getUrduMeaning(info.number)
                : info.englishNameTranslation,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: secondaryTextColor,
              fontFamily: isUrdu ? urduFontFamily : 'Urbanist',
              fontSize: 14,
              fontWeight: FontWeight.w500,
              height: isUrdu ? 1.55 : 1.3,
            ),
          ),
          const SizedBox(height: 2),

          // --- Primary Surah Name ---
          Text(
            isUrdu
                ? SurahNamesProvider.getUrduName(info.number)
                : info.englishName,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: primaryTextColor,
              fontFamily: isUrdu ? urduFontFamily : 'Urbanist',
              fontSize: 25,
              fontWeight: FontWeight.w800,
              letterSpacing: isUrdu ? 0 : -0.4,
              height: isUrdu ? 1.45 : 1.2,
            ),
          ),
          const SizedBox(height: 4),

          // --- Clean Normalized Arabic Surah Title ---
          Directionality(
            textDirection: TextDirection.rtl,
            child: Text(
              normalizedArabicTitle,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: HubColors.goldIcon(isDark),
                fontFamily: urduFontFamily,
                fontSize: 20,
                fontWeight: FontWeight.w700,
                height: 1.5,
              ),
            ),
          ),
          const SizedBox(height: 4),

          // --- Clean Abc Title-Case Metadata (Zero ALL CAPS) ---
          Text(
            isUrdu
                ? 'سورۃ ${info.number} · ${isMakki ? "مکی" : "مدنی"} · ${info.numberOfAyahs} آیات'
                : 'Surah ${info.number} · ${isMakki ? "Makki" : "Madani"} · ${info.numberOfAyahs} Ayahs',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: secondaryTextColor,
              fontFamily: isUrdu ? urduFontFamily : 'Urbanist',
              fontSize: 12.5,
              fontWeight: FontWeight.w600,
              height: isUrdu ? 1.5 : 1.3,
            ),
          ),
          const SizedBox(height: 16),

          // --- Compact Warm Tactile Play Audio Pill ---
          Center(
            child: HubTouchFeedback(
              onTap: onPlay,
              borderRadius: BorderRadius.circular(HubSpacing.radiusPill),
              scaleFactor: 0.97,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: pillBg,
                  borderRadius: BorderRadius.circular(HubSpacing.radiusPill),
                  border: Border.all(
                    color: isPlaying
                        ? activePillBg
                        : HubColors.goldBorder(isDark),
                    width: 0.9,
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    PhosphorIcon(
                      isPlaying
                          ? PhosphorIcons.pauseCircle
                          : PhosphorIcons.playCircle,
                      color: pillIconColor,
                      size: 19,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      isPlaying
                          ? (isUrdu ? 'تلاوت روکیں' : 'Pause Audio')
                          : (isUrdu ? 'سورة سنیں' : 'Play Audio'),
                      style: TextStyle(
                        color: pillFg,
                        fontSize: 13.5,
                        fontWeight: FontWeight.w700,
                        fontFamily: isUrdu ? urduFontFamily : 'Urbanist',
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          // --- Calligraphic Bismillah Cartouche ---
          // Skip for At-Tawba (9) and Al-Faatiha (1 where Bismillah is Ayah 1)
          if (!isAtTawba && info.number != 1) ...[
            const SizedBox(height: 20),
            Center(
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 12,
                ),
                decoration: BoxDecoration(
                  color: HubColors.surface(isDark),
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(
                    color: HubColors.goldBorder(isDark),
                    width: 0.9,
                  ),
                ),
                child: Directionality(
                  textDirection: TextDirection.rtl,
                  child: Text(
                    _normalizedBismillah,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontFamily: arabicFontFamily,
                      fontSize: 24,
                      fontWeight: FontWeight.w400,
                      wordSpacing: 2.0,
                      height: 1.9,
                      color: isDark
                          ? HubColors.goldSoft
                          : HubColors.lightTextPrimary,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 6),
          ],
        ],
      ),
    );
  }
}

/// Minimal, serene architectural illustration of the Holy Ka'bah (Makki) or
/// Masjid an-Nabawi's Green Dome (Madani), rendered cleanly on GPU canvas.
class _SurahSanctuaryPainter extends CustomPainter {
  const _SurahSanctuaryPainter({
    required this.isMakki,
    required this.isDark,
  });

  final bool isMakki;
  final bool isDark;

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final baseY = size.height - 12;

    // 1. Soft warm stone halo arch behind the sanctuary
    final haloPaint = Paint()
      ..color = isDark
          ? const Color(0xFF1F1C17).withValues(alpha: 0.78)
          : const Color(0xFFF3EDE0);
    canvas.drawCircle(Offset(cx, baseY - 34), 50, haloPaint);
    canvas.drawCircle(Offset(cx - 48, baseY - 22), 28, haloPaint);
    canvas.drawCircle(Offset(cx + 48, baseY - 22), 28, haloPaint);

    // Inner subtle antique gold aura
    final sunPaint = Paint()
      ..color = isDark
          ? HubColors.goldAccent.withValues(alpha: 0.16)
          : const Color(0xFFE7DEC9);
    canvas.drawCircle(Offset(cx, baseY - 46), 24, sunPaint);

    // 2. Twin slender minarets on left & right
    final minaretBody = Paint()
      ..color = isDark ? const Color(0xFF2B2722) : const Color(0xFFEAE2D0);
    final goldPaint = Paint()
      ..color = isDark ? const Color(0xFFE2C67E) : const Color(0xFFC5A059);
    final archPaint = Paint()
      ..color = isDark ? const Color(0xFF3E3323) : const Color(0xFFA68649);
    final domeJadePaint = Paint()
      ..color = isDark ? const Color(0xFF2B6E5B) : const Color(0xFF1E5D4B);

    for (final side in const [-1.0, 1.0]) {
      final mx = cx + side * 66;
      // Shaft
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(mx - 5, baseY - 62, 10, 44),
          const Radius.circular(2),
        ),
        minaretBody,
      );
      // Gold balcony ring
      canvas.drawRect(Rect.fromLTWH(mx - 7, baseY - 46, 14, 3), goldPaint);
      // Dome cap
      final capPath = Path()
        ..moveTo(mx - 5, baseY - 62)
        ..quadraticBezierTo(mx, baseY - 74, mx + 5, baseY - 62)
        ..close();
      canvas.drawPath(capPath, goldPaint);
      // Finial
      canvas.drawLine(
        Offset(mx, baseY - 72),
        Offset(mx, baseY - 78),
        Paint()
          ..color = goldPaint.color
          ..strokeWidth = 1.4
          ..strokeCap = StrokeCap.round,
      );
    }

    // 3. Courtyard colonnade (Riwaq) with warm antique bronze arches
    final colonnadeRect = Rect.fromLTWH(cx - 88, baseY - 22, 176, 20);
    canvas.drawRRect(
      RRect.fromRectAndRadius(colonnadeRect, const Radius.circular(4)),
      Paint()
        ..color = isDark ? const Color(0xFF23201B) : const Color(0xFFF8F4EA),
    );
    // Top gold trim on colonnade
    canvas.drawLine(
      Offset(cx - 88, baseY - 22),
      Offset(cx + 88, baseY - 22),
      Paint()
        ..color = goldPaint.color.withValues(alpha: 0.78)
        ..strokeWidth = 1.4,
    );
    // Arches along colonnade
    for (int i = 0; i < 11; i++) {
      final ax = cx - 80 + i * 16.0;
      if ((ax - cx).abs() < 26) continue; // Space behind central landmark
      final arch = Path()
        ..moveTo(ax - 4.5, baseY - 2)
        ..lineTo(ax - 4.5, baseY - 12)
        ..arcToPoint(
          Offset(ax + 4.5, baseY - 12),
          radius: const Radius.circular(4.5),
        )
        ..lineTo(ax + 4.5, baseY - 2)
        ..close();
      canvas.drawPath(arch, archPaint);
    }

    // 4. Soft curved ground shadow
    canvas.drawOval(
      Rect.fromCenter(center: Offset(cx, baseY + 2), width: 174, height: 10),
      Paint()
        ..color = isDark
            ? Colors.black.withValues(alpha: 0.30)
            : const Color(0xFFE7E0D0),
    );

    // 5. Centerpiece: Holy Ka'bah (Makki) or Green Dome (Madani)
    if (isMakki) {
      _paintKabah(canvas, cx, baseY, goldPaint);
    } else {
      _paintGreenDome(canvas, cx, baseY, goldPaint, domeJadePaint, archPaint);
    }
  }

  void _paintKabah(Canvas canvas, double cx, double baseY, Paint goldPaint) {
    final topY = baseY - 58;
    const halfW = 24.0;
    const roofDrop = 9.0;
    const wallH = 44.0;

    // Roof (warm obsidian charcoal top)
    final roof = Path()
      ..moveTo(cx, topY)
      ..lineTo(cx + halfW, topY + roofDrop)
      ..lineTo(cx, topY + roofDrop * 2)
      ..lineTo(cx - halfW, topY + roofDrop)
      ..close();
    canvas.drawPath(roof, Paint()..color = const Color(0xFF2D2A26));

    // Left face (deep Kiswah obsidian)
    final leftFace = Path()
      ..moveTo(cx - halfW, topY + roofDrop)
      ..lineTo(cx, topY + roofDrop * 2)
      ..lineTo(cx, topY + roofDrop * 2 + wallH)
      ..lineTo(cx - halfW, topY + roofDrop + wallH)
      ..close();
    canvas.drawPath(leftFace, Paint()..color = const Color(0xFF161513));

    // Right face (warm charcoal Kiswah)
    final rightFace = Path()
      ..moveTo(cx, topY + roofDrop * 2)
      ..lineTo(cx + halfW, topY + roofDrop)
      ..lineTo(cx + halfW, topY + roofDrop + wallH)
      ..lineTo(cx, topY + roofDrop * 2 + wallH)
      ..close();
    canvas.drawPath(rightFace, Paint()..color = const Color(0xFF211F1C));

    // Golden Hizam (Kiswah calligraphy band)
    final bandStroke = Paint()
      ..color = goldPaint.color
      ..strokeWidth = 3.2
      ..style = PaintingStyle.stroke;
    final hizam = Path()
      ..moveTo(cx - halfW, topY + roofDrop + 11)
      ..lineTo(cx, topY + roofDrop * 2 + 11)
      ..lineTo(cx + halfW, topY + roofDrop + 11);
    canvas.drawPath(hizam, bandStroke);

    // Golden Ka'bah Door on right face
    final door = Path()
      ..moveTo(cx + 9, topY + roofDrop * 2 + 18)
      ..lineTo(cx + 17, topY + roofDrop * 2 + 15)
      ..lineTo(cx + 17, topY + roofDrop * 2 + 34)
      ..lineTo(cx + 9, topY + roofDrop * 2 + 37)
      ..close();
    canvas.drawPath(door, goldPaint);
  }

  void _paintGreenDome(
    Canvas canvas,
    double cx,
    double baseY,
    Paint goldPaint,
    Paint domeJadePaint,
    Paint archPaint,
  ) {
    // Base sanctuary structure (warm limestone / alabaster)
    final bodyRect = Rect.fromLTWH(cx - 28, baseY - 34, 56, 32);
    canvas.drawRRect(
      RRect.fromRectAndRadius(bodyRect, const Radius.circular(4)),
      Paint()
        ..color = isDark ? const Color(0xFF26231E) : const Color(0xFFFDFBF7),
    );
    // Iconic Green Dome (Qubba al-Khadra) in heritage muted jade
    final dome = Path()
      ..moveTo(cx - 24, baseY - 34)
      ..cubicTo(cx - 24, baseY - 66, cx - 6, baseY - 72, cx, baseY - 76)
      ..cubicTo(cx + 6, baseY - 72, cx + 24, baseY - 66, cx + 24, baseY - 34)
      ..close();
    canvas.drawPath(dome, domeJadePaint);

    // Golden crescent finial
    canvas.drawLine(
      Offset(cx, baseY - 76),
      Offset(cx, baseY - 84),
      Paint()
        ..color = goldPaint.color
        ..strokeWidth = 1.8
        ..strokeCap = StrokeCap.round,
    );
    canvas.drawCircle(Offset(cx, baseY - 82), 2.5, goldPaint);

    // Central warm bronze arched entrance
    final door = Path()
      ..moveTo(cx - 8, baseY - 2)
      ..lineTo(cx - 8, baseY - 18)
      ..arcToPoint(
        Offset(cx + 8, baseY - 18),
        radius: const Radius.circular(8),
      )
      ..lineTo(cx + 8, baseY - 2)
      ..close();
    canvas.drawPath(door, archPaint);
  }

  @override
  bool shouldRepaint(covariant _SurahSanctuaryPainter oldDelegate) =>
      oldDelegate.isMakki != isMakki || oldDelegate.isDark != isDark;
}
