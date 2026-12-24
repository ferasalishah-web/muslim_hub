import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:muslim_hub/core/components/hub_toast.dart';
import 'package:muslim_hub/core/components/scrollable_column.dart';
import 'package:muslim_hub/core/components/sheets/battery_optimization_guide_sheet.dart';
import 'package:muslim_hub/core/constants/app_branding.dart';
import 'package:muslim_hub/core/design_system/hub_design_system.dart';
import 'package:muslim_hub/core/theme/hub_physics.dart';
import 'package:muslim_hub/core/typography/localized_font.dart';
import 'package:muslim_hub/core/typography/runtime_clock_font_loader.dart';
import 'package:muslim_hub/data/services/battery_optimization_service.dart';
import 'package:muslim_hub/data/services/notification_service.dart';
import 'package:muslim_hub/features/settings/presentation/widgets/settings_palette.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';

/// Step 4: Flagship Warm Obsidian & Illuminated Gold Prayer Notification
/// Preview (mirroring Muslim Hub's native Android countdown notification) +
/// 5s Test Adhan + Android Battery Reliability chip.
class OnboardingNotificationStep extends ConsumerWidget {
  const OnboardingNotificationStep({
    super.key,
    required this.palette,
    required this.isDark,
    required this.isUrdu,
  });

  final SettingsPalette palette;
  final bool isDark;
  final bool isUrdu;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final gold = HubColors.goldIcon(isDark);
    final fontFamily = localizedFontFamily(context);
    final isBatteryIgnored = ref.watch(isBatteryOptimizationIgnoredProvider);

    return ScrollableColumn(
      key: const ValueKey('step_notifications'),
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
      physics: kHubScrollPhysics,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 6),

        // 1. Flagship Native-Style Warm Obsidian & Gold Notification Preview
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: HubColors.surface(isDark),
            borderRadius: BorderRadius.circular(22),
            border: Border.all(
              color: HubColors.goldBorder(isDark),
              width: 1.0,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: isDark ? 0.42 : 0.08),
                blurRadius: 24,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // App Header Row + Illuminated Gold Countdown Capsule
              Row(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(9),
                    child: Image.asset(
                      AppBranding.appIcon,
                      width: 30,
                      height: 30,
                      fit: BoxFit.cover,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          AppBranding.appName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontFamily: fontFamily,
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                            color: HubColors.textPrimary(isDark),
                          ),
                        ),
                        Text(
                          isUrdu ? 'اگلی نماز · فجر' : 'Next Prayer · Fajr',
                          style: TextStyle(
                            fontFamily: fontFamily,
                            fontSize: 11,
                            color: HubColors.textSecondary(isDark),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: HubColors.goldSurface(isDark),
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(
                        color: HubColors.goldBorder(isDark),
                        width: 0.85,
                      ),
                    ),
                    child: Text(
                      '05:14 AM',
                      style: TextStyle(
                        fontFamily: RuntimeClockFontLoader.family,
                        fontFamilyFallback: const ['Urbanist'],
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                        color: gold,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),

              // Main Prayer Callout
              Text(
                isUrdu
                    ? 'نمازِ فجر کا وقت ہو چکا ہے'
                    : "It's time for Fajr prayer",
                style: TextStyle(
                  fontFamily: fontFamily,
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  color: HubColors.textPrimary(isDark),
                ),
              ),
              const SizedBox(height: 3),
              Text(
                isUrdu
                    ? 'حیّ علی الصلاۃ · حیّ علی الفلاح'
                    : "Hayya 'alas-Salah · Come to Prayer",
                style: TextStyle(
                  fontFamily: isUrdu ? arabicFontFamily : latinFontFamily,
                  fontSize: 12.5,
                  color: HubColors.textSecondary(isDark),
                ),
              ),
              const SizedBox(height: 14),

              // Interactive 5s Test Adhan Pill
              HubTouchFeedback(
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
                    color: HubColors.goldSurface(isDark),
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(
                      color: HubColors.goldBorder(isDark),
                      width: 0.8,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.play_arrow_rounded, size: 16, color: gold),
                      const SizedBox(width: 5),
                      Text(
                        isUrdu ? '5 سیکنڈ میں اذان ٹیسٹ کریں' : 'Test Adhan (5s)',
                        style: TextStyle(
                          fontFamily: fontFamily,
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: gold,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 22),

        // 2. Editorial Headline & Reassurance Copy
        Text(
          isUrdu ? 'ہر نماز کی بروقت یاد دہانی' : 'Never miss a sacred moment',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontFamily: fontFamily,
            fontSize: 24,
            fontWeight: FontWeight.w800,
            letterSpacing: isUrdu ? 0 : -0.4,
            height: isUrdu ? 1.45 : 1.18,
            color: HubColors.textPrimary(isDark),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          isUrdu
              ? 'فجر، اذان اور سحری و افطار کے لیے قابلِ اعتماد نوٹیفکیشنز — مکمل طور پر آف لائن'
              : 'Receive gentle Adhan alerts, live prayer countdowns, and Suhoor/Iftar reminders — completely offline.',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontFamily: fontFamily,
            fontSize: 13.5,
            height: isUrdu ? 1.5 : 1.42,
            color: HubColors.textSecondary(isDark),
          ),
        ),

        const SizedBox(height: 18),

        // 3. Smart Android Battery Reliability Tile
        if (isBatteryIgnored)
          HubCard(
            borderRadius: 14,
            padding: const EdgeInsets.symmetric(
              horizontal: 14,
              vertical: 11,
            ),
            child: Row(
              children: [
                Icon(
                  PhosphorIcons.checkCircleFill,
                  size: 18,
                  color: gold,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    isUrdu
                        ? 'بیک گراؤنڈ اذان مکمل طور پر محفوظ ہے'
                        : 'Background Adhan reliability is active',
                    style: TextStyle(
                      fontFamily: fontFamily,
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                      color: HubColors.textPrimary(isDark),
                    ),
                  ),
                ),
              ],
            ),
          )
        else
          HubCard(
            borderRadius: 14,
            onTap: () => showBatteryOptimizationGuideSheet(context),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
            child: Row(
              children: [
                const HubIconBadge(
                  icon: PhosphorIcons.batteryCharging,
                  size: 34,
                  iconSize: 17,
                  borderRadius: 10,
                ),
                const SizedBox(width: 11),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        isUrdu
                            ? 'لاک اسکرین پر یقینی اذان'
                            : 'Ensure Lock-Screen Adhan',
                        style: TextStyle(
                          fontFamily: fontFamily,
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: HubColors.textPrimary(isDark),
                        ),
                      ),
                      const SizedBox(height: 1),
                      Text(
                        isUrdu
                            ? 'بیٹری سیور سے بچاؤ کی 10 سیکنڈ گائیڈ'
                            : '10-second battery protection guide',
                        style: TextStyle(
                          fontFamily: fontFamily,
                          fontSize: 11.5,
                          color: HubColors.textSecondary(isDark),
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(
                  HubIcons.chevron(context),
                  size: 16,
                  color: HubColors.textMuted(isDark),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
