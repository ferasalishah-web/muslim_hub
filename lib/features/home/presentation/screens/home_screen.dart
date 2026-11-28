import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:muslim_hub/core/components/motion/hub_overscroll_elastic.dart';
import 'package:muslim_hub/core/components/motion/hub_staggered_entrance.dart';
import 'package:muslim_hub/core/theme/app_colors.dart';
import 'package:muslim_hub/core/theme/hub_spacing.dart';
import 'package:muslim_hub/features/home/presentation/widgets/home_battery_banner.dart';
import 'package:muslim_hub/features/home/presentation/widgets/home_continue_strip.dart';
import 'package:muslim_hub/features/home/presentation/widgets/home_forbidden_times_card.dart';
import 'package:muslim_hub/features/home/presentation/widgets/home_header.dart';
import 'package:muslim_hub/features/home/presentation/widgets/home_hero_prayer.dart';
import 'package:muslim_hub/features/home/presentation/widgets/home_night_prayer_card.dart';
import 'package:muslim_hub/features/home/presentation/widgets/home_prayer_timeline.dart';
import 'package:muslim_hub/features/home/presentation/widgets/home_quick_hub.dart';
import 'package:muslim_hub/features/home/presentation/widgets/home_special_event_card.dart';
import 'package:muslim_hub/features/prayer_times/application/live_prayer_audio_listener.dart';
import 'package:muslim_hub/features/prayer_times/presentation/widgets/live_adhan_playing_banner.dart';
import 'package:muslim_hub/features/quran/application/quran_audio_controller.dart';
import 'package:muslim_hub/features/quran/presentation/widgets/quran_player_layout.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final playerVisible = ref.watch(
      quranAudioControllerProvider.select((s) => s.isVisible),
    );
    // Keep live prayer audio notifier active to trigger Adhan at 00:00
    ref.watch(livePrayerAudioNotifierProvider);

    return Scaffold(
      backgroundColor: HubColors.background(isDark),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: ListView(
              physics: const BouncingScrollPhysics(),
              padding: EdgeInsets.fromLTRB(
                0,
                HubSpacing.xs,
                0,
                navigationScreenPlayerAwareBottomPadding(
                  playerVisible: playerVisible,
                ) + HubSpacing.xl,
              ),
              children: const [
                HubStaggeredEntrance(
                  index: 0,
                  child: HomeHeader(),
                ),
                SizedBox(height: HubSpacing.sm),
                HubStaggeredEntrance(
                  index: 1,
                  child: HomeSpecialEventCard(),
                ),
                SizedBox(height: HubSpacing.sm),
                HubStaggeredEntrance(
                  index: 2,
                  child: HubOverscrollElastic(
                    child: HomeHeroPrayer(),
                  ),
                ),
                LiveAdhanPlayingBanner(),
                HomeBatteryBanner(),
                SizedBox(height: HubSpacing.md),
                HubStaggeredEntrance(
                  index: 3,
                  child: HomePrayerTimeline(),
                ),
                SizedBox(height: HubSpacing.sm),
                HubStaggeredEntrance(
                  index: 4,
                  child: HomeNightPrayerCard(),
                ),
                SizedBox(height: HubSpacing.md),
                HubStaggeredEntrance(
                  index: 5,
                  child: HomeContinueStrip(),
                ),
                SizedBox(height: HubSpacing.lg),
                HubStaggeredEntrance(
                  index: 6,
                  child: HomeQuickHub(),
                ),
                SizedBox(height: HubSpacing.md),
                HubStaggeredEntrance(
                  index: 7,
                  child: HomeForbiddenTimesCard(),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
