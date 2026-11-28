import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:muslim_hub/core/components/hub_card.dart';
import 'package:muslim_hub/core/theme/app_colors.dart';
import 'package:muslim_hub/core/typography/localized_font.dart';

class AmalPrayerDonutChart extends StatelessWidget {
  final int jamaatCount;
  final int aloneCount;
  final int qadhaCount;
  final int missedCount;
  final String title;

  const AmalPrayerDonutChart({
    super.key,
    required this.jamaatCount,
    required this.aloneCount,
    required this.qadhaCount,
    required this.missedCount,
    this.title = 'Prayer Habits Breakdown',
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isUrdu = Localizations.localeOf(context).languageCode == 'ur';
    final total = jamaatCount + aloneCount + qadhaCount + missedCount;
    final totalCompleted = jamaatCount + aloneCount + qadhaCount;

    final categories = [
      (
        isUrdu ? 'باجماعت (مسجد)' : 'In Masjid',
        jamaatCount,
        HubColors.sagePrimary,
      ),
      (
        isUrdu ? 'انفرادی (گھر)' : 'At Home',
        aloneCount,
        const Color(0xFF2E8B75),
      ),
      (
        isUrdu ? 'قضاء' : 'Qadha',
        qadhaCount,
        const Color(0xFFD99B26),
      ),
      (
        isUrdu ? 'غیر ادا شدہ' : 'Missed',
        missedCount,
        isDark ? const Color(0xFF334155) : const Color(0xFFCBD5E1),
      ),
    ];

    return HubCard(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            isUrdu ? 'نمازوں کی تقسیم' : title,
            style: TextStyle(
              fontFamily: isUrdu ? urduFontFamily : 'Urbanist',
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: HubColors.textPrimary(isDark),
            ),
          ),
          const SizedBox(height: 18),
          Row(
            children: [
              // Donut Ring (CustomPainter)
              SizedBox(
                width: 110,
                height: 110,
                child: CustomPaint(
                  painter: _DonutChartPainter(
                    jamaat: jamaatCount,
                    alone: aloneCount,
                    qadha: qadhaCount,
                    missed: missedCount,
                    isDark: isDark,
                  ),
                  child: Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          '$totalCompleted',
                          style: TextStyle(
                            fontFamily: 'Urbanist',
                            fontSize: 20,
                            fontWeight: FontWeight.w800,
                            color: HubColors.textPrimary(isDark),
                          ),
                        ),
                        Text(
                          isUrdu ? 'ادا شدہ' : 'Prayed',
                          style: TextStyle(
                            fontFamily: isUrdu ? urduFontFamily : 'Urbanist',
                            fontSize: 10,
                            color: HubColors.textMuted(isDark),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 20),

              // Legend
              Expanded(
                child: Column(
                  children: categories.map((cat) {
                    final percentage = total > 0
                        ? ((cat.$2 / total) * 100).round()
                        : 0;
                    return Padding(
                      padding: const EdgeInsets.symmetric(vertical: 3),
                      child: Row(
                        children: [
                          Container(
                            width: 10,
                            height: 10,
                            decoration: BoxDecoration(
                              color: cat.$3,
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              cat.$1,
                              style: TextStyle(
                                fontFamily: isUrdu ? urduFontFamily : 'Urbanist',
                                fontSize: 12,
                                height: isUrdu ? 1.55 : 1.25,
                                color: HubColors.textSecondary(isDark),
                              ),
                            ),
                          ),
                          Text(
                            '${cat.$2} ($percentage%)',
                            style: TextStyle(
                              fontFamily: 'Urbanist',
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: HubColors.textPrimary(isDark),
                            ),
                          ),
                        ],
                      ),
                    );
                  }).toList(),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _DonutChartPainter extends CustomPainter {
  final int jamaat;
  final int alone;
  final int qadha;
  final int missed;
  final bool isDark;

  _DonutChartPainter({
    required this.jamaat,
    required this.alone,
    required this.qadha,
    required this.missed,
    required this.isDark,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final total = jamaat + alone + qadha + missed;
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2 - 6;
    const strokeWidth = 12.0;

    final basePaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..color = HubColors.surfaceElevated(isDark);

    canvas.drawCircle(center, radius, basePaint);

    if (total == 0) return;

    var startAngle = -math.pi / 2;

    final slices = [
      (jamaat, HubColors.sagePrimary),
      (alone, const Color(0xFF2E8B75)),
      (qadha, const Color(0xFFD99B26)),
      (missed, isDark ? const Color(0xFF334155) : const Color(0xFFCBD5E1)),
    ].where((s) => s.$1 > 0).toList(growable: false);

    if (slices.length == 1) {
      final paint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        ..color = slices.first.$2;
      canvas.drawCircle(center, radius, paint);
      return;
    }

    const gapAngle = 0.035;
    for (final slice in slices) {
      final rawSweep = (slice.$1 / total) * 2 * math.pi;
      final drawSweep = math.max(0.02, rawSweep - gapAngle);

      final paint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        ..strokeCap = StrokeCap.butt
        ..color = slice.$2;

      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        startAngle + gapAngle / 2,
        drawSweep,
        false,
        paint,
      );

      startAngle += rawSweep;
    }
  }

  @override
  bool shouldRepaint(covariant _DonutChartPainter oldDelegate) {
    return oldDelegate.jamaat != jamaat ||
        oldDelegate.alone != alone ||
        oldDelegate.qadha != qadha ||
        oldDelegate.missed != missed ||
        oldDelegate.isDark != isDark;
  }
}

