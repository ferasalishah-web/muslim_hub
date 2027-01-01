import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:hijri/hijri_calendar.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:muslim_hub/core/providers/app_settings_notifier.dart';
import 'package:muslim_hub/core/theme/app_colors.dart';
import 'package:muslim_hub/core/theme/hub_spacing.dart';
import 'package:muslim_hub/core/utils/test_environment.dart';
import 'package:muslim_hub/data/models/hijri_correction.dart';
import 'package:muslim_hub/features/home/presentation/widgets/home_battery_banner.dart';
import 'package:muslim_hub/features/home/presentation/widgets/home_continue_strip.dart';
import 'package:muslim_hub/features/home/presentation/widgets/home_daily_soul_cards.dart';
import 'package:muslim_hub/features/home/presentation/widgets/home_essentials_dock.dart';
import 'package:muslim_hub/features/home/presentation/widgets/home_event_dialog.dart';
import 'package:muslim_hub/features/home/presentation/widgets/home_more_timings_card.dart';
import 'package:muslim_hub/features/home/presentation/widgets/home_ramadan_card.dart';
import 'package:muslim_hub/features/home/presentation/widgets/home_sanctuary_header.dart';
import 'package:muslim_hub/features/home/presentation/widgets/home_special_event_card.dart';
import 'package:muslim_hub/features/prayer_times/application/live_prayer_audio_listener.dart';
import 'package:muslim_hub/features/prayer_times/application/prayer_solace_logic.dart';
import 'package:muslim_hub/features/prayer_times/presentation/widgets/live_adhan_playing_banner.dart';
import 'package:muslim_hub/features/quran/application/quran_audio_controller.dart';
import 'package:muslim_hub/features/quran/presentation/widgets/quran_player_layout.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  bool _checkedEidSheet = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || isTestBinding) return;
      PrayerSolaceLogic.precacheAllHeroImages(context);
      _maybeShowEidSheet();
    });
  }

  Future<void> _maybeShowEidSheet() async {
    if (!mounted || isTestBinding || _checkedEidSheet) return;
    _checkedEidSheet = true;

    final settings = ref.read(appSettingsNotifierProvider);
    final now = DateTime.now();
    final hijri = HijriCalendar.fromDate(
      now.getAdjusted(settings.hijriCorrection),
    );
    final events = homeEventsOn(now, hijri, settings.eventPreviews);
    final eidOcc = events.where((e) => e.event == HomeEvent.eid).firstOrNull;
    if (eidOcc == null) return;

    final tracker = ref.read(homeEventDialogTrackerProvider);
    if (tracker.wasSeen(eidOcc)) return;

    await tracker.markSeen(eidOcc);
    if (!mounted) return;
    await showEidCelebrationSheet(context, kind: resolveEidKind(hijri));
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final playerVisible = ref.watch(
      quranAudioControllerProvider.select((s) => s.isVisible),
    );
    // Keep live prayer audio notifier active to trigger Adhan at 00:00
    ref.watch(livePrayerAudioNotifierProvider);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
        statusBarBrightness: Brightness.dark,
        systemStatusBarContrastEnforced: false,
      ),
      child: Scaffold(
        backgroundColor: HubColors.background(isDark),
        body: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: ListView(
              physics: const ClampingScrollPhysics(),
              padding: EdgeInsets.fromLTRB(
                0,
                0,
                0,
                navigationScreenPlayerAwareBottomPadding(
                      playerVisible: playerVisible,
                    ) +
                    HubSpacing.xl,
              ),
              children: [
                // 1. Full-Bleed Sanctuary Header + Seamless Floating 2x4 Dock
                const HomeSanctuaryHeader(),
                Stack(
                  children: [
                    Positioned(
                      top: 0,
                      left: 0,
                      right: 0,
                      height: 24,
                      child: ColoredBox(
                        color: isDark
                            ? const Color(0xFF0B0A08)
                            : const Color(0xFF100E0C),
                      ),
                    ),
                    const HomeEssentialsDock(),
                  ],
                ),
                const SizedBox(height: 12),

                // 2. Live Alerts, Special Events & Resume Reading
                const LiveAdhanPlayingBanner(),
                const HomeBatteryBanner(),
                const HomeSpecialEventCard(),
                const HomeContinueStrip(),
                const SizedBox(height: 12),

                // 3. Ramadan 1448 Countdown Strip
                const HomeRamadanCard(),
                const SizedBox(height: HubSpacing.sectionGap),

                // 4. Sacred Timings (Tahajjud · Suhoor · Iftar · Prohibited Times)
                const HomeMoreTimingsCard(),
                const SizedBox(height: HubSpacing.sectionGap),

                // 5. Daily Soul (Name of the Day · Ayah of the Day)
                const HomeDailySoulSection(),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
