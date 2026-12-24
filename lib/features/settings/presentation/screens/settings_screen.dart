import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:muslim_hub/core/design_system/hub_design_system.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:muslim_hub/core/providers/app_settings_notifier.dart';
import 'package:muslim_hub/core/navigation/analytics_screen_names.dart';
import 'package:muslim_hub/core/navigation/app_routes.dart';
import 'package:muslim_hub/core/navigation/hub_page_route.dart';
import 'package:muslim_hub/core/providers/core_providers.dart';
import 'package:muslim_hub/data/models/user_location.dart';
import 'package:muslim_hub/data/providers/shared_prefs_provider.dart';
import 'package:muslim_hub/data/services/analytics_service.dart';
import 'package:muslim_hub/l10n/app_localization_ext.dart';
import 'package:muslim_hub/features/calendar/presentation/widgets/ramadan_setup_sheet.dart';
import 'package:muslim_hub/features/settings/presentation/screens/language_screen.dart';
import 'package:muslim_hub/features/prayer_times/presentation/screens/location_screen.dart';
import 'package:muslim_hub/features/settings/presentation/widgets/settings_palette.dart';
import 'package:muslim_hub/features/settings/presentation/widgets/settings_picker.dart';
import 'package:muslim_hub/features/settings/presentation/widgets/settings_picker_sheets.dart';
import 'package:muslim_hub/features/settings/presentation/screens/theme_screen.dart';
import 'package:muslim_hub/features/prayer_times/application/prayer_times_settings.dart';
import 'package:muslim_hub/features/prayer_times/presentation/screens/prayer_notification_settings_screen.dart';
import 'package:muslim_hub/features/prayer_times/application/user_location_notifier.dart';
import 'package:muslim_hub/features/quran/application/quran_audio_controller.dart';
import 'package:muslim_hub/features/quran/presentation/widgets/quran_player_layout.dart';
import 'package:muslim_hub/core/components/motion/hub_overscroll_elastic.dart';
import 'package:muslim_hub/core/components/motion/hub_staggered_entrance.dart';
import 'package:muslim_hub/core/theme/hub_physics.dart';
import 'package:muslim_hub/features/settings/presentation/widgets/settings_share_hero_card.dart';
import 'package:url_launcher/url_launcher.dart';

class _HapticFeedbackNotifier extends Notifier<bool> {
  @override
  bool build() {
    return ref.watch(sharedPreferencesProvider).getBool('haptic_feedback_enabled') ?? true;
  }

  Future<void> setEnabled(bool value) async {
    await ref.read(sharedPreferencesProvider).setBool('haptic_feedback_enabled', value);
    state = value;
  }
}

final _hapticFeedbackProvider =
    NotifierProvider<_HapticFeedbackNotifier, bool>(_HapticFeedbackNotifier.new);

/// Builds a clean RFC-6068 `mailto:` URI using `%20` percent-encoding (never `+`)
/// and warm humanized subject/body text free of dashes or plus signs.
Uri buildFeedbackEmailUri({
  required bool isUrdu,
  required String appVersion,
}) {
  final cleanVersion = appVersion.replaceAll(RegExp(r'[+\-–—]'), '.').trim();
  final subject = isUrdu
      ? 'مسلم ہب کے بارے میں رائے اور تجاویز'
      : 'Feedback & Suggestions for Muslim Hub';
  final body = isUrdu
      ? 'السلام علیکم مسلم ہب ٹیم،\n\n'
          'میں ایپ کو مزید بہتر بنانے کے لیے اپنی رائے شیئر کرنا چاہتا ہوں:\n\n'
          'مجھے ایپ میں سب سے زیادہ یہ پسند آیا:\n\n\n'
          'اس چیز کو مزید بہتر بنایا جا سکتا ہے:\n\n\n'
          'مسلم ہب ایپ سے ارسال کردہ (ورژن $cleanVersion)'
      : 'Assalamu Alaikum Muslim Hub Team,\n\n'
          'I would love to share some thoughts to help improve Muslim Hub:\n\n'
          'What I enjoy most:\n\n\n'
          'What could be even better:\n\n\n'
          'Sent from Muslim Hub (App Version $cleanVersion)';
  return Uri.parse(
    'mailto:ferasalishah@gmail.com'
    '?subject=${Uri.encodeComponent(subject)}'
    '&body=${Uri.encodeComponent(body)}',
  );
}

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key, this.onBack});

  final VoidCallback? onBack;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final playerVisible = ref.watch(
      quranAudioControllerProvider.select((state) => state.isVisible),
    );
    final palette = SettingsPalette.of(context);
    final analyticsService = ref.watch(analyticsServiceProvider);
    final settingsState = ref.watch(appSettingsNotifierProvider);
    final language = settingsState.language;
    final prayerSettings = ref.watch(prayerTimesSettingsNotifierProvider);
    final packageInfo = ref.watch(packageInfoProvider);
    final selectedLanguageId = ref.watch(selectedLanguageIdProvider);
    final userLocation = ref.watch(userLocationNotifierProvider);
    final hapticEnabled = ref.watch(_hapticFeedbackProvider);

    final sections = <(String, List<_SettingsCardData>)>[
      (
        context.loc.general,
        [
          _SettingsCardData(
            icon: HubIcons.language,
            title: context.loc.language,
            value:
                languageLabelFor(context, selectedLanguageId) ??
                switch (language) {
                  AppLanguage.en => context.loc.languageEnglish,
                  AppLanguage.ur => context.loc.languageUrdu,
                },
            onTap: () {
              analyticsService.logSettingsLanguageScreenOpened();
              showLanguageSheet(context);
            },
          ),
          _SettingsCardData(
            icon: HubIcons.location,
            title: context.loc.location,
            value: _locationLabel(context, userLocation),
            disableSubtitleTextScaling: true,
            onTap: () {
              analyticsService.logSettingsLocationScreenOpened();
              Navigator.of(context).push(
                HubPageRoute<void>(
                  settings: const RouteSettings(
                    name: AnalyticsScreenNames.location,
                  ),
                  builder: (context) => const LocationScreen(),
                ),
              );
            },
          ),
          _SettingsCardData(
            icon: HubIcons.theme,
            title: context.loc.appTheme,
            value: themeModeLabel(context, settingsState.themeMode),
            onTap: () {
              analyticsService.logSettingsThemeScreenOpened();
              showThemeSheet(context);
            },
          ),
          _SettingsCardData(
            icon: HubIcons.haptics,
            title: language == AppLanguage.ur ? 'ٹچ وائبریشن' : 'Haptic Feedback',
            subtitle: language == AppLanguage.ur
                ? 'بٹنز اور تسبیح پر ہلکا وائبریشن'
                : 'Tactile vibration on taps & Dhikr',
            switchValue: hapticEnabled,
            onSwitchChanged: (val) =>
                ref.read(_hapticFeedbackProvider.notifier).setEnabled(val),
          ),
        ],
      ),
      (
        language == AppLanguage.ur ? 'نماز' : 'Prayer',
        [
          _SettingsCardData(
            icon: HubIcons.calculationMethod,
            title: context.loc.calculationMethod,
            value: prayerSettings.prayerCalcMethod.getLabel(context),
            onTap: () {
              analyticsService.logSettingsCalculationScreenOpened();
              showCalculationMethodSheet(context);
            },
          ),
          _SettingsCardData(
            icon: HubIcons.kaaba,
            title: context.loc.juristicMethod,
            value: prayerSettings.asrCalculationMethod.getLabel(context),
            onTap: () {
              analyticsService.logSettingsJuristicScreenOpened();
              showJuristicMethodSheet(context);
            },
          ),
          _SettingsCardData(
            icon: HubIcons.location,
            title: context.loc.highLatitudeRule,
            value: prayerSettings.highLatitudeAdjustment.getLabel(context),
            onTap: () => showHighLatitudeRuleSheet(context),
          ),
          _SettingsCardData(
            icon: HubIcons.calendar,
            title: context.loc.hijriCorrection,
            value: settingsState.hijriCorrection.getLabel(context),
            onTap: () {
              analyticsService.logSettingsHijriCorrectionScreenOpened();
              showHijriCorrectionSheet(context);
            },
          ),
          _SettingsCardData(
            icon: HubIcons.timings,
            title: context.loc.timeFormat,
            value: prayerSettings.timeFormat.getLabel(context),
            onTap: () => showTimeFormatSheet(context),
          ),
          _SettingsCardData(
            icon: HubIcons.ramadan,
            title: language == AppLanguage.ur
                ? 'رمضان کی تیاری'
                : 'Ramadan Setup',
            subtitle: language == AppLanguage.ur
                ? 'سحری، افطار اور کیلنڈر کی ترتیب'
                : 'Suhoor, Iftar and calendar preferences',
            onTap: () => showRamadanSetupSheet(context),
          ),
          _SettingsCardData(
            icon: HubIcons.notifications,
            title: context.loc.notification,
            subtitle: language == AppLanguage.ur
                ? 'نماز کی یاددہانی اور اطلاع کی ترتیب'
                : 'Prayer reminders and alert sounds',
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                settings: const RouteSettings(
                  name: AnalyticsScreenNames.prayerNotificationSettings,
                ),
                builder: (context) => const PrayerNotificationSettingsScreen(),
              ),
            ),
          ),
        ],
      ),
      (
        context.loc.quran,
        [
          _SettingsCardData(
            icon: HubIcons.quran,
            title: context.loc.quranViewSettings,
            subtitle: language == AppLanguage.ur
                ? 'خط، سائز، ترجمہ اور تلاوت کی ترتیبات'
                : 'Script, font size, translation & recitation',
            onTap: () {
              Navigator.of(context).pushNamed(AppRoutes.quranViewSettings);
            },
          ),
        ],
      ),
      (
        language == AppLanguage.ur ? 'اسٹوریج' : 'Storage',
        [
          _SettingsCardData(
            icon: HubIcons.clearCache,
            title: language == AppLanguage.ur ? 'کیشے صاف کریں' : 'Clear Cache',
            subtitle: language == AppLanguage.ur
                ? 'عارضی فائلیں اور آڈیو کیشے صاف کریں'
                : 'Clear cached Quran audio to free storage',
            onTap: () => showClearCacheSheet(context),
          ),
        ],
      ),
      (
        language == AppLanguage.ur ? 'معاونت' : 'Support',
        [
          _SettingsCardData(
            icon: HubIcons.feedback,
            title: language == AppLanguage.ur ? 'رائے اور تجاویز' : 'Feedback',
            subtitle: 'ferasalishah@gmail.com',
            onTap: () async {
              analyticsService.logSettingsFeedbackTapped();
              final emailUri = buildFeedbackEmailUri(
                isUrdu: language == AppLanguage.ur,
                appVersion: packageInfo.version,
              );
              await launchUrl(emailUri, mode: LaunchMode.externalApplication);
            },
          ),
          _SettingsCardData(
            icon: HubIcons.privacy,
            title: context.loc.privacyPolicy,
            subtitle: 'smartailabs.site/privacy-policy',
            onTap: () async {
              final privacyUri = Uri.parse('https://smartailabs.site/privacy-policy/');
              await launchUrl(privacyUri, mode: LaunchMode.externalApplication);
            },
          ),
          _SettingsCardData(
            icon: HubIcons.rate,
            title: context.loc.rateThisApp,
            subtitle: context.loc.rateThisAppSubtitle,
            onTap: () => showRateAppSheet(context),
          ),
          _SettingsCardData(
            icon: HubIcons.credits,
            title: language == AppLanguage.ur ? 'کریڈٹس' : 'Credits',
            subtitle: language == AppLanguage.ur
                ? 'ٹیم سازین (رفیق)، قرآنی خطاطی اور اوپن سورس فونٹس'
                : 'Team Sazen (Rafeeq), Quranic calligraphy & open-source fonts',
            onTap: () => showCreditsSheet(context),
          ),
        ],
      ),
      if (kDebugMode)
        (
          language == AppLanguage.ur ? 'ڈویلپر' : 'Developer',
          [
            _SettingsCardData(
              icon: HubIcons.theme,
              title: 'Developer QA Gallery',
              subtitle: 'Sheets, dialogs, toasts & seasonal event previews',
              value: 'DEBUG',
              onTap: () => Navigator.of(context).pushNamed(
                AppRoutes.developerPanel,
              ),
            ),
          ],
        ),
    ];

    return Scaffold(
      backgroundColor: palette.background,
      appBar: HubAppBar(
        title: context.loc.settings,
        subtitle: language == AppLanguage.ur
            ? 'نماز کی یاد دہانی، تلاوت اور روحانی ترتیبات'
            : 'Customize prayer notifications, recitation & spiritual tools',
        palette: palette,
        showBackButton: false,
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          return Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 760),
              child: ListView(
                physics: kHubScrollPhysics,
                padding: EdgeInsets.fromLTRB(
                  HubSpacing.lg,
                  HubSpacing.xs,
                  HubSpacing.lg,
                  navigationScreenPlayerAwareBottomPadding(
                    playerVisible: playerVisible,
                  ) + HubSpacing.xl,
                ),
                children: [
                  const HubStaggeredEntrance(
                    index: 0,
                    child: HubOverscrollElastic(
                      child: SettingsShareHeroCard(),
                    ),
                  ),
                  const SizedBox(height: HubSpacing.sectionGap),
                  for (final (index, (title, cards)) in sections.indexed) ...[
                    if (index > 0)
                      const SizedBox(height: HubSpacing.sectionGap),
                    HubStaggeredEntrance(
                      index: index + 1,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          _SettingsSectionTitle(title: title, palette: palette),
                          const SizedBox(height: HubSpacing.sectionHeaderGap),
                          SettingsGroupCard(
                            palette: palette,
                            children: [
                              for (final (cardIndex, data) in cards.indexed)
                                SettingsTile(
                                  icon: data.icon,
                                  title: data.title,
                                  subtitle: data.subtitle,
                                  value: data.value,
                                  disableSubtitleTextScaling:
                                      data.disableSubtitleTextScaling,
                                  palette: palette,
                                  onTap: data.onTap,
                                  switchValue: data.switchValue,
                                  onSwitchChanged: data.onSwitchChanged,
                                  showDivider: cardIndex < cards.length - 1,
                                ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _SettingsSectionTitle extends StatelessWidget {
  const _SettingsSectionTitle({required this.title, required this.palette});

  final String title;
  final SettingsPalette palette;

  @override
  Widget build(BuildContext context) {
    return HubSectionHeader(
      title: title,
      padding: const EdgeInsetsDirectional.only(start: HubSpacing.xxs),
    );
  }
}

String _locationLabel(BuildContext context, UserLocation? location) {
  if (location == null) return context.loc.locationNotSet;

  final parts = [
    location.city,
    location.country,
  ].whereType<String>().where((part) => part.trim().isNotEmpty).toList();
  return parts.isEmpty ? context.loc.locationNotSet : parts.join(', ');
}

class _SettingsCardData {
  const _SettingsCardData({
    required this.icon,
    required this.title,
    this.subtitle,
    this.value,
    this.onTap,
    this.switchValue,
    this.onSwitchChanged,
    this.disableSubtitleTextScaling = false,
  }) : assert(
         (switchValue == null) == (onSwitchChanged == null),
         'Switch value and callback must be supplied together.',
       );

  final IconData icon;
  final String title;
  final String? subtitle;
  final String? value;
  final bool disableSubtitleTextScaling;
  final VoidCallback? onTap;
  final bool? switchValue;
  final ValueChanged<bool>? onSwitchChanged;
}
