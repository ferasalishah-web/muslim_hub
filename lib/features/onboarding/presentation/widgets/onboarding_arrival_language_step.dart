import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:muslim_hub/core/components/scrollable_column.dart';
import 'package:muslim_hub/core/constants/app_branding.dart';
import 'package:muslim_hub/core/providers/app_settings_notifier.dart';
import 'package:muslim_hub/core/theme/hub_physics.dart';
import 'package:muslim_hub/core/typography/localized_font.dart';
import 'package:muslim_hub/features/settings/presentation/widgets/settings_palette.dart';

class OnboardingWelcomeStep extends ConsumerStatefulWidget {
  final SettingsPalette palette;
  final bool isDark;
  final bool isUrdu;

  const OnboardingWelcomeStep({
    super.key,
    required this.palette,
    required this.isDark,
    required this.isUrdu,
  });

  @override
  ConsumerState<OnboardingWelcomeStep> createState() =>
      _OnboardingWelcomeStepState();
}

class _OnboardingWelcomeStepState extends ConsumerState<OnboardingWelcomeStep>
    with SingleTickerProviderStateMixin {
  late final AnimationController _haloController;

  @override
  void initState() {
    super.initState();
    _haloController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3400),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _haloController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final language = ref.watch(appSettingsNotifierProvider).language;
    final isEn = language == AppLanguage.en;
    final isDark = widget.isDark;
    final isUrdu = widget.isUrdu;
    final palette = widget.palette;
    final accent = isDark ? const Color(0xFF34D399) : const Color(0xFF047857);

    return ScrollableColumn(
      key: const ValueKey('step_welcome'),
      padding: const EdgeInsets.fromLTRB(24, 12, 24, 16),
      physics: kHubScrollPhysics,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 8),
        // Upper Hero Stage: Breathing halo + Crest
        SizedBox(
          height: 168,
          child: Center(
            child: AnimatedBuilder(
              animation: _haloController,
              builder: (_, child) {
                final scale = 0.94 + (_haloController.value * 0.08);
                return Stack(
                  alignment: Alignment.center,
                  children: [
                    Transform.scale(
                      scale: scale,
                      child: Container(
                        width: 164,
                        height: 164,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: RadialGradient(
                            colors: [
                              accent.withValues(alpha: isDark ? 0.24 : 0.16),
                              accent.withValues(alpha: 0.0),
                            ],
                          ),
                        ),
                      ),
                    ),
                    Container(
                      width: 120,
                      height: 120,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: accent.withValues(alpha: isDark ? 0.22 : 0.16),
                          width: 1,
                        ),
                      ),
                    ),
                    child!,
                  ],
                );
              },
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(22),
                  boxShadow: [
                    BoxShadow(
                      color: accent.withValues(alpha: 0.26),
                      blurRadius: 24,
                      offset: const Offset(0, 10),
                    ),
                  ],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(22),
                  child: Image.asset(
                    AppBranding.appIcon,
                    width: 72,
                    height: 72,
                    fit: BoxFit.cover,
                  ),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 6),

        // Illuminated Bismillah Calligraphic Ornament
        Center(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
            decoration: BoxDecoration(
              color: isDark
                  ? Colors.white.withValues(alpha: 0.04)
                  : Colors.white.withValues(alpha: 0.72),
              borderRadius: BorderRadius.circular(999),
              border: Border.all(
                color: (isDark
                        ? const Color(0xFFD4AF37)
                        : const Color(0xFFB48A2C))
                    .withValues(alpha: 0.30),
              ),
              boxShadow: isDark
                  ? const []
                  : [
                      BoxShadow(
                        color: accent.withValues(alpha: 0.06),
                        blurRadius: 16,
                        offset: const Offset(0, 4),
                      ),
                    ],
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.auto_awesome,
                  size: 11,
                  color: isDark
                      ? const Color(0xFFD4AF37)
                      : const Color(0xFFB48A2C),
                ),
                const SizedBox(width: 10),
                Flexible(
                  child: ShaderMask(
                    shaderCallback: (bounds) => LinearGradient(
                      colors: isDark
                          ? const [
                              Color(0xFF6EE7B7),
                              Color(0xFFF3D078),
                              Color(0xFF6EE7B7),
                            ]
                          : const [
                              Color(0xFF047857),
                              Color(0xFF9A6F18),
                              Color(0xFF047857),
                            ],
                    ).createShader(bounds),
                    child: const Text(
                      'بِسْمِ اللَّهِ الرَّحْمَٰنِ الرَّحِيمِ',
                      textDirection: TextDirection.rtl,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontFamily: 'Kitab',
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                        height: 1.35,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Icon(
                  Icons.auto_awesome,
                  size: 11,
                  color: isDark
                      ? const Color(0xFFD4AF37)
                      : const Color(0xFFB48A2C),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 20),

        // Editorial Lower Copy
        Text(
          isUrdu ? 'خوش آمدید' : 'Welcome to Muslim Hub',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: palette.title,
            fontFamily: localizedFontFamily(context),
            fontSize: 26,
            fontWeight: FontWeight.w800,
            height: isUrdu ? 1.45 : 1.15,
            letterSpacing: isUrdu ? 0 : -0.5,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          isUrdu
              ? 'قرآن، نماز اور قبلہ کے لیے ایک پرسکون اور باوقار ساتھی۔'
              : 'A quiet sanctuary for your daily Quran, prayers & Qibla.',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: palette.subtitle,
            fontFamily: localizedFontFamily(context),
            fontSize: 14.5,
            height: isUrdu ? 1.6 : 1.45,
          ),
        ),
        const SizedBox(height: 28),

        // Clean Segmented Pill Language Switcher (zero radio circles)
        Container(
          padding: const EdgeInsets.all(5),
          decoration: BoxDecoration(
            color: isDark
                ? Colors.white.withValues(alpha: 0.06)
                : Colors.black.withValues(alpha: 0.045),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: isDark
                  ? Colors.white.withValues(alpha: 0.08)
                  : Colors.black.withValues(alpha: 0.06),
            ),
          ),
          child: Row(
            children: [
              Expanded(
                child: _LanguagePill(
                  key: const ValueKey('lang_en'),
                  label: 'English',
                  code: 'EN',
                  selected: isEn,
                  isDark: isDark,
                  accent: accent,
                  onTap: () => ref
                      .read(appSettingsNotifierProvider.notifier)
                      .setLanguage(AppLanguage.en),
                ),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: _LanguagePill(
                  key: const ValueKey('lang_ur'),
                  label: 'اردو',
                  code: 'UR',
                  fontFamily: urduFontFamily,
                  selected: !isEn,
                  isDark: isDark,
                  accent: accent,
                  onTap: () => ref
                      .read(appSettingsNotifierProvider.notifier)
                      .setLanguage(AppLanguage.ur),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _LanguagePill extends StatelessWidget {
  final String label;
  final String code;
  final String? fontFamily;
  final bool selected;
  final bool isDark;
  final Color accent;
  final VoidCallback onTap;

  const _LanguagePill({
    super.key,
    required this.label,
    required this.code,
    this.fontFamily,
    required this.selected,
    required this.isDark,
    required this.accent,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final bg = selected
        ? (isDark ? const Color(0xFF13261F) : Colors.white)
        : Colors.transparent;

    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOutCubic,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 13),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: selected
                ? accent.withValues(alpha: 0.55)
                : Colors.transparent,
            width: 1.2,
          ),
          boxShadow: selected && !isDark
              ? [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.06),
                    blurRadius: 10,
                    offset: const Offset(0, 3),
                  ),
                ]
              : const [],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontFamily: fontFamily ?? localizedFontFamily(context),
                  fontSize: 15,
                  fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
                  color: selected
                      ? accent
                      : (isDark ? Colors.white60 : Colors.black54),
                ),
              ),
            ),
            if (selected) ...[
              const SizedBox(width: 6),
              Icon(Icons.check_circle_rounded, size: 16, color: accent),
            ],
          ],
        ),
      ),
    );
  }
}
