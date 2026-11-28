import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:muslim_hub/core/providers/app_settings_notifier.dart';
import 'package:muslim_hub/core/components/artwork/hub_illustrated_hero.dart';
import 'package:muslim_hub/core/components/cards/hub_selection_card.dart';
import 'package:muslim_hub/core/components/cards/language_flag_badge.dart';
import 'package:muslim_hub/core/components/scrollable_column.dart';
import 'package:muslim_hub/core/constants/app_branding.dart';
import 'package:muslim_hub/core/theme/hub_physics.dart';
import 'package:muslim_hub/core/typography/localized_font.dart';
import 'package:muslim_hub/features/settings/presentation/widgets/settings_palette.dart';

class OnboardingWelcomeStep extends ConsumerWidget {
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
  Widget build(BuildContext context, WidgetRef ref) {
    final language = ref.watch(appSettingsNotifierProvider).language;
    final isEn = language == AppLanguage.en;

    return ScrollableColumn(
      key: const ValueKey('step_welcome'),
      padding: const EdgeInsets.fromLTRB(20, 10, 20, 16),
      physics: kHubScrollPhysics,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        HubIllustratedHero(
          sceneType: HubSceneType.onboardingWelcome,
          borderRadius: 20,
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 22),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: Image.asset(
                  AppBranding.appIcon,
                  width: 58,
                  height: 58,
                  fit: BoxFit.cover,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      AppBranding.appName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontFamily: localizedFontFamily(context),
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                        color: isDark
                            ? const Color(0xFF6EE7B7)
                            : const Color(0xFF047857),
                        letterSpacing: -0.3,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      isUrdu
                          ? 'روحانی سکون اور روزمرہ عبادات کا باوقار ساتھی'
                          : 'A quiet, intentional companion for daily prayers and reflection.',
                      style: TextStyle(
                        fontFamily: localizedFontFamily(context),
                        fontSize: 12.5,
                        height: isUrdu ? 1.55 : 1.35,
                        color: palette.subtitle,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 22),
        Text(
          isUrdu ? 'خوش آمدید' : 'Welcome to Muslim Hub',
          style: TextStyle(
            color: palette.title,
            fontFamily: localizedFontFamily(context),
            fontSize: 24,
            fontWeight: FontWeight.w800,
            height: isUrdu ? 1.5 : 1.2,
            letterSpacing: isUrdu ? 0 : -0.4,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          isUrdu
              ? 'شروع کرنے کے لیے اپنی پسندیدہ زبان منتخب فرمائیں۔'
              : 'Select your preferred language to begin your journey.',
          style: TextStyle(
            color: palette.subtitle,
            fontFamily: localizedFontFamily(context),
            fontSize: 14,
            height: isUrdu ? 1.65 : 1.45,
          ),
        ),
        const SizedBox(height: 18),
        HubSelectionCard(
          key: const ValueKey('lang_en'),
          title: 'English',
          subtitle: 'Clean typography, comprehensive features',
          isSelected: isEn,
          leading: LanguageFlagBadge(
            flag: '🇬🇧',
            languageCode: 'EN',
            isSelected: isEn,
          ),
          onTap: () {
            ref
                .read(appSettingsNotifierProvider.notifier)
                .setLanguage(AppLanguage.en);
          },
        ),
        const SizedBox(height: 10),
        HubSelectionCard(
          key: const ValueKey('lang_ur'),
          title: 'اردو',
          titleFontFamily: urduFontFamily,
          subtitle: 'قومی زبان',
          subtitleFontFamily: urduFontFamily,
          isSelected: !isEn,
          leading: LanguageFlagBadge(
            flag: '🇵🇰',
            languageCode: 'UR',
            isSelected: !isEn,
          ),
          onTap: () {
            ref
                .read(appSettingsNotifierProvider.notifier)
                .setLanguage(AppLanguage.ur);
          },
        ),
      ],
    );
  }
}
