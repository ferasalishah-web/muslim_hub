import 'package:flutter/material.dart';
import 'package:muslim_hub/core/design_system/hub_design_system.dart';
import 'package:muslim_hub/features/home/presentation/widgets/home_forbidden_times_card.dart';
import 'package:muslim_hub/features/home/presentation/widgets/home_night_prayer_card.dart';

/// Always-open Sacred Timings section on Home displaying Suhoor, Iftar,
/// Tahajjud, and Prohibited Prayer Times with zero collapse accordions.
class HomeMoreTimingsCard extends StatelessWidget {
  const HomeMoreTimingsCard({super.key});

  @override
  Widget build(BuildContext context) {
    final isUrdu = Localizations.localeOf(context).languageCode == 'ur';

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        HubSectionHeader(
          title: isUrdu ? 'مقدس اوقات' : 'Sacred Timings',
          padding: const EdgeInsets.symmetric(horizontal: 18),
        ),
        const SizedBox(height: HubSpacing.sectionHeaderGap),
        const HomeNightPrayerCard(),
        const SizedBox(height: HubSpacing.sm),
        const HomeForbiddenTimesCard(),
      ],
    );
  }
}
