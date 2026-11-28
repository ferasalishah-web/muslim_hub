import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:muslim_hub/core/theme/app_theme.dart';
import 'package:muslim_hub/core/components/app_info_dialog.dart';
import 'package:muslim_hub/core/components/cancel_button.dart';
import 'package:muslim_hub/core/components/hub_toast.dart';
import 'package:muslim_hub/core/constants/app_branding.dart';
import 'package:muslim_hub/core/navigation/app_routes.dart';
import 'package:muslim_hub/core/theme/app_colors.dart';
import 'package:muslim_hub/core/theme/hub_physics.dart';
import 'package:muslim_hub/data/repositories/quran_api_repository.dart';
import 'package:muslim_hub/features/quran/domain/bundled_editions.dart';
import 'package:muslim_hub/features/quran/domain/quran_view_settings_model.dart';
import 'package:muslim_hub/features/quran/application/quran_view_settings_provider.dart';
import 'package:muslim_hub/features/quran/application/quran_audio_controller.dart';
import 'package:muslim_hub/features/quran/presentation/widgets/quran_player_layout.dart';
import 'package:muslim_hub/features/quran/reciters/application/reciter_state_notifier.dart';
import 'package:muslim_hub/features/quran/presentation/widgets/quran_setting_tile_card.dart';
import 'package:muslim_hub/features/quran/presentation/widgets/sacred_ayah_canvas.dart';
import 'package:muslim_hub/features/settings/presentation/widgets/settings_palette.dart';
import 'package:muslim_hub/features/settings/presentation/widgets/settings_picker.dart';
import 'package:muslim_hub/l10n/app_localization_ext.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';

class QuranViewSettingsScreen extends ConsumerWidget {
  const QuranViewSettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(quranViewSettingsNotifierProvider);
    final notifier = ref.read(quranViewSettingsNotifierProvider.notifier);
    final palette = SettingsPalette.of(context);
    final editionsAsync = ref.watch(editionsProvider);
    final previewTranslationAsync = ref.watch(
      quranEditionTextProvider((
        type: QuranFetchType.surah,
        number: 1,
        editionId: settings.translationEditionId,
      )),
    );
    final reciter = ref.watch(reciterStateNotifierProvider).reciter;
    final isUrdu = Localizations.localeOf(context).languageCode == 'ur';
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final playerVisible = ref.watch(
      quranAudioControllerProvider.select((state) => state.isVisible),
    );

    final selectedEditionName = resolveEditionDisplayName(
      settings.translationEditionId,
      isUrdu: isUrdu,
      loadedEditions: editionsAsync.asData?.value,
    );

    final previewAyahTranslation =
        previewTranslationAsync.asData?.value[1];

    return Scaffold(
      backgroundColor: HubColors.surface(isDark),
      appBar: SettingsAppBar(
        title: context.loc.quranViewSettings,
        palette: palette,
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: ListView(
            physics: kHubScrollPhysics,
            padding: EdgeInsets.fromLTRB(
              16,
              12,
              16,
              quranPlayerAwareBottomPadding(
                context,
                playerVisible: playerVisible,
              ) + 16,
            ),
            children: [
              SacredAyahCanvas(
                arabicFontSize: settings.arabicFontSize,
                translationFontSize: settings.translationFontSize,
                showTranslation: settings.showTranslation,
                previewTranslation: previewAyahTranslation,
                translationEditionId: settings.translationEditionId,
                onPresetSelected: (arabicSize, translationSize) {
                  notifier.setArabicFontSize(arabicSize);
                  notifier.setTranslationFontSize(translationSize);
                },
              ),
              const SizedBox(height: 12),
              _SectionHeader(
                title: isUrdu ? 'رسم الخط اور سائز' : 'TYPOGRAPHY & SIZING',
              ),
              QuranSettingTileCard(
                icon: PhosphorIcons.textAaBold,
                title: context.loc.arabicFontSize,
                valueBadge: '${settings.arabicFontSize.toInt()} pt',
                bottomControl: _buildStepperSlider(
                  context: context,
                  isDark: isDark,
                  value: settings.arabicFontSize,
                  min: 20,
                  max: 40,
                  onChanged: notifier.setArabicFontSize,
                ),
              ),
              const SizedBox(height: 10),
              QuranSettingTileCard(
                icon: PhosphorIcons.translateBold,
                title: context.loc.showTranslation,
                subtitle: context.loc.toggleTranslationVisibility,
                trailing: CupertinoSwitch(
                  value: settings.showTranslation,
                  activeTrackColor: HubColors.sagePrimary,
                  onChanged: notifier.toggleTranslation,
                ),
              ),
              if (settings.showTranslation) ...[
                const SizedBox(height: 10),
                QuranSettingTileCard(
                  icon: PhosphorIcons.textTBold,
                  title: context.loc.translationFontSize,
                  valueBadge: '${settings.translationFontSize.toInt()} pt',
                  bottomControl: _buildStepperSlider(
                    context: context,
                    isDark: isDark,
                    value: settings.translationFontSize,
                    min: 12,
                    max: 36,
                    onChanged: notifier.setTranslationFontSize,
                  ),
                ),
              ],
              const SizedBox(height: 12),
              _SectionHeader(
                title: isUrdu ? 'ترجمہ اور قاری' : 'TRANSLATION & VOICE',
              ),
              QuranSettingTileCard(
                icon: PhosphorIcons.booksBold,
                title: context.loc.translationEdition,
                subtitle: selectedEditionName,
                trailing: PhosphorIcon(
                  PhosphorIcons.caretRightBold,
                  size: 16,
                  color: HubColors.textMuted(isDark),
                ),
                onTap: () => Navigator.of(context).pushNamed(
                  AppRoutes.translationSelection,
                ),
              ),
              const SizedBox(height: 10),
              QuranSettingTileCard(
                icon: PhosphorIcons.microphoneStageBold,
                title: context.loc.changeReciter,
                subtitle: isUrdu ? reciter.name : reciter.englishName,
                trailing: PhosphorIcon(
                  PhosphorIcons.caretRightBold,
                  size: 16,
                  color: HubColors.textMuted(isDark),
                ),
                onTap: () => Navigator.of(context).pushNamed(
                  AppRoutes.chooseReciter,
                ),
              ),
              const SizedBox(height: 12),
              _SectionHeader(
                title: isUrdu ? 'ترجیحات' : 'PREFERENCES',
              ),
              QuranSettingTileCard(
                icon: PhosphorIcons.arrowCounterClockwiseBold,
                iconColor: const Color(0xFFEF4444),
                title: context.loc.resetToDefault,
                subtitle: context.loc.resetToDefaultSubtitle,
                trailing: PhosphorIcon(
                  PhosphorIcons.caretRightBold,
                  size: 16,
                  color: HubColors.textMuted(isDark),
                ),
                onTap: () => _showResetConfirmation(context, ref),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStepperSlider({
    required BuildContext context,
    required bool isDark,
    required double value,
    required double min,
    required double max,
    required ValueChanged<double> onChanged,
  }) {
    return Row(
      children: [
        _StepperButton(
          icon: PhosphorIcons.minusBold,
          isEnabled: value > min,
          onTap: () {
            HapticFeedback.selectionClick();
            final next = (value - 1).clamp(min, max);
            onChanged(next);
          },
          isDark: isDark,
        ),
        const SizedBox(width: 8),
        Expanded(
          child: SliderTheme(
            data: SliderTheme.of(context).copyWith(
              trackHeight: 3.5,
              activeTrackColor: HubColors.sagePrimary,
              inactiveTrackColor: isDark
                  ? const Color(0xFF22312A)
                  : const Color(0xFFE2E8F0),
              thumbColor: HubColors.sagePrimary,
              overlayColor: HubColors.sagePrimary.withValues(alpha: 0.12),
              thumbShape: const RoundSliderThumbShape(
                enabledThumbRadius: 7,
                elevation: 0,
                pressedElevation: 0,
              ),
            ),
            child: Slider(
              padding: EdgeInsets.zero,
              value: value.clamp(min, max),
              min: min,
              max: max,
              divisions: (max - min).toInt(),
              onChanged: (v) {
                onChanged(v);
              },
            ),
          ),
        ),
        const SizedBox(width: 8),
        _StepperButton(
          icon: PhosphorIcons.plusBold,
          isEnabled: value < max,
          onTap: () {
            HapticFeedback.selectionClick();
            final next = (value + 1).clamp(min, max);
            onChanged(next);
          },
          isDark: isDark,
        ),
      ],
    );
  }

  void _showResetConfirmation(BuildContext context, WidgetRef ref) {
    final theme = context.mainTheme;

    AppInfoDialog.show(
      context,
      title: context.loc.resetSettingsTitle,
      iconAsset: AppBranding.appIcon,
      gradientColors: [theme.secondaryColor, theme.primaryColor],
      contentWidgets: [
        Text(
          context.loc.resetSettingsMessage,
          textAlign: TextAlign.center,
          style: TextStyle(
            color: Colors.white.withValues(alpha: 0.9),
            fontSize: 14,
            height: 1.5,
          ),
        ),
        const SizedBox(height: 24),
        Row(
          children: [
            const Expanded(child: CancelButton()),
            const SizedBox(width: 12),
            Expanded(
              child: ElevatedButton(
                onPressed: () {
                  final notifier = ref.read(
                    quranViewSettingsNotifierProvider.notifier,
                  );

                  notifier.setArabicFontSize(
                    QuranViewSettings.defaultSettings.arabicFontSize,
                  );
                  notifier.setTranslationFontSize(
                    QuranViewSettings.defaultSettings.translationFontSize,
                  );
                  notifier.setTransliterationFontSize(
                    QuranViewSettings.defaultSettings.transliterationFontSize,
                  );
                  notifier.toggleTranslation(
                    QuranViewSettings.defaultSettings.showTranslation,
                  );
                  notifier.toggleTransliteration(
                    QuranViewSettings.defaultSettings.showTransliteration,
                  );
                  notifier.setTranslationEditionId(
                    QuranViewSettings.defaultSettings.translationEditionId,
                  );
                  notifier.setViewMode(
                    QuranViewSettings.defaultSettings.viewMode,
                  );
                  notifier.toggleContinueToNextSurah(
                    QuranViewSettings.defaultSettings.continueToNextSurah,
                  );
                  notifier.toggleSurahRepeat(
                    QuranViewSettings.defaultSettings.surahRepeat,
                  );
                  notifier.toggleAutoHidePlayerControls(
                    QuranViewSettings.defaultSettings.autoHidePlayerControls,
                  );

                  Navigator.pop(context);
                  showHubToast(context, context.loc.settingsResetSuccess);
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.redAccent,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                child: Text(
                  context.loc.reset,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 16, 4, 8),
      child: Text(
        title,
        style: TextStyle(
          fontFamily: 'Urbanist',
          fontSize: 11,
          fontWeight: FontWeight.w800,
          color: isDark ? const Color(0xFF6EE7B7) : const Color(0xFF055C43),
          letterSpacing: 0.8,
        ),
      ),
    );
  }
}

class _StepperButton extends StatelessWidget {
  const _StepperButton({
    required this.icon,
    required this.isEnabled,
    required this.onTap,
    required this.isDark,
  });

  final PhosphorIconData icon;
  final bool isEnabled;
  final VoidCallback onTap;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    final bg = isDark ? const Color(0xFF1B2420) : const Color(0xFFEFF5F2);
    final fg = isDark
        ? (isEnabled ? Colors.white : Colors.white30)
        : (isEnabled ? const Color(0xFF0F172A) : const Color(0xFF94A3B8));

    return Material(
      color: bg,
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        onTap: isEnabled ? onTap : null,
        borderRadius: BorderRadius.circular(10),
        child: Container(
          width: 34,
          height: 34,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: isDark
                  ? const Color(0xFF293830)
                  : const Color(0xFFDFE7E2),
              width: 0.8,
            ),
          ),
          child: PhosphorIcon(
            icon,
            size: 14,
            color: fg,
          ),
        ),
      ),
    );
  }
}

