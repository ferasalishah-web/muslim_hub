import 'dart:io' show Platform;
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/widget_previews.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:muslim_hub/core/providers/app_settings_notifier.dart';
import 'package:muslim_hub/data/services/analytics_service.dart';
import 'package:muslim_hub/l10n/app_localization_ext.dart';
import 'package:muslim_hub/features/settings/presentation/widgets/settings_palette.dart';
import 'package:muslim_hub/features/settings/presentation/widgets/settings_picker.dart';

const _themeModes = <ThemeMode>[
  ThemeMode.light,
  ThemeMode.system,
  ThemeMode.dark,
];

String themeModeLabel(BuildContext context, ThemeMode mode) {
  return switch (mode) {
    ThemeMode.light => context.loc.themeModeLight,
    ThemeMode.system => context.loc.themeModeSystem,
    ThemeMode.dark => context.loc.themeModeDark,
  };
}

class ThemeScreen extends ConsumerStatefulWidget {
  const ThemeScreen({super.key});

  @override
  ConsumerState<ThemeScreen> createState() => _ThemeScreenState();
}

class _ThemeScreenState extends ConsumerState<ThemeScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _rippleController;
  Offset? _rippleOrigin;
  Color _rippleColor = Colors.black;

  @override
  void initState() {
    super.initState();
    _rippleController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 580),
    );
  }

  @override
  void dispose() {
    _rippleController.dispose();
    super.dispose();
  }

  void _onSelectTheme(BuildContext tileContext, ThemeMode mode) {
    final currentMode = ref.read(appSettingsNotifierProvider).themeMode;
    if (currentMode != mode &&
        !Platform.environment.containsKey('FLUTTER_TEST') &&
        !MediaQuery.disableAnimationsOf(context)) {
      final box = tileContext.findRenderObject() as RenderBox?;
      final screenBox = context.findRenderObject() as RenderBox?;
      if (box != null && box.hasSize && screenBox != null && screenBox.hasSize) {
        final globalCenter = box.localToGlobal(box.size.center(Offset.zero));
        _rippleOrigin = screenBox.globalToLocal(globalCenter);
      } else {
        _rippleOrigin = null;
      }

      final platformDark =
          MediaQuery.platformBrightnessOf(context) == Brightness.dark;
      final targetIsDark = switch (mode) {
        ThemeMode.dark => true,
        ThemeMode.light => false,
        ThemeMode.system => platformDark,
      };
      _rippleColor = targetIsDark
          ? const Color(0xFF0A0F0D)
          : const Color(0xFFFFFFFF);
      _rippleController.forward(from: 0.0);
    }

    ref.read(appSettingsNotifierProvider.notifier).setThemeMode(mode);
    ref.read(analyticsServiceProvider).logSettingsThemeChanged(mode.name);
  }

  @override
  Widget build(BuildContext context) {
    final selectedMode = ref.watch(appSettingsNotifierProvider).themeMode;

    return Stack(
      children: [
        SettingsPickerScaffold(
          title: context.loc.theme,
          itemCount: _themeModes.length,
          itemBuilder: (context, index, palette) {
            final mode = _themeModes[index];
            return Builder(
              builder: (tileContext) => ThemePickerTile(
                mode: mode,
                title: themeModeLabel(tileContext, mode),
                selected: selectedMode == mode,
                palette: palette,
                onTap: () => _onSelectTheme(tileContext, mode),
              ),
            );
          },
        ),
        Positioned.fill(
          child: IgnorePointer(
            child: AnimatedBuilder(
              animation: _rippleController,
              builder: (context, _) {
                if (!_rippleController.isAnimating &&
                    _rippleController.value == 0.0) {
                  return const SizedBox.shrink();
                }
                return CustomPaint(
                  painter: _ThemeCircleRipplePainter(
                    progress: _rippleController.value,
                    origin: _rippleOrigin,
                    color: _rippleColor,
                  ),
                );
              },
            ),
          ),
        ),
      ],
    );
  }
}

class _ThemeCircleRipplePainter extends CustomPainter {
  const _ThemeCircleRipplePainter({
    required this.progress,
    required this.origin,
    required this.color,
  });

  final double progress;
  final Offset? origin;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    if (progress <= 0.0 || progress >= 1.0) return;

    final center = origin ?? Offset(size.width / 2, size.height / 2);
    final dx = math.max(center.dx, size.width - center.dx);
    final dy = math.max(center.dy, size.height - center.dy);
    final maxRadius = math.sqrt(dx * dx + dy * dy);

    final eased = Curves.easeOutQuart.transform(progress);
    final radius = maxRadius * eased;
    final opacity = progress < 0.35
        ? 0.78
        : 0.78 * (1.0 - ((progress - 0.35) / 0.65));

    final paint = Paint()
      ..color = color.withValues(alpha: opacity.clamp(0.0, 1.0))
      ..style = PaintingStyle.fill;

    canvas.drawCircle(center, radius, paint);

    // Subtle crisp leading edge ring for visual pop
    final ringPaint = Paint()
      ..color = color.withValues(alpha: (opacity * 0.9).clamp(0.0, 1.0))
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5;
    canvas.drawCircle(center, radius, ringPaint);
  }

  @override
  bool shouldRepaint(covariant _ThemeCircleRipplePainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.origin != origin ||
        oldDelegate.color != color;
  }
}

class ThemePickerTile extends StatelessWidget {
  const ThemePickerTile({
    super.key,
    required this.mode,
    required this.title,
    required this.selected,
    required this.palette,
    required this.onTap,
  });

  final ThemeMode mode;
  final String title;
  final bool selected;
  final SettingsPalette palette;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return SettingsPickerTile(
      title: title,
      selected: selected,
      palette: palette,
      onTap: onTap,
    );
  }
}

class ThemeModePreview extends StatelessWidget {
  const ThemeModePreview({super.key, required this.mode});

  final ThemeMode mode;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      excludeSemantics: true,
      child: Container(
        width: 132,
        height: 34,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(7),
          border: Border.all(color: SettingsPalette.of(context).divider),
        ),
        clipBehavior: Clip.antiAlias,
        child: switch (mode) {
          ThemeMode.light => const _MiniThemeLayout(light: true),
          ThemeMode.dark => const _MiniThemeLayout(light: false),
          ThemeMode.system => const Stack(
            fit: StackFit.expand,
            children: [
              ClipRect(
                clipper: _HalfPreviewClipper(leftHalf: true),
                child: _MiniThemeLayout(light: true),
              ),
              ClipRect(
                clipper: _HalfPreviewClipper(leftHalf: false),
                child: _MiniThemeLayout(light: false),
              ),
            ],
          ),
        },
      ),
    );
  }
}

class _HalfPreviewClipper extends CustomClipper<Rect> {
  const _HalfPreviewClipper({required this.leftHalf});

  final bool leftHalf;

  @override
  Rect getClip(Size size) {
    final halfWidth = size.width / 2;
    return Rect.fromLTWH(leftHalf ? 0 : halfWidth, 0, halfWidth, size.height);
  }

  @override
  bool shouldReclip(_HalfPreviewClipper oldClipper) {
    return leftHalf != oldClipper.leftHalf;
  }
}

class _MiniThemeLayout extends StatelessWidget {
  const _MiniThemeLayout({required this.light});

  final bool light;

  @override
  Widget build(BuildContext context) {
    final palette = light ? SettingsPalette.light : SettingsPalette.dark;

    return ColoredBox(
      color: palette.background,
      child: Padding(
        padding: const EdgeInsets.all(4),
        child: Row(
          children: [
            Container(
              width: 39,
              decoration: BoxDecoration(
                color: palette.selectedCard,
                borderRadius: BorderRadius.circular(3),
              ),
              padding: const EdgeInsets.all(4),
              alignment: Alignment.bottomLeft,
              child: Container(width: 19, height: 3, color: palette.accent),
            ),
            const SizedBox(width: 4),
            Expanded(
              child: Column(
                children: [
                  Container(
                    height: 8,
                    decoration: BoxDecoration(
                      color: palette.card,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  const SizedBox(height: 3),
                  Expanded(
                    child: Row(
                      children: List.generate(
                        3,
                        (index) => Expanded(
                          child: Padding(
                            padding: EdgeInsetsDirectional.only(
                              end: index == 2 ? 0 : 3,
                            ),
                            child: DecoratedBox(
                              decoration: BoxDecoration(
                                color: palette.card,
                                borderRadius: BorderRadius.circular(2),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

@Preview(name: 'Theme picker cards', group: 'Settings', size: Size(390, 330))
Widget themePickerCardsPreview() {
  return MaterialApp(
    theme: ThemeData(useMaterial3: true, fontFamily: 'Urbanist'),
    home: Builder(
      builder: (context) {
        final palette = SettingsPalette.of(context);
        return Scaffold(
          backgroundColor: palette.background,
          body: SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  for (final mode in _themeModes) ...[
                    ThemePickerTile(
                      mode: mode,
                      title: switch (mode) {
                        ThemeMode.light => 'Light',
                        ThemeMode.system => 'System',
                        ThemeMode.dark => 'Dark',
                      },
                      selected: mode == ThemeMode.system,
                      palette: palette,
                      onTap: () {},
                    ),
                    if (mode != _themeModes.last) const SizedBox(height: 12),
                  ],
                ],
              ),
            ),
          ),
        );
      },
    ),
  );
}
