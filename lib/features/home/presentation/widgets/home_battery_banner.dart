import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:muslim_hub/core/components/sheets/battery_optimization_guide_sheet.dart';
import 'package:muslim_hub/core/theme/hub_spacing.dart';
import 'package:muslim_hub/core/typography/localized_font.dart';
import 'package:muslim_hub/data/services/battery_optimization_service.dart';

/// A prominent, non-intrusive alert banner displayed on the Home Screen
/// whenever Android battery saver or OEM task killers restrict background Adhan alarms.
/// Auto-dismisses with an animated transition the moment the user grants exemption.
class HomeBatteryBanner extends ConsumerWidget {
  const HomeBatteryBanner({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isIgnored = ref.watch(isBatteryOptimizationIgnoredProvider);

    // If battery optimization is already disabled, do not show any banner.
    if (isIgnored) {
      return const SizedBox.shrink();
    }

    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isUrdu = Localizations.localeOf(context).languageCode == 'ur';

    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: HubSpacing.lg,
        vertical: HubSpacing.compact,
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(HubSpacing.radiusCard),
          onTap: () => showBatteryOptimizationGuideSheet(context),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF231C12) : const Color(0xFFFEF3C7),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: const Color(
                  0xFFD97706,
                ).withValues(alpha: isDark ? 0.45 : 0.35),
                width: 1.2,
              ),
              boxShadow: [
                BoxShadow(
                  color: const Color(
                    0xFFD97706,
                  ).withValues(alpha: isDark ? 0.20 : 0.08),
                  blurRadius: 12,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: Row(
              children: [
                Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: const Color(0xFFD97706).withValues(alpha: 0.18),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.battery_alert_rounded,
                    color: Color(0xFFD97706),
                    size: 22,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        isUrdu
                            ? 'بروقت اذان کے لیے اجازت درکار ہے'
                            : 'Enable 0-Delay Adhan Alarms',
                        style: TextStyle(
                          fontFamily: localizedFontFamily(context),
                          fontSize: 13.5,
                          fontWeight: FontWeight.w700,
                          height: isUrdu ? 1.5 : 1.25,
                          color: isDark
                              ? const Color(0xFFFDE68A)
                              : const Color(0xFF92400E),
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        isUrdu
                            ? 'بغیر تاخیر اذان کے لیے بیٹری کی پابندیاں ہٹائیں۔'
                            : 'Prevent Android from delaying Adhan notifications.',
                        style: TextStyle(
                          fontFamily: localizedFontFamily(context),
                          fontSize: 11.5,
                          color: isDark
                              ? const Color(0xFFF59E0B)
                              : const Color(0xFFB45309),
                          height: isUrdu ? 1.55 : 1.3,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFD97706),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    isUrdu ? 'سیٹ کریں' : 'Fix Now',
                    style: TextStyle(
                      fontFamily: localizedFontFamily(context),
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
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
