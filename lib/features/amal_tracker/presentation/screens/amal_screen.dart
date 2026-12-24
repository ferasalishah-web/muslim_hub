import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:muslim_hub/core/utils/test_environment.dart';
import 'package:muslim_hub/core/components/hub_app_bar.dart';
import 'package:muslim_hub/core/components/motion/hub_staggered_entrance.dart';
import 'package:muslim_hub/core/theme/app_colors.dart';
import 'package:muslim_hub/core/theme/hub_physics.dart';
import 'package:muslim_hub/core/theme/hub_spacing.dart';
import 'package:muslim_hub/features/amal_tracker/application/amal_provider.dart';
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

class AmalScreen extends ConsumerStatefulWidget {
  const AmalScreen({super.key});

  @override
  ConsumerState<AmalScreen> createState() => _AmalScreenState();
}

class _AmalScreenState extends ConsumerState<AmalScreen>
    with WidgetsBindingObserver {
  static const MethodChannel _adhanChannel = MethodChannel(
    'com.smartailabs.muslim.hub/adhan_alarms',
  );

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    if (!isTestBinding) {
      _adhanChannel.setMethodCallHandler((call) async {
        if (call.method == 'onNativeAmalUpdated' && mounted) {
          await ref.read(currentAmalRecordProvider.notifier).syncFromDisk();
        }
      });
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          unawaited(
            ref.read(currentAmalRecordProvider.notifier).syncFromDisk(),
          );
        }
      });
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && mounted && !isTestBinding) {
      unawaited(ref.read(currentAmalRecordProvider.notifier).syncFromDisk());
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    if (!isTestBinding) {
      _adhanChannel.setMethodCallHandler(null);
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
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
        showBackButton: false,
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
      body: AnimatedSwitcher(
        duration: const Duration(milliseconds: 240),
        switchInCurve: Curves.easeOutCubic,
        switchOutCurve: Curves.easeInCubic,
        child: ListView(
          key: ValueKey('amal_period_${period.name}'),
          physics: kHubScrollPhysics,
          padding: EdgeInsets.fromLTRB(
            HubSpacing.lg,
            HubSpacing.sm,
            HubSpacing.lg,
            navigationScreenPlayerAwareBottomPadding(
                  playerVisible: playerVisible,
                ) +
                HubSpacing.xl,
          ),
          children: [
            if (period == AmalViewPeriod.today) ...[
              // 1. Unified Warm Parchment Fulfillment Hero + Integrated Day Switcher
              HubStaggeredEntrance(
                index: 0,
                child: AmalScoreRing(
                  record: record,
                  onTap: () {
                    ref.read(amalViewPeriodProvider.notifier).state =
                        AmalViewPeriod.weekly;
                  },
                ),
              ),

              const SizedBox(height: HubSpacing.md),

              // 2. Five Obligatory Prayers (1-tap instant log + live times)
              HubStaggeredEntrance(
                index: 1,
                child: NamazTrackerCard(
                  farzPrayers: record.farzPrayers,
                  onStatusChange: notifier.setPrayerStatus,
                ),
              ),

              const SizedBox(height: HubSpacing.md),

              // 3. Sunan al-Rawatib (12 Confirmed Sunnahs)
              HubStaggeredEntrance(
                index: 2,
                child: SunanRawatibCard(
                  rawatib: record.rawatib,
                  onChanged: notifier.updateRawatib,
                ),
              ),

              const SizedBox(height: HubSpacing.md),

              // 4. Nawafil & Night Prayers (Tahajjud, Duha, Witr)
              HubStaggeredEntrance(
                index: 3,
                child: NawafilTrackerCard(
                  nawafil: record.nawafil,
                  onChanged: notifier.updateNawafil,
                ),
              ),

              const SizedBox(height: HubSpacing.md),

              // 5. Qur'an & Daily Adhkar
              HubStaggeredEntrance(
                index: 4,
                child: QuranAdhkarCard(
                  quranAdhkar: record.quranAdhkar,
                  onChanged: notifier.updateQuranAdhkar,
                ),
              ),

              const SizedBox(height: HubSpacing.md),

              // 6. Sawm (Fasting) & Sadaqah
              HubStaggeredEntrance(
                index: 5,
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

              // 7. Qadha Umri (Lifetime Missed Prayers)
              HubStaggeredEntrance(
                index: 6,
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
      ),
    );
  }
}
