import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:muslim_hub/core/components/hub_app_bar.dart';
import 'package:muslim_hub/core/components/motion/hub_staggered_entrance.dart';
import 'package:muslim_hub/core/theme/app_colors.dart';
import 'package:muslim_hub/core/theme/hub_physics.dart';
import 'package:muslim_hub/core/theme/hub_spacing.dart';
import 'package:muslim_hub/features/amal_tracker/application/amal_provider.dart';
import 'package:muslim_hub/features/amal_tracker/presentation/widgets/amal_day_selector.dart';
import 'package:muslim_hub/features/amal_tracker/presentation/widgets/amal_score_ring.dart';
import 'package:muslim_hub/features/amal_tracker/presentation/widgets/fasting_charity_card.dart';
import 'package:muslim_hub/features/amal_tracker/presentation/widgets/insights/amal_insights_view.dart';
import 'package:muslim_hub/features/amal_tracker/presentation/widgets/insights/amal_segmented_header.dart';
import 'package:muslim_hub/features/amal_tracker/presentation/widgets/namaz_tracker_card.dart';
import 'package:muslim_hub/features/amal_tracker/presentation/widgets/nawafil_tracker_card.dart';
import 'package:muslim_hub/features/amal_tracker/presentation/widgets/qadha_umri_card.dart';
import 'package:muslim_hub/features/amal_tracker/presentation/widgets/quran_adhkar_card.dart';
import 'package:muslim_hub/features/amal_tracker/presentation/widgets/sunan_rawatib_card.dart';
import 'package:muslim_hub/features/quran/application/quran_audio_controller.dart';
import 'package:muslim_hub/features/quran/presentation/widgets/quran_player_layout.dart';

class AmalScreen extends ConsumerWidget {
  const AmalScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isUrdu = Localizations.localeOf(context).languageCode == 'ur';
    final playerVisible = ref.watch(
      quranAudioControllerProvider.select((s) => s.isVisible),
    );
    final period = ref.watch(amalViewPeriodProvider);
    final record = ref.watch(currentAmalRecordProvider);
    final notifier = ref.read(currentAmalRecordProvider.notifier);
    final qadhaState = ref.watch(qadhaUmriNotifierProvider);
    final qadhaNotifier = ref.read(qadhaUmriNotifierProvider.notifier);

    return Scaffold(
      backgroundColor: HubColors.background(isDark),
      appBar: HubAppBar(
        title: isUrdu ? 'عمل ٹریکر' : 'Amal Tracker',
        subtitle: isUrdu
            ? 'نمازیں، سنن اور روحانی معمولات کا جائزہ'
            : 'Track your prayers, streaks, and spiritual routine',
        actions: [
          IconButton(
            tooltip: period == AmalViewPeriod.today
                ? (isUrdu ? 'روحانی تجزیات' : 'Insights & Trends')
                : (isUrdu ? 'روزانہ ٹریکر' : 'Daily Tracker'),
            onPressed: () {
              ref.read(amalViewPeriodProvider.notifier).state =
                  period == AmalViewPeriod.today
                      ? AmalViewPeriod.weekly
                      : AmalViewPeriod.today;
            },
            icon: Icon(
              period == AmalViewPeriod.today
                  ? Icons.auto_graph_rounded
                  : Icons.today_rounded,
              color: HubColors.accentText(isDark),
            ),
          ),
        ],
        bottom: const PreferredSize(
          preferredSize: Size.fromHeight(58),
          child: Padding(
            padding: EdgeInsets.fromLTRB(
              HubSpacing.lg,
              0,
              HubSpacing.lg,
              HubSpacing.smCompact,
            ),
            child: AmalSegmentedHeader(),
          ),
        ),
      ),
      body: ListView(
        physics: kHubScrollPhysics,
        padding: EdgeInsets.fromLTRB(
          HubSpacing.lg,
          HubSpacing.sm,
          HubSpacing.lg,
          navigationScreenPlayerAwareBottomPadding(
            playerVisible: playerVisible,
          ) + HubSpacing.xl,
        ),
        children: [
          if (period == AmalViewPeriod.today) ...[
            // 1. Day Navigation Bar
            const HubStaggeredEntrance(
              index: 0,
              child: AmalDaySelector(),
            ),

            const SizedBox(height: HubSpacing.md),

            // 3. Spiritual Fulfillment Score Ring (Tappable to explore insights)
            HubStaggeredEntrance(
              index: 1,
              child: AmalScoreRing(
                record: record,
                onTap: () {
                  ref.read(amalViewPeriodProvider.notifier).state =
                      AmalViewPeriod.weekly;
                },
              ),
            ),

            const SizedBox(height: HubSpacing.md),

            // 4. Five Obligatory Prayers Suite
            HubStaggeredEntrance(
              index: 2,
              child: NamazTrackerCard(
                farzPrayers: record.farzPrayers,
                onStatusChange: notifier.setPrayerStatus,
              ),
            ),

            const SizedBox(height: HubSpacing.md),

            // 5. Sunan al-Rawatib (12 Confirmed Sunnahs)
            HubStaggeredEntrance(
              index: 3,
              child: SunanRawatibCard(
                rawatib: record.rawatib,
                onChanged: notifier.updateRawatib,
              ),
            ),

            const SizedBox(height: HubSpacing.md),

            // 6. Nawafil & Night Prayers (Tahajjud, Duha, Witr)
            HubStaggeredEntrance(
              index: 4,
              child: NawafilTrackerCard(
                nawafil: record.nawafil,
                onChanged: notifier.updateNawafil,
              ),
            ),

            const SizedBox(height: HubSpacing.md),

            // 7. Qur'an & Daily Adhkar
            HubStaggeredEntrance(
              index: 5,
              child: QuranAdhkarCard(
                quranAdhkar: record.quranAdhkar,
                onChanged: notifier.updateQuranAdhkar,
              ),
            ),

            const SizedBox(height: HubSpacing.md),

            // 8. Sawm (Fasting) & Sadaqah
            HubStaggeredEntrance(
              index: 6,
              child: FastingCharityCard(
                fasting: record.fasting,
                gaveSadaqah: record.gaveSadaqah,
                helpedSomeone: record.helpedSomeone,
                onFastingChanged: notifier.setFasting,
                onToggleSadaqah: notifier.toggleSadaqah,
                onToggleHelpedSomeone: notifier.toggleHelpedSomeone,
              ),
            ),

            const SizedBox(height: HubSpacing.md),

            // 9. Qadha Umri (Lifetime Missed Prayers)
            HubStaggeredEntrance(
              index: 7,
              child: QadhaUmriCard(
                qadhaState: qadhaState,
                onDecrement: qadhaNotifier.decrement,
                onSetCount: qadhaNotifier.setCustomCount,
              ),
            ),
          ] else ...[
            // Weekly / Monthly / Yearly Insights View
            const HubStaggeredEntrance(
              index: 0,
              child: AmalInsightsView(),
            ),
          ],
        ],
      ),
    );
  }
}
