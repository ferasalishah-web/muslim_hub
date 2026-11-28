import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:muslim_hub/core/components/hub_segmented_tab_bar.dart';
import 'package:muslim_hub/core/theme/hub_spacing.dart';
import 'package:muslim_hub/features/duas/application/duas_providers.dart';

/// Horizontal category segmented bar powered by reusable [HubSegmentedTabBar].
class DuaCategoryPills extends ConsumerWidget {
  const DuaCategoryPills({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final categories = ref.watch(duaCategoriesProvider);
    final selectedId = ref.watch(selectedDuaCategoryProvider);
    final isUrdu = Localizations.localeOf(context).languageCode == 'ur';

    final selectedIndex = categories.indexWhere((c) => c.id == selectedId);
    final safeIndex = selectedIndex >= 0 ? selectedIndex : 0;

    return HubSegmentedTabBar(
      isScrollable: true,
      margin: const EdgeInsets.symmetric(horizontal: HubSpacing.md),
      items: categories
          .map((cat) => isUrdu ? cat.nameUr : cat.nameEn)
          .toList(growable: false),
      selectedIndex: safeIndex,
      onTabSelected: (index) {
        if (index >= 0 && index < categories.length) {
          ref
              .read(selectedDuaCategoryProvider.notifier)
              .setCategory(categories[index].id);
        }
      },
    );
  }
}
