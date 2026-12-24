import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_islamic_icons/flutter_islamic_icons.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:muslim_hub/core/components/cards/hub_selection_card.dart';
import 'package:muslim_hub/core/components/scrollable_column.dart';
import 'package:muslim_hub/core/design_system/hub_design_system.dart';
import 'package:muslim_hub/core/theme/hub_physics.dart';
import 'package:muslim_hub/core/typography/localized_font.dart';
import 'package:muslim_hub/core/utils/test_environment.dart';
import 'package:muslim_hub/data/providers/shared_prefs_provider.dart';
import 'package:muslim_hub/features/settings/presentation/widgets/settings_palette.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';

/// Persisted user-selected spiritual focus intentions chosen during Onboarding.
const String kOnboardingFocusGoalsPrefsKey = 'onboarding_focus_goals_v1';

class OnboardingFocusGoalsStep extends ConsumerStatefulWidget {
  const OnboardingFocusGoalsStep({
    super.key,
    required this.palette,
    required this.isDark,
    required this.isUrdu,
  });

  final SettingsPalette palette;
  final bool isDark;
  final bool isUrdu;

  @override
  ConsumerState<OnboardingFocusGoalsStep> createState() =>
      _OnboardingFocusGoalsStepState();
}

class _OnboardingFocusGoalsStepState
    extends ConsumerState<OnboardingFocusGoalsStep> {
  late Set<String> _selectedIds;

  @override
  void initState() {
    super.initState();
    final saved = ref
        .read(sharedPreferencesProvider)
        .getStringList(kOnboardingFocusGoalsPrefsKey);
    _selectedIds = saved != null && saved.isNotEmpty
        ? saved.toSet()
        : {'prayers', 'quran'};
  }

  void _toggleGoal(String id) {
    if (!isTestBinding) HapticFeedback.selectionClick();
    setState(() {
      if (_selectedIds.contains(id)) {
        _selectedIds.remove(id);
      } else {
        _selectedIds.add(id);
      }
    });
    ref
        .read(sharedPreferencesProvider)
        .setStringList(kOnboardingFocusGoalsPrefsKey, _selectedIds.toList());
  }

  @override
  Widget build(BuildContext context) {
    final isDark = widget.isDark;
    final isUrdu = widget.isUrdu;
    final fontFamily = localizedFontFamily(context);
    final gold = HubColors.goldIcon(isDark);

    final goals = <({
      String id,
      IconData icon,
      String title,
      String subtitle,
    })>[
      (
        id: 'prayers',
        icon: FlutterIslamicIcons.solidMosque,
        title: isUrdu ? 'پانچ وقت کی نماز اور اذان' : 'Consistent 5 Daily Prayers',
        subtitle: isUrdu
            ? 'درست اوقاتِ نماز، اذان اور اعمال ٹریکر'
            : 'Accurate Adhan alerts & daily Amal tracker',
      ),
      (
        id: 'quran',
        icon: FlutterIslamicIcons.solidQuran2,
        title: isUrdu ? 'روزانہ تلاوتِ قرآن' : 'Daily Quran Tilawat',
        subtitle: isUrdu
            ? '۱۶ سطری حافظی مصحف اور ۵۶ قراء کی تلاوت'
            : '16-Line Hafizi Mushaf & 56+ reciters',
      ),
      (
        id: 'azkar',
        icon: FlutterIslamicIcons.solidTasbih2,
        title: isUrdu ? 'صبح و شام کے اذکار و دعائیں' : 'Morning & Evening Azkar',
        subtitle: isUrdu
            ? 'مسنون دعائیں اور ڈیجیٹل تسبیح'
            : 'Authentic Hisn al-Muslim & tactile Tasbeeh',
      ),
      (
        id: 'ramadan',
        icon: PhosphorIcons.moonStars,
        title: isUrdu ? 'رمضان اور مسنون روزے' : 'Ramadan & Sunnah Fasts',
        subtitle: isUrdu
            ? 'ہجری کیلنڈر، سحری و افطار اور ایامِ بیض'
            : 'Hijri calendar, Suhoor/Iftar & White Days',
      ),
    ];

    return ScrollableColumn(
      key: const ValueKey('step_focus_goals'),
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
      physics: kHubScrollPhysics,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Subtle Gold Eyebrow Pill
        Center(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
            decoration: BoxDecoration(
              color: HubColors.goldSurface(isDark),
              borderRadius: BorderRadius.circular(999),
              border: Border.all(
                color: HubColors.goldBorder(isDark),
                width: 0.85,
              ),
            ),
            child: Text(
              isUrdu ? 'آپ کا روزمرہ معمول' : 'Personalize Your Journey',
              style: TextStyle(
                fontFamily: fontFamily,
                fontSize: 11.5,
                fontWeight: FontWeight.w700,
                color: gold,
                height: isUrdu ? 1.4 : 1.2,
              ),
            ),
          ),
        ),
        const SizedBox(height: 14),

        Text(
          isUrdu
              ? 'آج آپ کس عبادت پر توجہ دینا چاہتے ہیں؟'
              : 'What brings you to\nMuslim Hub today?',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontFamily: fontFamily,
            fontSize: isUrdu ? 23 : 25,
            fontWeight: FontWeight.w800,
            letterSpacing: isUrdu ? 0 : -0.45,
            height: isUrdu ? 1.45 : 1.18,
            color: HubColors.textPrimary(isDark),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          isUrdu
              ? 'ایک یا زیادہ اہداف منتخب کریں — آپ انہیں بعد میں بھی بدل سکتے ہیں'
              : 'Choose one or more goals to shape your daily experience.',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontFamily: fontFamily,
            fontSize: 13.5,
            height: isUrdu ? 1.5 : 1.4,
            color: HubColors.textSecondary(isDark),
          ),
        ),
        const SizedBox(height: 22),

        for (var i = 0; i < goals.length; i++) ...[
          if (i > 0) const SizedBox(height: 10),
          HubSelectionCard(
            key: ValueKey('onboarding_goal_${goals[i].id}'),
            isSelected: _selectedIds.contains(goals[i].id),
            onTap: () => _toggleGoal(goals[i].id),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
            leading: HubIconBadge(
              icon: goals[i].icon,
              size: 40,
              iconSize: 19,
              borderRadius: 12,
            ),
            title: goals[i].title,
            subtitle: goals[i].subtitle,
            titleFontFamily: fontFamily,
            subtitleFontFamily: fontFamily,
          ),
        ],
      ],
    );
  }
}

