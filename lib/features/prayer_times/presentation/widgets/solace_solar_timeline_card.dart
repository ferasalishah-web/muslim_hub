import 'package:adhan/adhan.dart';
import 'package:flutter/material.dart';
import 'package:muslim_hub/core/design_system/hub_design_system.dart';
import 'package:muslim_hub/core/typography/localized_font.dart';
import 'package:muslim_hub/core/typography/runtime_clock_font_loader.dart';
import 'package:muslim_hub/features/prayer_times/application/prayer_times_settings.dart';

/// Single unified Prayer Time Horizon card — zero duplicate start/end/duration
/// blocks, zero ALL CAPS, using `Outfit` clock typography and Antique Gold track.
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
    final fontFamily = localizedFontFamily(context);
    final totalSeconds = endTime.difference(startTime).inSeconds;
    final elapsedSeconds = now.difference(startTime).inSeconds;
    final fraction = totalSeconds > 0
        ? (elapsedSeconds / totalSeconds).clamp(0.0, 1.0)
        : 0.0;

    final isActive = now.isAfter(startTime) && now.isBefore(endTime);
    final isUpcoming = now.isBefore(startTime);

    final startFormatted = timeFormat.formatTimeWithContext(context, startTime);
    final endFormatted = timeFormat.formatTimeWithContext(context, endTime);
    final startParts = startFormatted.trim().split(RegExp(r'\s+'));
    final startDigits = startParts.isNotEmpty ? startParts.first : startFormatted;
    final startPeriod =
        startParts.length > 1 ? startParts.sublist(1).join(' ') : '';

    final String statusPill;
    if (isActive) {
      final rem = endTime.difference(now);
      final h = rem.inHours;
      final m = rem.inMinutes % 60;
      statusPill = isUrdu
          ? '${h > 0 ? '$h گھنٹے ' : ''}$m منٹ باقی'
          : '${h > 0 ? '${h}h ' : ''}${m}m left';
    } else if (isUpcoming) {
      final diff = startTime.difference(now);
      final h = diff.inHours;
      final m = diff.inMinutes % 60;
      statusPill = isUrdu
          ? '${h > 0 ? '$h گھنٹے ' : ''}$m منٹ بعد'
          : 'Starts in ${h > 0 ? '${h}h ' : ''}${m}m';
    } else {
      final span = endTime.difference(startTime);
      final h = span.inHours;
      final m = span.inMinutes % 60;
      statusPill = isUrdu
          ? 'دورانیہ ${h > 0 ? '$h گھنٹے ' : ''}$m منٹ'
          : '${h > 0 ? '${h}h ' : ''}${m}m window';
    }

    final goldTint = HubDesignTokens.iconForeground(isDark);

    return HubCard(
      borderRadius: 18,
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Top Row: Large Outfit Start Time + Single Remaining Pill
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              ValueListenableBuilder<bool>(
                valueListenable: RuntimeClockFontLoader.isLoaded,
                builder: (context, outfitReady, _) {
                  final clockFamily = isUrdu
                      ? urduFontFamily
                      : (outfitReady
                          ? RuntimeClockFontLoader.family
                          : 'Urbanist');
                  return Row(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.baseline,
                    textBaseline: TextBaseline.alphabetic,
                    children: [
                      Text(
                        startDigits,
                        style: TextStyle(
                          fontFamily: clockFamily,
                          fontSize: 32,
                          fontWeight: FontWeight.w700,
                          letterSpacing: isUrdu ? 0 : -1.0,
                          height: 1.05,
                          color: HubColors.textPrimary(isDark),
                          fontVariations: (!isUrdu && outfitReady)
                              ? const [FontVariation('wght', 700)]
                              : null,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                      if (startPeriod.isNotEmpty) ...[
                        const SizedBox(width: 5),
                        Text(
                          startPeriod,
                          style: TextStyle(
                            fontFamily: clockFamily,
                            fontSize: 13.5,
                            fontWeight: FontWeight.w600,
                            color: goldTint,
                            fontVariations: (!isUrdu && outfitReady)
                                ? const [FontVariation('wght', 600)]
                                : null,
                          ),
                        ),
                      ],
                    ],
                  );
                },
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 11,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: HubDesignTokens.linenSurface(isDark),
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(
                    color: HubColors.goldBorder(isDark),
                    width: 0.85,
                  ),
                ),
                child: Text(
                  statusPill,
                  style: TextStyle(
                    fontFamily: fontFamily,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: goldTint,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 14),

          // Slim Antique Gold Progress Track
          LayoutBuilder(
            builder: (context, constraints) {
              final w = constraints.maxWidth;
              const dotSize = 11.0;
              final dotLeft = ((w - dotSize) * fraction).clamp(0.0, w - dotSize);
              return Stack(
                clipBehavior: Clip.none,
                alignment: Alignment.centerLeft,
                children: [
                  Container(
                    height: 4.5,
                    width: w,
                    decoration: BoxDecoration(
                      color: HubColors.borderSubtle(isDark),
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                  Container(
                    height: 4.5,
                    width: w * fraction,
                    decoration: BoxDecoration(
                      color: goldTint,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                  Positioned(
                    left: dotLeft,
                    child: Container(
                      width: dotSize,
                      height: dotSize,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: goldTint,
                        border: Border.all(
                          color: HubColors.surface(isDark),
                          width: 2,
                        ),
                      ),
                    ),
                  ),
                ],
              );
            },
          ),

          const SizedBox(height: 10),

          // Clean Single-Line Start & Qada Captions
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                isUrdu ? 'آغاز $startFormatted' : 'Starts $startFormatted',
                style: TextStyle(
                  fontFamily: fontFamily,
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  color: HubColors.textSecondary(isDark),
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
              Flexible(
                child: Text(
                  isUrdu
                      ? 'اختتام $endFormatted ($endTarget)'
                      : 'Ends $endFormatted ($endTarget)',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.end,
                  style: TextStyle(
                    fontFamily: fontFamily,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: goldTint,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
