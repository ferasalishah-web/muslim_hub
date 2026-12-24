import 'package:flutter/material.dart';
import 'package:muslim_hub/core/components/hub_card.dart';
import 'package:muslim_hub/core/components/motion/hub_staggered_entrance.dart';
import 'package:muslim_hub/core/design_system/hub_design_tokens.dart';
import 'package:muslim_hub/core/theme/app_colors.dart';
import 'package:muslim_hub/core/theme/hub_physics.dart';
import 'package:muslim_hub/core/theme/hub_spacing.dart';
import 'package:muslim_hub/core/typography/app_typography.dart';
import 'package:muslim_hub/features/dhikr/application/dhikr_logic.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';

class AdhkarCardView extends StatefulWidget {
  const AdhkarCardView({super.key, required this.items});

  final List<AdhkarItem> items;

  @override
  State<AdhkarCardView> createState() => _AdhkarCardViewState();
}

class _AdhkarCardViewState extends State<AdhkarCardView> {
  late final Map<int, int> _counts;

  @override
  void initState() {
    super.initState();
    _counts = {for (int i = 0; i < widget.items.length; i++) i: 0};
  }

  void _increment(int index) {
    final current = _counts[index] ?? 0;
    final target = widget.items[index].targetCount;

    if (current < target) {
      setState(() {
        _counts[index] = current + 1;
      });
      final isDone = _counts[index] == target;
      DikrHapticHelper.tap(isDone: isDone);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return ListView.separated(
      physics: kHubScrollPhysics,
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 96),
      itemCount: widget.items.length,
      separatorBuilder: (_, _) => const SizedBox(height: 16),
      itemBuilder: (context, index) {
        final item = widget.items[index];
        final currentCount = _counts[index] ?? 0;
        final isCompleted = currentCount >= item.targetCount;

        return HubStaggeredEntrance(
          index: index,
          child: HubCard(
            padding: HubSpacing.cardPadding,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
              // Top Title & Virtue
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      item.title,
                      style: HubTypography.cardTitle(isDark),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: isCompleted
                          ? HubColors.sagePrimary.withValues(alpha: 0.15)
                          : HubColors.surfaceElevated(isDark),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: isCompleted
                            ? HubColors.sagePrimary
                            : HubColors.borderSubtle(isDark),
                        width: 0.8,
                      ),
                    ),
                    child: Text(
                      '$currentCount / ${item.targetCount}',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: isCompleted
                            ? HubColors.sagePrimary
                            : HubColors.textSecondary(isDark),
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 16),

              // Arabic Text
              Text(
                item.arabic,
                style: HubTypography.arabic(
                  isDark: isDark,
                  fontSize: 22,
                  height: 1.6,
                ),
                textAlign: TextAlign.right,
                textDirection: TextDirection.rtl,
              ),

              const SizedBox(height: 12),

              // Transliteration
              Text(
                item.transliteration,
                style: HubTypography.bodySecondary(isDark, fontSize: 13),
              ),

              const SizedBox(height: 8),

              // Translation
              Text(
                item.translation,
                style: HubTypography.body(isDark, fontSize: 13),
              ),

              const SizedBox(height: 12),

              // Virtue note
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: HubColors.surfaceElevated(isDark),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  children: [
                    PhosphorIcon(
                      PhosphorIcons.info,
                      size: 14,
                      color: HubColors.goldIcon(isDark),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        item.virtue,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w400,
                          color: HubColors.textSecondary(isDark),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 16),

              // Tap Button
              ElevatedButton.icon(
                onPressed: isCompleted ? null : () => _increment(index),
                style: ElevatedButton.styleFrom(
                  backgroundColor: isCompleted
                      ? HubColors.surfaceElevated(isDark)
                      : HubDesignTokens.primaryButtonBg(isDark),
                  foregroundColor: isCompleted
                      ? HubColors.textMuted(isDark)
                      : HubDesignTokens.primaryButtonFg(isDark),
                  elevation: 0,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                icon: PhosphorIcon(
                  isCompleted
                      ? PhosphorIcons.checkBold
                      : PhosphorIcons.handTap,
                  size: 18,
                ),
                label: Text(
                  isCompleted ? 'Completed' : 'Recite ($currentCount/${item.targetCount})',
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    },
  );
  }
}

abstract final class DikrHapticHelper {
  static void tap({required bool isDone}) {
    if (isDone) {
      DhikrLogics.onCountTap(isMilestone: true);
    } else {
      DhikrLogics.onCountTap(isMilestone: false);
    }
  }
}
