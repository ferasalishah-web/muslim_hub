import 'package:flutter/material.dart';
import 'package:flutter_islamic_icons/flutter_islamic_icons.dart';
import 'package:muslim_hub/core/components/hub_card.dart';
import 'package:muslim_hub/core/theme/app_colors.dart';
import 'package:muslim_hub/core/theme/hub_spacing.dart';
import 'package:muslim_hub/core/typography/localized_font.dart';
import 'package:muslim_hub/data/models/user_location.dart';
import 'package:muslim_hub/features/qibla/domain/qibla_math.dart';
import 'package:muslim_hub/features/qibla/presentation/widgets/qibla_calibration_sheet.dart';

/// 2x2 Sacred Navigation Metrics Grid presenting real-time Distance to Ka'bah,
/// Qibla Azimuth, Device Heading, and Sensor Calibration diagnostics.
class QiblaMetricsGrid extends StatelessWidget {
  const QiblaMetricsGrid({
    super.key,
    required this.location,
    required this.heading,
    required this.isAligned,
    this.hasHeading = true,
  });

  final UserLocation? location;
  final double heading;
  final bool isAligned;
  final bool hasHeading;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isUrdu = Localizations.localeOf(context).languageCode == 'ur';

    String distanceStr = '--';
    String bearingStr = '--';
    if (location != null) {
      final distKm = QiblaMath.distanceToKaabaKm(
        location!.latitude,
        location!.longitude,
      );
      distanceStr = QiblaMath.formatDistanceKm(distKm);

      final bearing = QiblaMath.qiblaBearing(
        location!.latitude,
        location!.longitude,
      );
      bearingStr = '${bearing.round()}°';
    }

    final headingStr = hasHeading
        ? '${heading.round()}° ${QiblaMath.cardinalDirection(heading)}'
        : (isUrdu ? 'ہم آہنگی...' : 'Syncing...');

    final goldIcon = HubColors.goldIcon(isDark);
    final headingAccent = isAligned
        ? goldIcon
        : HubColors.textPrimary(isDark);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: HubSpacing.lg),
      child: Column(
        children: [
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: _MetricCard(
                    icon: FlutterIslamicIcons.solidKaaba,
                    label: isUrdu ? 'کعبہ سے فاصلہ' : 'Distance to Ka\'bah',
                    value: distanceStr,
                    subtitle: isUrdu
                        ? 'مکہ المکرمہ'
                        : 'Makkah Al-Mukarramah',
                    isDark: isDark,
                    isUrdu: isUrdu,
                    accentColor: goldIcon,
                    isGoldBadge: true,
                    isNumericValue: true,
                  ),
                ),
                const SizedBox(width: HubSpacing.sm),
                Expanded(
                  child: _MetricCard(
                    icon: Icons.explore_outlined,
                    label: isUrdu ? 'زاویۂ قبلہ' : 'Qibla Azimuth',
                    value: bearingStr,
                    subtitle: isUrdu ? 'حقیقی شمال سے' : 'From True North',
                    isDark: isDark,
                    isUrdu: isUrdu,
                    accentColor: goldIcon,
                    isGoldBadge: true,
                    isNumericValue: true,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: HubSpacing.sm),
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: _MetricCard(
                    icon: Icons.navigation_outlined,
                    label: isUrdu ? 'فون کی سمت' : 'Device Heading',
                    value: headingStr,
                    subtitle: isUrdu ? 'براہِ راست رخ' : 'Live Orientation',
                    isDark: isDark,
                    isUrdu: isUrdu,
                    accentColor: headingAccent,
                    isGoldBadge: isAligned,
                    isNumericValue: hasHeading,
                  ),
                ),
                const SizedBox(width: HubSpacing.sm),
                Expanded(
                  child: _MetricCard(
                    icon: Icons.tune_rounded,
                    label: isUrdu ? 'کمپاس سینسر' : 'Compass Sensor',
                    value: isUrdu ? 'کیلیبریٹ' : 'Calibrate',
                    subtitle: isUrdu
                        ? '8 کی شکل میں گھمائیں'
                        : 'Tap for Figure-8 Guide',
                    isDark: isDark,
                    isUrdu: isUrdu,
                    accentColor: goldIcon,
                    isGoldBadge: true,
                    onTap: () => QiblaCalibrationSheet.show(context),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _MetricCard extends StatelessWidget {
  const _MetricCard({
    required this.icon,
    required this.label,
    required this.value,
    required this.subtitle,
    required this.isDark,
    required this.isUrdu,
    required this.accentColor,
    this.isGoldBadge = false,
    this.isNumericValue = false,
    this.onTap,
  });

  final IconData icon;
  final String label;
  final String value;
  final String subtitle;
  final bool isDark;
  final bool isUrdu;
  final Color accentColor;
  final bool isGoldBadge;
  final bool isNumericValue;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final textPrimary = HubColors.textPrimary(isDark);
    final textSecondary = HubColors.textSecondary(isDark);
    final fontFamily = localizedFontFamily(context);

    return HubCard(
      onTap: onTap,
      padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: isGoldBadge
                      ? HubColors.goldSurface(isDark)
                      : HubColors.surfaceElevated(isDark),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: isGoldBadge
                        ? HubColors.goldBorder(isDark)
                        : HubColors.borderSubtle(isDark),
                    width: 0.8,
                  ),
                ),
                alignment: Alignment.center,
                child: Icon(
                  icon,
                  size: 16.5,
                  color: accentColor,
                ),
              ),
              if (onTap != null)
                Icon(
                  isUrdu
                      ? Icons.arrow_back_ios_rounded
                      : Icons.arrow_forward_ios_rounded,
                  size: 12,
                  color: textSecondary.withValues(alpha: 0.65),
                ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: textSecondary,
              fontFamily: fontFamily,
              fontSize: 11.5,
              fontWeight: FontWeight.w500,
              height: isUrdu ? 1.45 : 1.2,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: textPrimary,
              fontFamily: isNumericValue ? 'Urbanist' : fontFamily,
              fontWeight: FontWeight.w700,
              fontSize: 16,
              height: isNumericValue ? 1.2 : (isUrdu ? 1.45 : 1.2),
              fontFeatures: isNumericValue
                  ? const [FontFeature.tabularFigures()]
                  : null,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            subtitle,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: textSecondary.withValues(alpha: 0.82),
              fontFamily: fontFamily,
              fontSize: 10.5,
              height: isUrdu ? 1.4 : 1.25,
            ),
          ),
        ],
      ),
    );
  }
}
