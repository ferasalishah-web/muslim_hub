import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:muslim_hub/core/components/artwork/hub_illustrated_hero.dart';
import 'package:muslim_hub/core/components/cards/hub_selection_card.dart';
import 'package:muslim_hub/core/components/scrollable_column.dart';
import 'package:muslim_hub/core/theme/hub_physics.dart';
import 'package:muslim_hub/core/typography/localized_font.dart';
import 'package:muslim_hub/data/models/user_location.dart';
import 'package:muslim_hub/features/prayer_times/application/user_location_notifier.dart';
import 'package:muslim_hub/features/settings/presentation/widgets/settings_palette.dart';

class OnboardingLocationStep extends ConsumerWidget {
  final SettingsPalette palette;
  final bool isDark;
  final bool isUrdu;
  final bool updatingLocation;
  final String? city;
  final String? country;
  final VoidCallback onUseAutomaticLocation;
  final VoidCallback onChooseCountry;

  const OnboardingLocationStep({
    super.key,
    required this.palette,
    required this.isDark,
    required this.isUrdu,
    required this.updatingLocation,
    required this.city,
    required this.country,
    required this.onUseAutomaticLocation,
    required this.onChooseCountry,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final location = ref.watch(userLocationNotifierProvider);
    final hasLocation = location != null;
    final isAuto = location?.source == UserLocationSource.automatic;

    return ScrollableColumn(
      key: const ValueKey('step_location'),
      padding: const EdgeInsets.fromLTRB(20, 10, 20, 16),
      physics: kHubScrollPhysics,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Top Artwork
        HubIllustratedHero(
          sceneType: HubSceneType.onboardingLocationPrayer,
          borderRadius: 20,
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 22),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFF047857)
                      .withValues(alpha: isDark ? 0.35 : 0.12),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  isUrdu ? 'اوقاتِ نماز' : 'ASTRONOMICAL ACCURACY',
                  style: TextStyle(
                    fontFamily: localizedFontFamily(context),
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                    color: isDark
                        ? const Color(0xFF6EE7B7)
                        : const Color(0xFF047857),
                    letterSpacing: 0.5,
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                hasLocation
                    ? '${location.city ?? ''}${location.country != null ? ', ${location.country}' : ''}'
                    : (isUrdu
                        ? 'اپنے شہر کا تعین کریں'
                        : 'Set your prayer location'),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontFamily: localizedFontFamily(context),
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: palette.title,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                isUrdu
                    ? 'فجر • ظہر • عصر • مغرب • عشاء کے عین درست اوقات'
                    : 'Fajr, Dhuhr, Asr, Maghrib, and Isha calculated for your skyline.',
                style: TextStyle(
                  fontFamily: localizedFontFamily(context),
                  fontSize: 12,
                  height: isUrdu ? 1.55 : 1.3,
                  color: palette.subtitle,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 22),
        Text(
          isUrdu ? 'درست اوقاتِ نماز' : 'Precise Prayer Times',
          style: TextStyle(
            color: palette.title,
            fontFamily: localizedFontFamily(context),
            fontSize: 24,
            fontWeight: FontWeight.w800,
            height: isUrdu ? 1.5 : 1.2,
            letterSpacing: isUrdu ? 0 : -0.4,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          isUrdu
              ? 'اپنے مقام کے مطابق سحر، افطار اور اوقاتِ نماز کے تعین کے لیے مقام منتخب فرمائیں۔'
              : 'Enable location detection so prayer timings and Qibla direction are accurate for you.',
          style: TextStyle(
            color: palette.subtitle,
            fontFamily: localizedFontFamily(context),
            fontSize: 14,
            height: isUrdu ? 1.65 : 1.45,
          ),
        ),
        const SizedBox(height: 16),
        HubSelectionCard(
          key: const ValueKey('loc_auto'),
          title: isUrdu ? 'خودکار مقام (GPS)' : 'Use Automatic Location',
          subtitle: isUrdu
              ? 'موجودہ مقام سے درست ترین اوقات'
              : 'Automatic detection via GPS coordinates',
          isSelected: isAuto,
          leading: Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: const Color(0xFF047857)
                  .withValues(alpha: isDark ? 0.25 : 0.10),
              borderRadius: BorderRadius.circular(12),
            ),
            child: updatingLocation && isAuto
                ? const Center(
                    child: SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Color(0xFF047857),
                      ),
                    ),
                  )
                : const Icon(
                    Icons.my_location_rounded,
                    color: Color(0xFF047857),
                    size: 22,
                  ),
          ),
          onTap: onUseAutomaticLocation,
        ),
        const SizedBox(height: 8),
        HubSelectionCard(
          key: const ValueKey('loc_manual'),
          title: isUrdu ? 'شہر خود منتخب کریں' : 'Select City Manually',
          subtitle: (city != null && !isAuto)
              ? '$city, $country'
              : (isUrdu
                  ? 'ہزاروں بین الاقوامی شہروں میں تلاش کریں'
                  : 'Search across 10,000+ cities worldwide'),
          isSelected: hasLocation && !isAuto,
          leading: Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: isDark
                  ? Colors.white.withValues(alpha: 0.08)
                  : const Color(0xFFF1F5F3),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              Icons.location_city_rounded,
              color: palette.title,
              size: 22,
            ),
          ),
          onTap: onChooseCountry,
        ),
      ],
    );
  }
}

