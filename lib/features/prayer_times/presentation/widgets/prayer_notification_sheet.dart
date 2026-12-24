import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:muslim_hub/core/components/hub_bottom_sheet.dart';
import 'package:muslim_hub/core/components/hub_section_header.dart';
import 'package:muslim_hub/core/components/hub_toast.dart';
import 'package:muslim_hub/core/components/hub_touch_feedback.dart';
import 'package:muslim_hub/core/components/motion/hub_staggered_entrance.dart';
import 'package:muslim_hub/core/design_system/hub_design_tokens.dart';
import 'package:muslim_hub/core/theme/app_colors.dart';
import 'package:muslim_hub/core/theme/hub_spacing.dart';
import 'package:muslim_hub/core/typography/localized_font.dart';
import 'package:muslim_hub/core/utils/test_environment.dart';
import 'package:muslim_hub/data/services/notification_service.dart';
import 'package:muslim_hub/features/prayer_times/application/prayer_reliability_provider.dart';
import 'package:muslim_hub/features/prayer_times/application/prayer_times_settings.dart';

/// Opens the unified, single-sheet Prayer Notification Control Center from the
/// bottom — replacing nested full-screen Editor -> Sound -> Timing pushes.
Future<void> showPrayerNotificationSheet(
  BuildContext context,
  PrayerNotifKey prayerKey,
  String prayerName,
) {
  final isUrdu = Localizations.localeOf(context).languageCode == 'ur';
  return HubBottomSheet.show<void>(
    context: context,
    headerIcon: Icons.notifications_active_outlined,
    title: prayerName,
    subtitle: isUrdu
        ? 'اذان، آواز اور یاددہانی کی فوری ترتیب'
        : 'Alert sound, volume channel & reminder timing',
    child: _PrayerNotificationSheetBody(
      prayerKey: prayerKey,
      prayerName: prayerName,
    ),
  );
}

/// Opens the global Notification Timing picker as a slide-up bottom sheet.
Future<void> showNotificationTimingSheet(BuildContext context) {
  final isUrdu = Localizations.localeOf(context).languageCode == 'ur';
  return HubBottomSheet.show<void>(
    context: context,
    headerIcon: Icons.schedule_rounded,
    title: isUrdu ? 'اطلاع کا وقت' : 'Notification Time',
    subtitle: isUrdu
        ? 'اذان وقت پر بجے گی · اضافی وضو یاددہانی منتخب کریں'
        : 'Adhan rings on time · optional Wudu reminder before',
    child: const _NotificationTimingSheetBody(),
  );
}

class _PrayerNotificationSheetBody extends ConsumerStatefulWidget {
  const _PrayerNotificationSheetBody({
    required this.prayerKey,
    required this.prayerName,
  });

  final PrayerNotifKey prayerKey;
  final String prayerName;

  @override
  ConsumerState<_PrayerNotificationSheetBody> createState() =>
      _PrayerNotificationSheetBodyState();
}

class _PrayerNotificationSheetBodyState
    extends ConsumerState<_PrayerNotificationSheetBody> {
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

  @override
  Widget build(BuildContext context) {
    final isUrdu = Localizations.localeOf(context).languageCode == 'ur';
    final settings = ref.watch(prayerTimesSettingsNotifierProvider);
    final notifier = ref.read(prayerTimesSettingsNotifierProvider.notifier);

    final enabled = settings.notificationSettings[widget.prayerKey] == true;
    final currentSound = settings.getSound(widget.prayerKey);
    final currentVolume = settings.getVolumeType(widget.prayerKey);
    final currentTiming = settings.notificationTiming;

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
          // 1. Master Enable / Mute Card
          HubStaggeredEntrance(
            index: 0,
            child: HubSheetGroupCard(
              children: [
                HubSheetToggleTile(
                  icon: enabled
                      ? Icons.notifications_active_rounded
                      : Icons.notifications_off_outlined,
                  title: isUrdu ? 'نماز کی اطلاع' : 'Prayer Alert',
                  subtitle: enabled
                      ? currentSound.getSummaryLabel(
                          context,
                          currentVolume,
                        )
                      : (isUrdu ? 'خاموش (بند)' : 'Muted'),
                  value: enabled,
                  onChanged: (_) async {
                    final ok = await notifier.toggleNotification(
                      widget.prayerKey,
                    );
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

          // Smoothly reveal Sound, Channel, Timing & Test controls when enabled
          AnimatedSize(
            duration: const Duration(milliseconds: 280),
            curve: Curves.easeOutCubic,
            alignment: Alignment.topCenter,
            child: enabled
                ? Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const SizedBox(height: 18),
                      _SheetSectionLabel(
                        title: isUrdu ? 'اطلاع کی آواز' : 'Alert Sound',
                      ),
                      const SizedBox(height: 8),
                      for (final sound in widget.prayerKey.availableSounds) ...[
                        HubSheetOptionTile(
                          icon: switch (sound) {
                            NotificationSound.silent =>
                              Icons.notifications_off_rounded,
                            NotificationSound.default_ =>
                              Icons.notifications_rounded,
                            NotificationSound.falahSound =>
                              Icons.graphic_eq_rounded,
                          },
                          title: sound.getLabel(context),
                          subtitle: switch (sound) {
                            NotificationSound.silent => isUrdu
                                ? 'صرف اسکرین پر خاموش اطلاع'
                                : 'Visual banner only, no sound',
                            NotificationSound.default_ => isUrdu
                                ? 'فون کی عام نوٹیفکیشن ٹون'
                                : 'System default notification chime',
                            NotificationSound.falahSound => isUrdu
                                ? 'خوبصورت اذان کی آواز'
                                : 'Full Adhan audio alert',
                          },
                          selected: currentSound == sound,
                          onTap: () => notifier.setNotificationSound(
                            widget.prayerKey,
                            sound,
                          ),
                        ),
                        const SizedBox(height: 8),
                      ],

                      // Smoothly reveal Alarm vs Notification channel for Adhan
                      AnimatedSize(
                        duration: const Duration(milliseconds: 240),
                        curve: Curves.easeOutCubic,
                        child: currentSound == NotificationSound.falahSound
                            ? Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  const SizedBox(height: 10),
                                  _SheetSectionLabel(
                                    title: isUrdu
                                        ? 'آواز کا چینل'
                                        : 'Audio Channel',
                                  ),
                                  const SizedBox(height: 8),
                                  Row(
                                    children: [
                                      for (final vol
                                          in NotificationVolumeType.values) ...[
                                        Expanded(
                                          child: _ChannelPill(
                                            label: vol ==
                                                    NotificationVolumeType.alarm
                                                ? (isUrdu
                                                      ? 'الارم والیوم'
                                                      : 'Alarm Volume')
                                                : (isUrdu
                                                      ? 'نوٹیفکیشن والیوم'
                                                      : 'Notification'),
                                            icon: vol ==
                                                    NotificationVolumeType.alarm
                                                ? Icons.alarm_rounded
                                                : Icons.volume_up_rounded,
                                            selected: currentVolume == vol,
                                            onTap: () => notifier
                                                .setNotificationVolumeType(
                                                  widget.prayerKey,
                                                  vol,
                                                ),
                                          ),
                                        ),
                                        if (vol !=
                                            NotificationVolumeType.values.last)
                                          const SizedBox(width: 8),
                                      ],
                                    ],
                                  ),
                                ],
                              )
                            : const SizedBox.shrink(),
                      ),

                      const SizedBox(height: 16),
                      _SheetSectionLabel(
                        title: isUrdu ? 'یاددہانی کا وقت' : 'Reminder Timing',
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          for (final timing in NotificationTiming.values)
                            _TimingChip(
                              label: timing.getLabel(context),
                              selected: currentTiming == timing,
                              onTap: () => notifier.setNotificationTiming(
                                timing,
                              ),
                            ),
                        ],
                      ),

                      const SizedBox(height: 20),
                      HubSheetPrimaryButton(
                        enabled: _secondsLeft == 0,
                        icon: _secondsLeft > 0
                            ? Icons.timer_rounded
                            : Icons.play_circle_outline_rounded,
                        label: _secondsLeft > 0
                            ? (isUrdu
                                  ? '$_secondsLeft سیکنڈ میں اذان چلے گی...'
                                  : 'Ringing in ${_secondsLeft}s...')
                            : (isUrdu
                                  ? 'اذان ٹیسٹ کریں (5 سیکنڈ)'
                                  : 'Test Adhan Alert (5s)'),
                        onTap: () => _testNotification(settings),
                      ),
                    ],
                  )
                : const SizedBox.shrink(),
          ),
        ],
      ),
    );
  }
}

class _NotificationTimingSheetBody extends ConsumerWidget {
  const _NotificationTimingSheetBody();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final current = ref
        .watch(prayerTimesSettingsNotifierProvider)
        .notificationTiming;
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
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: isDark
                  ? const Color(0xFF221F1A)
                  : const Color(0xFFF5EFE4),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: HubColors.goldAccent.withValues(
                  alpha: isDark ? 0.28 : 0.22,
                ),
              ),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  Icons.info_outline_rounded,
                  size: 18,
                  color: HubColors.accentText(isDark),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    isUrdu
                        ? 'اذان ہمیشہ عین نماز کے وقت پر ہی بجے گی۔ پہلے کا وقت منتخب کرنے پر وضو کی تیاری کیلئے اضافی یاددہانی ملے گی۔'
                        : 'Adhan always rings on time (:00). Choosing an earlier option adds a quiet Wudu preparation reminder before each prayer.',
                    style: TextStyle(
                      color: HubColors.textSecondary(isDark),
                      fontFamily: localizedFontFamily(context),
                      fontSize: 12.5,
                      height: isUrdu ? 1.55 : 1.35,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          for (final (i, timing) in NotificationTiming.values.indexed) ...[
            HubStaggeredEntrance(
              index: i,
              child: HubSheetOptionTile(
                title: timing.getLabel(context),
                selected: timing == current,
                onTap: () {
                  ref
                      .read(prayerTimesSettingsNotifierProvider.notifier)
                      .setNotificationTiming(timing);
                  Navigator.of(context).maybePop();
                },
              ),
            ),
            if (i < NotificationTiming.values.length - 1)
              const SizedBox(height: 8),
          ],
        ],
      ),
    );
  }
}

class _SheetSectionLabel extends StatelessWidget {
  const _SheetSectionLabel({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) => HubSectionHeader(
    title: title,
    padding: EdgeInsets.zero,
  );
}

class _ChannelPill extends StatelessWidget {
  const _ChannelPill({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final activeBg = HubDesignTokens.primaryButtonBg(isDark);
    final activeFg = HubDesignTokens.primaryButtonFg(isDark);
    return HubTouchFeedback(
      onTap: () {
        if (!isTestBinding) {
          HapticFeedback.selectionClick();
        }
        onTap();
      },
      borderRadius: BorderRadius.circular(14),
      scaleFactor: 0.97,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
        decoration: BoxDecoration(
          color: selected
              ? activeBg
              : (isDark ? const Color(0xFF161513) : const Color(0xFFFFFFFF)),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: selected ? activeBg : HubColors.borderSubtle(isDark),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 16,
              color: selected ? activeFg : HubColors.textSecondary(isDark),
            ),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontFamily: localizedFontFamily(context),
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: selected ? activeFg : HubColors.textPrimary(isDark),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TimingChip extends StatelessWidget {
  const _TimingChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final activeBg = HubDesignTokens.primaryButtonBg(isDark);
    final activeFg = HubDesignTokens.primaryButtonFg(isDark);
    return HubTouchFeedback(
      onTap: () {
        if (!isTestBinding) {
          HapticFeedback.selectionClick();
        }
        onTap();
      },
      borderRadius: BorderRadius.circular(999),
      scaleFactor: 0.96,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
        decoration: BoxDecoration(
          color: selected
              ? activeBg
              : (isDark ? const Color(0xFF161513) : const Color(0xFFFFFFFF)),
          borderRadius: BorderRadius.circular(999),
          border: Border.all(
            color: selected ? activeBg : HubColors.borderSubtle(isDark),
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontFamily: localizedFontFamily(context),
            fontSize: 12.5,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
            color: selected ? activeFg : HubColors.textPrimary(isDark),
          ),
        ),
      ),
    );
  }
}
