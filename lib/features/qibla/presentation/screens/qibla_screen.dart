import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_device_compass/flutter_device_compass.dart';
import 'package:flutter_qiblah_advanced/flutter_qiblah_advanced.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:muslim_hub/core/components/hub_app_bar.dart';
import 'package:muslim_hub/core/components/hub_card.dart';
import 'package:muslim_hub/core/navigation/analytics_screen_names.dart';
import 'package:muslim_hub/core/navigation/hub_page_route.dart';
import 'package:muslim_hub/core/theme/app_colors.dart';
import 'package:muslim_hub/core/theme/hub_spacing.dart';
import 'package:muslim_hub/core/typography/localized_font.dart';
import 'package:muslim_hub/data/models/user_location.dart';
import 'package:muslim_hub/features/prayer_times/presentation/screens/location_screen.dart';
import 'package:muslim_hub/features/prayer_times/application/user_location_notifier.dart';
import 'package:muslim_hub/features/qibla/presentation/widgets/qibla_compass.dart';
import 'package:muslim_hub/features/qibla/presentation/widgets/qibla_calibration_sheet.dart';
import 'package:muslim_hub/features/quran/application/quran_audio_controller.dart';
import 'package:muslim_hub/features/quran/presentation/widgets/quran_player_layout.dart';
import 'package:muslim_hub/features/settings/presentation/widgets/settings_palette.dart';
import 'package:muslim_hub/l10n/app_localization_ext.dart';

final compassSupportedProvider = FutureProvider<bool?>((ref) async {
  final qiblahSupport = await FlutterQiblah.androidDeviceSensorSupport();
  if (qiblahSupport == true) return true;
  try {
    final compassSupport = await FlutterCompass.hasSensors;
    return compassSupport ?? qiblahSupport;
  } catch (_) {
    return qiblahSupport;
  }
});

class QiblaScreen extends ConsumerWidget {
  const QiblaScreen({super.key, this.onBack});

  final VoidCallback? onBack;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final palette = SettingsPalette.of(context);
    final location = ref.watch(userLocationNotifierProvider);
    final compassEnabled = ref.watch(compassSupportedProvider);
    final playerVisible = ref.watch(
      quranAudioControllerProvider.select((state) => state.isVisible),
    );

    void _openLocation(BuildContext context) {
      Navigator.of(context).push(
        HubPageRoute<void>(
          settings: const RouteSettings(name: AnalyticsScreenNames.location),
          builder: (context) => const LocationScreen(),
        ),
      );
    }

    return Scaffold(
      backgroundColor: palette.background,
      appBar: HubAppBar(
        title: context.loc.qibla,
        palette: palette,
        showBackButton: onBack != null,
        onBack: onBack,
        actions: [
          IconButton(
            icon: const Icon(Icons.tune_rounded, size: 22),
            tooltip: 'Calibrate Compass',
            color: palette.title,
            onPressed: () => QiblaCalibrationSheet.show(context),
          ),
          const SizedBox(width: HubSpacing.sm),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 620),
          child: Column(
            children: [
              _LocationSummary(
                location: location,
                palette: palette,
                onTap: () => _openLocation(context),
              ),
              Expanded(
                child: compassEnabled.when(
                  data: (enabled) => enabled == false
                      ? _CompassUnavailable(palette: palette)
                      : const QiblahCompass(),
                  // Render QiblahCompass optimistically instead of a blank spinner
                  // while the hardware sensor check resolves.
                  loading: () => const QiblahCompass(),
                  error: (error, stackTrace) =>
                      _CompassUnavailable(palette: palette),
                ),
              ),
              SizedBox(
                height: navigationScreenPlayerAwareBottomPadding(
                  playerVisible: playerVisible,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _LocationSummary extends StatelessWidget {
  const _LocationSummary({
    required this.location,
    required this.palette,
    required this.onTap,
  });

  final UserLocation? location;
  final SettingsPalette palette;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: HubSpacing.lg,
        vertical: HubSpacing.xs,
      ),
      child: HubCard(
        onTap: onTap,
        padding: const EdgeInsets.symmetric(
          horizontal: HubSpacing.md,
          vertical: HubSpacing.smCompact,
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: HubColors.sagePrimary.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(HubSpacing.radiusSm),
              ),
              alignment: Alignment.center,
              child: const Icon(
                CupertinoIcons.location_solid,
                color: HubColors.sagePrimary,
                size: 17,
              ),
            ),
            const SizedBox(width: HubSpacing.sm),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    context.loc.location,
                    style: TextStyle(
                      color: palette.title,
                      fontFamily: localizedFontFamily(context),
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 2),
                  MediaQuery.withNoTextScaling(
                    child: Text(
                      _locationLabel(context, location),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: palette.subtitle,
                        fontFamily: 'Urbanist',
                        fontSize: 13,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              Icons.chevron_right_rounded,
              color: palette.subtitle.withValues(alpha: 0.6),
              size: 20,
            ),
          ],
        ),
      ),
    );
  }
}

String _locationLabel(BuildContext context, UserLocation? location) {
  if (location == null) return context.loc.locationNotSet;

  final place = [
    location.city?.trim(),
    location.country?.trim(),
  ].whereType<String>().where((part) => part.isNotEmpty).join(', ');

  if (place.isNotEmpty) return place;
  return '${location.latitude.toStringAsFixed(2)}, '
      '${location.longitude.toStringAsFixed(2)}';
}

class _CompassUnavailable extends StatelessWidget {
  const _CompassUnavailable({required this.palette});

  final SettingsPalette palette;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.explore_off_outlined,
              size: 56,
              color: palette.subtitle.withValues(alpha: 0.45),
            ),
            const SizedBox(height: 16),
            Text(
              context.loc.compassNotSupported,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: palette.subtitle,
                fontFamily: localizedFontFamily(context),
                fontSize: 16,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
