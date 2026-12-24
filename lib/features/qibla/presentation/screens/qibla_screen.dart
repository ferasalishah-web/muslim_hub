import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_device_compass/flutter_device_compass.dart';
import 'package:flutter_qiblah_advanced/flutter_qiblah_advanced.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:muslim_hub/core/components/hub_app_bar.dart';
import 'package:muslim_hub/core/components/hub_touch_feedback.dart';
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

    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isUrdu = Localizations.localeOf(context).languageCode == 'ur';

    return Scaffold(
      backgroundColor: palette.background,
      appBar: HubAppBar(
        title: context.loc.qibla,
        palette: palette,
        showBackButton: onBack != null,
        onBack: onBack,
        actions: [
          _AppBarLocationChip(
            label: _shortLocationLabel(context, location),
            isDark: isDark,
            isUrdu: isUrdu,
            onTap: () => _openLocation(context),
          ),
          const SizedBox(width: 4),
          IconButton(
            icon: const Icon(Icons.tune_rounded, size: 21),
            tooltip: isUrdu ? 'کمپاس کیلیبریٹ کریں' : 'Calibrate Compass',
            color: palette.title,
            onPressed: () => QiblaCalibrationSheet.show(context),
          ),
          const SizedBox(width: HubSpacing.xs),
        ],
      ),
      body: SafeArea(
        top: false,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 620),
            child: Column(
              children: [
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
                if (playerVisible)
                  SizedBox(
                    height: quranPlayerAwareBottomPadding(
                      context,
                      playerVisible: true,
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

class _AppBarLocationChip extends StatelessWidget {
  const _AppBarLocationChip({
    required this.label,
    required this.isDark,
    required this.isUrdu,
    required this.onTap,
  });

  final String label;
  final bool isDark;
  final bool isUrdu;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final accent = HubColors.accentText(isDark);
    return Center(
      child: HubTouchFeedback(
        onTap: onTap,
        borderRadius: BorderRadius.circular(999),
        child: Container(
          constraints: const BoxConstraints(maxWidth: 148),
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            color: HubColors.surface(isDark),
            borderRadius: BorderRadius.circular(999),
            border: Border.all(
              color: HubColors.border(isDark),
              width: 0.9,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                CupertinoIcons.location_solid,
                size: 13.5,
                color: accent,
              ),
              const SizedBox(width: 5),
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontFamily: localizedFontFamily(context),
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    height: isUrdu ? 1.3 : 1.15,
                    color: HubColors.textPrimary(isDark),
                  ),
                ),
              ),
              const SizedBox(width: 2),
              Icon(
                Icons.keyboard_arrow_down_rounded,
                size: 15,
                color: HubColors.textSecondary(isDark),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

String _shortLocationLabel(BuildContext context, UserLocation? location) {
  if (location == null) return context.loc.location;
  final city = location.city?.trim();
  if (city != null && city.isNotEmpty) return city;
  final country = location.country?.trim();
  if (country != null && country.isNotEmpty) return country;
  return '${location.latitude.toStringAsFixed(1)}, '
      '${location.longitude.toStringAsFixed(1)}';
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
