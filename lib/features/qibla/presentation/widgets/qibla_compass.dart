import 'dart:async';
import 'dart:io' show Platform;
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_device_compass/flutter_device_compass.dart';
import 'package:flutter_islamic_icons/flutter_islamic_icons.dart';
import 'package:flutter_qiblah_advanced/flutter_qiblah_advanced.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:muslim_hub/core/theme/app_colors.dart';
import 'package:muslim_hub/core/theme/hub_spacing.dart';
import 'package:muslim_hub/core/typography/localized_font.dart';
import 'package:muslim_hub/data/models/user_location.dart';
import 'package:muslim_hub/features/prayer_times/application/user_location_notifier.dart';
import 'package:muslim_hub/features/qibla/domain/qibla_math.dart';
import 'package:muslim_hub/features/qibla/presentation/widgets/qibla_metrics_grid.dart';
import 'package:muslim_hub/features/settings/presentation/widgets/settings_palette.dart';
import 'package:muslim_hub/l10n/app_localization_ext.dart';

/// Emits normalized compass heading updates from device hardware sensors.
/// Overridable in widget tests so Qibla rendering is deterministically testable.
final qiblaHeadingStreamProvider = Provider<Stream<double?>?>((ref) {
  if (Platform.environment.containsKey('FLUTTER_TEST')) {
    return null;
  }
  return FlutterCompass.events?.map((event) => event.heading);
});

enum QiblaTurnDirection { aligned, left, right }

@immutable
class QiblaAlignment {
  const QiblaAlignment({required this.direction, required this.degrees});

  factory QiblaAlignment.fromAngle(double qiblahAngle) {
    final angle = _normalizeAngle(qiblahAngle);
    if (angle <= 5 || angle >= 355) {
      return const QiblaAlignment(
        direction: QiblaTurnDirection.aligned,
        degrees: 0,
      );
    }

    if (angle <= 180) {
      return QiblaAlignment(
        direction: QiblaTurnDirection.left,
        degrees: angle.round(),
      );
    }

    return QiblaAlignment(
      direction: QiblaTurnDirection.right,
      degrees: (360 - angle).round(),
    );
  }

  final QiblaTurnDirection direction;
  final int degrees;

  bool get isAligned => direction == QiblaTurnDirection.aligned;
}

class QiblahCompass extends ConsumerStatefulWidget {
  const QiblahCompass({super.key});

  /// Resets the cached compass heading between widget tests.
  @visibleForTesting
  static void resetCachedHeadingForTest() {
    _LiveQiblaCompassState._lastKnownHeading = null;
  }

  @override
  ConsumerState<QiblahCompass> createState() => _QiblahCompassState();
}

class _QiblahCompassState extends ConsumerState<QiblahCompass> {
  bool _checking = false;

  @override
  void dispose() {
    FlutterQiblah().dispose();
    super.dispose();
  }

  Future<void> _requestPermission() async {
    setState(() => _checking = true);
    try {
      await ref
          .read(userLocationNotifierProvider.notifier)
          .updateUserLocation();
    } catch (_) {
      // Keep permission prompt available when the platform request fails.
    } finally {
      if (mounted) setState(() => _checking = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final location = ref.watch(userLocationNotifierProvider);
    final palette = SettingsPalette.of(context);

    if (location != null) return const _LiveQiblaCompass();
    return _LocationPermissionState(
      palette: palette,
      isChecking: _checking,
      onGetDirection: _requestPermission,
    );
  }
}

class _LocationPermissionState extends StatelessWidget {
  const _LocationPermissionState({
    required this.palette,
    required this.isChecking,
    required this.onGetDirection,
  });

  final SettingsPalette palette;
  final bool isChecking;
  final VoidCallback onGetDirection;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final diameter = math.min(
          (constraints.maxWidth - 48).clamp(180, 280),
          (constraints.maxHeight - 150).clamp(160, 280),
        ).toDouble();

        return Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Opacity(
              opacity: 0.35,
              child: QiblaCompassDial(
                size: diameter,
                heading: 0,
                qiblahAngle: 0,
                palette: palette,
                showQiblaMarker: false,
              ),
            ),
            const SizedBox(height: 20),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 28),
              child: Text(
                context.loc.locationRequiredDescription,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: palette.subtitle,
                  fontFamily: 'Urbanist',
                  fontSize: 14,
                  height: 1.35,
                ),
              ),
            ),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: isChecking ? null : onGetDirection,
              icon: isChecking
                  ? const SizedBox.square(
                      dimension: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.my_location_rounded, size: 20),
              label: Text(
                isChecking
                    ? context.loc.waitingForLocation
                    : context.loc.grantLocationPermission,
              ),
              style: FilledButton.styleFrom(
                backgroundColor: HubColors.sagePrimary,
                foregroundColor: Colors.white,
                minimumSize: const Size(0, 42),
                padding: const EdgeInsets.symmetric(horizontal: 24),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(HubSpacing.radiusMd),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _LiveQiblaCompass extends ConsumerStatefulWidget {
  const _LiveQiblaCompass();

  @override
  ConsumerState<_LiveQiblaCompass> createState() => _LiveQiblaCompassState();
}

class _LiveQiblaCompassState extends ConsumerState<_LiveQiblaCompass> {
  static double? _lastKnownHeading;

  StreamSubscription<dynamic>? _subscription;
  double _heading = 0;
  double _qiblahAngle = 0;
  bool _hasData = false;
  bool _wasAligned = false;

  @override
  void initState() {
    super.initState();
    _syncGeometryFromLocation();
    _startListening();
  }

  void _syncGeometryFromLocation() {
    final location = ref.read(userLocationNotifierProvider);
    final bearing = location != null
        ? QiblaMath.qiblaBearing(location.latitude, location.longitude)
        : 0.0;
    if (_lastKnownHeading != null && !_hasData) {
      _heading = _lastKnownHeading!;
      _hasData = true;
    }
    _qiblahAngle = QiblaMath.normalizeAngle(_heading + (360 - bearing));
  }

  void _applyReading(double rawHeading, {double? explicitQiblah}) {
    final normalizedHeading = QiblaMath.normalizeAngle(rawHeading);
    final location = ref.read(userLocationNotifierProvider);
    final bearing = location != null
        ? QiblaMath.qiblaBearing(location.latitude, location.longitude)
        : 0.0;
    final rawQiblah = explicitQiblah != null
        ? QiblaMath.normalizeAngle(explicitQiblah)
        : QiblaMath.normalizeAngle(normalizedHeading + (360 - bearing));

    if (!_hasData) {
      _heading = normalizedHeading;
      _qiblahAngle = rawQiblah;
      _hasData = true;
    } else {
      // Smooth damping: 0.40 gives instant responsiveness while filtering sensor micro-jitter
      _heading = QiblaMath.lerpAngle(_heading, normalizedHeading, 0.40);
      _qiblahAngle = QiblaMath.lerpAngle(_qiblahAngle, rawQiblah, 0.40);
    }
    _lastKnownHeading = _heading;

    final alignment = QiblaAlignment.fromAngle(_qiblahAngle);
    if (alignment.isAligned && !_wasAligned) {
      HapticFeedback.mediumImpact();
    }
    _wasAligned = alignment.isAligned;

    if (mounted) setState(() {});
  }

  void _startListening() {
    _subscription?.cancel();
    Stream<double?>? headingStream;
    try {
      headingStream = ref.read(qiblaHeadingStreamProvider);
    } catch (_) {
      headingStream = null;
    }

    if (headingStream != null) {
      _subscription = headingStream.listen(
        (heading) {
          if (!mounted || heading == null) return;
          _applyReading(heading);
        },
        onError: (_) => _fallbackToQiblahStream(),
      );
    } else if (!Platform.environment.containsKey('FLUTTER_TEST')) {
      _fallbackToQiblahStream();
    }
  }

  void _fallbackToQiblahStream() {
    _subscription?.cancel();
    try {
      _subscription = FlutterQiblah.qiblahStream.listen(
        (direction) {
          if (!mounted) return;
          _applyReading(
            direction.direction,
            explicitQiblah: direction.qiblah,
          );
        },
        onError: (_) {},
      );
    } catch (_) {
      // Ignore sensor stream attachment errors on unsupported environments.
    }
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final palette = SettingsPalette.of(context);
    final location = ref.watch(userLocationNotifierProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isUrdu = Localizations.localeOf(context).languageCode == 'ur';

    ref.listen<UserLocation?>(userLocationNotifierProvider, (prev, next) {
      if (prev != next) {
        _syncGeometryFromLocation();
        _startListening();
      }
    });

    final alignment = _hasData ? QiblaAlignment.fromAngle(_qiblahAngle) : null;
    final isAligned = alignment?.isAligned ?? false;
    final instruction = alignment != null
        ? _instruction(context, alignment)
        : (isUrdu ? 'قبلہ رخ حاصل کیا جا رہا ہے...' : 'Calibrating heading...');

    return LayoutBuilder(
      builder: (context, constraints) {
        final availableHeight = constraints.maxHeight;
        // Dynamically scaled diameter so all 4 metrics cards fit on screen without being cut off
        final widthBound = (constraints.maxWidth - 40).clamp(160.0, 260.0);
        final heightBound = (availableHeight * 0.44).clamp(160.0, 250.0);
        final diameter = math.min(widthBound, heightBound);

        return SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: availableHeight),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                const SizedBox(height: HubSpacing.xs),

                // Direction Guidance Banner (rendered on frame 0 to prevent spinner blanking)
                Semantics(
                  liveRegion: true,
                  label: instruction,
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 300),
                    curve: Curves.easeOutCubic,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 18,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: isAligned
                          ? HubColors.sagePrimary.withValues(alpha: isDark ? 0.25 : 0.12)
                          : (isDark
                              ? Colors.white.withValues(alpha: 0.05)
                              : Colors.black.withValues(alpha: 0.04)),
                      borderRadius: BorderRadius.circular(HubSpacing.radiusCard),
                      border: Border.all(
                        color: isAligned
                            ? HubColors.sagePrimary
                            : HubColors.border(isDark),
                        width: isAligned ? 1.5 : 1.0,
                      ),
                      boxShadow: isAligned
                          ? [
                              BoxShadow(
                                color: HubColors.sagePrimary.withValues(alpha: 0.25),
                                blurRadius: 12,
                                offset: const Offset(0, 2),
                              ),
                            ]
                          : null,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          alignment == null
                              ? Icons.explore_outlined
                              : (isAligned
                                  ? Icons.check_circle_rounded
                                  : (alignment.direction ==
                                          QiblaTurnDirection.left
                                      ? Icons.rotate_left_rounded
                                      : Icons.rotate_right_rounded)),
                          size: 18,
                          color: isAligned
                              ? HubColors.sagePrimary
                              : (isDark
                                  ? HubColors.darkTextSecondary
                                  : HubColors.lightTextSecondary),
                        ),
                        const SizedBox(width: 8),
                        AnimatedDefaultTextStyle(
                          duration: const Duration(milliseconds: 220),
                          style: TextStyle(
                            color: isAligned
                                ? (isDark ? Colors.white : HubColors.sagePrimary)
                                : palette.title,
                            fontFamily: localizedFontFamily(context),
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                          ),
                          child: Text(instruction, textAlign: TextAlign.center),
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: HubSpacing.xs),

                // Astrolabe Dial Canvas
                RepaintBoundary(
                  child: QiblaCompassDial(
                    size: diameter,
                    heading: _heading,
                    qiblahAngle: _qiblahAngle,
                    palette: palette,
                  ),
                ),

                const SizedBox(height: HubSpacing.sm),

                // 2x2 Sacred Metrics Grid
                QiblaMetricsGrid(
                  location: location,
                  heading: _heading,
                  isAligned: isAligned,
                  hasHeading: _hasData,
                ),

                const SizedBox(height: HubSpacing.xs),
              ],
            ),
          ),
        );
      },
    );
  }
}

String _instruction(BuildContext context, QiblaAlignment alignment) {
  return switch (alignment.direction) {
    QiblaTurnDirection.aligned => context.loc.qiblaFacing,
    QiblaTurnDirection.left => context.loc.qiblaTurnLeft(alignment.degrees),
    QiblaTurnDirection.right => context.loc.qiblaTurnRight(alignment.degrees),
  };
}

/// The Authentic Islamic Astrolabe Compass Dial.
/// Combines a rich custom painted brass & emerald dial with cardinal markers
/// and the Holy Ka'bah medallion pointer.
class QiblaCompassDial extends StatelessWidget {
  const QiblaCompassDial({
    super.key,
    required this.size,
    required this.heading,
    required this.qiblahAngle,
    required this.palette,
    this.showQiblaMarker = true,
  });

  final double size;
  final double heading;
  final double qiblahAngle;
  final SettingsPalette palette;
  final bool showQiblaMarker;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final alignment = QiblaAlignment.fromAngle(qiblahAngle);
    final markerAngle = -_normalizeAngle(qiblahAngle) * math.pi / 180;
    final markerRadius = size / 2 - 16;

    final tickColor = isDark ? HubColors.goldSoft : HubColors.goldAccent;
    final primaryRoseColor = isDark ? Colors.white : HubColors.sagePrimary;

    return SizedBox.square(
      dimension: size,
      child: Stack(
        alignment: Alignment.center,
        clipBehavior: Clip.none,
        children: [
          // Authentic Astrolabe Graduation Rings & Rose CustomPainter
          CustomPaint(
            size: Size.square(size),
            painter: _AstrolabeCompassPainter(
              heading: heading,
              isAligned: alignment.isAligned,
              tickColor: tickColor,
              roseColor: primaryRoseColor,
              isDark: isDark,
            ),
          ),

          // Cardinal Point Labels (N, E, S, W) - Text widgets for accessibility & tests
          for (final cardinal in _cardinals)
            _CardinalLabel(
              size: size,
              heading: heading,
              cardinal: cardinal,
              color: cardinal.label == 'N'
                  ? HubColors.goldAccent
                  : palette.title,
            ),

          // Center Astrolabe Pivot / Reticle
          _AstrolabePivot(
            size: size * 0.16,
            isAligned: alignment.isAligned,
            isDark: isDark,
          ),

          // Ka'bah Medallion Beacon Pointer
          if (showQiblaMarker)
            Transform.translate(
              offset: Offset(
                math.sin(markerAngle) * markerRadius,
                -math.cos(markerAngle) * markerRadius,
              ),
              child: Container(
                width: size * 0.165,
                height: size * 0.165,
                decoration: BoxDecoration(
                  color: alignment.isAligned
                      ? HubColors.sagePrimary
                      : (isDark ? const Color(0xFF1E3830) : const Color(0xFF0F5A47)),
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: HubColors.goldAccent,
                    width: 1.5,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: (alignment.isAligned
                              ? HubColors.sagePrimary
                              : HubColors.goldAccent)
                          .withValues(alpha: alignment.isAligned ? 0.5 : 0.25),
                      blurRadius: alignment.isAligned ? 12 : 6,
                      spreadRadius: alignment.isAligned ? 2 : 0,
                    ),
                  ],
                ),
                alignment: Alignment.center,
                child: Icon(
                  FlutterIslamicIcons.solidKaaba,
                  color: HubColors.goldSoft,
                  size: size * 0.08,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _Cardinal {
  const _Cardinal(this.label, this.bearing);

  final String label;
  final double bearing;
}

const _cardinals = [
  _Cardinal('N', 0),
  _Cardinal('E', 90),
  _Cardinal('S', 180),
  _Cardinal('W', 270),
];

class _CardinalLabel extends StatelessWidget {
  const _CardinalLabel({
    required this.size,
    required this.heading,
    required this.cardinal,
    required this.color,
  });

  final double size;
  final double heading;
  final _Cardinal cardinal;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final angle = _normalizeAngle(cardinal.bearing - heading) * math.pi / 180;
    final radius = size * 0.32;
    final labelSize = size * 0.095;

    final isNorth = cardinal.label == 'N';

    return Transform.translate(
      offset: Offset(math.sin(angle) * radius, -math.cos(angle) * radius),
      child: SizedBox.square(
        dimension: labelSize,
        child: Center(
          child: Text(
            cardinal.label,
            style: TextStyle(
              color: color,
              fontFamily: 'Urbanist',
              fontSize: size * (isNorth ? 0.058 : 0.050),
              fontWeight: isNorth ? FontWeight.w800 : FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }
}

class _AstrolabePivot extends StatelessWidget {
  const _AstrolabePivot({
    required this.size,
    required this.isAligned,
    required this.isDark,
  });

  final double size;
  final bool isAligned;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF14241F) : const Color(0xFFF5FAF7),
        shape: BoxShape.circle,
        border: Border.all(
          color: isAligned ? HubColors.sagePrimary : HubColors.goldAccent,
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.15),
            blurRadius: 6,
          ),
        ],
      ),
      alignment: Alignment.center,
      child: Container(
        width: size * 0.45,
        height: size * 0.45,
        decoration: BoxDecoration(
          color: isAligned ? HubColors.sagePrimary : HubColors.goldAccent,
          shape: BoxShape.circle,
        ),
      ),
    );
  }
}

/// Authentic Islamic Astrolabe CustomPainter.
/// Draws:
/// - Outer brass graduation ring with 72 ticks (30° major, 10° medium, 5° minor)
/// - Inner ornamental concentric circles
/// - Rotating 8-point geometric compass rose
/// - Celestial alignment aura when aligned
class _AstrolabeCompassPainter extends CustomPainter {
  const _AstrolabeCompassPainter({
    required this.heading,
    required this.isAligned,
    required this.tickColor,
    required this.roseColor,
    required this.isDark,
  });

  final double heading;
  final bool isAligned;
  final Color tickColor;
  final Color roseColor;
  final bool isDark;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final outerRadius = size.shortestSide / 2 - 16;
    final innerRadius = outerRadius - 16;

    // 1. Subtle Background Dial Disc
    final dialBgPaint = Paint()
      ..color = isDark
          ? const Color(0xFF0F1B17).withValues(alpha: 0.85)
          : const Color(0xFFF9FCFA).withValues(alpha: 0.9)
      ..style = PaintingStyle.fill;
    canvas.drawCircle(center, outerRadius + 8, dialBgPaint);

    // 2. Alignment Aura Glow if locked onto Qibla
    if (isAligned) {
      final glowPaint = Paint()
        ..color = HubColors.sagePrimary.withValues(alpha: isDark ? 0.28 : 0.18)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 14
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 10);
      canvas.drawCircle(center, outerRadius, glowPaint);
    }

    // 3. Dual Concentric Graduation Rings
    final rimPaint = Paint()
      ..color = tickColor.withValues(alpha: isDark ? 0.4 : 0.35)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0;
    canvas.drawCircle(center, outerRadius, rimPaint);
    canvas.drawCircle(center, innerRadius, rimPaint);

    // 4. Subtle Inner Astrolabe Inlay Ring
    final inlayPaint = Paint()
      ..color = isDark
          ? Colors.white.withValues(alpha: 0.04)
          : Colors.black.withValues(alpha: 0.03)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.8;
    canvas.drawCircle(center, outerRadius * 0.58, inlayPaint);

    // 5. 72 Graduation Ticks (Degrees relative to device)
    final tickPaint = Paint()
      ..color = tickColor
      ..strokeCap = StrokeCap.round;

    for (var i = 0; i < 72; i++) {
      final deg = i * 5;
      final rad = deg * math.pi / 180;
      final isMajor = i % 6 == 0; // Every 30 degrees
      final isMedium = i % 2 == 0; // Every 10 degrees

      final tickLen = isMajor ? 13.0 : (isMedium ? 8.5 : 5.0);
      tickPaint.strokeWidth = isMajor ? 2.0 : (isMedium ? 1.2 : 0.8);
      tickPaint.color = isMajor
          ? tickColor
          : (isMedium
              ? tickColor.withValues(alpha: 0.75)
              : tickColor.withValues(alpha: 0.4));

      final outer = Offset(
        center.dx + math.sin(rad) * outerRadius,
        center.dy - math.cos(rad) * outerRadius,
      );
      final inner = Offset(
        center.dx + math.sin(rad) * (outerRadius - tickLen),
        center.dy - math.cos(rad) * (outerRadius - tickLen),
      );
      canvas.drawLine(inner, outer, tickPaint);
    }

    // 6. Rotating 8-Point Geometric Compass Rose
    // Heading rotates the rose so North aligns with actual magnetic North
    final roseAngle = -heading * math.pi / 180;
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(roseAngle);

    final roseRadius = outerRadius * 0.52;
    _drawCompassRose(canvas, roseRadius);

    canvas.restore();
  }

  void _drawCompassRose(Canvas canvas, double radius) {
    // 8 points: 4 cardinal (longer), 4 ordinal (shorter)
    final cardinalLen = radius;
    final ordinalLen = radius * 0.65;
    final width = radius * 0.16;

    final northPaint = Paint()
      ..color = HubColors.goldAccent
      ..style = PaintingStyle.fill;
    final northShadowPaint = Paint()
      ..color = HubColors.goldSoft.withValues(alpha: 0.7)
      ..style = PaintingStyle.fill;

    final bodyPaint = Paint()
      ..color = roseColor.withValues(alpha: isDark ? 0.75 : 0.5)
      ..style = PaintingStyle.fill;
    final bodyShadowPaint = Paint()
      ..color = roseColor.withValues(alpha: isDark ? 0.35 : 0.2)
      ..style = PaintingStyle.fill;

    for (var i = 0; i < 8; i++) {
      final isNorth = i == 0;
      final isCardinal = i % 2 == 0;
      final len = isCardinal ? cardinalLen : ordinalLen;

      final pPaint = isNorth ? northPaint : bodyPaint;
      final sPaint = isNorth ? northShadowPaint : bodyShadowPaint;

      // Draw two-toned faceted needle point
      final leftFacet = Path()
        ..moveTo(0, 0)
        ..lineTo(-width * 0.5, 0)
        ..lineTo(0, -len)
        ..close();
      canvas.drawPath(leftFacet, pPaint);

      final rightFacet = Path()
        ..moveTo(0, 0)
        ..lineTo(width * 0.5, 0)
        ..lineTo(0, -len)
        ..close();
      canvas.drawPath(rightFacet, sPaint);

      canvas.rotate(math.pi / 4); // 45 degrees
    }
  }

  @override
  bool shouldRepaint(_AstrolabeCompassPainter oldDelegate) =>
      oldDelegate.heading != heading ||
      oldDelegate.isAligned != isAligned ||
      oldDelegate.tickColor != tickColor ||
      oldDelegate.roseColor != roseColor ||
      oldDelegate.isDark != isDark;
}

double _normalizeAngle(double angle) => ((angle % 360) + 360) % 360;
