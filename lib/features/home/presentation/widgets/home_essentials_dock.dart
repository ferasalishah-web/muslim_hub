import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:muslim_hub/core/design_system/hub_design_system.dart';
import 'package:muslim_hub/core/navigation/app_routes.dart';
import 'package:muslim_hub/core/navigation/hub_page_route.dart';
import 'package:muslim_hub/core/typography/localized_font.dart';
import 'package:muslim_hub/core/utils/test_environment.dart';
import 'package:muslim_hub/features/qibla/presentation/screens/qibla_screen.dart';

/// Floating Pearl-White 2x4 Essentials Dock that overlaps the bottom edge of
/// `HomeSanctuaryHeader` by `-26px`, providing crisp 1-tap access to core
/// Muslim Hub features in our quiet-luxury Emerald & Warm Gold design language.
class HomeEssentialsDock extends ConsumerWidget {
  const HomeEssentialsDock({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isUrdu = Localizations.localeOf(context).languageCode == 'ur';

    final items = <_DockItem>[
      // Row 1 — Daily Core Worship (5x/day F-Pattern priority)
      _DockItem(
        label: isUrdu ? 'اوقات' : 'Timings',
        icon: HubIcons.mosque,
        onTap: () => Navigator.of(context).pushNamed(AppRoutes.prayerTimes),
      ),
      _DockItem(
        label: isUrdu ? 'قبلہ' : 'Qibla',
        icon: HubIcons.qibla,
        onTap: () => Navigator.of(context).push(
          HubPageRoute<void>(
            builder: (ctx) => QiblaScreen(
              onBack: () => Navigator.of(ctx).pop(),
            ),
          ),
        ),
      ),
      _DockItem(
        label: isUrdu ? 'دعائیں' : 'Duas',
        icon: HubIcons.duas,
        onTap: () => Navigator.of(context).pushNamed(AppRoutes.duas),
      ),
      _DockItem(
        label: isUrdu ? 'تسبیح' : 'Tasbeeh',
        icon: HubIcons.tasbeeh,
        onTap: () => Navigator.of(context).pushNamed(AppRoutes.dhikr),
      ),
      // Row 2 — Guidance, Sacred Names & Islamic Pillars
      _DockItem(
        label: isUrdu ? 'نماز' : 'Namaz',
        icon: HubIcons.sajadah,
        onTap: () =>
            Navigator.of(context).pushNamed(AppRoutes.completeNamazGuide),
      ),
      _DockItem(
        label: isUrdu ? 'اسماء' : 'Asma',
        icon: HubIcons.namesOfAllah,
        onTap: () => Navigator.of(context).pushNamed(AppRoutes.asmaulHusna),
      ),
      _DockItem(
        label: isUrdu ? 'کیلنڈر' : 'Calendar',
        icon: HubIcons.islamicCalendar,
        onTap: () => Navigator.of(context).pushNamed(AppRoutes.hijriCalendar),
      ),
      _DockItem(
        label: isUrdu ? 'زکوٰۃ' : 'Zakat',
        icon: HubIcons.zakat,
        onTap: () => Navigator.of(context).pushNamed(AppRoutes.zakat),
      ),
    ];

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: CustomPaint(
        key: const ValueKey('home-essentials-dock'),
        painter: _SanctuaryCurvedDockPainter(
          fillColor: isDark ? const Color(0xFF161513) : Colors.white,
          borderColor: HubColors.borderSubtle(isDark),
          shadowColor: const Color(
            0xFF12100E,
          ).withValues(alpha: isDark ? 0.42 : 0.08),
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(10, 24, 10, 18),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  for (int i = 0; i < 4; i++)
                    Expanded(
                      child: _DockButton(item: items[i], isDark: isDark),
                    ),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  for (int i = 4; i < 8; i++)
                    Expanded(
                      child: _DockButton(item: items[i], isDark: isDark),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Sculptural Pearl-White dock card with a subtle, organic concave top curve
/// dipping gently across the center between softly rounded shoulders.
class _SanctuaryCurvedDockPainter extends CustomPainter {
  const _SanctuaryCurvedDockPainter({
    required this.fillColor,
    required this.borderColor,
    required this.shadowColor,
  });

  final Color fillColor;
  final Color borderColor;
  final Color shadowColor;

  Path _buildDockPath(Size size) {
    final w = size.width;
    final h = size.height;
    const r = 20.0;
    const dip = 10.5;

    return Path()
      // Start at top-left after corner arc
      ..moveTo(r, 0)
      // Graceful concave dip across the top center
      ..cubicTo(w * 0.30, dip, w * 0.70, dip, w - r, 0)
      // Top-right corner
      ..quadraticBezierTo(w, 0, w, r)
      // Right edge
      ..lineTo(w, h - r)
      // Bottom-right corner
      ..quadraticBezierTo(w, h, w - r, h)
      // Bottom edge
      ..lineTo(r, h)
      // Bottom-left corner
      ..quadraticBezierTo(0, h, 0, h - r)
      // Left edge
      ..lineTo(0, r)
      // Top-left corner
      ..quadraticBezierTo(0, 0, r, 0)
      ..close();
  }

  @override
  void paint(Canvas canvas, Size size) {
    final path = _buildDockPath(size);

    // Soft Emerald-tinted ambient shadow
    canvas.save();
    canvas.translate(0, 8);
    canvas.drawPath(
      path,
      Paint()
        ..color = shadowColor
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 18),
    );
    canvas.restore();

    // Card fill
    canvas.drawPath(path, Paint()..color = fillColor);

    // Delicate hairline border
    canvas.drawPath(
      path,
      Paint()
        ..color = borderColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.75,
    );
  }

  @override
  bool shouldRepaint(covariant _SanctuaryCurvedDockPainter oldDelegate) =>
      oldDelegate.fillColor != fillColor ||
      oldDelegate.borderColor != borderColor ||
      oldDelegate.shadowColor != shadowColor;
}

class _DockItem {
  const _DockItem({
    required this.label,
    required this.icon,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final VoidCallback onTap;
}

class _DockButton extends StatefulWidget {
  const _DockButton({required this.item, required this.isDark});

  final _DockItem item;
  final bool isDark;

  @override
  State<_DockButton> createState() => _DockButtonState();
}

class _DockButtonState extends State<_DockButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final isDark = widget.isDark;
    final isUrdu = Localizations.localeOf(context).languageCode == 'ur';

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: (_) {
        if (!isTestBinding) HapticFeedback.selectionClick();
        setState(() => _pressed = true);
      },
      onTapUp: (_) {
        setState(() => _pressed = false);
        widget.item.onTap();
      },
      onTapCancel: () => setState(() => _pressed = false),
      child: AnimatedScale(
        scale: _pressed ? 0.93 : 1.0,
        duration: const Duration(milliseconds: 140),
        curve: Curves.easeOutCubic,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AnimatedSlide(
              offset: _pressed ? const Offset(0, -0.10) : Offset.zero,
              duration: const Duration(milliseconds: 160),
              curve: Curves.easeOutBack,
              child: HubIconBadge(
                icon: widget.item.icon,
                size: 44,
                iconSize: 21,
                borderRadius: 14,
                pressed: _pressed,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              widget.item.label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: localizedFontFamily(context),
                fontSize: 11.5,
                fontWeight: FontWeight.w600,
                height: isUrdu ? 1.45 : 1.2,
                color: HubColors.textPrimary(isDark),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
