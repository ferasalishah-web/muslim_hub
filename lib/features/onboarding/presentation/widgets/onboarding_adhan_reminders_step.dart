import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:muslim_hub/core/components/hub_toast.dart';
import 'package:muslim_hub/core/components/scrollable_column.dart';
import 'package:muslim_hub/core/components/sheets/battery_optimization_guide_sheet.dart';
import 'package:muslim_hub/core/constants/app_branding.dart';
import 'package:muslim_hub/core/theme/hub_physics.dart';
import 'package:muslim_hub/core/typography/localized_font.dart';
import 'package:muslim_hub/data/services/battery_optimization_service.dart';
import 'package:muslim_hub/data/services/notification_service.dart';
import 'package:muslim_hub/features/settings/presentation/widgets/settings_palette.dart';

class OnboardingNotificationStep extends ConsumerWidget {
  final SettingsPalette palette;
  final bool isDark;
  final bool isUrdu;

  const OnboardingNotificationStep({
    super.key,
    required this.palette,
    required this.isDark,
    required this.isUrdu,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final accent = isDark ? const Color(0xFF34D399) : const Color(0xFF047857);
    final isBatteryIgnored = ref.watch(isBatteryOptimizationIgnoredProvider);

    return ScrollableColumn(
      key: const ValueKey('step_notifications'),
      padding: const EdgeInsets.fromLTRB(24, 10, 24, 16),
      physics: kHubScrollPhysics,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 12),
        // Upper Hero Stage: Floating Frosted Adhan Preview Card
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: isDark ? const Color(0xFF13221C) : Colors.white,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(
              color: accent.withValues(alpha: isDark ? 0.35 : 0.20),
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: isDark ? 0.45 : 0.08),
                blurRadius: 24,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: Image.asset(
                      AppBranding.appIcon,
                      width: 34,
                      height: 34,
                      fit: BoxFit.cover,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      AppBranding.appName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontFamily: localizedFontFamily(context),
                        fontSize: 13,
                        fontWeight: FontWeight.w800,
                        color: accent,
                      ),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: accent.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      isUrdu ? 'فجر 05:14' : 'Fajr • 05:14',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: accent,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Text(
                isUrdu
                    ? 'نمازِ فجر کا وقت ہو چکا ہے'
                    : "It's time for Fajr prayer",
                style: TextStyle(
                  fontFamily: localizedFontFamily(context),
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  color: palette.title,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                isUrdu
                    ? 'حیّ علی الصلاۃ • حیّ علی الفلاح'
                    : "Hayya 'alas-Salah • Come to Prayer",
                style: TextStyle(
                  fontFamily: isUrdu ? arabicFontFamily : latinFontFamily,
                  fontSize: 12.5,
                  color: palette.subtitle,
                ),
              ),
              const SizedBox(height: 14),
              InkWell(
                borderRadius: BorderRadius.circular(999),
                onTap: () async {
                  final notif = ref.read(notificationServiceProvider);
                  await notif.init();
                  await notif.requestPermissions();
                  await notif.scheduleTestNotification(
                    prayerName: isUrdu ? 'فجر' : 'Fajr',
                    soundAsset: 'assets/sounds/azan1.mp3',
                    volumeType: 'alarm',
                    delaySeconds: 5,
                  );
                  if (context.mounted) {
                    showHubToast(
                      context,
                      isUrdu
                          ? '5 سیکنڈ میں اذان چلے گی، اسکرین لاک کر کے چیک کریں!'
                          : 'Adhan test scheduled in 5s. Lock your screen to verify!',
                      type: HubToastType.info,
                    );
                  }
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 7,
                  ),
                  decoration: BoxDecoration(
                    color: accent.withValues(alpha: isDark ? 0.20 : 0.10),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.play_arrow_rounded, size: 16, color: accent),
                      const SizedBox(width: 5),
                      Flexible(
                        child: Text(
                          isUrdu ? '5 سیکنڈ اذان ٹیسٹ' : 'Preview Adhan (5s)',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontFamily: localizedFontFamily(context),
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: accent,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 26),

        // Editorial Lower Copy
        Text(
          isUrdu ? 'فجر کی اذان کبھی نہ چھوٹے' : 'Never miss Fajr again',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: palette.title,
            fontFamily: localizedFontFamily(context),
            fontSize: 25,
            fontWeight: FontWeight.w800,
            height: isUrdu ? 1.45 : 1.15,
            letterSpacing: isUrdu ? 0 : -0.45,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          isUrdu
              ? 'پرسکون اذان اور بروقت یاد دہانی — اسکرین بند ہونے پر بھی۔'
              : 'Peaceful Adhan alerts that ring on time, even when your phone sleeps.',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: palette.subtitle,
            fontFamily: localizedFontFamily(context),
            fontSize: 14.5,
            height: isUrdu ? 1.6 : 1.45,
          ),
        ),
        const SizedBox(height: 20),

        // Quiet Background Adhan Protection Pill
        Center(
          child: InkWell(
            borderRadius: BorderRadius.circular(999),
            onTap: () => showBatteryOptimizationGuideSheet(context),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
              decoration: BoxDecoration(
                color: isDark
                    ? Colors.white.withValues(alpha: 0.05)
                    : Colors.black.withValues(alpha: 0.04),
                borderRadius: BorderRadius.circular(999),
                border: Border.all(
                  color: isBatteryIgnored
                      ? accent.withValues(alpha: 0.45)
                      : (isDark
                          ? Colors.white.withValues(alpha: 0.09)
                          : Colors.black.withValues(alpha: 0.08)),
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    isBatteryIgnored
                        ? Icons.verified_rounded
                        : Icons.battery_saver_rounded,
                    size: 16,
                    color: accent,
                  ),
                  const SizedBox(width: 7),
                  Flexible(
                    child: Text(
                      isBatteryIgnored
                          ? (isUrdu
                              ? 'پس منظر اذان محفوظ ہے'
                              : 'Background Adhan Protected')
                          : (isUrdu
                              ? 'پس منظر اذان کی اجازت دیں'
                              : 'Protect Background Adhan'),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontFamily: localizedFontFamily(context),
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                        color: isBatteryIgnored ? accent : palette.title,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
