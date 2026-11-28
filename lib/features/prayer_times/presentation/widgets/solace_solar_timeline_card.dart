import 'package:adhan/adhan.dart';
import 'package:flutter/material.dart';
import 'package:muslim_hub/core/theme/app_colors.dart';
import 'package:muslim_hub/features/prayer_times/application/prayer_times_settings.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';

class SolarTimelineCard extends StatelessWidget {
  const SolarTimelineCard({
    super.key,
    required this.prayer,
    required this.startTime,
    required this.endTime,
    required this.endTarget,
    required this.now,
    required this.timeFormat,
    required this.isDark,
    required this.isUrdu,
  });

  final Prayer prayer;
  final DateTime startTime;
  final DateTime endTime;
  final String endTarget;
  final DateTime now;
  final TimeFormatOption timeFormat;
  final bool isDark;
  final bool isUrdu;

  @override
  Widget build(BuildContext context) {
    final totalSeconds = endTime.difference(startTime).inSeconds;
    final elapsedSeconds = now.difference(startTime).inSeconds;
    final fraction = totalSeconds > 0
        ? (elapsedSeconds / totalSeconds).clamp(0.0, 1.0)
        : 0.0;

    final isActive = now.isAfter(startTime) && now.isBefore(endTime);
    final isUpcoming = now.isBefore(startTime);

    final totalDuration = endTime.difference(startTime);
    final totalHours = totalDuration.inHours;
    final totalMinutes = totalDuration.inMinutes % 60;
    final totalSpanStr = totalHours > 0
        ? (isUrdu
            ? '$totalHours گھنٹے $totalMinutes منٹ'
            : '${totalHours}h ${totalMinutes}m')
        : (isUrdu ? '$totalMinutes منٹ' : '${totalMinutes}m');

    final remaining = endTime.difference(now);
    final remainingHours = remaining.inHours;
    final remainingMinutes = remaining.inMinutes % 60;

    final startFormatted = timeFormat.formatTimeWithContext(context, startTime);
    final endFormatted = timeFormat.formatTimeWithContext(context, endTime);

    final liveMessage = isActive
        ? (isUrdu
            ? '${remainingHours > 0 ? '$remainingHours گھنٹے ' : ''}$remainingMinutes منٹ باقی ($endTarget تک)'
            : '${remainingHours > 0 ? '${remainingHours}h ' : ''}${remainingMinutes}m remaining until $endTarget')
        : isUpcoming
            ? (() {
                final diff = startTime.difference(now);
                final h = diff.inHours;
                final m = diff.inMinutes % 60;
                return isUrdu
                    ? 'اذان میں ${h > 0 ? '$h گھنٹے ' : ''}$m منٹ باقی ہیں'
                    : 'Adhan begins in ${h > 0 ? '${h}h ' : ''}${m}m';
              })()
            : (isUrdu
                ? 'اس نماز کا وقت مکمل ہوچکا ہے ($endFormatted پر)'
                : 'Prayer time concluded at $endFormatted');

    return Container(
      decoration: BoxDecoration(
        color: HubColors.surface(isDark),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: HubColors.borderSubtle(isDark), width: 0.8),
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  PhosphorIcon(
                    PhosphorIcons.sunHorizonFill,
                    size: 16,
                    color: HubColors.sagePrimary,
                  ),
                  const SizedBox(width: 7),
                  Text(
                    isUrdu ? 'اوقاتِ نماز کا دورانیہ' : 'Prayer Time Horizon',
                    style: TextStyle(
                      fontFamily: 'Urbanist',
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: HubColors.textPrimary(isDark),
                    ),
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: HubColors.sagePrimary.withValues(
                    alpha: isDark ? 0.15 : 0.08,
                  ),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: HubColors.sagePrimary.withValues(alpha: 0.25),
                    width: 0.8,
                  ),
                ),
                child: Text(
                  isUrdu ? 'دورانیہ: $totalSpanStr' : '$totalSpanStr duration',
                  style: const TextStyle(
                    fontFamily: 'Urbanist',
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: HubColors.sagePrimary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          LayoutBuilder(
            builder: (context, constraints) {
              final w = constraints.maxWidth;
              const markerSize = 14.0;
              final markerPos = (w - markerSize) * fraction;

              return Column(
                children: [
                  Stack(
                    clipBehavior: Clip.none,
                    children: [
                      Container(
                        height: 6,
                        width: double.infinity,
                        decoration: BoxDecoration(
                          color: isDark
                              ? Colors.white.withValues(alpha: 0.08)
                              : const Color(0xFFE2E8F0),
                          borderRadius: BorderRadius.circular(3),
                        ),
                      ),
                      Container(
                        height: 6,
                        width: w * fraction,
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [
                              HubColors.sagePrimary,
                              HubColors.goldAccent,
                            ],
                          ),
                          borderRadius: BorderRadius.circular(3),
                        ),
                      ),
                      Positioned(
                        left: markerPos,
                        top: -4,
                        child: Container(
                          width: markerSize,
                          height: markerSize,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: isActive
                                ? HubColors.goldAccent
                                : HubColors.sagePrimary,
                            border:
                                Border.all(color: HubColors.offWhite, width: 2),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        startFormatted,
                        style: TextStyle(
                          fontFamily: 'Urbanist',
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                          color: HubColors.textPrimary(isDark),
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                      Text(
                        '$endFormatted ($endTarget)',
                        style: TextStyle(
                          fontFamily: 'Urbanist',
                          fontSize: 11.5,
                          fontWeight: FontWeight.w600,
                          color: HubColors.textSecondary(isDark),
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                    ],
                  ),
                ],
              );
            },
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: isActive
                  ? HubColors.sagePrimary.withValues(
                      alpha: isDark ? 0.12 : 0.06,
                    )
                  : (isDark
                      ? const Color(0xFF101715)
                      : const Color(0xFFF7FAF8)),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: isActive
                    ? HubColors.sagePrimary.withValues(alpha: 0.3)
                    : HubColors.borderSubtle(isDark),
                width: 0.8,
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                PhosphorIcon(
                  isActive
                      ? PhosphorIcons.hourglassHighBold
                      : isUpcoming
                          ? PhosphorIcons.clockCountdownBold
                          : PhosphorIcons.checkCircleBold,
                  size: 14,
                  color: isActive
                      ? HubColors.sagePrimary
                      : isUpcoming
                          ? HubColors.goldAccent
                          : HubColors.textMuted(isDark),
                ),
                const SizedBox(width: 7),
                Flexible(
                  child: Text(
                    liveMessage,
                    style: TextStyle(
                      fontFamily: 'Urbanist',
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: isActive
                          ? HubColors.sagePrimary
                          : isUpcoming
                              ? (isDark
                                  ? HubColors.goldSoft
                                  : HubColors.goldAccent)
                              : HubColors.textSecondary(isDark),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 10),
            decoration: BoxDecoration(
              color: isDark
                  ? Colors.white.withValues(alpha: 0.03)
                  : HubColors.sagePrimary.withValues(alpha: 0.04),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: HubColors.borderSubtle(isDark),
                width: 0.6,
              ),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    children: [
                      Text(
                        isUrdu ? 'آغاز اذان' : 'ADHAN',
                        style: TextStyle(
                          fontFamily: 'Urbanist',
                          fontSize: 9.5,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.5,
                          color: HubColors.textMuted(isDark),
                        ),
                      ),
                      const SizedBox(height: 2),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          startFormatted,
                          style: TextStyle(
                            fontFamily: 'Urbanist',
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: HubColors.textPrimary(isDark),
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  width: 1,
                  height: 22,
                  color: HubColors.borderSubtle(isDark),
                ),
                Expanded(
                  child: Column(
                    children: [
                      Text(
                        isUrdu ? 'کل دورانیہ' : 'DURATION',
                        style: TextStyle(
                          fontFamily: 'Urbanist',
                          fontSize: 9.5,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.5,
                          color: HubColors.textMuted(isDark),
                        ),
                      ),
                      const SizedBox(height: 2),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          totalSpanStr,
                          style: const TextStyle(
                            fontFamily: 'Urbanist',
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: HubColors.sagePrimary,
                            fontFeatures: [FontFeature.tabularFigures()],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  width: 1,
                  height: 22,
                  color: HubColors.borderSubtle(isDark),
                ),
                Expanded(
                  child: Column(
                    children: [
                      Text(
                        isUrdu ? 'اختتام' : 'ENDS AT',
                        style: TextStyle(
                          fontFamily: 'Urbanist',
                          fontSize: 9.5,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.5,
                          color: HubColors.textMuted(isDark),
                        ),
                      ),
                      const SizedBox(height: 2),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          endFormatted,
                          style: TextStyle(
                            fontFamily: 'Urbanist',
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: HubColors.textPrimary(isDark),
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
