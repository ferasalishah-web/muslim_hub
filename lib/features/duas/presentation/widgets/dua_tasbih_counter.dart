import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';
import 'package:muslim_hub/core/components/hub_card.dart';
import 'package:muslim_hub/core/components/hub_touch_feedback.dart';
import 'package:muslim_hub/core/theme/app_colors.dart';
import 'package:muslim_hub/core/theme/hub_spacing.dart';
import 'package:muslim_hub/features/duas/application/duas_providers.dart';

/// Interactive, tactile Tasbih Counter widget for Dua detail screens.
/// Features a circular progress ring, haptic vibrations, goal completion state,
/// and smooth reset capability.
class DuaTasbihCounter extends ConsumerWidget {
  final String duaId;
  final int targetCount;

  const DuaTasbihCounter({
    super.key,
    required this.duaId,
    required this.targetCount,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final count = ref.watch(duaCountProvider(duaId));
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isCompleted = count >= targetCount;
    final progress =
        targetCount > 0 ? (count / targetCount).clamp(0.0, 1.0) : 1.0;

    return HubCard(
      padding: const EdgeInsets.symmetric(
        horizontal: HubSpacing.md,
        vertical: HubSpacing.mdCompact,
      ),
      child: Row(
        children: [
          // Interactive Tap Zone (Circle + Label)
          Expanded(
            child: HubTouchFeedback(
              onTap: () {
                if (count + 1 == targetCount) {
                  HapticFeedback.heavyImpact();
                } else {
                  HapticFeedback.lightImpact();
                }
                ref.read(duaCountersProvider.notifier).increment(duaId);
              },
              borderRadius: BorderRadius.circular(16),
              scaleFactor: 0.96,
              child: Row(
                children: [
                  SizedBox(
                    width: 72,
                    height: 72,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        // Circular Progress Indicator
                        CustomPaint(
                          size: const Size(72, 72),
                          painter: _TasbihRingPainter(
                            progress: progress,
                            trackColor: isDark
                                ? HubColors.darkSurfaceElevated
                                : const Color(0xFFE2E8F0),
                            progressColor: HubColors.goldIcon(isDark),
                            strokeWidth: 4.5,
                          ),
                        ),

                        // Center Count / Checkmark
                        Container(
                          width: 58,
                          height: 58,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: isCompleted
                                ? HubColors.goldIcon(isDark)
                                : HubColors.surfaceElevated(isDark),
                          ),
                          child: Center(
                            child: isCompleted
                                ? Icon(
                                    Icons.check_rounded,
                                    color: isDark
                                        ? const Color(0xFF161513)
                                        : Colors.white,
                                    size: 28,
                                  )
                                : Text(
                                    '$count',
                                    style: TextStyle(
                                      fontSize: 20,
                                      fontWeight: FontWeight.w800,
                                      color: HubColors.textPrimary(isDark),
                                    ),
                                  ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(width: 16),

                  // Middle Label & Goal Progress
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Text(
                              isCompleted ? 'Goal Completed' : 'Tap to Count',
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                                color: isCompleted
                                    ? HubColors.goldIcon(isDark)
                                    : HubColors.textPrimary(isDark),
                              ),
                            ),
                            if (isCompleted) ...[
                              const SizedBox(width: 6),
                              Icon(
                                PhosphorIcons.checkCircleFill,
                                color: HubColors.goldIcon(isDark),
                                size: 16,
                              ),
                            ],
                          ],
                        ),
                        const SizedBox(height: 3),
                        Text(
                          isCompleted
                              ? 'Recited $count of $targetCount times • ما شاء الله'
                              : 'Target: $targetCount ${targetCount == 1 ? 'time' : 'times'} (Current: $count)',
                          style: TextStyle(
                            fontSize: 12,
                            color: HubColors.textMuted(isDark),
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Reset button
          if (count > 0) ...[
            const SizedBox(width: 8),
            HubTouchFeedback(
              onTap: () {
                HapticFeedback.mediumImpact();
                ref.read(duaCountersProvider.notifier).reset(duaId);
              },
              borderRadius: BorderRadius.circular(12),
              scaleFactor: 0.90,
              child: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: HubColors.surfaceElevated(isDark),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  PhosphorIcons.arrowCounterClockwiseBold,
                  size: 16,
                  color: HubColors.textMuted(isDark),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _TasbihRingPainter extends CustomPainter {
  final double progress;
  final Color trackColor;
  final Color progressColor;
  final double strokeWidth;

  const _TasbihRingPainter({
    required this.progress,
    required this.trackColor,
    required this.progressColor,
    required this.strokeWidth,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (size.width - strokeWidth) / 2;

    // Track
    final trackPaint = Paint()
      ..color = trackColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth;
    canvas.drawCircle(center, radius, trackPaint);

    // Progress Arc
    if (progress > 0) {
      final progressPaint = Paint()
        ..color = progressColor
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeWidth = strokeWidth;

      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        -math.pi / 2,
        2 * math.pi * progress,
        false,
        progressPaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _TasbihRingPainter oldDelegate) =>
      oldDelegate.progress != progress ||
      oldDelegate.trackColor != trackColor ||
      oldDelegate.progressColor != progressColor;
}
