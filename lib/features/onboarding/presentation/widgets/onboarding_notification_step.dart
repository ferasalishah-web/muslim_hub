import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:muslim_hub/core/components/artwork/hub_illustrated_hero.dart';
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
    return ScrollableColumn(
      key: const ValueKey('step_notifications'),
      padding: const EdgeInsets.fromLTRB(20, 10, 20, 16),
      physics: kHubScrollPhysics,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        HubIllustratedHero(
          sceneType: HubSceneType.onboardingNotification,
          borderRadius: 20,
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 22),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFF047857)
                      .withValues(alpha: isDark ? 0.35 : 0.12),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  isUrdu ? 'یاد دہانی' : 'TIMELY REMINDERS',
                  style: TextStyle(
                    fontFamily: localizedFontFamily(context),
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                    color: isDark
                        ? const Color(0xFF6EE7B7)
                        : const Color(0xFF047857),
                    letterSpacing: 0.5,
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                isUrdu ? 'باجماعت نماز اور اذان' : 'Never miss a prayer',
                style: TextStyle(
                  fontFamily: localizedFontFamily(context),
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: palette.title,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                isUrdu
                    ? 'مصروف دن میں اللہ کے ذکر کے لیے پرسکون نوٹیفیکیشنز'
                    : 'Peaceful, respectful notifications call you to success.',
                style: TextStyle(
                  fontFamily: localizedFontFamily(context),
                  fontSize: 12,
                  height: isUrdu ? 1.55 : 1.3,
                  color: palette.subtitle,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 22),
        Text(
          isUrdu ? 'نماز کی یاد دہانی' : 'Prayer Reminders',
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
              ? 'بروقت نماز ادا کرنے کے لیے پرسکون اذان اور نوٹیفیکیشنز حاصل کریں۔'
              : 'Receive timely, peaceful alerts so you stay mindful of your prayers throughout the day.',
          style: TextStyle(
            color: palette.subtitle,
            fontFamily: localizedFontFamily(context),
            fontSize: 14,
            height: isUrdu ? 1.65 : 1.45,
          ),
        ),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: isDark ? const Color(0xFF161F1B) : Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: const Color(0xFF047857)
                  .withValues(alpha: isDark ? 0.35 : 0.18),
              width: 1.2,
            ),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF047857)
                    .withValues(alpha: isDark ? 0.20 : 0.06),
                blurRadius: 14,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.asset(
                  AppBranding.appIcon,
                  width: 44,
                  height: 44,
                  fit: BoxFit.cover,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            AppBranding.appName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontFamily: localizedFontFamily(context),
                              fontSize: 12.5,
                              fontWeight: FontWeight.w700,
                              color: const Color(0xFF047857),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          'Now',
                          style: TextStyle(
                            fontSize: 11,
                            color: palette.subtitle,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 3),
                    Text(
                      isUrdu
                          ? 'نمازِ ظہر کا وقت ہو چکا ہے'
                          : "It's time for the Dhuhr prayer",
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontFamily: localizedFontFamily(context),
                        fontSize: 14.5,
                        fontWeight: FontWeight.w700,
                        color: palette.title,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      isUrdu
                          ? 'حیّ علی الصلاۃ • حیّ علی الفلاح'
                          : 'Hayya \'alas-Salah • Come to Prayer',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontFamily: isUrdu
                            ? arabicFontFamily
                            : latinFontFamily,
                        fontSize: 12,
                        color: palette.subtitle,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: InkWell(
                        borderRadius: BorderRadius.circular(10),
                        onTap: () async {
                          final notif = ref.read(notificationServiceProvider);
                          await notif.init();
                          await notif.requestPermissions();
                          await notif.scheduleTestNotification(
                            prayerName: isUrdu ? 'ظہر' : 'Dhuhr',
                            soundAsset: 'assets/sounds/azan1.mp3',
                            volumeType: 'alarm',
                            delaySeconds: 5,
                          );
                          if (context.mounted) {
                            showHubToast(
                              context,
                              isUrdu
                                  ? '5 سیکنڈ میں اذان چلے گی، اسکرین لاک کر کے چیک کریں!'
                                  : 'Exact Adhan test scheduled in 5s. Lock your screen to verify!',
                              type: HubToastType.info,
                            );
                          }
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFF047857)
                                .withValues(alpha: isDark ? 0.25 : 0.1),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.play_arrow_rounded,
                                size: 15,
                                color: isDark
                                    ? const Color(0xFF6EE7B7)
                                    : const Color(0xFF047857),
                              ),
                              const SizedBox(width: 4),
                              Flexible(
                                child: Text(
                                  isUrdu ? '5 سیکنڈ اذان ٹیسٹ' : 'Test Adhan (5s)',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontFamily: localizedFontFamily(context),
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w700,
                                    color: isDark
                                        ? const Color(0xFF6EE7B7)
                                        : const Color(0xFF047857),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(16),
            onTap: () => showBatteryOptimizationGuideSheet(context),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              decoration: BoxDecoration(
                color: palette.card,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: palette.divider,
                  width: 1,
                ),
              ),
              child: Row(
                children: [
                  Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: const Color(0xFF047857).withValues(alpha: 0.12),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.battery_saver_rounded,
                      color: Color(0xFF047857),
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          isUrdu ? 'بروقت اذان کی درستگی' : 'Exact Background Adhan',
                          style: TextStyle(
                            fontFamily: localizedFontFamily(context),
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: palette.title,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          isUrdu
                              ? 'بغیر تاخیر اذان کے لیے بیٹری پابندی ہٹائیں'
                              : 'Remove battery restrictions for 0-delay alarms',
                          style: TextStyle(
                            fontFamily: localizedFontFamily(context),
                            fontSize: 11.5,
                            color: palette.subtitle,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Builder(
                    builder: (context) {
                      final isIgnored = ref.watch(isBatteryOptimizationIgnoredProvider);
                      if (isIgnored) {
                        return Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                          decoration: BoxDecoration(
                            color: const Color(0xFF047857).withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(Icons.check_circle_rounded, size: 14, color: Color(0xFF047857)),
                              const SizedBox(width: 4),
                              Text(
                                isUrdu ? 'فعال ہے' : 'Enabled',
                                style: TextStyle(
                                  fontFamily: localizedFontFamily(context),
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  color: const Color(0xFF047857),
                                ),
                              ),
                            ],
                          ),
                        );
                      }
                      return TextButton(
                        onPressed: () => showBatteryOptimizationGuideSheet(context),
                        style: TextButton.styleFrom(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                          minimumSize: Size.zero,
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          foregroundColor: const Color(0xFF047857),
                        ),
                        child: Text(
                          isUrdu ? 'سیٹ کریں' : 'Enable',
                          style: TextStyle(
                            fontFamily: localizedFontFamily(context),
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      );
                    },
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

