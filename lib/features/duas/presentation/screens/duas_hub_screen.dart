import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';
import 'package:muslim_hub/core/components/artwork/hub_illustrated_hero.dart';
import 'package:muslim_hub/core/components/hub_app_bar.dart';
import 'package:muslim_hub/core/components/hub_touch_feedback.dart';
import 'package:muslim_hub/core/components/motion/hub_staggered_entrance.dart';
import 'package:muslim_hub/core/theme/app_colors.dart';
import 'package:muslim_hub/core/theme/hub_physics.dart';
import 'package:muslim_hub/core/theme/hub_spacing.dart';
import 'package:muslim_hub/core/typography/localized_font.dart';
import 'package:muslim_hub/data/models/dua_item.dart';
import 'package:muslim_hub/features/duas/presentation/screens/dua_detail_screen.dart';
import 'package:muslim_hub/features/duas/application/duas_providers.dart';
import 'package:muslim_hub/features/duas/presentation/widgets/dua_card.dart';
import 'package:muslim_hub/features/duas/presentation/widgets/dua_category_pills.dart';

/// The central Duas & Azkar Hub for Hisn al-Muslim (300+ authentic supplications).
class DuasHubScreen extends ConsumerStatefulWidget {
  const DuasHubScreen({super.key});

  @override
  ConsumerState<DuasHubScreen> createState() => _DuasHubScreenState();
}

class _DuasHubScreenState extends ConsumerState<DuasHubScreen> {
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocus = FocusNode();

  @override
  void dispose() {
    _searchController.dispose();
    _searchFocus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isUrdu = Localizations.localeOf(context).languageCode == 'ur';
    final duas = ref.watch(filteredDuasProvider);
    final dailyDua = ref.watch(dailyDuaProvider);
    final searchQuery = ref.watch(duaSearchQueryProvider);
    final selectedCategory = ref.watch(selectedDuaCategoryProvider);

    final canPopDirectly = searchQuery.isEmpty && selectedCategory == 'all';

    return PopScope(
      canPop: canPopDirectly,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) return;
        if (searchQuery.isNotEmpty) {
          _searchController.clear();
          ref.read(duaSearchQueryProvider.notifier).clear();
          _searchFocus.unfocus();
        } else if (selectedCategory != 'all') {
          ref.read(selectedDuaCategoryProvider.notifier).setCategory('all');
        }
      },
      child: Scaffold(
      backgroundColor: HubColors.background(isDark),
      appBar: HubAppBar(
        title: isUrdu ? 'دعائیں و اذکار' : 'Duas & Azkar',
        showBackButton: true,
        onBack: () => Navigator.of(context).pop(),
      ),
      body: CustomScrollView(
        physics: kHubScrollPhysics,
        slivers: [
          // 1. Search Bar Header
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(
                HubSpacing.lg,
                HubSpacing.xs,
                HubSpacing.lg,
                HubSpacing.sm,
              ),
              child: _SearchBar(
                controller: _searchController,
                focusNode: _searchFocus,
                isDark: isDark,
                query: searchQuery,
                onChanged: (val) {
                  ref.read(duaSearchQueryProvider.notifier).setQuery(val);
                },
                onClear: () {
                  _searchController.clear();
                  ref.read(duaSearchQueryProvider.notifier).clear();
                },
              ),
            ),
          ),

          // 2. Featured Daily Supplication Hero (only when not searching)
          if (searchQuery.isEmpty && selectedCategory == 'all') ...[
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.only(bottom: 14),
                child: HubStaggeredEntrance(
                  index: 0,
                  child: _DailyDuaHeroCard(
                    dua: dailyDua,
                    isDark: isDark,
                    isUrdu: isUrdu,
                  ),
                ),
              ),
            ),
          ],

          // 3. Category Horizontal Tab Pills
          const SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.only(bottom: 10),
              child: DuaCategoryPills(),
            ),
          ),

          // 4. Section Header with Live Results Count
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 6),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    isUrdu
                        ? 'مجموعہ دعائیں'
                        : (searchQuery.isNotEmpty
                            ? 'Search Results'
                            : 'Supplications'),
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: HubColors.textPrimary(isDark),
                      fontFamily:
                          isUrdu ? 'Noto Nastaliq Urdu' : 'Urbanist',
                    ),
                  ),
                  Text(
                    '${duas.length} ${duas.length == 1 ? 'Dua' : 'Duas'}',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: HubColors.textMuted(isDark),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // 5. Duas List / Empty State
          if (duas.isEmpty)
            SliverFillRemaining(
              hasScrollBody: false,
              child: _EmptyDuasState(
                query: searchQuery,
                isDark: isDark,
                onClear: () {
                  _searchController.clear();
                  ref.read(duaSearchQueryProvider.notifier).clear();
                  ref.read(selectedDuaCategoryProvider.notifier).setCategory('all');
                },
              ),
            )
          else
            SliverPadding(
              padding: const EdgeInsets.only(bottom: 24),
              sliver: SliverList(
                delegate: SliverChildBuilderDelegate(
                  (context, index) {
                    final item = duas[index];
                    final card = DuaCard(
                      key: ValueKey(item.id),
                      dua: item,
                    );
                    if (index < 7) {
                      return HubStaggeredEntrance(
                        index: index + 1,
                        child: card,
                      );
                    }
                    return card;
                  },
                  childCount: duas.length,
                ),
              ),
            ),
        ],
      ),
    ),
    );
  }
}

class _SearchBar extends StatelessWidget {
  final TextEditingController controller;
  final FocusNode focusNode;
  final bool isDark;
  final String query;
  final ValueChanged<String> onChanged;
  final VoidCallback onClear;

  const _SearchBar({
    required this.controller,
    required this.focusNode,
    required this.isDark,
    required this.query,
    required this.onChanged,
    required this.onClear,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 48,
      decoration: BoxDecoration(
        color: HubColors.surfaceElevated(isDark),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: HubColors.borderSubtle(isDark),
          width: 0.8,
        ),
      ),
      child: TextField(
        controller: controller,
        focusNode: focusNode,
        onChanged: onChanged,
        style: TextStyle(
          fontSize: 14,
          color: HubColors.textPrimary(isDark),
        ),
        decoration: InputDecoration(
          hintText: 'Search 300+ Duas (Arabic, Urdu, English)...',
          hintStyle: TextStyle(
            fontSize: 13,
            color: HubColors.textMuted(isDark),
          ),
          prefixIcon: Icon(
            PhosphorIcons.magnifyingGlassBold,
            size: 18,
            color: HubColors.textMuted(isDark),
          ),
          suffixIcon: query.isNotEmpty
              ? IconButton(
                  icon: const Icon(PhosphorIcons.xCircleFill, size: 18),
                  color: HubColors.textMuted(isDark),
                  onPressed: onClear,
                )
              : null,
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(vertical: 12),
        ),
      ),
    );
  }
}

class _DailyDuaHeroCard extends StatelessWidget {
  final DuaItem dua;
  final bool isDark;
  final bool isUrdu;

  const _DailyDuaHeroCard({
    required this.dua,
    required this.isDark,
    required this.isUrdu,
  });

  @override
  Widget build(BuildContext context) {
    final hero = HubHeroPalette.of(context);
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: HubSpacing.lg),
      child: HubTouchFeedback(
        onTap: () {
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) => DuaDetailScreen(dua: dua),
            ),
          );
        },
        borderRadius: BorderRadius.circular(HubSpacing.radiusHero),
        scaleFactor: 0.98,
        child: HubIllustratedHero(
          sceneType: HubSceneType.dailyDua,
          emeraldSignature: true,
          padding: const EdgeInsets.all(HubSpacing.md),
          borderRadius: HubSpacing.radiusHero,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Category Badge (Clean, zero bloated chips)
              Row(
                children: [
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(
                      color: hero.badgeBg,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: hero.badgeBorder,
                        width: 0.8,
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          PhosphorIcons.sparkleFill,
                          color: hero.gold,
                          size: 13,
                        ),
                        const SizedBox(width: 5),
                        Text(
                          'DAILY SUPPLICATION',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: hero.gold,
                            fontSize: 10.5,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.6,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 12),

              // Title
              Text(
                dua.titleEn,
                style: TextStyle(
                  color: hero.primary,
                  fontSize: 17,
                  fontWeight: FontWeight.w800,
                ),
              ),

              if (dua.titleUr.isNotEmpty) ...[
                const SizedBox(height: 2),
                Text(
                  dua.titleUr,
                  style: TextStyle(
                    fontFamily: 'Noto Nastaliq Urdu',
                    color: hero.gold,
                    fontSize: 15.5,
                    height: 1.55,
                  ),
                ),
              ],

              const SizedBox(height: 12),

              // Arabic Quote Box
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                decoration: BoxDecoration(
                  color: hero.innerBoxBg,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: hero.innerBoxBorder,
                    width: 0.8,
                  ),
                ),
                child: Directionality(
                  textDirection: TextDirection.rtl,
                  child: Text(
                    dua.cleanArabicText,
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontFamily: arabicFontFamily,
                      fontSize: 20,
                      height: 1.8,
                      color: hero.arabic,
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 14),

              // Bottom CTA
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      isUrdu && dua.urduTranslation.isNotEmpty
                          ? dua.urduTranslation
                          : dua.englishTranslation,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontFamily:
                            isUrdu ? 'Noto Nastaliq Urdu' : 'Urbanist',
                        color: hero.secondary,
                        fontSize: 11.5,
                        height: isUrdu ? 1.55 : 1.25,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 13, vertical: 6.5),
                    decoration: BoxDecoration(
                      color: hero.ctaBg,
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(
                            alpha: hero.isDark ? 0.18 : 0.08,
                          ),
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          isUrdu ? 'پڑھیے' : 'Recite Dua',
                          style: TextStyle(
                            fontFamily:
                                isUrdu ? 'Noto Nastaliq Urdu' : 'Urbanist',
                            color: hero.ctaText,
                            fontSize: 12,
                            height: isUrdu ? 1.5 : 1.2,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(width: 4),
                        Icon(
                          isUrdu
                              ? Icons.arrow_back_rounded
                              : Icons.arrow_forward_rounded,
                          size: 14,
                          color: hero.ctaText,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _EmptyDuasState extends StatelessWidget {
  final String query;
  final bool isDark;
  final VoidCallback onClear;

  const _EmptyDuasState({
    required this.query,
    required this.isDark,
    required this.onClear,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: HubColors.sagePrimary.withValues(alpha: 0.10),
              ),
              child: const Icon(
                PhosphorIcons.magnifyingGlassBold,
                size: 32,
                color: HubColors.sagePrimary,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              query.isNotEmpty
                  ? 'No Duas Found'
                  : 'No Saved Duas Yet',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: HubColors.textPrimary(isDark),
              ),
            ),
            const SizedBox(height: 6),
            Text(
              query.isNotEmpty
                  ? 'We could not find any supplications matching "$query". Try searching in Arabic, English, or Urdu.'
                  : 'Tap the bookmark icon on any Dua card to save it here for quick daily access.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 13,
                color: HubColors.textMuted(isDark),
                height: 1.4,
              ),
            ),
            const SizedBox(height: 18),
            ElevatedButton(
              onPressed: onClear,
              style: ElevatedButton.styleFrom(
                backgroundColor: HubColors.sagePrimary,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
                elevation: 0,
              ),
              child: const Text('Reset Filter'),
            ),
          ],
        ),
      ),
    );
  }
}
