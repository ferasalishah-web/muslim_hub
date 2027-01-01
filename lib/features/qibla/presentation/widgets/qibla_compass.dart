import 'dart:async';
import 'dart:io' show Platform;
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_device_compass/flutter_device_compass.dart';
import 'package:flutter_islamic_icons/flutter_islamic_icons.dart';
import 'package:flutter_qiblah_advanced/flutter_qiblah_advanced.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:muslim_hub/core/components/hub_touch_feedback.dart';
import 'package:muslim_hub/core/design_system/hub_design_tokens.dart';
import 'package:muslim_hub/core/theme/app_colors.dart';
import 'package:muslim_hub/core/theme/hub_physics.dart';
import 'package:muslim_hub/core/theme/hub_spacing.dart';
import 'package:muslim_hub/core/typography/localized_font.dart';
import 'package:muslim_hub/data/models/user_location.dart';
import 'package:muslim_hub/data/providers/shared_prefs_provider.dart';
import 'package:muslim_hub/features/prayer_times/application/user_location_notifier.dart';
import 'package:muslim_hub/features/qibla/domain/qibla_math.dart';
import 'package:muslim_hub/features/qibla/presentation/widgets/qibla_horizon_panorama.dart';
import 'package:muslim_hub/features/qibla/presentation/widgets/qibla_metrics_grid.dart';
import 'package:muslim_hub/features/settings/presentation/widgets/settings_palette.dart';
import 'package:muslim_hub/l10n/app_localization_ext.dart';

enum QiblaCompassTemplate {
  astrolabe,
  horizon,
  kiswahGold,
  madinahEmerald,
  minimalist;

  String label({required bool isUrdu}) => switch (this) {
    astrolabe => isUrdu ? 'اصطرلاب' : 'Astrolabe',
    horizon => isUrdu ? 'افقِ کعبہ' : 'Horizon',
    kiswahGold => isUrdu ? 'کسوہ' : 'Kiswah',
    madinahEmerald => isUrdu ? 'مدینہ' : 'Madinah',
    minimalist => isUrdu ? 'سادہ' : 'Minimal',
  };

  Color swatchColor(bool isDark) => switch (this) {
    astrolabe => HubColors.goldAccent,
    horizon => const Color(0xFFD9B45A),
    kiswahGold => const Color(0xFF1A1610),
    madinahEmerald => const Color(0xFF0A4D3C),
    minimalist => isDark ? const Color(0xFFCBD5E1) : const Color(0xFF334155),
  };
}

class QiblaCompassTemplateNotifier extends Notifier<QiblaCompassTemplate> {
  static const _prefKey = 'qibla_compass_template_v1';

  @override
  QiblaCompassTemplate build() {
    try {
      final prefs = ref.watch(sharedPreferencesProvider);
      final saved = prefs.getString(_prefKey);
      return QiblaCompassTemplate.values
              .where((t) => t.name == saved)
              .firstOrNull ??
          QiblaCompassTemplate.astrolabe;
    } catch (_) {
      return QiblaCompassTemplate.astrolabe;
    }
  }

  void select(QiblaCompassTemplate template) {
    if (state == template) return;
    state = template;
    try {
      ref.read(sharedPreferencesProvider).setString(_prefKey, template.name);
    } catch (_) {}
  }
}

final qiblaCompassTemplateProvider =
    NotifierProvider<QiblaCompassTemplateNotifier, QiblaCompassTemplate>(
      QiblaCompassTemplateNotifier.new,
    );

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
                backgroundColor: HubDesignTokens.primaryButtonBg(
                  Theme.of(context).brightness == Brightness.dark,
                ),
                foregroundColor: HubDesignTokens.primaryButtonFg(
                  Theme.of(context).brightness == Brightness.dark,
                ),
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
    final template = ref.watch(qiblaCompassTemplateProvider);
    final instruction = alignment != null
        ? _instruction(context, alignment)
        : (isUrdu ? 'قبلہ رخ حاصل کیا جا رہا ہے...' : 'Calibrating heading...');

    return LayoutBuilder(
      builder: (context, constraints) {
        final availableHeight = constraints.maxHeight;
        // Dynamically scaled diameter so guidance pill, compass, template switcher,
        // and all 4 metric cards fit cleanly on screen with zero bottom cutoff.
        final widthBound = (constraints.maxWidth - 40).clamp(175.0, 268.0);
        final heightBound = (availableHeight * 0.42).clamp(175.0, 260.0);
        final diameter = math.min(widthBound, heightBound);

        return SingleChildScrollView(
          physics: kHubScrollPhysics,
          padding: const EdgeInsets.only(top: 6, bottom: 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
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
                        ? HubColors.goldSurface(isDark)
                        : HubColors.surface(isDark),
                    borderRadius: BorderRadius.circular(HubSpacing.radiusCard),
                    border: Border.all(
                      color: isAligned
                          ? HubColors.goldIcon(isDark)
                          : HubColors.border(isDark),
                      width: isAligned ? 1.4 : 0.9,
                    ),
                    boxShadow: isAligned
                        ? [
                            BoxShadow(
                              color: HubColors.goldAccent.withValues(
                                alpha: isDark ? 0.22 : 0.16,
                              ),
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
                            ? HubColors.goldIcon(isDark)
                            : HubColors.textSecondary(isDark),
                      ),
                      const SizedBox(width: 8),
                      AnimatedDefaultTextStyle(
                        duration: const Duration(milliseconds: 220),
                        style: TextStyle(
                          color: isAligned
                              ? (isDark
                                    ? HubColors.goldSoft
                                    : HubColors.lightTextPrimary)
                              : palette.title,
                          fontFamily: localizedFontFamily(context),
                          fontSize: 14.5,
                          fontWeight: FontWeight.w600,
                        ),
                        child: Text(instruction, textAlign: TextAlign.center),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 10),

              // Bespoke Compass Dial Canvas or Live Kaaba Horizon Panorama
              RepaintBoundary(
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 280),
                  switchInCurve: Curves.easeOutCubic,
                  child: template == QiblaCompassTemplate.horizon
                      ? QiblaHorizonPanorama(
                          key: const ValueKey<QiblaCompassTemplate>(
                            QiblaCompassTemplate.horizon,
                          ),
                          height: (diameter - 52).clamp(168.0, 212.0),
                          heading: _heading,
                          qiblahAngle: _qiblahAngle,
                          palette: palette,
                          isDark: isDark,
                          isUrdu: isUrdu,
                        )
                      : QiblaCompassDial(
                          key: ValueKey<QiblaCompassTemplate>(template),
                          size: diameter,
                          heading: _heading,
                          qiblahAngle: _qiblahAngle,
                          palette: palette,
                          template: template,
                        ),
                ),
              ),

              const SizedBox(height: 10),

              // Compact 4-Template Switcher Strip
              _TemplateSwitcherStrip(
                selected: template,
                isDark: isDark,
                isUrdu: isUrdu,
                onSelect: (t) {
                  HapticFeedback.selectionClick();
                  ref.read(qiblaCompassTemplateProvider.notifier).select(t);
                },
              ),

              const SizedBox(height: 14),

              // 2x2 Sacred Metrics Grid
              QiblaMetricsGrid(
                location: location,
                heading: _heading,
                isAligned: isAligned,
                hasHeading: _hasData,
              ),
            ],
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

class _TemplateSwitcherStrip extends StatelessWidget {
  const _TemplateSwitcherStrip({
    required this.selected,
    required this.isDark,
    required this.isUrdu,
    required this.onSelect,
  });

  final QiblaCompassTemplate selected;
  final bool isDark;
  final bool isUrdu;
  final ValueChanged<QiblaCompassTemplate> onSelect;

  @override
  Widget build(BuildContext context) {
    final accent = HubColors.accentText(isDark);
    return LayoutBuilder(
      builder: (context, constraints) {
        return SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          physics: kHubScrollPhysics,
          padding: const EdgeInsets.symmetric(horizontal: HubSpacing.lg),
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minWidth: (constraints.maxWidth - HubSpacing.lg * 2).clamp(
                0.0,
                double.infinity,
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                for (var i = 0; i < QiblaCompassTemplate.values.length; i++) ...[
                  if (i > 0) const SizedBox(width: 6),
                  Builder(
                    builder: (context) {
                      final t = QiblaCompassTemplate.values[i];
                      final isSelected = t == selected;
                      return HubTouchFeedback(
                        key: ValueKey('qibla_template_${t.name}'),
                        onTap: () => onSelect(t),
                        borderRadius: BorderRadius.circular(999),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 220),
                          curve: Curves.easeOutCubic,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 11,
                            vertical: 7,
                          ),
                          decoration: BoxDecoration(
                            color: isSelected
                                ? accent.withValues(alpha: isDark ? 0.18 : 0.11)
                                : HubColors.surface(isDark),
                            borderRadius: BorderRadius.circular(999),
                            border: Border.all(
                              color: isSelected
                                  ? accent.withValues(alpha: 0.75)
                                  : HubColors.borderSubtle(isDark),
                              width: isSelected ? 1.2 : 0.8,
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                width: 8,
                                height: 8,
                                decoration: BoxDecoration(
                                  color: t.swatchColor(isDark),
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: HubColors.goldAccent.withValues(
                                      alpha: 0.65,
                                    ),
                                    width: 0.8,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 6),
                              Text(
                                t.label(isUrdu: isUrdu),
                                maxLines: 1,
                                softWrap: false,
                                style: TextStyle(
                                  fontFamily: localizedFontFamily(context),
                                  fontSize: 12,
                                  fontWeight: isSelected
                                      ? FontWeight.w700
                                      : FontWeight.w500,
                                  height: isUrdu ? 1.35 : 1.15,
                                  color: isSelected
                                      ? accent
                                      : HubColors.textSecondary(isDark),
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }
}

/// The Authentic Islamic Astrolabe Compass Dial supporting 4 curated templates.
class QiblaCompassDial extends StatelessWidget {
  const QiblaCompassDial({
    super.key,
    required this.size,
    required this.heading,
    required this.qiblahAngle,
    required this.palette,
    this.showQiblaMarker = true,
    this.template = QiblaCompassTemplate.astrolabe,
  });

  final double size;
  final double heading;
  final double qiblahAngle;
  final SettingsPalette palette;
  final bool showQiblaMarker;
  final QiblaCompassTemplate template;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final alignment = QiblaAlignment.fromAngle(qiblahAngle);
    final markerAngle = -_normalizeAngle(qiblahAngle) * math.pi / 180;
    final beaconSize = (size * 0.145).clamp(32.0, 40.0);
    final dialSize = size - beaconSize - 6;
    final markerRadius = (dialSize / 2) + (beaconSize * 0.22);

    final isDarkDial =
        template == QiblaCompassTemplate.kiswahGold ||
        template == QiblaCompassTemplate.madinahEmerald ||
        isDark;

    final tickColor = switch (template) {
      QiblaCompassTemplate.kiswahGold => const Color(0xFFE5B842),
      QiblaCompassTemplate.madinahEmerald => const Color(0xFF6EE7B7),
      QiblaCompassTemplate.minimalist =>
        isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B),
      QiblaCompassTemplate.astrolabe ||
      QiblaCompassTemplate.horizon =>
        isDark ? HubColors.goldSoft : HubColors.goldAccent,
    };

    final primaryRoseColor = switch (template) {
      QiblaCompassTemplate.kiswahGold => const Color(0xFFFDE68A),
      QiblaCompassTemplate.madinahEmerald => const Color(0xFF34D399),
      QiblaCompassTemplate.minimalist =>
        isDark ? Colors.white : const Color(0xFF0F172A),
      QiblaCompassTemplate.astrolabe ||
      QiblaCompassTemplate.horizon =>
        isDark ? Colors.white : HubColors.sagePrimary,
    };

    final cardinalTextColor = isDarkDial
        ? const Color(0xFFE8EFEA)
        : palette.title;
    final northTextColor = switch (template) {
      QiblaCompassTemplate.kiswahGold => const Color(0xFFF5C84C),
      QiblaCompassTemplate.madinahEmerald => const Color(0xFF6EE7B7),
      QiblaCompassTemplate.minimalist => HubColors.sagePrimary,
      QiblaCompassTemplate.astrolabe ||
      QiblaCompassTemplate.horizon => HubColors.goldAccent,
    };

    final beaconBg = switch (template) {
      QiblaCompassTemplate.kiswahGold => const Color(0xFF17130C),
      QiblaCompassTemplate.madinahEmerald => const Color(0xFF0B3B2E),
      QiblaCompassTemplate.minimalist =>
        isDark ? const Color(0xFF1E293B) : const Color(0xFF0F172A),
      QiblaCompassTemplate.astrolabe ||
      QiblaCompassTemplate.horizon =>
        alignment.isAligned
            ? HubColors.sagePrimary
            : (isDark ? const Color(0xFF1E3830) : const Color(0xFF0F5A47)),
    };

    return SizedBox.square(
      dimension: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          CustomPaint(
            size: Size.square(dialSize),
            painter: _AstrolabeCompassPainter(
              heading: heading,
              isAligned: alignment.isAligned,
              tickColor: tickColor,
              roseColor: primaryRoseColor,
              isDark: isDark,
              template: template,
            ),
          ),

          for (final cardinal in _cardinals)
            _CardinalLabel(
              size: dialSize,
              heading: heading,
              cardinal: cardinal,
              color: cardinal.label == 'N' ? northTextColor : cardinalTextColor,
            ),

          _AstrolabePivot(
            size: dialSize * 0.15,
            isAligned: alignment.isAligned,
            isDark: isDarkDial,
            accentColor: northTextColor,
          ),

          if (showQiblaMarker)
            Transform.translate(
              offset: Offset(
                math.sin(markerAngle) * markerRadius,
                -math.cos(markerAngle) * markerRadius,
              ),
              child: Container(
                width: beaconSize,
                height: beaconSize,
                decoration: BoxDecoration(
                  color: alignment.isAligned ? HubColors.sagePrimary : beaconBg,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: template == QiblaCompassTemplate.minimalist
                        ? HubColors.sagePrimary
                        : HubColors.goldAccent,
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
                  color: template == QiblaCompassTemplate.minimalist
                      ? Colors.white
                      : HubColors.goldSoft,
                  size: beaconSize * 0.48,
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
    this.accentColor = HubColors.goldAccent,
  });

  final double size;
  final bool isAligned;
  final bool isDark;
  final Color accentColor;

  @override
  Widget build(BuildContext context) {
    final ringColor = isAligned ? HubColors.sagePrimary : accentColor;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF14241F) : const Color(0xFFF5FAF7),
        shape: BoxShape.circle,
        border: Border.all(color: ringColor, width: 1.5),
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
          color: ringColor,
          shape: BoxShape.circle,
        ),
      ),
    );
  }
}

class _AstrolabeCompassPainter extends CustomPainter {
  const _AstrolabeCompassPainter({
    required this.heading,
    required this.isAligned,
    required this.tickColor,
    required this.roseColor,
    required this.isDark,
    this.template = QiblaCompassTemplate.astrolabe,
  });

  final double heading;
  final bool isAligned;
  final Color tickColor;
  final Color roseColor;
  final bool isDark;
  final QiblaCompassTemplate template;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final outerRadius = size.shortestSide / 2 - 12;
    final innerRadius = outerRadius - 14;
    final discRadius = outerRadius + 6;
    final discRect = Rect.fromCircle(center: center, radius: discRadius);

    // 1. Template-Specific Dial Disc Surface
    final dialBgPaint = Paint()..style = PaintingStyle.fill;
    switch (template) {
      case QiblaCompassTemplate.kiswahGold:
        dialBgPaint.shader = const RadialGradient(
          colors: [Color(0xFF211B11), Color(0xFF0E0C08)],
        ).createShader(discRect);
      case QiblaCompassTemplate.madinahEmerald:
        dialBgPaint.shader = const RadialGradient(
          colors: [Color(0xFF103B2E), Color(0xFF071C16)],
        ).createShader(discRect);
      case QiblaCompassTemplate.minimalist:
        dialBgPaint.color = isDark
            ? const Color(0xFF12151B)
            : const Color(0xFFFFFFFF);
      case QiblaCompassTemplate.astrolabe:
      case QiblaCompassTemplate.horizon:
        dialBgPaint.color = isDark
            ? const Color(0xFF0F1B17).withValues(alpha: 0.9)
            : const Color(0xFFF9FCFA);
    }
    canvas.drawCircle(center, discRadius, dialBgPaint);

    // Subtle outer bezel border for dark/light definition
    canvas.drawCircle(
      center,
      discRadius,
      Paint()
        ..color = tickColor.withValues(
          alpha: template == QiblaCompassTemplate.kiswahGold ? 0.55 : 0.25,
        )
        ..style = PaintingStyle.stroke
        ..strokeWidth = template == QiblaCompassTemplate.minimalist ? 1.0 : 1.4,
    );

    // 2. Alignment Aura Glow if locked onto Qibla
    if (isAligned) {
      final glowRect = Rect.fromCircle(center: center, radius: discRadius + 6);
      final glowPaint = Paint()
        ..shader = RadialGradient(
          colors: [
            HubColors.sagePrimary.withValues(alpha: 0),
            HubColors.sagePrimary.withValues(alpha: isDark ? 0.26 : 0.18),
            HubColors.sagePrimary.withValues(alpha: 0),
          ],
          stops: const [0.75, 0.90, 1.0],
        ).createShader(glowRect);
      canvas.drawCircle(center, discRadius + 6, glowPaint);
    }

    // 3. Concentric Graduation Rings
    final rimPaint = Paint()
      ..color = tickColor.withValues(alpha: 0.35)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.9;
    canvas.drawCircle(center, outerRadius, rimPaint);
    if (template != QiblaCompassTemplate.minimalist) {
      canvas.drawCircle(center, innerRadius, rimPaint);
    }

    // 4. Kiswah / Madinah subtle 8-point Rub el Hizb geometric inlay
    if (template == QiblaCompassTemplate.kiswahGold ||
        template == QiblaCompassTemplate.madinahEmerald) {
      final inlayR = outerRadius * 0.56;
      final half = inlayR * 0.7071;
      final sq = Rect.fromCenter(
        center: center,
        width: half * 2,
        height: half * 2,
      );
      final inlayPaint = Paint()
        ..color = tickColor.withValues(alpha: 0.14)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.9;
      canvas.drawRect(sq, inlayPaint);
      canvas.save();
      canvas.translate(center.dx, center.dy);
      canvas.rotate(math.pi / 4);
      canvas.drawRect(
        Rect.fromCenter(center: Offset.zero, width: half * 2, height: half * 2),
        inlayPaint,
      );
      canvas.restore();
    } else {
      final inlayPaint = Paint()
        ..color = (isDark ? Colors.white : Colors.black).withValues(alpha: 0.05)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.8;
      canvas.drawCircle(center, outerRadius * 0.56, inlayPaint);
    }

    // 5. Graduation Ticks
    final tickPaint = Paint()..strokeCap = StrokeCap.round;
    final tickCount = template == QiblaCompassTemplate.minimalist ? 36 : 72;
    final stepDeg = 360 / tickCount;

    for (var i = 0; i < tickCount; i++) {
      final deg = i * stepDeg;
      final rad = deg * math.pi / 180;
      final isMajor = template == QiblaCompassTemplate.minimalist
          ? i % 3 == 0
          : i % 6 == 0;
      final isMedium = template == QiblaCompassTemplate.minimalist
          ? false
          : i % 2 == 0;

      final tickLen = isMajor ? 11.5 : (isMedium ? 7.5 : 4.5);
      tickPaint.strokeWidth = isMajor ? 1.8 : (isMedium ? 1.1 : 0.75);
      tickPaint.color = isMajor
          ? tickColor
          : (isMedium
                ? tickColor.withValues(alpha: 0.7)
                : tickColor.withValues(alpha: 0.35));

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

    // 6. Rotating Compass Rose or Swiss Razor Needle
    final roseAngle = -heading * math.pi / 180;
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(roseAngle);

    final roseRadius = outerRadius * 0.50;
    if (template == QiblaCompassTemplate.minimalist) {
      _drawMinimalistNeedle(canvas, roseRadius);
    } else {
      _drawCompassRose(canvas, roseRadius);
    }

    canvas.restore();
  }

  void _drawMinimalistNeedle(Canvas canvas, double radius) {
    final northPath = Path()
      ..moveTo(0, -radius * 1.05)
      ..lineTo(5.5, 0)
      ..lineTo(-5.5, 0)
      ..close();
    canvas.drawPath(
      northPath,
      Paint()
        ..color = HubColors.sagePrimary
        ..style = PaintingStyle.fill,
    );

    final southPath = Path()
      ..moveTo(0, radius * 0.88)
      ..lineTo(4.5, 0)
      ..lineTo(-4.5, 0)
      ..close();
    canvas.drawPath(
      southPath,
      Paint()
        ..color = roseColor.withValues(alpha: 0.35)
        ..style = PaintingStyle.fill,
    );
  }

  void _drawCompassRose(Canvas canvas, double radius) {
    final cardinalLen = radius;
    final ordinalLen = radius * 0.65;
    final width = radius * 0.16;

    final northColor = template == QiblaCompassTemplate.madinahEmerald
        ? const Color(0xFF6EE7B7)
        : HubColors.goldAccent;

    final northPaint = Paint()
      ..color = northColor
      ..style = PaintingStyle.fill;
    final northShadowPaint = Paint()
      ..color = northColor.withValues(alpha: 0.65)
      ..style = PaintingStyle.fill;

    final bodyPaint = Paint()
      ..color = roseColor.withValues(alpha: 0.72)
      ..style = PaintingStyle.fill;
    final bodyShadowPaint = Paint()
      ..color = roseColor.withValues(alpha: 0.32)
      ..style = PaintingStyle.fill;

    for (var i = 0; i < 8; i++) {
      final isNorth = i == 0;
      final isCardinal = i % 2 == 0;
      final len = isCardinal ? cardinalLen : ordinalLen;

      final pPaint = isNorth ? northPaint : bodyPaint;
      final sPaint = isNorth ? northShadowPaint : bodyShadowPaint;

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

      canvas.rotate(math.pi / 4);
    }
  }

  @override
  bool shouldRepaint(_AstrolabeCompassPainter oldDelegate) =>
      oldDelegate.heading != heading ||
      oldDelegate.isAligned != isAligned ||
      oldDelegate.tickColor != tickColor ||
      oldDelegate.roseColor != roseColor ||
      oldDelegate.isDark != isDark ||
      oldDelegate.template != template;
}

double _normalizeAngle(double angle) => ((angle % 360) + 360) % 360;
