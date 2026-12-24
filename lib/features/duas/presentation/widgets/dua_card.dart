import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_islamic_icons/flutter_islamic_icons.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';
import 'package:muslim_hub/core/design_system/hub_design_system.dart';
import 'package:muslim_hub/core/navigation/hub_page_route.dart';
import 'package:muslim_hub/core/typography/localized_font.dart';
import 'package:muslim_hub/data/models/dua_item.dart';
import 'package:muslim_hub/features/duas/application/duas_providers.dart';
import 'package:muslim_hub/features/duas/presentation/screens/dua_detail_screen.dart';

/// Clean, scannable editorial Dua card following Hick's Law.
/// Shows a category-aware Illuminated Gold icon badge, localized Dua title,
/// authentic reference, and spring bookmark; tapping opens [DuaDetailScreen].
class DuaCard extends ConsumerWidget {
  final DuaItem dua;
  final VoidCallback? onTap;

  const DuaCard({super.key, required this.dua, this.onTap});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isUrdu = Localizations.localeOf(context).languageCode == 'ur';
    final isFavorite = ref.watch(favoriteDuaIdsProvider).contains(dua.id);
    final title = isUrdu && dua.titleUr.isNotEmpty ? dua.titleUr : dua.titleEn;
    final refText = dua.reference?.trim() ?? '';

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 5),
      child: HubCard(
        onTap:
            onTap ??
            () {
              Navigator.of(context).push(
                HubPageRoute<void>(
                  transition: HubRouteTransition.sharedAxis,
                  builder: (_) => DuaDetailScreen(dua: dua),
                ),
              );
            },
        borderRadius: 16,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
        child: Row(
          children: [
            // Category-aware Illuminated Antique Gold outline badge
            HubIconBadge(icon: _categoryIcon(dua.categoryId)),
            const SizedBox(width: 12),

            // Localized Dua Name + Quiet Reference Subtitle
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontFamily: isUrdu ? urduFontFamily : 'Urbanist',
                      fontSize: isUrdu ? 15.5 : 15,
                      fontWeight: FontWeight.w700,
                      color: HubColors.textPrimary(isDark),
                      height: isUrdu ? 1.45 : 1.28,
                    ),
                  ),
                  if (refText.isNotEmpty) ...[
                    const SizedBox(height: 3),
                    Text(
                      refText,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontFamily: 'Urbanist',
                        fontSize: 11.5,
                        fontWeight: FontWeight.w500,
                        color: HubColors.textMuted(isDark),
                      ),
                    ),
                  ],
                ],
              ),
            ),

            const SizedBox(width: 6),

            // Tactile spring-animated Bookmark button in Antique Gold
            GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () {
                HapticFeedback.selectionClick();
                ref
                    .read(favoriteDuaIdsProvider.notifier)
                    .toggleFavorite(dua.id);
              },
              child: Padding(
                padding: const EdgeInsets.all(6),
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 220),
                  switchInCurve: Curves.easeOutBack,
                  transitionBuilder: (child, anim) => ScaleTransition(
                    scale: anim,
                    child: FadeTransition(opacity: anim, child: child),
                  ),
                  child: Icon(
                    isFavorite ? HubIcons.bookmarkFilled : HubIcons.bookmark,
                    key: ValueKey<bool>(isFavorite),
                    size: 20,
                    color: isFavorite
                        ? HubColors.goldIcon(isDark)
                        : HubColors.textMuted(isDark),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  static IconData _categoryIcon(String categoryId) => switch (categoryId) {
    'morning_evening' => PhosphorIcons.sunHorizon,
    'quranic_rabbana' => HubIcons.quran,
    'salah' => FlutterIslamicIcons.prayingPerson,
    'forgiveness_repentance' => PhosphorIcons.heart,
    'protection_ruqyah' => PhosphorIcons.shieldCheck,
    'sleep_wake' => PhosphorIcons.moonStars,
    'food_drink' => PhosphorIcons.forkKnife,
    'travel' => PhosphorIcons.airplaneTilt,
    'home_family' => PhosphorIcons.house,
    'wudu' => PhosphorIcons.drop,
    'illness_funeral' => PhosphorIcons.firstAid,
    'praise_gratitude' => PhosphorIcons.sparkle,
    'nature_weather' => PhosphorIcons.cloudRain,
    'ramadan_fasting' => PhosphorIcons.moon,
    'hajj_umrah' => FlutterIslamicIcons.kaaba,
    _ => HubIcons.duas,
  };
}
