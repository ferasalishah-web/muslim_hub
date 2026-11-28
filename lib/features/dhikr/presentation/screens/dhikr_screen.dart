import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:muslim_hub/core/components/hub_app_bar.dart';
import 'package:muslim_hub/core/components/hub_segmented_tab_bar.dart';
import 'package:muslim_hub/core/theme/app_colors.dart';
import 'package:muslim_hub/core/theme/hub_spacing.dart';
import 'package:muslim_hub/features/dhikr/application/dhikr_logic.dart';
import 'package:muslim_hub/features/dhikr/application/dhikr_provider.dart';
import 'package:muslim_hub/features/dhikr/presentation/widgets/adhkar_card_view.dart';
import 'package:muslim_hub/features/dhikr/presentation/widgets/tasbeeh_counter_view.dart';

class DhikrScreen extends ConsumerWidget {
  const DhikrScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentTab = ref.watch(dhikrScreenTabProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isUrdu = Localizations.localeOf(context).languageCode == 'ur';

    final tabItems = isUrdu
        ? const ['تسبیح', 'صبح کے اذکار', 'شام کے اذکار']
        : const ['Tasbeeh', 'Morning Azkar', 'Evening Azkar'];

    return Scaffold(
      backgroundColor: HubColors.background(isDark),
      appBar: HubAppBar(
        title: isUrdu ? 'ذکر و تسبیح' : 'Dhikr & Tasbeeh',
        showBackButton: true,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(54),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(
              HubSpacing.lg,
              0,
              HubSpacing.lg,
              HubSpacing.smCompact,
            ),
            child: HubSegmentedTabBar(
              margin: EdgeInsets.zero,
              items: tabItems,
              selectedIndex: currentTab,
              onTabSelected: (index) {
                ref.read(dhikrScreenTabProvider.notifier).state = index;
              },
            ),
          ),
        ),
      ),
      body: switch (currentTab) {
        0 => const TasbeehCounterView(),
        1 => const AdhkarCardView(items: DhikrLogics.morningAdhkar),
        2 => const AdhkarCardView(items: DhikrLogics.eveningAdhkar),
        _ => const TasbeehCounterView(),
      },
    );
  }
}
