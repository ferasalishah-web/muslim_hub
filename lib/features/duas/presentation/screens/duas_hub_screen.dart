import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';
import 'package:muslim_hub/core/components/motion/hub_staggered_entrance.dart';
import 'package:muslim_hub/core/design_system/hub_design_system.dart';
import 'package:muslim_hub/core/navigation/hub_page_route.dart';
import 'package:muslim_hub/core/theme/hub_physics.dart';
import 'package:muslim_hub/core/typography/localized_font.dart';
import 'package:muslim_hub/features/duas/application/duas_providers.dart';
import 'package:muslim_hub/features/duas/presentation/screens/dua_detail_screen.dart';
import 'package:muslim_hub/features/duas/presentation/widgets/dua_card.dart';
import 'package:muslim_hub/features/duas/presentation/widgets/dua_category_pills.dart';
import 'package:muslim_hub/features/duas/presentation/widgets/dua_daily_hero_card.dart';
import 'package:muslim_hub/features/duas/presentation/widgets/dua_search_bar.dart';

/// The central Duas & Azkar Hub for Hisn al-Muslim authentic supplications.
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
                child: DuaSearchBar(
                  controller: _searchController,
                  focusNode: _searchFocus,
                  isDark: isDark,
                  isUrdu: isUrdu,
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
            if (searchQuery.isEmpty && selectedCategory == 'all')
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 14),
                  child: HubStaggeredEntrance(
                    index: 0,
                    child: DuaDailyHeroCard(
                      dua: dailyDua,
                      isDark: isDark,
                      isUrdu: isUrdu,
                    ),
                  ),
                ),
              ),

            // 3. Category Horizontal Tab Pills
            const SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.only(bottom: 10),
                child: DuaCategoryPills(),
              ),
            ),

            // 4. Section Header with Live Results Count
            SliverToBoxAdapter(
              child: HubSectionHeader(
                title: isUrdu
                    ? (searchQuery.isNotEmpty ? 'تلاش کے نتائج' : 'مجموعہ دعائیں')
                    : (searchQuery.isNotEmpty
                          ? 'Search Results'
                          : 'Supplications'),
                padding: const EdgeInsets.fromLTRB(20, 14, 20, 10),
                trailing: Text(
                  isUrdu
                      ? '${duas.length} دعائیں'
                      : '${duas.length} ${duas.length == 1 ? 'Dua' : 'Duas'}',
                  style: TextStyle(
                    fontFamily: isUrdu ? urduFontFamily : 'Urbanist',
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: HubColors.textMuted(isDark),
                  ),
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
                  isUrdu: isUrdu,
                  onClear: () {
                    _searchController.clear();
                    ref.read(duaSearchQueryProvider.notifier).clear();
                    ref
                        .read(selectedDuaCategoryProvider.notifier)
                        .setCategory('all');
                  },
                ),
              )
            else
              SliverPadding(
                padding: const EdgeInsets.only(bottom: 24),
                sliver: SliverList(
                  delegate: SliverChildBuilderDelegate((context, index) {
                    final item = duas[index];
                    final card = DuaCard(
                      key: ValueKey(item.id),
                      dua: item,
                      onTap: () {
                        Navigator.of(context).push(
                          HubPageRoute<void>(
                            transition: HubRouteTransition.sharedAxis,
                            builder: (_) => DuaDetailScreen(
                              dua: item,
                              duas: duas,
                              initialIndex: index,
                            ),
                          ),
                        );
                      },
                    );
                    if (index < 7) {
                      return HubStaggeredEntrance(
                        index: index + 1,
                        child: card,
                      );
                    }
                    return card;
                  }, childCount: duas.length),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _EmptyDuasState extends StatelessWidget {
  const _EmptyDuasState({
    required this.query,
    required this.isDark,
    required this.isUrdu,
    required this.onClear,
  });

  final String query;
  final bool isDark;
  final bool isUrdu;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    final hasQuery = query.isNotEmpty;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            HubIconBadge(
              icon: hasQuery
                  ? PhosphorIcons.magnifyingGlass
                  : HubIcons.bookmark,
              size: 56,
              iconSize: 26,
              borderRadius: 16,
            ),
            const SizedBox(height: 16),
            Text(
              hasQuery
                  ? (isUrdu ? 'کوئی دعا نہیں ملی' : 'No Duas Found')
                  : (isUrdu ? 'کوئی محفوظ دعا نہیں' : 'No Saved Duas Yet'),
              style: TextStyle(
                fontFamily: isUrdu ? urduFontFamily : 'Urbanist',
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: HubColors.textPrimary(isDark),
              ),
            ),
            const SizedBox(height: 6),
            Text(
              hasQuery
                  ? (isUrdu
                        ? '"$query" سے ملتی جلتی کوئی دعا نہیں ملی۔ عربی، اردو یا انگریزی میں تلاش کریں۔'
                        : 'No supplications matched "$query". Try searching in Arabic, English, or Urdu.')
                  : (isUrdu
                        ? 'فوری رسائی کے لیے کسی بھی دعا پر بک مارک آئیکن کو ٹیپ کریں۔'
                        : 'Tap the bookmark icon on any Dua card to save it here for quick daily access.'),
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: isUrdu ? urduFontFamily : 'Urbanist',
                fontSize: 13,
                color: HubColors.textMuted(isDark),
                height: 1.5,
              ),
            ),
            const SizedBox(height: 18),
            ElevatedButton(
              onPressed: onClear,
              style: ElevatedButton.styleFrom(
                backgroundColor: HubDesignTokens.primaryButtonBg(isDark),
                foregroundColor: HubDesignTokens.primaryButtonFg(isDark),
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 11,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
                elevation: 0,
              ),
              child: Text(
                isUrdu ? 'فلٹر صاف کریں' : 'Reset Filter',
                style: TextStyle(
                  fontFamily: isUrdu ? urduFontFamily : 'Urbanist',
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
