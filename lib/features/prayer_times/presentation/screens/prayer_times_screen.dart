import 'package:adhan/adhan.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:muslim_hub/core/navigation/analytics_screen_names.dart';
import 'package:muslim_hub/core/navigation/app_routes.dart';
import 'package:muslim_hub/core/providers/current_day_provider.dart';
import 'package:muslim_hub/core/theme/hub_physics.dart';
import 'package:muslim_hub/core/theme/hub_spacing.dart';
import 'package:muslim_hub/data/models/user_location.dart';
import 'package:muslim_hub/features/prayer_times/presentation/screens/location_screen.dart';
import 'package:muslim_hub/features/prayer_times/presentation/screens/prayer_solace_screen.dart';
import 'package:muslim_hub/features/prayer_times/application/user_location_notifier.dart';
import 'package:muslim_hub/features/prayer_times/presentation/widgets/live_adhan_playing_banner.dart';
import 'package:muslim_hub/features/prayer_times/presentation/widgets/monthly_prayer_timetable_sheet.dart';
import 'package:muslim_hub/features/prayer_times/presentation/widgets/prayer_times_content.dart';
import 'package:muslim_hub/features/quran/application/quran_audio_controller.dart';
import 'package:muslim_hub/features/quran/presentation/widgets/quran_player_layout.dart';
import 'package:muslim_hub/features/settings/presentation/widgets/settings_palette.dart';
import 'package:muslim_hub/features/settings/presentation/widgets/settings_picker.dart';
import 'package:muslim_hub/l10n/app_localization_ext.dart';

class PrayerTimesScreen extends HookConsumerWidget {
  const PrayerTimesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final palette = SettingsPalette.of(context);
    final location = ref.watch(userLocationNotifierProvider);
    final today = ref.watch(currentDayProvider);
    final selectedDate = useState(today);
    useEffect(() {
      selectedDate.value = today;
      return null;
    }, [today]);
    final scrollController = useScrollController();
    final playerVisible = ref.watch(
      quranAudioControllerProvider.select((state) => state.isVisible),
    );

    final routeArgs =
        ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
    final initialPrayer = routeArgs?['prayer'] as Prayer?;
    final selectedPrayer = useState<Prayer?>(initialPrayer);
    final prayerKeys = useMemoized(
      () => {for (final p in Prayer.values) p: GlobalKey()},
    );

    useEffect(() {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        for (final asset in const [
          'assets/images/fajr.webp',
          'assets/images/dhuhr.webp',
          'assets/images/asr.webp',
          'assets/images/maghrib.webp',
          'assets/images/isha.webp',
        ]) {
          precacheImage(AssetImage(asset), context);
        }
      });
      return null;
    }, const []);

    useEffect(() {
      if (initialPrayer != null) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          final key = prayerKeys[initialPrayer];
          if (key?.currentContext != null) {
            Scrollable.ensureVisible(
              key!.currentContext!,
              duration: const Duration(milliseconds: 400),
              curve: Curves.easeOutCubic,
              alignment: 0.15,
            );
          }
        });
      }
      return null;
    }, [initialPrayer]);

    return Scaffold(
      backgroundColor: palette.background,
      appBar: SettingsAppBar(
        title: context.loc.prayerTimes,
        palette: palette,
        actions: [
          if (location != null)
            IconButton(
              icon: Icon(
                Icons.calendar_month_outlined,
                color: palette.title,
                size: 22,
              ),
              tooltip: Localizations.localeOf(context).languageCode == 'ur'
                  ? 'ماہانہ شیڈول'
                  : 'Monthly Schedule',
              onPressed: () => showMonthlyPrayerTimetableSheet(
                context,
                location: location,
                initialDate: selectedDate.value,
                initialPrayer: selectedPrayer.value,
              ),
            ),
          Padding(
            padding: const EdgeInsetsDirectional.only(end: 12),
            child: Center(
              child: HomeLocationAction(
                location: _locationLabel(context, location),
                palette: palette,
                onTap: () => _openLocation(context),
              ),
            ),
          ),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 760),
          child: ListView(
            controller: scrollController,
            physics: kHubScrollPhysics,
            padding: EdgeInsets.fromLTRB(
              HubSpacing.lg,
              HubSpacing.xs,
              HubSpacing.lg,
              quranPlayerAwareBottomPadding(
                context,
                playerVisible: playerVisible,
              ),
            ),
            children: [
              const LiveAdhanPlayingBanner(),
              if (location == null)
                _NoLocationPlaceholder(
                  palette: palette,
                  onGrantPermission: () => _openLocation(context),
                )
              else
                PrayerTimesContent(
                  location: location,
                  selectedDate: selectedDate.value,
                  palette: palette,
                  selectedPrayer: selectedPrayer.value,
                  onSelectPrayer: (p) {
                    selectedPrayer.value = p;
                    Navigator.of(context).pushNamed(
                      AppRoutes.prayerSolace,
                      arguments: PrayerSolaceArgs(
                        prayer: p,
                        date: selectedDate.value,
                      ),
                    );
                  },
                  prayerKeys: prayerKeys,
                ),
            ],
          ),
        ),
      ),
    );
  }

  void _openLocation(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        settings: const RouteSettings(name: AnalyticsScreenNames.location),
        builder: (context) => const LocationScreen(),
      ),
    );
  }

  static String _locationLabel(BuildContext context, UserLocation? location) {
    if (location == null) return context.loc.locationNotSet;
    final parts = [
      location.city,
    ].whereType<String>().where((part) => part.trim().isNotEmpty).toList();
    return parts.isEmpty ? context.loc.locationNotSet : parts.join(', ');
  }
}

class _NoLocationPlaceholder extends StatelessWidget {
  const _NoLocationPlaceholder({
    required this.palette,
    required this.onGrantPermission,
  });

  final SettingsPalette palette;
  final VoidCallback onGrantPermission;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: palette.card,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Icon(Icons.location_off_outlined, color: palette.accent, size: 38),
            const SizedBox(height: 12),
            Text(
              context.loc.locationRequiredTitle,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: palette.title,
                fontSize: 18,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              context.loc.locationRequiredDescription,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: palette.subtitle,
                fontSize: 14,
                height: 1.4,
              ),
            ),
            const SizedBox(height: 18),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: onGrantPermission,
                icon: const Icon(CupertinoIcons.location),
                label: Text(context.loc.grantLocationPermission),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
