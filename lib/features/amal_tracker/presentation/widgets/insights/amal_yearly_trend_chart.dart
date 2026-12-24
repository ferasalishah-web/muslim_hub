import 'package:flutter/material.dart';
import 'package:muslim_hub/core/components/hub_card.dart';
import 'package:muslim_hub/core/components/hub_icon_badge.dart';
import 'package:muslim_hub/core/theme/app_colors.dart';
import 'package:muslim_hub/core/typography/localized_font.dart';
import 'package:muslim_hub/features/amal_tracker/domain/amal_insights_models.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';

class AmalYearlyTrendChart extends StatelessWidget {
  final AmalYearlyInsights insights;

  const AmalYearlyTrendChart({super.key, required this.insights});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isUrdu = Localizations.localeOf(context).languageCode == 'ur';
    final gold = isDark ? const Color(0xFFE7CE8E) : const Color(0xFF9A762A);

    return Column(
      children: [
        // 12-Month Illuminated Gold Sparkline Card
        HubCard(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      isUrdu
                          ? 'سالانہ روحانی کارکردگی'
                          : '${insights.year} Spiritual Rhythm',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontFamily: localizedFontFamily(context),
                        fontSize: 15.5,
                        fontWeight: FontWeight.w700,
                        color: HubColors.textPrimary(isDark),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: isDark
                          ? const Color(0xFF221F1A)
                          : const Color(0xFFF3EDE2),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      '${insights.yearlyAverageScore}% ${isUrdu ? 'اوسط' : 'Avg'}',
                      style: TextStyle(
                        fontFamily: localizedFontFamily(context),
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                        color: gold,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),

              SizedBox(
                height: 116,
                width: double.infinity,
                child: CustomPaint(
                  painter: _YearlySparklinePainter(
                    trends: insights.monthlyTrends,
                    isDark: isDark,
                  ),
                ),
              ),
              const SizedBox(height: 10),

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

        const SizedBox(height: 12),

        // Key Milestone Stats
        Row(
          children: [
            Expanded(
              child: HubCard(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const HubIconBadge(
                          icon: PhosphorIcons.bookOpenText,
                          size: 30,
                          iconSize: 15,
                          borderRadius: 9,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            isUrdu ? 'قرآن ختم' : 'Quran Khatam',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontFamily: localizedFontFamily(context),
                              fontSize: 12,
                              color: HubColors.textSecondary(isDark),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Text(
                      isUrdu
                          ? '${insights.totalKhatams.toStringAsFixed(1)} ختم'
                          : '${insights.totalKhatams.toStringAsFixed(1)} ${insights.totalKhatams == 1.0 ? 'Khatam' : 'Khatams'}',
                      style: TextStyle(
                        fontFamily: localizedFontFamily(context),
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
                        fontFamily: localizedFontFamily(context),
                        fontSize: 11,
                        color: HubColors.textMuted(isDark),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: HubCard(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const HubIconBadge(
                          icon: PhosphorIcons.clockCounterClockwise,
                          size: 30,
                          iconSize: 15,
                          borderRadius: 9,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            isUrdu ? 'قضاء عمری ادا' : 'Qadha Made Up',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontFamily: localizedFontFamily(context),
                              fontSize: 12,
                              color: HubColors.textSecondary(isDark),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Text(
                      '${insights.totalQadhaUmriPrayedThisYear}',
                      style: TextStyle(
                        fontFamily: 'Urbanist',
                        fontSize: 17,
                        fontWeight: FontWeight.w800,
                        color: HubColors.textPrimary(isDark),
                      ),
                    ),
                    Text(
                      isUrdu ? 'نمازیں ادا کیں' : 'Prayers fulfilled',
                      style: TextStyle(
                        fontFamily: localizedFontFamily(context),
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
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              const HubIconBadge(
                icon: PhosphorIcons.medal,
                size: 40,
                iconSize: 19,
                borderRadius: 12,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      isUrdu ? 'بہترین مہینہ' : 'Most Dedicated Month',
                      style: TextStyle(
                        fontFamily: localizedFontFamily(context),
                        fontSize: 11.5,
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
                      fontFamily: localizedFontFamily(context),
                      fontSize: 11.5,
                      color: HubColors.textSecondary(isDark),
                    ),
                  ),
                  Text(
                    isUrdu
                        ? '${insights.longestStreakDays} دن'
                        : '${insights.longestStreakDays} ${insights.longestStreakDays == 1 ? 'Day' : 'Days'}',
                    style: TextStyle(
                      fontFamily: localizedFontFamily(context),
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: gold,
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
  const _YearlySparklinePainter({required this.trends, required this.isDark});

  final List<MonthlyScoreAggregate> trends;
  final bool isDark;

  @override
  void paint(Canvas canvas, Size size) {
    if (trends.length < 2) return;

    final width = size.width;
    final height = size.height;
    final dx = width / (trends.length - 1);
    final gold = isDark ? const Color(0xFFE7CE8E) : const Color(0xFF9A762A);

    final points = <Offset>[];
    for (var i = 0; i < trends.length; i++) {
      final scoreRatio = (trends[i].averageScore / 100.0).clamp(0.0, 1.0);
      final x = i * dx;
      final y = height - (scoreRatio * (height - 16)) - 8;
      points.add(Offset(x, y));
    }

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
          gold.withValues(alpha: isDark ? 0.28 : 0.22),
          gold.withValues(alpha: 0.0),
        ],
      ).createShader(Rect.fromLTWH(0, 0, width, height));

    canvas.drawPath(fillPath, fillPaint);

    final strokePaint = Paint()
      ..color = gold
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.6
      ..strokeCap = StrokeCap.round;

    canvas.drawPath(path, strokePaint);

    final dotPaint = Paint()..color = gold;
    for (final p in points) {
      canvas.drawCircle(p, 3.2, dotPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _YearlySparklinePainter oldDelegate) =>
      oldDelegate.trends != trends || oldDelegate.isDark != isDark;
}
