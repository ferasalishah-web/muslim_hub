import 'package:flutter/material.dart';
import 'package:flutter_islamic_icons/flutter_islamic_icons.dart';
import 'package:muslim_hub/core/components/hub_card.dart';
import 'package:muslim_hub/core/theme/app_colors.dart';
import 'package:muslim_hub/core/theme/hub_spacing.dart';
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

    // Calculate distance and bearing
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

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: HubSpacing.lg),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: _MetricCard(
                  icon: FlutterIslamicIcons.solidKaaba,
                  label: 'Distance to Ka\'bah',
                  value: distanceStr,
                  subtitle: 'Makkah Al-Mukarramah',
                  isDark: isDark,
                  accentColor: HubColors.goldAccent,
                ),
              ),
              const SizedBox(width: HubSpacing.sm),
              Expanded(
                child: _MetricCard(
                  icon: Icons.explore_outlined,
                  label: 'Qibla Azimuth',
                  value: bearingStr,
                  subtitle: 'From True North',
                  isDark: isDark,
                  accentColor: HubColors.sagePrimary,
                ),
              ),
            ],
          ),
          const SizedBox(height: HubSpacing.sm),
          Row(
            children: [
              Expanded(
                child: _MetricCard(
                  icon: Icons.navigation_outlined,
                  label: 'Device Heading',
                  value: headingStr,
                  subtitle: 'Live Orientation',
                  isDark: isDark,
                  accentColor: isAligned
                      ? HubColors.sageAccent
                      : (isDark
                          ? HubColors.darkTextSecondary
                          : HubColors.lightTextSecondary),
                ),
              ),
              const SizedBox(width: HubSpacing.sm),
              Expanded(
                child: _MetricCard(
                  icon: Icons.tune_rounded,
                  label: 'Compass Sensor',
                  value: 'Calibrate',
                  subtitle: 'Tap for Figure-8 Guide',
                  isDark: isDark,
                  accentColor: HubColors.goldAccent,
                  onTap: () => QiblaCalibrationSheet.show(context),
                ),
              ),
            ],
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
    required this.accentColor,
    this.onTap,
  });

  final IconData icon;
  final String label;
  final String value;
  final String subtitle;
  final bool isDark;
  final Color accentColor;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final textPrimary = HubColors.textPrimary(isDark);
    final textSecondary = HubColors.textSecondary(isDark);

    return HubCard(
      onTap: onTap,
      padding: const EdgeInsets.symmetric(
        horizontal: HubSpacing.md,
        vertical: HubSpacing.xs,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                width: 26,
                height: 26,
                decoration: BoxDecoration(
                  color: accentColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(HubSpacing.radiusSm),
                ),
                alignment: Alignment.center,
                child: Icon(
                  icon,
                  size: 15,
                  color: accentColor,
                ),
              ),
              if (onTap != null)
                Icon(
                  Icons.arrow_forward_ios_rounded,
                  size: 11,
                  color: textSecondary.withValues(alpha: 0.6),
                ),
            ],
          ),
          const SizedBox(height: 5),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: textSecondary,
              fontFamily: 'Urbanist',
              fontSize: 11,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: textPrimary,
              fontFamily: 'Urbanist',
              fontWeight: FontWeight.w700,
              fontSize: 15,
            ),
          ),
          const SizedBox(height: 1),
          Text(
            subtitle,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: textSecondary.withValues(alpha: 0.8),
              fontFamily: 'Urbanist',
              fontSize: 10,
            ),
          ),
        ],
      ),
    );
  }
}
