import 'package:flutter/material.dart';
import 'package:muslim_hub/core/components/hub_card.dart';
import 'package:muslim_hub/core/theme/app_colors.dart';
import 'package:muslim_hub/core/typography/localized_font.dart';
import 'package:muslim_hub/features/amal_tracker/domain/amal_insights_models.dart';

class AmalYearlyTrendChart extends StatelessWidget {
  final AmalYearlyInsights insights;

  const AmalYearlyTrendChart({super.key, required this.insights});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isUrdu = Localizations.localeOf(context).languageCode == 'ur';

    return Column(
      children: [
        // 12-Month Sparkline Card
        HubCard(
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    isUrdu ? 'سالانہ روحانی کارکردگی' : '${insights.year} Spiritual Rhythm',
                    style: TextStyle(
                      fontFamily: isUrdu ? urduFontFamily : 'Urbanist',
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: HubColors.textPrimary(isDark),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: HubColors.goldAccent.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      '${insights.yearlyAverageScore}% ${isUrdu ? 'سالانہ اوسط' : 'Avg'}',
                      style: TextStyle(
                        fontFamily: 'Urbanist',
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: HubColors.goldAccent,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),

              // Sparkline Chart (CustomPainter)
              SizedBox(
                height: 120,
                width: double.infinity,
                child: CustomPaint(
                  painter: _YearlySparklinePainter(
                    trends: insights.monthlyTrends,
                    isDark: isDark,
                  ),
                ),
              ),
              const SizedBox(height: 12),

              // Month labels
              Directionality(
                textDirection: TextDirection.ltr,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: insights.monthlyTrends.map((t) {
                    return Text(
                      t.monthShort.substring(0, 1),
                      style: TextStyle(
                        fontFamily: 'Urbanist',
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: HubColors.textMuted(isDark),
                      ),
                    );
                  }).toList(),
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 14),

        // Key Milestone Stats
        Row(
          children: [
            Expanded(
              child: HubCard(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          Icons.menu_book_rounded,
                          size: 16,
                          color: HubColors.accentText(isDark),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          isUrdu ? 'قرآن ختم' : 'Quran Khatam',
                          style: TextStyle(
                            fontFamily: isUrdu ? urduFontFamily : 'Urbanist',
                            fontSize: 12,
                            height: isUrdu ? 1.45 : 1.2,
                            color: HubColors.textSecondary(isDark),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      isUrdu
                          ? '${insights.totalKhatams.toStringAsFixed(1)} ختم'
                          : '${insights.totalKhatams.toStringAsFixed(1)} ${insights.totalKhatams == 1.0 ? 'Khatam' : 'Khatams'}',
                      style: TextStyle(
                        fontFamily: isUrdu ? urduFontFamily : 'Urbanist',
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        color: HubColors.textPrimary(isDark),
                      ),
                    ),
                    Text(
                      isUrdu
                          ? '${insights.totalQuranPagesRead} صفحات'
                          : '${insights.totalQuranPagesRead} ${insights.totalQuranPagesRead == 1 ? 'page' : 'pages'} read',
                      style: TextStyle(
                        fontFamily: isUrdu ? urduFontFamily : 'Urbanist',
                        fontSize: 11,
                        color: HubColors.textMuted(isDark),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: HubCard(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(
                          Icons.history_rounded,
                          size: 16,
                          color: HubColors.goldAccent,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          isUrdu ? 'قضاء عمری ادا' : 'Qadha Made Up',
                          style: TextStyle(
                            fontFamily: isUrdu ? urduFontFamily : 'Urbanist',
                            fontSize: 12,
                            color: HubColors.textSecondary(isDark),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '${insights.totalQadhaUmriPrayedThisYear}',
                      style: TextStyle(
                        fontFamily: 'Urbanist',
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        color: HubColors.textPrimary(isDark),
                      ),
                    ),
                    Text(
                      isUrdu ? 'نمازیں ادا کیں' : 'Prayers fulfilled',
                      style: TextStyle(
                        fontFamily: isUrdu ? urduFontFamily : 'Urbanist',
                        fontSize: 11,
                        color: HubColors.textMuted(isDark),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),

        const SizedBox(height: 12),

        // Consistency & Best Month Card
        HubCard(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: HubColors.sagePrimary.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  Icons.star_rounded,
                  size: 22,
                  color: HubColors.accentText(isDark),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      isUrdu ? 'بہترین مہینہ' : 'Most Dedicated Month',
                      style: TextStyle(
                        fontFamily: isUrdu ? urduFontFamily : 'Urbanist',
                        fontSize: 12,
                        height: isUrdu ? 1.5 : 1.25,
                        color: HubColors.textSecondary(isDark),
                      ),
                    ),
                    Text(
                      insights.mostConsistentMonth,
                      style: TextStyle(
                        fontFamily: 'Urbanist',
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: HubColors.textPrimary(isDark),
                      ),
                    ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    isUrdu ? 'طویل ترین تسلسل' : 'Longest Streak',
                    style: TextStyle(
                      fontFamily: isUrdu ? urduFontFamily : 'Urbanist',
                      fontSize: 12,
                      height: isUrdu ? 1.5 : 1.25,
                      color: HubColors.textSecondary(isDark),
                    ),
                  ),
                  Text(
                    isUrdu
                        ? '🔥 ${insights.longestStreakDays} دن'
                        : '🔥 ${insights.longestStreakDays} ${insights.longestStreakDays == 1 ? 'Day' : 'Days'}',
                    style: TextStyle(
                      fontFamily: isUrdu ? urduFontFamily : 'Urbanist',
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      height: isUrdu ? 1.5 : 1.25,
                      color: HubColors.goldAccent,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _YearlySparklinePainter extends CustomPainter {
  final List<MonthlyScoreAggregate> trends;
  final bool isDark;

  _YearlySparklinePainter({required this.trends, required this.isDark});

  @override
  void paint(Canvas canvas, Size size) {
    if (trends.isEmpty) return;

    final width = size.width;
    final height = size.height;
    final dx = width / (trends.length - 1);

    final points = <Offset>[];
    for (var i = 0; i < trends.length; i++) {
      final scoreRatio = (trends[i].averageScore / 100.0).clamp(0.0, 1.0);
      final x = i * dx;
      final y = height - (scoreRatio * (height - 16)) - 8;
      points.add(Offset(x, y));
    }

    // Gradient fill under the curve
    final path = Path()..moveTo(points.first.dx, points.first.dy);
    for (var i = 1; i < points.length; i++) {
      final prev = points[i - 1];
      final curr = points[i];
      final cX = (prev.dx + curr.dx) / 2;
      path.cubicTo(cX, prev.dy, cX, curr.dy, curr.dx, curr.dy);
    }

    final fillPath = Path.from(path)
      ..lineTo(points.last.dx, height)
      ..lineTo(points.first.dx, height)
      ..close();

    final fillPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          HubColors.sagePrimary.withValues(alpha: isDark ? 0.35 : 0.25),
          HubColors.sagePrimary.withValues(alpha: 0.0),
        ],
      ).createShader(Rect.fromLTWH(0, 0, width, height));

    canvas.drawPath(fillPath, fillPaint);

    // Stroke line
    final strokePaint = Paint()
      ..color = HubColors.sagePrimary
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.8
      ..strokeCap = StrokeCap.round;

    canvas.drawPath(path, strokePaint);

    // Points on active months
    final dotPaint = Paint()..color = HubColors.goldAccent;
    for (final p in points) {
      canvas.drawCircle(p, 3.5, dotPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _YearlySparklinePainter oldDelegate) => true;
}

