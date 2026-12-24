import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:muslim_hub/core/components/cards/hub_selection_card.dart';
import 'package:muslim_hub/core/components/cards/reciter_avatar.dart';
import 'package:muslim_hub/core/components/hub_segmented_tab_bar.dart';
import 'package:muslim_hub/core/components/scaffolds/searchable_picker_scaffold.dart';
import 'package:muslim_hub/core/design_system/hub_design_system.dart';
import 'package:muslim_hub/core/theme/hub_physics.dart';
import 'package:muslim_hub/core/typography/localized_font.dart';
import 'package:muslim_hub/features/quran/listen/application/listen_quran_controller.dart';
import 'package:muslim_hub/features/quran/listen/data/listen_reciters_catalog.dart';
import 'package:muslim_hub/features/settings/presentation/widgets/settings_palette.dart';
import 'package:muslim_hub/l10n/app_localization_ext.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';

/// Full-screen Choose Reciter screen for Listen Quran (56+ verified global
/// reciters), cloned from [ReciterSelectionScreen] with category tabs, instant
/// search, Recent highlight, and Favorites persistence.
class ListenReciterSelectionScreen extends ConsumerStatefulWidget {
  const ListenReciterSelectionScreen({super.key});

  @override
  ConsumerState<ListenReciterSelectionScreen> createState() =>
      _ListenReciterSelectionScreenState();
}

class _ListenReciterSelectionScreenState
    extends ConsumerState<ListenReciterSelectionScreen> {
  String _searchQuery = '';
  int _selectedTabIndex = 0;

  static const _categories = ListenReciterCategory.values;

  @override
  Widget build(BuildContext context) {
    final palette = SettingsPalette.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isUrdu = Localizations.localeOf(context).languageCode == 'ur';
    final selectedReciter = ref.watch(listenSelectedReciterProvider);
    final favoriteIds = ref.watch(listenFavoriteRecitersProvider);
    final activeCategory = _categories[_selectedTabIndex];

    final isSearching = _searchQuery.trim().isNotEmpty;
    final q = _searchQuery.trim().toLowerCase();

    final categoryList = kListenRecitersCatalog.where((r) {
      return switch (activeCategory) {
        ListenReciterCategory.all => true,
        ListenReciterCategory.favorites => favoriteIds.contains(r.id),
        _ => r.category == activeCategory,
      };
    }).toList();

    final filtered = isSearching
        ? kListenRecitersCatalog.where((r) {
            return r.nameEn.toLowerCase().contains(q) ||
                r.nameAr.contains(q) ||
                r.id.toLowerCase().contains(q);
          }).toList()
        : categoryList;

    final showRecent =
        !isSearching && activeCategory == ListenReciterCategory.all;
    final mainList = showRecent
        ? filtered.where((r) => r.id != selectedReciter.id).toList()
        : filtered;

    return SearchablePickerScaffold(
      title: context.loc.chooseReciter,
      searchHint: isUrdu ? 'قاری تلاش کریں' : 'Search reciters',
      palette: palette,
      onQueryChanged: (query) => setState(() => _searchQuery = query),
      child: Column(
        children: [
          if (!isSearching) ...[
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: HubSegmentedTabBar(
                isScrollable: true,
                margin: const EdgeInsets.symmetric(horizontal: 14),
                items: _categories
                    .map((c) => c.label(isUrdu: isUrdu))
                    .toList(growable: false),
                selectedIndex: _selectedTabIndex,
                onTabSelected: (index) {
                  setState(() => _selectedTabIndex = index);
                },
              ),
            ),
          ],
          Expanded(
            child: filtered.isEmpty
                ? (activeCategory == ListenReciterCategory.favorites &&
                          !isSearching
                      ? _buildFavoritesEmptyState(
                          palette: palette,
                          selectedReciter: selectedReciter,
                          favoriteIds: favoriteIds,
                          isDark: isDark,
                          isUrdu: isUrdu,
                        )
                      : _buildSearchEmptyState(
                          isDark: isDark,
                          isUrdu: isUrdu,
                          message: context.loc.noResultsFound,
                        ))
                : ListView(
                    physics: kHubScrollPhysics,
                    padding: const EdgeInsets.fromLTRB(14, 4, 14, 24),
                    children: [
                      if (showRecent) ...[
                        _SectionLabel(
                          title: isUrdu ? 'حالیہ' : 'Recent',
                          palette: palette,
                          isUrdu: isUrdu,
                          isFirst: true,
                        ),
                        _buildReciterCard(
                          reciter: selectedReciter,
                          isSelected: true,
                          isFavorite: favoriteIds.contains(selectedReciter.id),
                          isDark: isDark,
                          isUrdu: isUrdu,
                        ),
                      ],
                      _SectionLabel(
                        title: isSearching
                            ? (isUrdu ? 'تلاش کے نتائج' : 'Search Results')
                            : (activeCategory == ListenReciterCategory.all
                                  ? (isUrdu ? 'تمام قراء' : 'All Reciters')
                                  : activeCategory.label(isUrdu: isUrdu)),
                        count: mainList.length,
                        palette: palette,
                        isUrdu: isUrdu,
                        isFirst: !showRecent,
                      ),
                      ...mainList.map(
                        (reciter) => _buildReciterCard(
                          reciter: reciter,
                          isSelected: reciter.id == selectedReciter.id,
                          isFavorite: favoriteIds.contains(reciter.id),
                          isDark: isDark,
                          isUrdu: isUrdu,
                        ),
                      ),
                    ],
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildReciterCard({
    required ListenReciter reciter,
    required bool isSelected,
    required bool isFavorite,
    required bool isDark,
    required bool isUrdu,
  }) {
    final gold = HubColors.goldIcon(isDark);
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: HubSelectionCard(
        key: ValueKey('listen_reciter_${reciter.id}'),
        isSelected: isSelected,
        showCheckmark: false,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        onTap: () {
          HapticFeedback.selectionClick();
          ref.read(listenQuranControllerProvider.notifier).onReciterChanged(
            reciter,
          );
          Navigator.of(context).pop(reciter);
        },
        leading: ReciterAvatar(
          identifier: 'listen_${reciter.id}',
          imageUrl: reciter.imageUrl,
          name: reciter.nameEn,
          size: 46,
          borderRadius: 13,
          isSelected: isSelected,
        ),
        title: reciter.nameEn,
        subtitle: reciter.nameAr,
        subtitleFontFamily: urduFontFamily,
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () {
                HapticFeedback.selectionClick();
                ref.read(listenFavoriteRecitersProvider.notifier).toggle(
                  reciter.id,
                );
              },
              child: Padding(
                padding: const EdgeInsets.all(6),
                child: Icon(
                  isFavorite ? PhosphorIcons.heartFill : PhosphorIcons.heart,
                  size: 19,
                  color: isFavorite ? gold : HubColors.textMuted(isDark),
                ),
              ),
            ),
            const SizedBox(width: 4),
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: 24,
              height: 24,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isSelected ? gold : Colors.transparent,
                border: Border.all(
                  color: isSelected ? gold : HubColors.borderSubtle(isDark),
                  width: 1.5,
                ),
              ),
              alignment: Alignment.center,
              child: isSelected
                  ? Icon(
                      Icons.check_rounded,
                      size: 15,
                      color: isDark ? const Color(0xFF161513) : Colors.white,
                    )
                  : null,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFavoritesEmptyState({
    required SettingsPalette palette,
    required ListenReciter selectedReciter,
    required Set<String> favoriteIds,
    required bool isDark,
    required bool isUrdu,
  }) {
    final suggestedIds = const ['alafasy', 'abdulwali_arkani', 'sudais'];
    final suggested = suggestedIds
        .map(findListenReciterById)
        .toList(growable: false);
    final buttonBg = HubDesignTokens.primaryButtonBg(isDark);
    final buttonFg = HubDesignTokens.primaryButtonFg(isDark);

    return ListView(
      physics: kHubScrollPhysics,
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
      children: [
        HubEditorialCard(
          tone: HubEditorialTone.parchment,
          borderRadius: 22,
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 22),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const HubIconBadge(
                icon: PhosphorIcons.heart,
                size: 56,
                iconSize: 26,
                borderRadius: 16,
              ),
              const SizedBox(height: 16),
              Text(
                isUrdu
                    ? 'ابھی کوئی پسندیدہ قاری محفوظ نہیں'
                    : 'No Favorite Reciters Yet',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: isUrdu ? urduFontFamily : 'Urbanist',
                  fontSize: isUrdu ? 18 : 17.5,
                  fontWeight: FontWeight.w800,
                  color: HubColors.textPrimary(isDark),
                  height: isUrdu ? 1.45 : 1.25,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                isUrdu
                    ? 'اپنے پسندیدہ قراء کو ایک جگہ محفوظ رکھنے کے لیے کسی بھی قاری پر دل کے آئیکن کو ٹیپ کریں۔'
                    : 'Tap the heart icon on any reciter to keep your favorite voices ready in one place.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: isUrdu ? urduFontFamily : 'Urbanist',
                  fontSize: 13,
                  height: isUrdu ? 1.55 : 1.45,
                  color: HubColors.textSecondary(isDark),
                ),
              ),
              const SizedBox(height: 18),
              HubTouchFeedback(
                onTap: () {
                  HapticFeedback.selectionClick();
                  setState(() => _selectedTabIndex = 0);
                },
                borderRadius: BorderRadius.circular(999),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 11,
                  ),
                  decoration: BoxDecoration(
                    color: buttonBg,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    isUrdu ? 'تمام قراء دیکھیں' : 'Browse All Reciters',
                    style: TextStyle(
                      fontFamily: isUrdu ? urduFontFamily : 'Urbanist',
                      fontSize: 13.5,
                      fontWeight: FontWeight.w700,
                      color: buttonFg,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        _SectionLabel(
          title: isUrdu ? 'مقبول قراء' : 'Suggested Reciters',
          palette: palette,
          isUrdu: isUrdu,
          count: suggested.length,
        ),
        ...suggested.map(
          (reciter) => _buildReciterCard(
            reciter: reciter,
            isSelected: reciter.id == selectedReciter.id,
            isFavorite: favoriteIds.contains(reciter.id),
            isDark: isDark,
            isUrdu: isUrdu,
          ),
        ),
      ],
    );
  }

  Widget _buildSearchEmptyState({
    required bool isDark,
    required bool isUrdu,
    required String message,
  }) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const HubIconBadge(
              icon: PhosphorIcons.magnifyingGlass,
              size: 54,
              iconSize: 24,
              borderRadius: 16,
            ),
            const SizedBox(height: 14),
            Text(
              message,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: isUrdu ? urduFontFamily : 'Urbanist',
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: HubColors.textPrimary(isDark),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel({
    required this.title,
    required this.palette,
    required this.isUrdu,
    this.count,
    this.isFirst = false,
  });

  final String title;
  final SettingsPalette palette;
  final bool isUrdu;
  final int? count;
  final bool isFirst;

  @override
  Widget build(BuildContext context) {
    return HubSectionHeader(
      title: title,
      padding: EdgeInsets.fromLTRB(
        4,
        isFirst ? 8 : 14,
        4,
        HubSpacing.sectionHeaderGap,
      ),
      trailing: count != null
          ? Text(
              '$count',
              style: TextStyle(
                fontFamily: 'Urbanist',
                fontSize: 12.5,
                fontWeight: FontWeight.w700,
                color: palette.subtitle,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            )
          : null,
    );
  }
}

