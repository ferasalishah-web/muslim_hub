import 'package:flutter/material.dart';
import 'package:muslim_hub/core/typography/localized_font.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:muslim_hub/core/components/center_loading_view.dart';
import 'package:muslim_hub/core/components/hub_app_bar.dart';
import 'package:muslim_hub/core/components/hub_bottom_sheet.dart';
import 'package:muslim_hub/core/components/hub_segmented_tab_bar.dart';
import 'package:muslim_hub/core/components/motion/hub_staggered_entrance.dart';
import 'package:muslim_hub/core/extensions/number_localization.dart';
import 'package:muslim_hub/core/navigation/app_routes.dart';
import 'package:muslim_hub/core/theme/hub_physics.dart';
import 'package:muslim_hub/core/theme/hub_spacing.dart';
import 'package:muslim_hub/data/providers/surah_info_provider.dart';
import 'package:muslim_hub/features/quran/application/juz_names_provider.dart';
import 'package:muslim_hub/features/quran/presentation/widgets/quran_bookmarks_tab.dart';
import 'package:muslim_hub/features/quran/presentation/widgets/quran_daily_surahs_strip.dart';
import 'package:muslim_hub/features/quran/presentation/widgets/quran_resume_banner_card.dart';
import 'package:muslim_hub/features/quran/hafizi_quran/domain/hafizi_quran_labels.dart';
import 'package:muslim_hub/features/quran/hafizi_quran/application/hafizi_bookmarks_service.dart';
import 'package:muslim_hub/features/quran/hafizi_quran/data/hafizi_quran_data.dart';
import 'package:muslim_hub/features/quran/hafizi_quran/presentation/widgets/hifz_routine_strip.dart';
import 'package:muslim_hub/features/quran/application/surah_names_provider.dart';
import 'package:muslim_hub/features/quran/presentation/widgets/hub_surah_list_card.dart';
import 'package:muslim_hub/features/settings/presentation/widgets/settings_palette.dart';
import 'package:muslim_hub/features/settings/presentation/widgets/settings_picker.dart';
import 'package:muslim_hub/l10n/app_localization_ext.dart';

/// Picks a place to open: a surah, a juz or one of its quarters, or a page
/// typed into the search. Pops with the chosen [HafiziPagePosition] (or pushes
/// to the reader when [standalone] is true).
class HafiziQuranIndexScreen extends ConsumerStatefulWidget {
  const HafiziQuranIndexScreen({
    super.key,
    required this.currentPage,
    this.standalone = false,
  });

  final int currentPage;
  final bool standalone;

  @override
  ConsumerState<HafiziQuranIndexScreen> createState() =>
      _HafiziQuranIndexScreenState();
}

class _HafiziQuranIndexScreenState
    extends ConsumerState<HafiziQuranIndexScreen> {
  final _search = TextEditingController();
  final _searchFocus = FocusNode();
  bool _isSearching = false;

  @override
  void dispose() {
    _search.dispose();
    _searchFocus.dispose();
    super.dispose();
  }

  void _openSearch() {
    setState(() => _isSearching = true);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _searchFocus.requestFocus();
    });
  }

  void _closeSearch() {
    _search.clear();
    _searchFocus.unfocus();
    setState(() => _isSearching = false);
  }

  void _onSelect(HafiziPagePosition position) {
    if (widget.standalone) {
      Navigator.of(context).pushNamed(
        AppRoutes.sixteenLineQuran,
        arguments: position,
      );
    } else {
      Navigator.of(context).pop(position);
    }
  }

  @override
  Widget build(BuildContext context) {
    final palette = SettingsPalette.of(context);
    final quranAsync = ref.watch(sixteenLineQuranProvider);
    final isUrdu = Localizations.localeOf(context).languageCode == 'ur';

    final title = widget.standalone
        ? HafiziQuranLabels.title(context)
        : context.loc.sixteenLineGoTo;

    return DefaultTabController(
      length: 3,
      child: Builder(
        builder: (tabCtx) {
          final tabController = DefaultTabController.of(tabCtx);
          return ListenableBuilder(
            listenable: Listenable.merge([_search, tabController]),
            builder: (context, child) {
              final hasSearch = _isSearching || _search.text.isNotEmpty;
              final onSubTab = tabController.index != 0;
              return PopScope(
                canPop: !hasSearch && !onSubTab,
                onPopInvokedWithResult: (didPop, _) {
                  if (didPop) return;
                  if (hasSearch) {
                    _closeSearch();
                  } else if (onSubTab) {
                    tabController.animateTo(0);
                  }
                },
                child: child!,
              );
            },
            child: Scaffold(
        backgroundColor: palette.background,
        appBar: HubAppBar(
          title: title,
          subtitle: (!_isSearching && widget.standalone)
              ? HafiziQuranLabels.subtitle(context)
              : null,
          titleWidget: _isSearching
              ? TextField(
                  key: const ValueKey('sixteen-line-search'),
                  controller: _search,
                  focusNode: _searchFocus,
                  autofocus: true,
                  textInputAction: TextInputAction.search,
                  onSubmitted: (raw) {
                    final data = quranAsync.asData?.value;
                    if (data == null) return;
                    final page = _Query(raw, data.pageCount).page;
                    if (page != null) {
                      _onSelect(HafiziPagePosition(page));
                    }
                  },
                  style: TextStyle(
                    fontFamily: isUrdu ? urduFontFamily : 'Urbanist',
                    fontSize: 15,
                    color: palette.title,
                  ),
                  decoration: InputDecoration(
                    hintText: context.loc.sixteenLineSearchHint,
                    hintStyle: TextStyle(
                      fontFamily: isUrdu ? urduFontFamily : 'Urbanist',
                      fontSize: 14,
                      color: palette.subtitle,
                    ),
                    border: InputBorder.none,
                    isDense: true,
                  ),
                )
              : null,
          palette: palette,
          actions: [
            IconButton(
              key: const ValueKey('sixteen-line-search-toggle'),
              icon: Icon(
                _isSearching ? Icons.close_rounded : Icons.search_rounded,
                size: 22,
              ),
              tooltip: _isSearching
                  ? (isUrdu ? 'تلاش بند کریں' : 'Close Search')
                  : (isUrdu ? 'تلاش کریں' : 'Search'),
              color: palette.title,
              onPressed: _isSearching ? _closeSearch : _openSearch,
            ),
            const SizedBox(width: 4),
          ],
          bottom: PreferredSize(
            preferredSize: const Size.fromHeight(52),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
              child: Builder(
                builder: (tabContext) {
                  final controller = DefaultTabController.of(tabContext);
                  return ListenableBuilder(
                    listenable: controller,
                    builder: (_, _) => HubSegmentedTabBar(
                      items: [
                        context.loc.surah,
                        context.loc.juz,
                        context.loc.bookmarks,
                      ],
                      selectedIndex: controller.index,
                      onTabSelected: controller.animateTo,
                    ),
                  );
                },
              ),
            ),
          ),
        ),
        body: switch (quranAsync) {
          AsyncData(:final value) => NestedScrollView(
              physics: kHubScrollPhysics,
              headerSliverBuilder: (context, innerBoxIsScrolled) => [
                if (widget.standalone && !_isSearching)
                  SliverToBoxAdapter(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const SizedBox(height: 8),
                        _ResumeHeader(
                          currentPage: widget.currentPage,
                          quran: value,
                          palette: palette,
                          onTap: () =>
                              _onSelect(HafiziPagePosition(widget.currentPage)),
                        ),
                        const SizedBox(height: 12),
                        QuranDailySurahsStrip(
                          onSelectSurah: (surahNumber) =>
                              _onSelect(value.surahStart(surahNumber)),
                        ),
                        const SizedBox(height: 4),
                        HifzRoutineStrip(
                          quran: value,
                          currentPage: widget.currentPage,
                          palette: palette,
                          onOpenPage: (p) => _onSelect(HafiziPagePosition(p)),
                        ),
                        const SizedBox(height: 6),
                      ],
                    ),
                  ),
              ],
              body: ValueListenableBuilder(
                valueListenable: _search,
                builder: (context, search, _) {
                  final query = _Query(search.text, value.pageCount);
                  return TabBarView(
                    children: [
                      _SurahList(
                        quran: value,
                        query: query,
                        currentPage: widget.currentPage,
                        palette: palette,
                        onSelect: _onSelect,
                      ),
                      _JuzList(
                        quran: value,
                        query: query,
                        currentPage: widget.currentPage,
                        palette: palette,
                        onSelect: _onSelect,
                      ),
                      _BookmarksList(
                        query: query,
                        palette: palette,
                        onSelect: _onSelect,
                      ),
                    ],
                  );
                },
              ),
            ),
          _ => CenterLoadingView(color: palette.accent),
        },
      ),
          );
        },
      ),
    );
  }
}

class _BookmarksList extends ConsumerWidget {
  const _BookmarksList({
    required this.query,
    required this.palette,
    required this.onSelect,
  });

  final _Query query;
  final SettingsPalette palette;
  final ValueChanged<HafiziPagePosition> onSelect;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isUrdu = Localizations.localeOf(context).languageCode == 'ur';
    final all = ref.watch(sixteenLineBookmarksProvider);
    final filtered = query.text.isEmpty
        ? all
        : all.where((b) {
            final printed = '${b.page + 1}';
            return b.surahName.toLowerCase().contains(query.text) ||
                printed.contains(query.text);
          }).toList();

    if (filtered.isEmpty) {
      return BookmarkEmptyArch(
        palette: palette,
        subtitle: isUrdu
            ? 'کسی بھی صفحے پر نشانی لگائیں تاکہ یہاں نظر آئے'
            : 'Bookmark any Mushaf page to see it here',
      );
    }

    return ListView.separated(
      key: const ValueKey('sixteen-line-bookmarks-list'),
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 16),
      itemCount: filtered.length,
      separatorBuilder: (_, _) => const SizedBox(height: 8),
      itemBuilder: (_, index) {
        final bookmark = filtered[index];
        final printedPage = bookmark.page + 1;
        return HubSurahListCard(
          key: ValueKey('sixteen-line-bookmark-${bookmark.page}'),
          surahNumber: printedPage,
          title: bookmark.surahName,
          customSubtitle:
              '${context.loc.juz} ${bookmark.juzNumber.toLocalizedNumber(context)}',
          pageLabel: context.loc.sixteenLinePageNumber(
            printedPage.toLocalizedNumber(context),
          ),
          arabicName: '',
          onTap: () => onSelect(HafiziPagePosition(bookmark.page)),
          trailing: IconButton(
            tooltip: isUrdu ? 'نشانی ہٹائیں' : 'Remove Bookmark',
            icon: Icon(
              Icons.bookmark_rounded,
              color: palette.accent,
              size: 22,
            ),
            onPressed: () => ref
                .read(sixteenLineBookmarksProvider.notifier)
                .removeBookmark(bookmark.page),
          ),
        );
      },
    );
  }
}

class _ResumeHeader extends ConsumerWidget {
  const _ResumeHeader({
    required this.currentPage,
    required this.quran,
    required this.palette,
    required this.onTap,
  });

  final int currentPage;
  final HafiziQuranData quran;
  final SettingsPalette palette;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isUrdu = Localizations.localeOf(context).languageCode == 'ur';
    final surahs = ref.watch(surahInfoProvider);
    final surahNum = quran.surahForPage(currentPage);
    final surahName = isUrdu
        ? SurahNamesProvider.getUrduName(surahNum)
        : (surahs.isNotEmpty && surahNum <= surahs.length
            ? surahs[surahNum - 1].englishName
            : 'Surah $surahNum');
    final rawArabic = (surahs.isNotEmpty && surahNum <= surahs.length)
        ? surahs[surahNum - 1].name
        : '';
    final juzNum = quran.juzForPage(currentPage);
    final pageStr = currentPage.toLocalizedNumber(context);
    final juzDisplay = juzNum.toLocalizedNumber(context);
    final progress = (currentPage / quran.pageCount).clamp(0.01, 1.0);
    final percentDisplay = (progress * 100).round().toLocalizedNumber(context);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: QuranResumeBannerCard(
        eyebrow: isUrdu
            ? 'پڑھنا جاری رکھیں · صفحہ $pageStr'
            : 'Resume Reading · Page $pageStr',
        title: surahName,
        subtitle: isUrdu
            ? 'پارہ $juzDisplay از ۳۰ · $percentDisplay%'
            : 'Juz $juzDisplay of 30 · $percentDisplay%',
        arabicTitle: rawArabic,
        progress: progress,
        onTap: onTap,
      ),
    );
  }
}

/// What was typed, ready to match against names and numbers.
class _Query {
  factory _Query(String text, int pageCount) {
    final key = _searchKey(text);
    final number = int.tryParse(key);
    final isPage = number != null && number >= 1 && number <= pageCount;
    return _Query._(text.trim(), key, number, isPage ? number : null);
  }

  const _Query._(this.text, this.key, this.number, this.page);

  final String text;
  final String key;

  /// Set when only a number was typed.
  final int? number;

  /// [number], when there is such a page.
  final int? page;

  bool get isEmpty => key.isEmpty;

  bool matches(int itemNumber, Iterable<String> names) {
    if (isEmpty) return true;
    if (number != null) return itemNumber == number;
    return names.any((name) => _searchKey(name).contains(key));
  }
}

const _easternDigits = '٠١٢٣٤٥٦٧٨٩';
const _urduDigits = '۰۱۲۳۴۵۶۷۸۹';

/// Reduces [text] to what spellings of a name share, so "Yaseen" finds
/// "Ya-Sin", "baqarah" finds "Al-Baqara" and "يس" finds "یس".
String _searchKey(String text) {
  final buffer = StringBuffer();
  for (final char in text.toLowerCase().split('')) {
    final eastern = _easternDigits.indexOf(char);
    final urdu = _urduDigits.indexOf(char);
    buffer.write(
      eastern >= 0
          ? eastern
          : urdu >= 0
              ? urdu
              : char,
    );
  }
  var key = buffer
      .toString()
      // Vowel marks and Quranic signs.
      .replaceAll(RegExp('[ً-ٰٟۖ-ۭ]'), '')
      // Arabic letter forms to their Urdu ones.
      .replaceAll(RegExp('[يى]'), 'ی')
      .replaceAll('ك', 'ک')
      .replaceAll(RegExp('[ةه]'), 'ہ')
      .replaceAll(RegExp('[أإآٱ]'), 'ا')
      // Spaces, hyphens and apostrophes.
      .replaceAll(RegExp(r'[^a-z0-9؀-ۿ]'), '')
      // Long vowels, written either way.
      .replaceAll('ee', 'i')
      .replaceAll('oo', 'u')
      .replaceAllMapped(RegExp(r'([a-z])\1+'), (match) => match[1]!);
  if (key.length > 2 && key.endsWith('h') && int.tryParse(key) == null) {
    key = key.substring(0, key.length - 1);
  }
  return key;
}

/// A list of results, led by the typed page when there is one.
class _Results extends StatelessWidget {
  const _Results({
    required this.query,
    required this.palette,
    required this.items,
    required this.onSelectPage,
  });

  final _Query query;
  final SettingsPalette palette;
  final List<Widget> items;
  final ValueChanged<int> onSelectPage;

  @override
  Widget build(BuildContext context) {
    final page = query.page;
    final tiles = [
      if (page != null)
        SettingsPickerTile(
          key: const ValueKey('sixteen-line-page-go'),
          title: context.loc.sixteenLineGoToPageNumber(
            page.toLocalizedNumber(context),
          ),
          selected: false,
          palette: palette,
          onTap: () => onSelectPage(page),
        ),
      ...items,
    ];
    if (tiles.isEmpty) {
      final isUrdu = Localizations.localeOf(context).languageCode == 'ur';
      return Padding(
        padding: const EdgeInsets.all(24),
        child: Text(
          context.loc.sixteenLineNoMatch(query.text),
          textAlign: TextAlign.center,
          style: TextStyle(
            color: palette.subtitle,
            fontFamily: isUrdu ? urduFontFamily : 'Urbanist',
            fontSize: 15,
          ),
        ),
      );
    }
    return ListView.separated(
      padding: const EdgeInsets.all(12),
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      itemCount: tiles.length,
      separatorBuilder: (context, index) => const SizedBox(height: 8),
      itemBuilder: (context, index) => index < 8
          ? HubStaggeredEntrance(index: index, child: tiles[index])
          : tiles[index],
    );
  }
}

class _SurahList extends ConsumerWidget {
  const _SurahList({
    required this.quran,
    required this.query,
    required this.currentPage,
    required this.palette,
    required this.onSelect,
  });

  final HafiziQuranData quran;
  final _Query query;
  final int currentPage;
  final SettingsPalette palette;
  final ValueChanged<HafiziPagePosition> onSelect;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final surahs = ref.watch(surahInfoProvider);
    final isUrdu = Localizations.localeOf(context).languageCode == 'ur';
    final current = quran.surahForPage(currentPage);
    return _Results(
      query: query,
      palette: palette,
      onSelectPage: (p) => onSelect(HafiziPagePosition(p)),
      items: [
        for (final surah in surahs)
          if (query.matches(surah.number, [
            surah.englishName,
            surah.englishNameTranslation,
            surah.name,
            SurahNamesProvider.getUrduName(surah.number),
          ]))
            HubSurahListCard(
              key: ValueKey('sixteen-line-surah-${surah.number}'),
              surahNumber: surah.number,
              title: isUrdu
                  ? SurahNamesProvider.getUrduName(surah.number)
                  : surah.englishName,
              meaning: isUrdu
                  ? SurahNamesProvider.getUrduMeaning(surah.number)
                  : surah.englishNameTranslation,
              revelationType: surah.revelationType,
              verseCount: surah.numberOfAyahs,
              arabicName: surah.name,
              pageLabel: context.loc.sixteenLinePageNumber(
                quran.surahStartPages[surah.number - 1].toLocalizedNumber(
                  context,
                ),
              ),
              isActive: surah.number == current,
              onTap: () => onSelect(quran.surahStart(surah.number)),
            ),
      ],
    );
  }
}

class _JuzList extends StatelessWidget {
  const _JuzList({
    required this.quran,
    required this.query,
    required this.currentPage,
    required this.palette,
    required this.onSelect,
  });

  final HafiziQuranData quran;
  final _Query query;
  final int currentPage;
  final SettingsPalette palette;
  final ValueChanged<HafiziPagePosition> onSelect;

  @override
  Widget build(BuildContext context) {
    final isUrdu = Localizations.localeOf(context).languageCode == 'ur';
    final current = quran.juzForPage(currentPage);
    return _Results(
      query: query,
      palette: palette,
      onSelectPage: (p) => onSelect(HafiziPagePosition(p)),
      items: [
        for (var number = 1; number <= quran.juzStartPages.length; number++)
          if (query.matches(number, [
            JuzNamesProvider.getEnglishName(number),
            JuzNamesProvider.getUrduName(number),
            JuzNamesProvider.getArabicName(number),
          ]))
            HubSurahListCard(
              key: ValueKey('sixteen-line-juz-$number'),
              surahNumber: number,
              title: isUrdu
                  ? JuzNamesProvider.getUrduName(number)
                  : JuzNamesProvider.getEnglishName(number),
              customSubtitle: isUrdu
                  ? JuzNamesProvider.getUrduOrdinalName(number)
                  : '${context.loc.juz} $number',
              pageLabel: context.loc.sixteenLinePageNumber(
                quran.juzStartPages[number - 1].toLocalizedNumber(context),
              ),
              arabicName: JuzNamesProvider.getArabicName(number),
              isActive: number == current,
              onTap: () => _pickQuarter(context, number),
            ),
      ],
    );
  }

  /// Asks which part of [juz] to open, then opens it.
  Future<void> _pickQuarter(BuildContext context, int juz) async {
    final isUrdu = Localizations.localeOf(context).languageCode == 'ur';
    final loc = context.loc;
    final name = isUrdu
        ? JuzNamesProvider.getUrduName(juz)
        : JuzNamesProvider.getEnglishName(juz);
    final position = await HubBottomSheet.show<HafiziPagePosition>(
      context: context,
      title: '${loc.juz} ${juz.toLocalizedNumber(context)} · $name',
      subtitle: isUrdu
          ? 'پارے کا مطلوبہ حصہ منتخب کریں'
          : 'Choose where to begin reading',
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          HubSpacing.lg,
          HubSpacing.md,
          HubSpacing.lg,
          HubSpacing.xl,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final quarter in JuzQuarter.values) ...[
              if (quarter != JuzQuarter.start) const SizedBox(height: 8),
              HubSheetOptionTile(
                key: ValueKey('sixteen-line-juz-$juz-${quarter.name}'),
                title: switch (quarter) {
                  JuzQuarter.start => loc.sixteenLineJuzStart,
                  JuzQuarter.rub => loc.sixteenLineJuzRub,
                  JuzQuarter.nisf => loc.sixteenLineJuzNisf,
                  JuzQuarter.thalatha => loc.sixteenLineJuzSalasa,
                },
                subtitle: loc.sixteenLinePageNumber(
                  quran
                      .juzQuarter(juz, quarter)
                      .page
                      .toLocalizedNumber(context),
                ),
                selected: false,
                onTap: () =>
                    Navigator.of(context).pop(quran.juzQuarter(juz, quarter)),
              ),
            ],
          ],
        ),
      ),
    );
    if (position != null) onSelect(position);
  }
}
