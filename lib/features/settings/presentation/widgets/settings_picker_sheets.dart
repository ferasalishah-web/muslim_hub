import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:hijri/hijri_calendar.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:muslim_hub/core/components/hub_bottom_sheet.dart';
import 'package:muslim_hub/core/components/hub_toast.dart';
import 'package:muslim_hub/core/components/hub_touch_feedback.dart';
import 'package:muslim_hub/core/components/motion/hub_staggered_entrance.dart';
import 'package:muslim_hub/core/extensions/hijri_date_formatter.dart';
import 'package:muslim_hub/core/providers/app_settings_notifier.dart';
import 'package:muslim_hub/core/services/in_app_review_service.dart';
import 'package:muslim_hub/core/theme/app_colors.dart';
import 'package:muslim_hub/core/theme/hub_spacing.dart';
import 'package:muslim_hub/core/typography/localized_font.dart';
import 'package:muslim_hub/core/utils/test_environment.dart';
import 'package:muslim_hub/data/models/hijri_correction.dart';
import 'package:muslim_hub/data/services/analytics_service.dart';
import 'package:muslim_hub/features/prayer_times/application/prayer_times_settings.dart';
import 'package:muslim_hub/features/settings/presentation/screens/language_screen.dart';
import 'package:muslim_hub/features/settings/presentation/screens/theme_screen.dart';
import 'package:muslim_hub/l10n/app_localization_ext.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:path_provider/path_provider.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';
import 'package:url_launcher/url_launcher.dart';

/// Slide-up Language picker sheet (`English` / `اردو`).
Future<void> showLanguageSheet(BuildContext context) {
  final isUrdu = Localizations.localeOf(context).languageCode == 'ur';
  return HubBottomSheet.show<void>(
    context: context,
    headerIcon: Icons.translate_rounded,
    title: context.loc.language,
    subtitle: isUrdu
        ? 'پوری ایپ کی زبان فوری تبدیل کریں'
        : 'Switch app language & script instantly',
    child: const _LanguageSheetBody(),
  );
}

/// Slide-up Theme picker sheet with 3 visual preview cards (`Light` / `System` / `Dark`).
Future<void> showThemeSheet(BuildContext context) {
  final isUrdu = Localizations.localeOf(context).languageCode == 'ur';
  return HubBottomSheet.show<void>(
    context: context,
    headerIcon: Icons.palette_outlined,
    title: context.loc.appTheme,
    subtitle: isUrdu
        ? 'اپنی پسند کا ماحول منتخب کریں'
        : 'Choose your serene reading appearance',
    child: const _ThemeSheetBody(),
  );
}

/// Slide-up Prayer Calculation Method sheet.
Future<void> showCalculationMethodSheet(BuildContext context) {
  final isUrdu = Localizations.localeOf(context).languageCode == 'ur';
  return HubBottomSheet.show<void>(
    context: context,
    headerIcon: Icons.access_time_rounded,
    title: context.loc.calculationMethod,
    subtitle: isUrdu
        ? 'اپنے علاقے کے مطابق اوقاتِ نماز کا طریقہ'
        : 'Regional authority for Fajr & Isha angles',
    child: const _CalculationMethodSheetBody(),
  );
}

/// Slide-up Asr Juristic Method sheet (`Standard` vs `Hanafi`).
Future<void> showJuristicMethodSheet(BuildContext context) {
  final isUrdu = Localizations.localeOf(context).languageCode == 'ur';
  return HubBottomSheet.show<void>(
    context: context,
    headerIcon: Icons.layers_outlined,
    title: context.loc.juristicMethod,
    subtitle: isUrdu
        ? 'نمازِ عصر کے وقت کا فقہی مسلک'
        : 'Asr shadow length calculation rule',
    child: const _JuristicMethodSheetBody(),
  );
}

/// Slide-up High Latitude Rule sheet for northern/southern regions.
Future<void> showHighLatitudeRuleSheet(BuildContext context) {
  final isUrdu = Localizations.localeOf(context).languageCode == 'ur';
  return HubBottomSheet.show<void>(
    context: context,
    title: context.loc.highLatitudeRule,
    subtitle: isUrdu
        ? 'شمالی و جنوبی ممالک کے لیے فجر و عشاء کا اصول'
        : 'Fajr & Isha adjustment for high-latitude regions',
    child: const _HighLatitudeRuleSheetBody(),
  );
}

/// Slide-up Hijri Date Correction sheet with live formatted Hijri date preview.
Future<void> showHijriCorrectionSheet(BuildContext context) {
  final isUrdu = Localizations.localeOf(context).languageCode == 'ur';
  return HubBottomSheet.show<void>(
    context: context,
    headerIcon: Icons.calendar_today_rounded,
    title: context.loc.hijriCorrection,
    subtitle: isUrdu
        ? 'مقامی رویتِ ہلال کے مطابق تاریخ کی درستگی'
        : 'Align Hijri date with local moon sighting',
    child: const _HijriCorrectionSheetBody(),
  );
}

/// Slide-up Time Format sheet (`12-Hour` vs `24-Hour`) with live preview.
Future<void> showTimeFormatSheet(BuildContext context) {
  final isUrdu = Localizations.localeOf(context).languageCode == 'ur';
  return HubBottomSheet.show<void>(
    context: context,
    headerIcon: Icons.schedule_rounded,
    title: context.loc.timeFormat,
    subtitle: isUrdu
        ? 'اوقاتِ نماز دکھانے کا انداز'
        : 'How prayer times appear across the app',
    child: const _TimeFormatSheetBody(),
  );
}

/// Slide-up Clear Storage Cache confirmation sheet.
Future<void> showClearCacheSheet(BuildContext context) {
  final isUrdu = Localizations.localeOf(context).languageCode == 'ur';
  return HubBottomSheet.show<void>(
    context: context,
    headerIcon: Icons.cleaning_services_rounded,
    title: isUrdu ? 'کیشے صاف کریں' : 'Clear Cache',
    subtitle: isUrdu
        ? 'بک مارکس اور ترتیبات محفوظ رہیں گی'
        : 'Your bookmarks & settings stay completely safe',
    child: const _ClearCacheSheetBody(),
  );
}

/// Slide-up Rate This App sheet with real Google Play review & feedback routing.
Future<void> showRateAppSheet(BuildContext context) {
  final isUrdu = Localizations.localeOf(context).languageCode == 'ur';
  return HubBottomSheet.show<void>(
    context: context,
    title: context.loc.rateThisApp,
    subtitle: isUrdu
        ? 'آپ کی رائے مسلم ہب کو مزید بہتر بناتی ہے'
        : 'Your honest feedback helps Muslim Hub grow',
    child: const _RateAppSheetBody(),
  );
}

/// Slide-up Credits & Acknowledgments sheet.
Future<void> showCreditsSheet(BuildContext context) {
  final isUrdu = Localizations.localeOf(context).languageCode == 'ur';
  return HubBottomSheet.show<void>(
    context: context,
    headerIcon: Icons.volunteer_activism_rounded,
    title: isUrdu ? 'کریڈٹس' : 'Credits',
    subtitle: isUrdu
        ? 'اوپن سورس خطاطی اور کمیونٹی تعاون'
        : 'Open-source calligraphy & community support',
    child: const _CreditsSheetBody(),
  );
}

class _LanguageSheetBody extends ConsumerWidget {
  const _LanguageSheetBody();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final appLanguage = ref.watch(appSettingsNotifierProvider).language;
    final selectedLanguageId = ref.watch(selectedLanguageIdProvider);
    final selectedId =
        selectedLanguageId ??
        switch (appLanguage) {
          AppLanguage.en => 'en',
          AppLanguage.ur => 'ur',
        };
    final gold = isDark ? const Color(0xFFE7CE8E) : const Color(0xFF9A762A);

    return Padding(
      padding: const EdgeInsets.fromLTRB(
        HubSpacing.lg,
        HubSpacing.md,
        HubSpacing.lg,
        HubSpacing.xl,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final (i, option) in languageOptions.indexed) ...[
            HubStaggeredEntrance(
              index: i,
              child: HubSheetOptionTile(
                leading: Container(
                  width: 40,
                  height: 38,
                  decoration: BoxDecoration(
                    color: option.id == selectedId
                        ? gold.withValues(alpha: isDark ? 0.22 : 0.16)
                        : (isDark
                              ? const Color(0xFF221F1A)
                              : const Color(0xFFF3EDE2)),
                    borderRadius: BorderRadius.circular(11),
                    border: Border.all(
                      color: option.id == selectedId
                          ? gold.withValues(alpha: 0.42)
                          : HubColors.borderSubtle(isDark),
                      width: 0.85,
                    ),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    option.id == 'ur' ? 'اردو' : 'EN',
                    style: TextStyle(
                      fontFamily:
                          option.id == 'ur' ? urduFontFamily : 'Urbanist',
                      fontSize: option.id == 'ur' ? 12.5 : 13,
                      fontWeight: FontWeight.w700,
                      color: option.id == selectedId
                          ? gold
                          : HubColors.textPrimary(isDark),
                    ),
                  ),
                ),
                title: option.localizedLabel(context),
                subtitle: option.id == 'ur'
                    ? 'اردو یوزر انٹرفیس اور ترجمہ'
                    : 'English interface & translations',
                selected: option.id == selectedId,
                onTap: () {
                  ref.read(selectedLanguageIdProvider.notifier).state =
                      option.id;
                  ref
                      .read(analyticsServiceProvider)
                      .logSettingsLanguageChanged(
                        option.effectiveLanguage.languageCode,
                      );
                  ref
                      .read(appSettingsNotifierProvider.notifier)
                      .setLanguage(option.effectiveLanguage);
                  Navigator.of(context).maybePop();
                },
              ),
            ),
            if (i < languageOptions.length - 1) const SizedBox(height: 10),
          ],
        ],
      ),
    );
  }
}

class _ThemeSheetBody extends ConsumerWidget {
  const _ThemeSheetBody();

  static const _modes = [ThemeMode.light, ThemeMode.system, ThemeMode.dark];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedMode = ref.watch(appSettingsNotifierProvider).themeMode;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Padding(
      padding: const EdgeInsets.fromLTRB(
        HubSpacing.lg,
        HubSpacing.md,
        HubSpacing.lg,
        HubSpacing.xl,
      ),
      child: Row(
        children: [
          for (final (i, mode) in _modes.indexed) ...[
            Expanded(
              child: HubStaggeredEntrance(
                index: i,
                child: _ThemePreviewCard(
                  mode: mode,
                  label: themeModeLabel(context, mode),
                  selected: mode == selectedMode,
                  isDarkSurface: isDark,
                  onTap: () {
                    if (!isTestBinding) {
                      HapticFeedback.selectionClick();
                    }
                    ref
                        .read(appSettingsNotifierProvider.notifier)
                        .setThemeMode(mode);
                    ref
                        .read(analyticsServiceProvider)
                        .logSettingsThemeChanged(mode.name);
                  },
                ),
              ),
            ),
            if (i < _modes.length - 1) const SizedBox(width: 10),
          ],
        ],
      ),
    );
  }
}

class _ThemePreviewCard extends StatelessWidget {
  const _ThemePreviewCard({
    required this.mode,
    required this.label,
    required this.selected,
    required this.isDarkSurface,
    required this.onTap,
  });

  final ThemeMode mode;
  final String label;
  final bool selected;
  final bool isDarkSurface;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isUrdu = Localizations.localeOf(context).languageCode == 'ur';
    final gold =
        isDarkSurface ? const Color(0xFFE7CE8E) : const Color(0xFF9A762A);
    final previewBg = switch (mode) {
      ThemeMode.light => const Color(0xFFF7F5F0),
      ThemeMode.dark => const Color(0xFF0D0D0C),
      ThemeMode.system => const Color(0xFFF3EDE2),
    };
    final previewBar = switch (mode) {
      ThemeMode.light => const Color(0xFFFFFFFF),
      ThemeMode.dark => const Color(0xFF1F1D19),
      ThemeMode.system => const Color(0xFF9A762A),
    };
    final icon = switch (mode) {
      ThemeMode.light => Icons.wb_sunny_outlined,
      ThemeMode.dark => Icons.nights_stay_outlined,
      ThemeMode.system => Icons.brightness_auto_outlined,
    };

    return HubTouchFeedback(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      scaleFactor: 0.96,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOutCubic,
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: selected
              ? (isDarkSurface
                    ? const Color(0xFF221F1A)
                    : const Color(0xFFF5EFE4))
              : (isDarkSurface
                    ? const Color(0xFF161513)
                    : const Color(0xFFFFFFFF)),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: selected
                ? gold.withValues(alpha: isDarkSurface ? 0.55 : 0.45)
                : HubColors.borderSubtle(isDarkSurface),
            width: selected ? 1.3 : 0.9,
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              height: 60,
              width: double.infinity,
              decoration: BoxDecoration(
                color: previewBg,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: mode == ThemeMode.dark
                      ? Colors.white.withValues(alpha: 0.08)
                      : Colors.black.withValues(alpha: 0.06),
                ),
              ),
              padding: const EdgeInsets.all(8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Icon(
                        icon,
                        size: 16,
                        color: mode == ThemeMode.dark
                            ? const Color(0xFFE7CE8E)
                            : const Color(0xFF9A762A),
                      ),
                      if (selected)
                        Container(
                          width: 16,
                          height: 16,
                          decoration: BoxDecoration(
                            color: gold,
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            Icons.check_rounded,
                            size: 11,
                            color: isDarkSurface
                                ? const Color(0xFF161513)
                                : Colors.white,
                          ),
                        ),
                    ],
                  ),
                  Container(
                    height: 8,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: previewBar,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontFamily: localizedFontFamily(context),
                fontSize: 13,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
                color: selected
                    ? gold
                    : HubColors.textPrimary(isDarkSurface),
                height: isUrdu ? 1.5 : 1.2,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CalculationMethodSheetBody extends ConsumerWidget {
  const _CalculationMethodSheetBody();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedMethod = ref.watch(
      prayerTimesSettingsNotifierProvider.select(
        (settings) => settings.prayerCalcMethod,
      ),
    );

    return Padding(
      padding: const EdgeInsets.fromLTRB(
        HubSpacing.lg,
        HubSpacing.md,
        HubSpacing.lg,
        HubSpacing.xl,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final (i, method) in PrayerCalcMethod.values.indexed) ...[
            HubStaggeredEntrance(
              index: i.clamp(0, 6),
              child: HubSheetOptionTile(
                title: method.getLabel(context),
                selected: method == selectedMethod,
                onTap: () {
                  ref
                      .read(prayerTimesSettingsNotifierProvider.notifier)
                      .setPrayerCalcMethod(method);
                  ref
                      .read(analyticsServiceProvider)
                      .logSettingsCalculationMethodChanged(method.name);
                  Navigator.of(context).maybePop();
                },
              ),
            ),
            if (i < PrayerCalcMethod.values.length - 1)
              const SizedBox(height: 8),
          ],
        ],
      ),
    );
  }
}

class _JuristicMethodSheetBody extends ConsumerWidget {
  const _JuristicMethodSheetBody();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isUrdu = Localizations.localeOf(context).languageCode == 'ur';
    final selectedMethod = ref.watch(
      prayerTimesSettingsNotifierProvider.select(
        (settings) => settings.asrCalculationMethod,
      ),
    );

    return Padding(
      padding: const EdgeInsets.fromLTRB(
        HubSpacing.lg,
        HubSpacing.md,
        HubSpacing.lg,
        HubSpacing.xl,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final (i, method) in AsrCalculationMethod.values.indexed) ...[
            HubStaggeredEntrance(
              index: i,
              child: HubSheetOptionTile(
                icon: Icons.wb_twilight_rounded,
                title: method.getLabel(context),
                subtitle: method == AsrCalculationMethod.hanafi
                    ? (isUrdu
                          ? 'پاکستان، بھارت اور بنگلہ دیش میں رائج (مثلِ ثانی)'
                          : 'Used in Pakistan, India & South Asia (2× shadow)')
                    : (isUrdu
                          ? 'شافعی، مالکی اور حنبلی مسلک (مثلِ اول)'
                          : 'Shafi\'i, Maliki & Hanbali (1× shadow)'),
                selected: method == selectedMethod,
                onTap: () {
                  ref
                      .read(prayerTimesSettingsNotifierProvider.notifier)
                      .setAsrCalculationMethod(method);
                  ref
                      .read(analyticsServiceProvider)
                      .logSettingsJuristicMethodChanged(method.name);
                  Navigator.of(context).maybePop();
                },
              ),
            ),
            if (i < AsrCalculationMethod.values.length - 1)
              const SizedBox(height: 10),
          ],
        ],
      ),
    );
  }
}

class _HighLatitudeRuleSheetBody extends ConsumerWidget {
  const _HighLatitudeRuleSheetBody();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedRule = ref.watch(
      prayerTimesSettingsNotifierProvider.select(
        (settings) => settings.highLatitudeAdjustment,
      ),
    );

    return Padding(
      padding: const EdgeInsets.fromLTRB(
        HubSpacing.lg,
        HubSpacing.md,
        HubSpacing.lg,
        HubSpacing.xl,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final (i, rule) in HLAdjustment.values.indexed) ...[
            HubStaggeredEntrance(
              index: i,
              child: HubSheetOptionTile(
                title: rule.getLabel(context),
                selected: rule == selectedRule,
                onTap: () {
                  ref
                      .read(prayerTimesSettingsNotifierProvider.notifier)
                      .setHighLatitudeAdjustment(rule);
                  ref
                      .read(analyticsServiceProvider)
                      .logSettingsHighLatitudeRuleChanged(rule.name);
                  Navigator.of(context).maybePop();
                },
              ),
            ),
            if (i < HLAdjustment.values.length - 1)
              const SizedBox(height: 8),
          ],
        ],
      ),
    );
  }
}

class _HijriCorrectionSheetBody extends ConsumerWidget {
  const _HijriCorrectionSheetBody();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedCorrection = ref.watch(
      appSettingsNotifierProvider.select((s) => s.hijriCorrection),
    );
    final today = DateTime.now();

    return Padding(
      padding: const EdgeInsets.fromLTRB(
        HubSpacing.lg,
        HubSpacing.md,
        HubSpacing.lg,
        HubSpacing.xl,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final (i, correction) in HijriCorrection.values.indexed) ...[
            HubStaggeredEntrance(
              index: i,
              child: HubSheetOptionTile(
                title: correction.getLabel(context),
                subtitle: HijriDateFormatter.formatShort(
                  context,
                  HijriCalendar.fromDate(correction.getAdjustedDate(today)),
                ),
                selected: correction == selectedCorrection,
                onTap: () {
                  ref
                      .read(appSettingsNotifierProvider.notifier)
                      .setHijriCorrection(correction);
                  ref
                      .read(analyticsServiceProvider)
                      .logSettingsHijriCorrectionChanged(correction.name);
                  Navigator.of(context).maybePop();
                },
              ),
            ),
            if (i < HijriCorrection.values.length - 1)
              const SizedBox(height: 8),
          ],
        ],
      ),
    );
  }
}

class _TimeFormatSheetBody extends ConsumerWidget {
  const _TimeFormatSheetBody();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final current = ref.watch(prayerTimesSettingsNotifierProvider).timeFormat;

    return Padding(
      padding: const EdgeInsets.fromLTRB(
        HubSpacing.lg,
        HubSpacing.md,
        HubSpacing.lg,
        HubSpacing.xl,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final (i, format) in TimeFormatOption.values.indexed) ...[
            HubStaggeredEntrance(
              index: i,
              child: HubSheetOptionTile(
                icon: Icons.schedule_rounded,
                title: format.getLabel(context),
                trailingLabel: format == TimeFormatOption.twelveHour
                    ? '05:45 AM'
                    : '05:45',
                selected: format == current,
                onTap: () {
                  ref
                      .read(prayerTimesSettingsNotifierProvider.notifier)
                      .setTimeFormat(format);
                  Navigator.of(context).maybePop();
                },
              ),
            ),
            if (i < TimeFormatOption.values.length - 1)
              const SizedBox(height: 10),
          ],
        ],
      ),
    );
  }
}

class _ClearCacheSheetBody extends StatelessWidget {
  const _ClearCacheSheetBody();

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isUrdu = Localizations.localeOf(context).languageCode == 'ur';

    return Padding(
      padding: const EdgeInsets.fromLTRB(
        HubSpacing.lg,
        HubSpacing.md,
        HubSpacing.lg,
        HubSpacing.xl,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: isDark
                  ? const Color(0xFF221F1A)
                  : const Color(0xFFF5EFE4),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                color: HubColors.goldAccent.withValues(
                  alpha: isDark ? 0.24 : 0.20,
                ),
              ),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  PhosphorIcons.broom,
                  size: 20,
                  color: HubColors.goldAccent,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    isUrdu
                        ? 'یہ عارضی آڈیو اور کیشے فائلیں صاف کر کے فون کی جگہ خالی کرے گا۔ آپ کے بک مارکس، تسبیح اور ترتیبات محفوظ رہیں گی۔'
                        : 'This clears temporary Quran audio and cached files to free device storage. Your bookmarks, Dhikr counts, and preferences remain untouched.',
                    style: TextStyle(
                      fontFamily: localizedFontFamily(context),
                      fontSize: 13.5,
                      height: isUrdu ? 1.65 : 1.45,
                      color: HubColors.textSecondary(isDark),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          Row(
            children: [
              Expanded(
                child: HubSheetSecondaryButton(
                  label: context.loc.cancel,
                  onTap: () => Navigator.of(context).maybePop(),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: HubSheetPrimaryButton(
                  label: isUrdu ? 'صاف کریں' : 'Clear Now',
                  onTap: () async {
                    Navigator.of(context).pop();
                    try {
                      final tempDir = await getTemporaryDirectory();
                      if (tempDir.existsSync()) {
                        tempDir.deleteSync(recursive: true);
                      }
                    } catch (_) {}
                    if (context.mounted) {
                      showHubToast(
                        context,
                        isUrdu
                            ? 'کیشے کامیابی سے صاف ہو گیا'
                            : 'Storage cache cleared successfully',
                      );
                    }
                  },
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _RateAppSheetBody extends ConsumerStatefulWidget {
  const _RateAppSheetBody();

  @override
  ConsumerState<_RateAppSheetBody> createState() => _RateAppSheetBodyState();
}

class _RateAppSheetBodyState extends ConsumerState<_RateAppSheetBody> {
  int _selectedStars = 5;
  bool _submitting = false;

  Future<void> _handleSubmit() async {
    if (_submitting) return;
    setState(() => _submitting = true);

    final isUrdu = Localizations.localeOf(context).languageCode == 'ur';
    final analytics = ref.read(analyticsServiceProvider);

    if (_selectedStars >= 4) {
      analytics.logSettingsRateAppTapped();
      final launched = await InAppReviewService.instance.openStoreReview();
      if (!mounted) return;
      Navigator.of(context).pop();
      showHubToast(
        context,
        launched
            ? (isUrdu
                  ? 'جزاک اللہ خیراً! آپ کی محبت کا شکریہ'
                  : 'JazakAllah Khair! Thank you for supporting Muslim Hub')
            : (isUrdu
                  ? 'پلے اسٹور کھولنے میں دشواری ہوئی'
                  : 'Could not open Play Store right now'),
      );
    } else {
      analytics.logSettingsFeedbackTapped();
      var version = '2.1.0';
      try {
        final info = await PackageInfo.fromPlatform();
        version = info.version;
      } catch (_) {}
      final emailUri = Uri(
        scheme: 'mailto',
        path: 'ferasalishah@gmail.com',
        queryParameters: {
          'subject': isUrdu
              ? 'مسلم ہب ایپ رائے (v$version)'
              : 'Muslim Hub Feedback (v$version)',
          'body': isUrdu
              ? 'السلام علیکم،\n\nمسلم ہب کو بہتر بنانے کے لیے میری تجویز:\n'
              : 'Assalamu Alaikum,\n\nHere is how Muslim Hub can be improved:\n',
        },
      );
      await launchUrl(emailUri, mode: LaunchMode.externalApplication);
      if (!mounted) return;
      Navigator.of(context).pop();
      showHubToast(
        context,
        isUrdu
            ? 'آپ کی قیمتی رائے کا شکریہ'
            : 'Thank you for helping us improve Muslim Hub',
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isUrdu = Localizations.localeOf(context).languageCode == 'ur';
    final gold = isDark ? const Color(0xFFE7CE8E) : const Color(0xFF9A762A);
    final isPositive = _selectedStars >= 4;

    final feelingText = switch (_selectedStars) {
      5 => isUrdu
          ? 'ماشاءاللہ! پلے اسٹور پر 5 اسٹار دے کر ہماری حوصلہ افزائی کریں'
          : 'MashaAllah! Share a 5-star review on Google Play to help others find Muslim Hub.',
      4 => isUrdu
          ? 'آپ کا شکریہ! پلے اسٹور پر اپنی رائے ضرور شیئر کریں'
          : 'Thank you! A quick review on Google Play means a lot to our small team.',
      _ => isUrdu
          ? 'ہم مزید بہتر بنانا چاہتے ہیں۔ ہمیں ای میل کے ذریعے بتائیں کیا بہتر کیا جا سکتا ہے'
          : 'We want to make Muslim Hub better for you. Tell us directly what we can improve.',
    };

    return Padding(
      padding: const EdgeInsets.fromLTRB(
        HubSpacing.lg,
        HubSpacing.md,
        HubSpacing.lg,
        HubSpacing.xl,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
            decoration: BoxDecoration(
              color: isDark
                  ? const Color(0xFF221F1A)
                  : const Color(0xFFF5EFE4),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                color: gold.withValues(alpha: isDark ? 0.26 : 0.22),
              ),
            ),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    for (var star = 1; star <= 5; star++)
                      GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: () {
                          if (!isTestBinding) {
                            HapticFeedback.selectionClick();
                          }
                          setState(() => _selectedStars = star);
                        },
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 5),
                          child: AnimatedScale(
                            duration: const Duration(milliseconds: 160),
                            scale: star <= _selectedStars ? 1.08 : 0.94,
                            child: Icon(
                              star <= _selectedStars
                                  ? Icons.star_rounded
                                  : Icons.star_outline_rounded,
                              size: 34,
                              color: star <= _selectedStars
                                  ? gold
                                  : HubColors.textMuted(isDark).withValues(
                                      alpha: 0.45,
                                    ),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  feelingText,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontFamily: localizedFontFamily(context),
                    fontSize: 13.5,
                    height: isUrdu ? 1.6 : 1.4,
                    color: HubColors.textSecondary(isDark),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          HubSheetPrimaryButton(
            enabled: !_submitting,
            icon: isPositive ? Icons.star_rounded : Icons.mail_outline_rounded,
            label: isPositive
                ? (isUrdu ? 'پلے اسٹور پر ریٹ کریں' : 'Rate on Google Play')
                : (isUrdu ? 'رائے بھیجیں' : 'Send Feedback'),
            onTap: _handleSubmit,
          ),
          const SizedBox(height: 8),
          HubSheetSecondaryButton(
            label: isUrdu ? 'بعد میں' : 'Maybe Later',
            onTap: () => Navigator.of(context).maybePop(),
          ),
        ],
      ),
    );
  }
}

class _CreditsSheetBody extends StatelessWidget {
  const _CreditsSheetBody();

  @override
  Widget build(BuildContext context) {
    final isUrdu = Localizations.localeOf(context).languageCode == 'ur';

    final items = [
      (
        icon: PhosphorIcons.handshake,
        title: isUrdu ? 'ٹیم سازین (رفیق)' : 'Team Sazen (Rafeeq)',
        subtitle: isUrdu
            ? 'ایسٹس اور تعاون کے لیے خصوصی شکریہ · rafeeq.teamsazen.com'
            : 'Supported with assets & resources · rafeeq.teamsazen.com',
        uri: Uri.https('rafeeq.teamsazen.com'),
      ),
      (
        icon: PhosphorIcons.bookOpenText,
        title: 'Digital Khatt IndoPak',
        subtitle: isUrdu
            ? 'قرآنی اور عربی خطاطی · Digital Khatt / Tarteel QUL (SIL OFL 1.1)'
            : 'Quranic & Arabic calligraphy · Digital Khatt / Tarteel QUL (SIL OFL 1.1)',
        uri: Uri.https(
          'qul.tarteel.ai',
          '/resources/font/digital-khatt-indopak-font',
        ),
      ),
      (
        icon: PhosphorIcons.textAa,
        title: 'IBM Plex Sans Arabic',
        subtitle: isUrdu
            ? 'اردو یوزر انٹرفیس اور ترجمہ · IBM (SIL OFL 1.1)'
            : 'Urdu UI & translations · IBM (SIL OFL 1.1)',
        uri: Uri.https('github.com', '/IBM/plex'),
      ),
    ];

    return Padding(
      padding: const EdgeInsets.fromLTRB(
        HubSpacing.lg,
        HubSpacing.md,
        HubSpacing.lg,
        HubSpacing.xl,
      ),
      child: HubSheetGroupCard(
        children: [
          for (final item in items)
            HubSheetActionTile(
              icon: item.icon,
              title: item.title,
              subtitle: item.subtitle,
              onTap: () => launchUrl(
                item.uri,
                mode: LaunchMode.externalApplication,
              ),
            ),
        ],
      ),
    );
  }
}
