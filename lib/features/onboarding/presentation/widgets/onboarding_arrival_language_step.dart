import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:muslim_hub/core/components/cards/hub_selection_card.dart';
import 'package:muslim_hub/core/components/hub_segmented_tab_bar.dart';
import 'package:muslim_hub/core/components/scrollable_column.dart';
import 'package:muslim_hub/core/constants/app_branding.dart';
import 'package:muslim_hub/core/design_system/hub_design_system.dart';
import 'package:muslim_hub/core/providers/app_settings_notifier.dart';
import 'package:muslim_hub/core/theme/hub_physics.dart';
import 'package:muslim_hub/core/typography/localized_font.dart';
import 'package:muslim_hub/core/utils/test_environment.dart';
import 'package:muslim_hub/features/settings/presentation/widgets/settings_palette.dart';

/// Step 1: Seamless Welcome Hero (gliding from SplashScreen), illuminated
/// Bismillah, and live Language + Appearance controls in Muslim Hub's Warm
/// Obsidian Ink & Illuminated Antique Gold design language.
class OnboardingWelcomeStep extends ConsumerStatefulWidget {
  const OnboardingWelcomeStep({
    super.key,
    required this.palette,
    required this.isDark,
    required this.isUrdu,
  });

  final SettingsPalette palette;
  final bool isDark;
  final bool isUrdu;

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
    final settings = ref.watch(appSettingsNotifierProvider);
    final isEn = settings.language == AppLanguage.en;
    final isDark = widget.isDark;
    final isUrdu = widget.isUrdu;
    final fontFamily = localizedFontFamily(context);
    final gold = HubColors.goldIcon(isDark);

    final themeIndex = switch (settings.themeMode) {
      ThemeMode.system => 0,
      ThemeMode.light => 1,
      ThemeMode.dark => 2,
    };

    return ScrollableColumn(
      key: const ValueKey('step_welcome'),
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
      physics: kHubScrollPhysics,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // 1. Hero Crest Stage (seamless glide from SplashScreen)
        SizedBox(
          height: 146,
          child: Center(
            child: AnimatedBuilder(
              animation: _haloController,
              builder: (_, child) {
                final scale = 0.95 + (_haloController.value * 0.06);
                return Stack(
                  alignment: Alignment.center,
                  children: [
                    Transform.scale(
                      scale: scale,
                      child: Container(
                        width: 142,
                        height: 142,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: RadialGradient(
                            colors: [
                              HubColors.goldAccent.withValues(
                                alpha: isDark ? 0.20 : 0.14,
                              ),
                              HubColors.goldAccent.withValues(alpha: 0.0),
                            ],
                          ),
                        ),
                      ),
                    ),
                    Container(
                      width: 108,
                      height: 108,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: HubColors.goldBorder(isDark),
                          width: 1.0,
                        ),
                      ),
                    ),
                    child!,
                  ],
                );
              },
              child: Hero(
                tag: 'muslim_hub_emblem',
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(22),
                    border: Border.all(
                      color: HubColors.goldBorder(isDark),
                      width: 1.0,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(
                          alpha: isDark ? 0.36 : 0.10,
                        ),
                        blurRadius: 20,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(21),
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
        ),

        // 2. Quiet Illuminated Bismillah in DigitalKhattIndoPak
        Center(
          child: Directionality(
            textDirection: TextDirection.rtl,
            child: Text(
              'بِسْمِ اللّٰهِ الرَّحْمٰنِ الرَّحِيْمِ',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: HubTypography.arabicFontFamily,
                fontFamilyFallback: HubTypography.arabicFontFallback,
                fontSize: 19,
                height: 1.6,
                color: gold,
              ),
            ),
          ),
        ),
        const SizedBox(height: 8),

        // 3. Editorial Headline & Concise Promise
        Text(
          isUrdu ? 'مسلم ہب میں خوش آمدید' : 'Welcome to Muslim Hub',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontFamily: fontFamily,
            fontSize: isUrdu ? 26 : 26,
            fontWeight: FontWeight.w800,
            letterSpacing: isUrdu ? 0 : -0.45,
            height: isUrdu ? 1.4 : 1.15,
            color: HubColors.textPrimary(isDark),
          ),
        ),
        const SizedBox(height: 6),
        Text(
          isUrdu
              ? 'نماز، قرآن، قبلہ اور اذکار کا پرسکون روزمرہ ساتھی'
              : 'Your calm daily sanctuary for Prayer, Quran & Dhikr.',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontFamily: fontFamily,
            fontSize: 13.5,
            height: isUrdu ? 1.5 : 1.4,
            color: HubColors.textSecondary(isDark),
          ),
        ),
        const SizedBox(height: 22),

        // 4. Live Language Selector (English / اردو)
        HubSectionHeader(
          title: isUrdu ? 'زبان منتخب کریں' : 'Choose Language',
          padding: const EdgeInsets.symmetric(horizontal: 4),
        ),
        const SizedBox(height: HubSpacing.sectionHeaderGap),
        Row(
          children: [
            Expanded(
              child: HubSelectionCard(
                key: const ValueKey('onboarding_lang_en'),
                isSelected: isEn,
                onTap: () {
                  if (!isTestBinding) HapticFeedback.selectionClick();
                  ref
                      .read(appSettingsNotifierProvider.notifier)
                      .setLanguage(AppLanguage.en);
                },
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 13,
                ),
                title: 'English',
                subtitle: 'Default',
                titleFontFamily: 'Urbanist',
                subtitleFontFamily: 'Urbanist',
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: HubSelectionCard(
                key: const ValueKey('onboarding_lang_ur'),
                isSelected: !isEn,
                onTap: () {
                  if (!isTestBinding) HapticFeedback.selectionClick();
                  ref
                      .read(appSettingsNotifierProvider.notifier)
                      .setLanguage(AppLanguage.ur);
                },
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 13,
                ),
                title: 'اردو',
                subtitle: 'Urdu',
                titleFontFamily: urduFontFamily,
                subtitleFontFamily: 'Urbanist',
              ),
            ),
          ],
        ),

        const SizedBox(height: 18),

        // 5. Live Appearance Selector (System / Light / Dark)
        HubSectionHeader(
          title: isUrdu ? 'تھیم کا انداز' : 'Appearance',
          padding: const EdgeInsets.symmetric(horizontal: 4),
        ),
        const SizedBox(height: HubSpacing.sectionHeaderGap),
        HubSegmentedTabBar(
          items: [
            isUrdu ? 'سسٹم' : 'System',
            isUrdu ? 'لائٹ' : 'Light',
            isUrdu ? 'ڈارک' : 'Dark',
          ],
          selectedIndex: themeIndex,
          onTabSelected: (index) {
            if (!isTestBinding) HapticFeedback.selectionClick();
            final mode = switch (index) {
              1 => ThemeMode.light,
              2 => ThemeMode.dark,
              _ => ThemeMode.system,
            };
            ref.read(appSettingsNotifierProvider.notifier).setThemeMode(mode);
          },
        ),
      ],
    );
  }
}
