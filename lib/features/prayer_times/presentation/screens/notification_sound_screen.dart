import 'dart:async';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_islamic_icons/flutter_islamic_icons.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:muslim_hub/core/components/cards/hub_selection_card.dart';
import 'package:muslim_hub/core/components/hub_card.dart';
import 'package:muslim_hub/core/components/hub_toast.dart';
import 'package:muslim_hub/core/components/sheets/battery_optimization_guide_sheet.dart';
import 'package:muslim_hub/core/navigation/analytics_screen_names.dart';
import 'package:muslim_hub/core/navigation/hub_page_route.dart';
import 'package:muslim_hub/core/theme/app_colors.dart';
import 'package:muslim_hub/core/theme/hub_physics.dart';
import 'package:muslim_hub/core/theme/hub_spacing.dart';
import 'package:muslim_hub/core/typography/localized_font.dart';
import 'package:muslim_hub/data/services/notification_service.dart';
import 'package:muslim_hub/features/prayer_times/application/prayer_reliability_provider.dart';
import 'package:muslim_hub/features/prayer_times/application/prayer_times_settings.dart';
import 'package:muslim_hub/features/settings/presentation/widgets/settings_palette.dart';
import 'package:muslim_hub/features/settings/presentation/widgets/settings_picker.dart';
import 'package:muslim_hub/l10n/app_localization_ext.dart';

class NotificationSoundScreen extends ConsumerStatefulWidget {
  final PrayerNotifKey prayerKey;
  final String prayerName;

  const NotificationSoundScreen({
    super.key,
    required this.prayerKey,
    required this.prayerName,
  });

  @override
  ConsumerState<NotificationSoundScreen> createState() =>
      _NotificationSoundScreenState();
}

class _NotificationSoundScreenState
    extends ConsumerState<NotificationSoundScreen> {
  Timer? _countdownTimer;
  int _secondsLeft = 0;

  @override
  void dispose() {
    _countdownTimer?.cancel();
    super.dispose();
  }

  Future<void> _testNotification(PrayerTimesSettings settings) async {
    final isUrdu = Localizations.localeOf(context).languageCode == 'ur';
    final currentSound = settings.getSound(widget.prayerKey);
    if (currentSound == NotificationSound.silent) {
      showHubToast(
        context,
        isUrdu
            ? 'آواز خاموش پر سیٹ ہے، ٹیسٹ کیلئے کوئی آواز منتخب کریں۔'
            : 'Sound is set to Silent. Select Default or Salah Sound to test.',
        type: HubToastType.info,
      );
      return;
    }

    final service = ref.read(notificationServiceProvider);
    final hasPerm = await service.hasPermission();
    if (!hasPerm) {
      final granted = await service.requestPermissions();
      await ref.read(adhanReliabilityProvider.notifier).refresh();
      if (granted != true) {
        if (mounted) {
          showHubToast(
            context,
            isUrdu
                ? 'ٹیسٹ کیلئے براہ کرم نوٹیفکیشن کی اجازت دیں۔'
                : 'Please allow notification permission to test alerts.',
            type: HubToastType.info,
          );
        }
        return;
      }
    }

    final volumeType = settings.getVolumeType(widget.prayerKey);
    await service.scheduleTestNotification(
      prayerName: widget.prayerName,
      soundAsset: currentSound.getTestSoundAsset(),
      volumeType: currentSound == NotificationSound.falahSound
          ? volumeType.name
          : 'notification',
      delaySeconds: 5,
    );

    _countdownTimer?.cancel();
    if (!mounted) return;
    setState(() => _secondsLeft = 5);
    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) {
        t.cancel();
        return;
      }
      if (_secondsLeft <= 1) {
        t.cancel();
        setState(() => _secondsLeft = 0);
      } else {
        setState(() => _secondsLeft -= 1);
      }
    });

    showHubToast(
      context,
      isUrdu
          ? '5 سیکنڈ میں اذان چلے گی، فون لاک کر کے ٹیسٹ کریں!'
          : 'Adhan will ring in 5 seconds. Lock your phone now to test!',
      type: HubToastType.info,
    );
  }

  IconData _getSoundIconData(NotificationSound sound) {
    return switch (sound) {
      NotificationSound.silent => Icons.notifications_off_rounded,
      NotificationSound.default_ => Icons.notifications_active_rounded,
      NotificationSound.falahSound => FlutterIslamicIcons.solidMosque,
    };
  }

  String _getSoundDescription(BuildContext context, NotificationSound sound) {
    return switch (sound) {
      NotificationSound.silent => context.loc.soundSilentDesc,
      NotificationSound.default_ => context.loc.soundDefaultDesc,
      NotificationSound.falahSound => context.loc.soundFalahDesc,
    };
  }

  @override
  Widget build(BuildContext context) {
    final palette = SettingsPalette.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isUrdu = Localizations.localeOf(context).languageCode == 'ur';
    final settings = ref.watch(prayerTimesSettingsNotifierProvider);
    final reliability = ref.watch(adhanReliabilityProvider);
    final currentSound = settings.getSound(widget.prayerKey);
    final isNotificationEnabled =
        settings.notificationSettings[widget.prayerKey] ?? false;
    final currentVolumeType = settings.getVolumeType(widget.prayerKey);
    final titleFont = localizedFontFamily(context);

    final statusColor = reliability.allCorePassed
        ? const Color(0xFF047857)
        : const Color(0xFFD97706);

    return Scaffold(
      backgroundColor: palette.background,
      appBar: SettingsAppBar(
        title: isUrdu
            ? '${widget.prayerName} · آواز'
            : '${widget.prayerName} · Sound',
        palette: palette,
      ),
      body: SingleChildScrollView(
        physics: kHubScrollPhysics,
        padding: HubSpacing.screenPadding,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Current Selection Hero Card
                HubCard(
                  borderRadius: HubSpacing.radiusHero,
                  padding: HubSpacing.cardPadding,
                  child: Column(
                    children: [
                      Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                          color: HubColors.sagePrimary.withValues(alpha: 0.12),
                          borderRadius:
                              BorderRadius.circular(HubSpacing.radiusMd),
                        ),
                        alignment: Alignment.center,
                        child: Icon(
                          _getSoundIconData(currentSound),
                          size: 26,
                          color: HubColors.sagePrimary,
                        ),
                      ),
                      const SizedBox(height: HubSpacing.sm),
                      Text(
                        context.loc.currentOption,
                        style: TextStyle(
                          fontFamily: titleFont,
                          color: palette.subtitle,
                          fontSize: 12.5,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        currentSound.getSummaryLabel(
                          context,
                          currentVolumeType,
                        ),
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontFamily: titleFont,
                          color: palette.title,
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: HubSpacing.sm),

                // Enable / Disable Notification Switch Card
                HubCard(
                  padding: HubSpacing.cardPadding,
                  child: Row(
                    children: [
                      Icon(
                        isNotificationEnabled
                            ? Icons.notifications_active_rounded
                            : Icons.notifications_off_rounded,
                        color: isNotificationEnabled
                            ? palette.accent
                            : palette.subtitle,
                      ),
                      const SizedBox(width: HubSpacing.md),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              context.loc.notificationEnabled,
                              style: TextStyle(
                                fontFamily: titleFont,
                                fontWeight: FontWeight.w600,
                                fontSize: 14.5,
                                color: palette.title,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              isNotificationEnabled
                                  ? context.loc.notificationEnabledOn
                                  : context.loc.notificationEnabledOff,
                              style: TextStyle(
                                fontFamily: titleFont,
                                fontSize: 12,
                                color: palette.subtitle,
                              ),
                            ),
                          ],
                        ),
                      ),
                      CupertinoSwitch(
                        value: isNotificationEnabled,
                        activeTrackColor: palette.accent,
                        onChanged: (_) async {
                          final ok = await ref
                              .read(prayerTimesSettingsNotifierProvider.notifier)
                              .toggleNotification(widget.prayerKey);
                          if (!ok && context.mounted) {
                            showHubToast(
                              context,
                              isUrdu
                                  ? 'براہ کرم نوٹیفکیشن کی اجازت دیں۔'
                                  : 'Please allow notification permission in Settings.',
                              type: HubToastType.info,
                            );
                          }
                        },
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: HubSpacing.md),

                _SectionTitle(
                  title: isUrdu
                      ? context.loc.selectOption
                      : context.loc.selectOption.toUpperCase(),
                  isDark: isDark,
                  fontFamily: titleFont,
                ),
                const SizedBox(height: HubSpacing.xs),
                for (final sound in widget.prayerKey.availableSounds)
                  HubSelectionCard(
                    title: sound.getLabel(context),
                    titleFontFamily: titleFont,
                    subtitle: _getSoundDescription(context, sound),
                    isSelected: sound == currentSound,
                    leading: Icon(
                      _getSoundIconData(sound),
                      color: sound == currentSound
                          ? palette.accent
                          : palette.subtitle,
                    ),
                    onTap: () {
                      ref
                          .read(prayerTimesSettingsNotifierProvider.notifier)
                          .setNotificationSound(widget.prayerKey, sound);
                    },
                  ),

                if (currentSound == NotificationSound.falahSound) ...[
                  const SizedBox(height: HubSpacing.md),
                  _SectionTitle(
                    title: isUrdu
                        ? context.loc.volumeControl
                        : context.loc.volumeControl.toUpperCase(),
                    isDark: isDark,
                    fontFamily: titleFont,
                  ),
                  const SizedBox(height: HubSpacing.xs),
                  for (final volumeType in [
                    NotificationVolumeType.notification,
                    NotificationVolumeType.alarm,
                  ])
                    HubSelectionCard(
                      title: volumeType.getLabel(context),
                      titleFontFamily: titleFont,
                      subtitle: volumeType.getDescription(context),
                      isSelected: volumeType == currentVolumeType,
                      leading: Icon(
                        volumeType == NotificationVolumeType.notification
                            ? Icons.volume_down_rounded
                            : Icons.volume_up_rounded,
                        color: volumeType == currentVolumeType
                            ? palette.accent
                            : palette.subtitle,
                      ),
                      onTap: () {
                        ref
                            .read(prayerTimesSettingsNotifierProvider.notifier)
                            .setNotificationVolumeType(
                              widget.prayerKey,
                              volumeType,
                            );
                      },
                    ),
                ],
                const SizedBox(height: HubSpacing.md),

                // Real Full Background & Exact Alarm Reliability Banner
                HubCard(
                  onTap: () => showBatteryOptimizationGuideSheet(context),
                  padding: HubSpacing.cardPadding,
                  child: Row(
                    children: [
                      Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                          color: statusColor.withValues(alpha: 0.12),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          reliability.allCorePassed
                              ? Icons.verified_user_rounded
                              : Icons.battery_saver_rounded,
                          color: statusColor,
                          size: 20,
                        ),
                      ),
                      const SizedBox(width: HubSpacing.sm),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              isUrdu
                                  ? 'قابل اعتماد بیک گراؤنڈ اذان'
                                  : 'Reliable Background Adhan',
                              style: TextStyle(
                                fontFamily: titleFont,
                                fontSize: 13.5,
                                fontWeight: FontWeight.w600,
                                color: palette.title,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              isUrdu
                                  ? 'بیٹری اور عین وقت الارم پابندیاں چیک کریں'
                                  : 'Disable battery & alarm restrictions for exact Adhan',
                              style: TextStyle(
                                fontFamily: titleFont,
                                fontSize: 11.5,
                                color: palette.subtitle,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: HubSpacing.xs),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 9,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: statusColor.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          reliability.allCorePassed
                              ? (isUrdu ? 'محفوظ' : '4/4 Ready')
                              : (isUrdu
                                  ? '${reliability.passedCount}/4 چیک'
                                  : '${reliability.passedCount}/4 Setup'),
                          style: TextStyle(
                            fontFamily: 'Urbanist',
                            color: statusColor,
                            fontSize: 11.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: HubSpacing.md),

                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: FilledButton.icon(
                    onPressed: isNotificationEnabled &&
                            currentSound != NotificationSound.silent
                        ? () => _testNotification(settings)
                        : null,
                    icon: const Icon(Icons.notifications_outlined),
                    label: Text(
                      _secondsLeft > 0
                          ? (isUrdu
                              ? 'اذان $_secondsLeft سیکنڈ میں چلے گی...'
                              : 'Ringing in ${_secondsLeft}s...')
                          : context.loc.testNotification,
                      style: TextStyle(
                        fontFamily: titleFont,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    style: FilledButton.styleFrom(
                      backgroundColor: HubColors.sagePrimary,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius:
                            BorderRadius.circular(HubSpacing.radiusMd),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({
    required this.title,
    required this.isDark,
    required this.fontFamily,
  });

  final String title;
  final bool isDark;
  final String fontFamily;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
      child: Text(
        title,
        style: TextStyle(
          fontFamily: fontFamily,
          fontSize: 11.5,
          fontWeight: FontWeight.w700,
          color: HubColors.textMuted(isDark),
          letterSpacing: 1.1,
        ),
      ),
    );
  }
}

void showNotificationSoundScreen(
  BuildContext context,
  PrayerNotifKey prayerKey,
  String prayerName,
) {
  Navigator.of(context).push(
    HubPageRoute<void>(
      settings: const RouteSettings(
        name: AnalyticsScreenNames.notificationSound,
      ),
      builder: (context) =>
          NotificationSoundScreen(prayerKey: prayerKey, prayerName: prayerName),
    ),
  );
}
