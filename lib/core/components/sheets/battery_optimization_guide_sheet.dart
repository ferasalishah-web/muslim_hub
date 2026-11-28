import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:muslim_hub/core/components/hub_bottom_sheet.dart';
import 'package:muslim_hub/core/theme/app_colors.dart';
import 'package:muslim_hub/data/services/battery_optimization_service.dart';
import 'package:muslim_hub/data/services/native_adhan_bridge.dart';
import 'package:muslim_hub/features/prayer_times/application/prayer_reliability_provider.dart';

/// Shows the Quiet-Luxury Battery, OEM Auto-Start & Background Adhan Guide Sheet.
void showBatteryOptimizationGuideSheet(BuildContext context) {
  HubBottomSheet.show(
    context: context,
    child: const BatteryOptimizationGuideSheet(),
  );
}

class BatteryOptimizationGuideSheet extends ConsumerStatefulWidget {
  const BatteryOptimizationGuideSheet({super.key});

  @override
  ConsumerState<BatteryOptimizationGuideSheet> createState() =>
      _BatteryOptimizationGuideSheetState();
}

class _BatteryOptimizationGuideSheetState
    extends ConsumerState<BatteryOptimizationGuideSheet> {
  String _manufacturer = '';

  @override
  void initState() {
    super.initState();
    _loadDeviceInfo();
  }

  Future<void> _loadDeviceInfo() async {
    final diag = await ref
        .read(nativeAdhanBridgeProvider)
        .getReliabilityDiagnostics();
    if (!mounted || diag == null) return;
    setState(() => _manufacturer = diag.manufacturer);
  }

  String _oemHint(bool isUrdu) {
    final m = _manufacturer.trim().toLowerCase();
    if (m.contains('xiaomi') || m.contains('redmi') || m.contains('poco')) {
      return isUrdu
          ? 'Xiaomi / Redmi: Autostart فعال کریں اور Battery Saver کو "No restrictions" پر سیٹ کریں۔'
          : 'Xiaomi / Redmi: Enable Autostart and set Battery Saver to "No restrictions".';
    }
    if (m.contains('samsung')) {
      return isUrdu
          ? 'Samsung: Battery کو "Unrestricted" کریں اور App کو Sleeping Apps سے نکالیں۔'
          : 'Samsung: Set Battery to "Unrestricted" and exclude Muslim Hub from Sleeping apps.';
    }
    if (m.contains('oppo') || m.contains('realme') || m.contains('oneplus')) {
      return isUrdu
          ? 'Oppo / Realme / OnePlus: App Info میں Allow auto-launch اور Allow background activity فعال کریں۔'
          : 'Oppo / Realme / OnePlus: Enable "Allow auto-launch" and "Allow background activity".';
    }
    if (m.contains('vivo') || m.contains('iqoo')) {
      return isUrdu
          ? 'Vivo / iQOO: Background power consumption کو "High background power usage" پر سیٹ کریں۔'
          : 'Vivo / iQOO: Allow "High background power consumption" in Battery settings.';
    }
    if (m.contains('tecno') || m.contains('infinix') || m.contains('itel')) {
      return isUrdu
          ? 'TECNO / Infinix: App Info میں Battery کو "Unrestricted" کریں اور Auto-start کی اجازت دیں۔'
          : 'TECNO / Infinix: Set Battery to "Unrestricted" and allow Auto-start.';
    }
    if (m.contains('huawei') || m.contains('honor')) {
      return isUrdu
          ? 'Huawei / Honor: App Launch میں Automatic manage بند کر کے تینوں دستی ٹوگل فعال کریں۔'
          : 'Huawei / Honor: Disable Automatic manage in App Launch and enable all manual toggles.';
    }
    return isUrdu
        ? 'پس منظر کی پابندیاں ہٹائیں تاکہ آف لائن اور Doze موڈ میں بھی اذان ٹھیک وقت پر چلے۔'
        : 'Allow background startup and disable power restrictions so Adhan rings offline in Doze.';
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isUrdu = Localizations.localeOf(context).languageCode == 'ur';
    final isIgnored = ref.watch(isBatteryOptimizationIgnoredProvider);
    final reliability = ref.watch(adhanReliabilityProvider);
    final reliabilityNotifier = ref.read(adhanReliabilityProvider.notifier);
    final statusColor =
        isIgnored ? const Color(0xFF047857) : const Color(0xFFD97706);

    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: statusColor.withValues(alpha: 0.15),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    isIgnored
                        ? Icons.check_circle_rounded
                        : Icons.battery_alert_rounded,
                    color: statusColor,
                    size: 24,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        isUrdu
                            ? 'پس منظر اذان اور بیٹری سیٹنگز'
                            : 'Background Adhan & Battery',
                        style: TextStyle(
                          fontFamily: 'Urbanist',
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          color: HubColors.textPrimary(isDark),
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        isIgnored
                            ? (isUrdu
                                ? 'اذان کے درست اوقات محفوظ ہیں'
                                : '0-delay Adhan alerts guaranteed')
                            : (isUrdu
                                ? 'بروقت اذان کے لیے بیٹری کی پابندیاں ہٹائیں'
                                : 'Remove restrictions for 0-delay Adhan'),
                        style: TextStyle(
                          fontFamily: 'Urbanist',
                          fontSize: 12.5,
                          color: HubColors.textMuted(isDark),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              decoration: BoxDecoration(
                color: statusColor.withValues(alpha: isDark ? 0.15 : 0.08),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: statusColor.withValues(alpha: 0.3)),
              ),
              child: Row(
                children: [
                  Icon(
                    isIgnored
                        ? Icons.verified_user_rounded
                        : Icons.warning_amber_rounded,
                    size: 20,
                    color: statusColor,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      isIgnored
                          ? (isUrdu
                              ? 'بیٹری آپٹیمائزیشن ہٹائی جا چکی ہے۔ اذان پس منظر میں وقت پر گونجے گی۔'
                              : 'Battery optimization removed. Adhan is protected from background sleep.')
                          : (isUrdu
                              ? 'فون سسٹم اذان کا الارم روک سکتا ہے۔ برائے مہربانی "Unrestricted" منتخب کریں۔'
                              : 'System power saving can delay background alarms. Set Battery to Unrestricted.'),
                      style: TextStyle(
                        fontFamily: 'Urbanist',
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                        color: statusColor,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),

            if (!isIgnored) ...[
              _ActionGuideCard(
                isDark: isDark,
                icon: Icons.settings_applications_rounded,
                iconColor: HubColors.sagePrimary,
                title: isUrdu
                    ? '۱. ایپ بیٹری سیٹنگز (تجویز کردہ)'
                    : 'Direct App Info (Recommended)',
                subtitle: isUrdu
                    ? 'ایپ انفو کھولیں → Battery → "Unrestricted" منتخب کریں'
                    : 'Open Muslim Hub Info → Tap Battery → Choose "Unrestricted"',
                buttonLabel:
                    isUrdu ? 'ایپ سیٹنگز کھولیں' : 'Open Muslim Hub App Info',
                isPrimary: true,
                onTap: () => ref
                    .read(isBatteryOptimizationIgnoredProvider.notifier)
                    .openAppDetails(),
              ),
              const SizedBox(height: 10),
              _ActionGuideCard(
                isDark: isDark,
                icon: Icons.rocket_launch_rounded,
                iconColor: const Color(0xFF047857),
                title: isUrdu
                    ? '۲. آٹو اسٹارٹ اور بیک گراؤنڈ کنٹرول'
                    : 'Device Auto-Start Manager',
                subtitle: _oemHint(isUrdu),
                buttonLabel: isUrdu
                    ? 'آٹو اسٹارٹ سیٹنگز کھولیں'
                    : 'Open Auto-Start / Background',
                isPrimary: false,
                onTap: () => ref
                    .read(isBatteryOptimizationIgnoredProvider.notifier)
                    .openOemAutoStartSettings(),
              ),
              const SizedBox(height: 10),
              _ActionGuideCard(
                isDark: isDark,
                icon: Icons.battery_saver_rounded,
                iconColor: const Color(0xFF047857),
                title: isUrdu
                    ? '۳. سسٹم بیٹری لسٹ'
                    : 'System Battery Optimization List',
                subtitle: isUrdu
                    ? 'اوپر "All apps" منتخب کر کے Muslim Hub کو "Don\'t optimize" پر سیٹ کریں'
                    : 'Switch filter to "All apps", locate Muslim Hub, choose "Don\'t optimize"',
                buttonLabel: isUrdu
                    ? 'سسٹم بیٹری لسٹ کھولیں'
                    : 'Open System Battery List',
                isPrimary: false,
                onTap: () => ref
                    .read(isBatteryOptimizationIgnoredProvider.notifier)
                    .openBatterySettings(),
              ),
              const SizedBox(height: 12),

              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                decoration: BoxDecoration(
                  color: isDark
                      ? const Color(0xFF141D1A)
                      : const Color(0xFFF3F7F5),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(
                      Icons.help_outline_rounded,
                      size: 16,
                      color: HubColors.sagePrimary,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        isUrdu
                            ? 'اہم وضاحت: اینڈرائیڈ میں "Not Optimized" فہرست صرف پہلے سے فعال ایپس دکھاتی ہے۔ اگر سسٹم لسٹ کھلے تو اوپر ڈراپ ڈاؤن سے "All apps" منتخب کریں، پھر مسلم ہب چنیں۔'
                            : 'Note: Android\'s "Not Optimized" list only shows apps already exempted. Switch the top dropdown to "All apps", then select Muslim Hub.',
                        style: TextStyle(
                          fontFamily: 'Urbanist',
                          fontSize: 11,
                          color: HubColors.textMuted(isDark),
                          height: 1.35,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ] else ...[
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: isDark ? const Color(0xFF1E2825) : Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: HubColors.borderSubtle(isDark)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      isUrdu
                          ? 'ڈیوائس آٹو اسٹارٹ چیک'
                          : 'OEM Auto-Start Tip',
                      style: TextStyle(
                        fontFamily: 'Urbanist',
                        fontSize: 13.5,
                        fontWeight: FontWeight.w700,
                        color: HubColors.textPrimary(isDark),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      _oemHint(isUrdu),
                      style: TextStyle(
                        fontFamily: 'Urbanist',
                        fontSize: 12,
                        color: HubColors.textMuted(isDark),
                        height: 1.4,
                      ),
                    ),
                    const SizedBox(height: 10),
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton.icon(
                        onPressed: () => ref
                            .read(isBatteryOptimizationIgnoredProvider.notifier)
                            .openOemAutoStartSettings(),
                        icon: const Icon(Icons.rocket_launch_rounded, size: 16),
                        label: Text(
                          isUrdu
                              ? 'آٹو اسٹارٹ چیک کریں'
                              : 'Check OEM Auto-Start Settings',
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
            if (!reliability.notificationsEnabled ||
                !reliability.exactAlarmsGranted ||
                !reliability.fullScreenIntentGranted) ...[
              const SizedBox(height: 10),
              _ActionGuideCard(
                isDark: isDark,
                icon: Icons.alarm_on_rounded,
                iconColor: const Color(0xFFD97706),
                title: isUrdu
                    ? 'الارم اور لاک اسکرین اجازتیں'
                    : 'Alarm & Lock-Screen Permissions',
                subtitle: isUrdu
                    ? (!reliability.notificationsEnabled
                        ? 'نوٹیفکیشن کی اجازت باقی ہے'
                        : (!reliability.exactAlarmsGranted
                            ? 'عین وقت الارم (Exact Alarm) فعال کریں'
                            : 'لاک اسکرین اذان فل اسکرین کی اجازت دیں'))
                    : (!reliability.notificationsEnabled
                        ? 'Grant notification permission so Adhan alerts can appear.'
                        : (!reliability.exactAlarmsGranted
                            ? 'Allow Exact Alarms so prayers trigger on the exact minute.'
                            : 'Allow Full-Screen Alerts so Adhan wakes your lock screen.')),
                buttonLabel: isUrdu ? 'ابھی فعال کریں' : 'Fix Permission Now',
                isPrimary: true,
                onTap: () => reliabilityNotifier.fixNextMissingStep(context),
              ),
            ],
            const SizedBox(height: 14),

            SizedBox(
              width: double.infinity,
              child: TextButton(
                onPressed: () => Navigator.of(context).pop(),
                style: TextButton.styleFrom(
                  foregroundColor: HubColors.textMuted(isDark),
                  padding: const EdgeInsets.symmetric(vertical: 12),
                ),
                child: Text(
                  isUrdu ? 'بند کریں' : 'Done',
                  style: const TextStyle(
                    fontFamily: 'Urbanist',
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ActionGuideCard extends StatelessWidget {
  const _ActionGuideCard({
    required this.isDark,
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.subtitle,
    required this.buttonLabel,
    required this.isPrimary,
    required this.onTap,
  });

  final bool isDark;
  final IconData icon;
  final Color iconColor;
  final String title;
  final String subtitle;
  final String buttonLabel;
  final bool isPrimary;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E2825) : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: HubColors.borderSubtle(isDark)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: iconColor.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, size: 18, color: iconColor),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        fontFamily: 'Urbanist',
                        fontSize: 13.5,
                        fontWeight: FontWeight.w700,
                        color: HubColors.textPrimary(isDark),
                      ),
                    ),
                    Text(
                      subtitle,
                      style: TextStyle(
                        fontFamily: 'Urbanist',
                        fontSize: 11.5,
                        color: HubColors.textMuted(isDark),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            child: isPrimary
                ? FilledButton.icon(
                    onPressed: onTap,
                    style: FilledButton.styleFrom(
                      backgroundColor: HubColors.sagePrimary,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      padding: const EdgeInsets.symmetric(vertical: 11),
                    ),
                    icon: const Icon(Icons.open_in_new_rounded, size: 16),
                    label: Text(
                      buttonLabel,
                      style: const TextStyle(
                        fontFamily: 'Urbanist',
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  )
                : OutlinedButton.icon(
                    onPressed: onTap,
                    style: OutlinedButton.styleFrom(
                      foregroundColor: HubColors.textPrimary(isDark),
                      side: BorderSide(color: HubColors.borderSubtle(isDark)),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      padding: const EdgeInsets.symmetric(vertical: 11),
                    ),
                    icon: const Icon(Icons.tune_rounded, size: 16),
                    label: Text(
                      buttonLabel,
                      style: const TextStyle(
                        fontFamily: 'Urbanist',
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}
