import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:muslim_hub/core/components/hub_segmented_tab_bar.dart';
import 'package:muslim_hub/features/amal_tracker/application/amal_provider.dart';

class AmalSegmentedHeader extends ConsumerWidget {
  const AmalSegmentedHeader({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final activePeriod = ref.watch(amalViewPeriodProvider);
    final isUrdu = Localizations.localeOf(context).languageCode == 'ur';

    final labels = [
      isUrdu ? 'آج' : 'Today',
      isUrdu ? 'ہفتہ وار' : 'Weekly',
      isUrdu ? 'ماہانہ' : 'Monthly',
      isUrdu ? 'سالانہ' : 'Yearly',
    ];

    return HubSegmentedTabBar(
      margin: EdgeInsets.zero,
      items: labels,
      selectedIndex: activePeriod.index,
      onTabSelected: (index) {
        ref.read(amalViewPeriodProvider.notifier).state = AmalViewPeriod.values[index];
      },
    );
  }
}
