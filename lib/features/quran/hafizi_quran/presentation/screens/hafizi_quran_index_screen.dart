import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:muslim_hub/core/components/center_loading_view.dart';
import 'package:muslim_hub/core/components/hub_app_bar.dart';
import 'package:muslim_hub/core/components/hub_segmented_tab_bar.dart';
import 'package:muslim_hub/core/components/hub_touch_feedback.dart';
import 'package:muslim_hub/core/components/motion/hub_staggered_entrance.dart';
import 'package:muslim_hub/core/extensions/number_localization.dart';
import 'package:muslim_hub/core/navigation/app_routes.dart';
import 'package:muslim_hub/core/theme/hub_spacing.dart';
import 'package:muslim_hub/data/providers/surah_info_provider.dart';
import 'package:muslim_hub/features/quran/application/juz_names_provider.dart';
import 'package:muslim_hub/features/quran/presentation/widgets/quran_bookmarks_tab.dart';
import 'package:muslim_hub/features/quran/hafizi_quran/domain/hafizi_quran_labels.dart';
import 'package:muslim_hub/features/quran/hafizi_quran/application/hafizi_bookmarks_service.dart';
import 'package:muslim_hub/features/quran/hafizi_quran/data/hafizi_quran_data.dart';
import 'package:muslim_hub/features/quran/hafizi_quran/presentation/widgets/hifz_routine_strip.dart';
import 'package:muslim_hub/features/quran/hafizi_quran/presentation/widgets/hafizi_mushaf_download_card.dart';
import 'package:muslim_hub/features/quran/application/surah_names_provider.dart';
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

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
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
    final labelStyle = TextStyle(
      fontFamily: isUrdu ? 'Noto Nastaliq Urdu' : 'Urbanist',
      fontWeight: FontWeight.w600,
      fontSize: 15,
    );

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
              final hasSearch = _search.text.isNotEmpty;
              final onSubTab = tabController.index != 0;
              return PopScope(
                canPop: !hasSearch && !onSubTab,
                onPopInvokedWithResult: (didPop, _) {
                  if (didPop) return;
                  if (hasSearch) {
                    _search.clear();
                    FocusManager.instance.primaryFocus?.unfocus();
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
          subtitle: widget.standalone ? HafiziQuranLabels.subtitle(context) : null,
          palette: palette,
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
          AsyncData(:final value) => Column(
              children: [
                if (widget.standalone) ...[
                  _ResumeHeader(
                    currentPage: widget.currentPage,
                    quran: value,
                    palette: palette,
                    onTap: () => _onSelect(HafiziPagePosition(widget.currentPage)),
                  ),
                  HifzRoutineStrip(
                    quran: value,
                    currentPage: widget.currentPage,
                    palette: palette,
                    onOpenPage: (p) => _onSelect(HafiziPagePosition(p)),
                  ),
                  const Padding(
                    padding: EdgeInsets.fromLTRB(12, 10, 12, 0),
                    child: HafiziMushafDownloadCard(compact: true),
                  ),
                ],
                _SearchField(
                  controller: _search,
                  pageCount: value.pageCount,
                  palette: palette,
                  onSubmittedPage: (page) => _onSelect(HafiziPagePosition(page)),
                ),
                Expanded(
                  child: ValueListenableBuilder(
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
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                  child: SafeArea(
                    top: false,
                    child: Text(
                      context.loc.sixteenLineCredit,
                      key: const ValueKey('sixteen-line-credit'),
                      textAlign: TextAlign.center,
                      style: labelStyle.copyWith(
                        color: palette.subtitle,
                        fontWeight: FontWeight.w400,
                        fontSize: 12,
                      ),
                    ),
                  ),
                ),
              ],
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
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 16),
      itemCount: filtered.length,
      separatorBuilder: (_, _) => const SizedBox(height: 8),
      itemBuilder: (_, index) {
        final bookmark = filtered[index];
        return HafiziBookmarkCard(
          bookmark: bookmark,
          palette: palette,
          onOpen: () => onSelect(HafiziPagePosition(bookmark.page)),
          onRemove: () => ref
              .read(sixteenLineBookmarksProvider.notifier)
              .removeBookmark(bookmark.page),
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
    final juzNum = quran.juzForPage(currentPage);
    final pageStr = currentPage.toLocalizedNumber(context);

    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 0),
      child: HubTouchFeedback(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          decoration: BoxDecoration(
            color: palette.card,
            borderRadius: BorderRadius.circular(12),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          child: Row(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: palette.accent.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(Icons.menu_book_rounded, color: palette.accent, size: 20),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      isUrdu ? 'پڑھنا جاری رکھیں' : 'Resume Reading',
                      style: TextStyle(
                        color: palette.title,
                        fontFamily: isUrdu ? 'Noto Nastaliq Urdu' : 'Urbanist',
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      '$surahName · ${context.loc.juz} $juzNum · ${context.loc.sixteenLinePageNumber(pageStr)}',
                      style: TextStyle(
                        color: palette.subtitle,
                        fontFamily: isUrdu ? 'Noto Nastaliq Urdu' : 'Urbanist',
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(Icons.arrow_forward_ios_rounded, size: 14, color: palette.subtitle),
            ],
          ),
        ),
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

class _SearchField extends StatelessWidget {
  const _SearchField({
    required this.controller,
    required this.pageCount,
    required this.palette,
    required this.onSubmittedPage,
  });

  final TextEditingController controller;
  final int pageCount;
  final SettingsPalette palette;
  final ValueChanged<int> onSubmittedPage;

  @override
  Widget build(BuildContext context) {
    final isUrdu = Localizations.localeOf(context).languageCode == 'ur';
    final font = isUrdu ? 'Noto Nastaliq Urdu' : 'Urbanist';
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 0),
      child: ValueListenableBuilder(
        valueListenable: controller,
        builder: (context, value, _) => TextField(
          key: const ValueKey('sixteen-line-search'),
          controller: controller,
          textInputAction: TextInputAction.go,
          onSubmitted: (text) {
            final page = _Query(text, pageCount).page;
            if (page != null) {
              onSubmittedPage(page);
            }
          },
          style: TextStyle(color: palette.title, fontFamily: font),
          decoration: InputDecoration(
            isDense: true,
            filled: true,
            fillColor: palette.card,
            prefixIcon: Icon(Icons.search_rounded, color: palette.subtitle),
            suffixIcon: value.text.isEmpty
                ? null
                : IconButton(
                    tooltip: MaterialLocalizations.of(
                      context,
                    ).deleteButtonTooltip,
                    onPressed: controller.clear,
                    icon: Icon(Icons.close_rounded, color: palette.subtitle),
                  ),
            hintText: context.loc.sixteenLineSearchHint,
            hintStyle: TextStyle(color: palette.subtitle, fontFamily: font),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide.none,
            ),
          ),
        ),
      ),
    );
  }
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
            fontFamily: isUrdu ? 'Noto Nastaliq Urdu' : 'Urbanist',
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
            SettingsPickerTile(
              key: ValueKey('sixteen-line-surah-${surah.number}'),
              title:
                  '${surah.number.toLocalizedNumber(context)}. '
                  '${isUrdu ? SurahNamesProvider.getUrduName(surah.number) : surah.englishName}',
              subtitle: context.loc.sixteenLinePageNumber(
                quran.surahStartPages[surah.number - 1].toLocalizedNumber(
                  context,
                ),
              ),
              selected: surah.number == current,
              palette: palette,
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
            SettingsPickerTile(
              key: ValueKey('sixteen-line-juz-$number'),
              title:
                  '${number.toLocalizedNumber(context)}. '
                  '${isUrdu ? JuzNamesProvider.getUrduName(number) : JuzNamesProvider.getEnglishName(number)}',
              subtitle: context.loc.sixteenLinePageNumber(
                quran.juzStartPages[number - 1].toLocalizedNumber(context),
              ),
              selected: number == current,
              palette: palette,
              onTap: () => _pickQuarter(context, number),
            ),
      ],
    );
  }

  /// Asks which part of [juz] to open, then opens it.
  Future<void> _pickQuarter(BuildContext context, int juz) async {
    final position = await showDialog<HafiziPagePosition>(
      context: context,
      builder: (context) =>
          _JuzQuarterDialog(quran: quran, juz: juz, palette: palette),
    );
    if (position != null) onSelect(position);
  }
}

/// The juz's start, quarter, half and three quarter marks, each with its
/// page. Pops with the one tapped.
class _JuzQuarterDialog extends StatelessWidget {
  const _JuzQuarterDialog({
    required this.quran,
    required this.juz,
    required this.palette,
  });

  final HafiziQuranData quran;
  final int juz;
  final SettingsPalette palette;

  @override
  Widget build(BuildContext context) {
    final isUrdu = Localizations.localeOf(context).languageCode == 'ur';
    final loc = context.loc;
    final name = isUrdu
        ? JuzNamesProvider.getUrduName(juz)
        : JuzNamesProvider.getEnglishName(juz);
    return Dialog(
      backgroundColor: palette.background,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(HubSpacing.radiusCard)),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 20, 16, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              '${loc.juz} ${juz.toLocalizedNumber(context)} · $name',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: palette.title,
                fontFamily: isUrdu ? 'Noto Nastaliq Urdu' : 'Urbanist',
                fontSize: 17,
                height: 1.3,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 14),
            for (final quarter in JuzQuarter.values) ...[
              if (quarter != JuzQuarter.start) const SizedBox(height: 8),
              SettingsPickerTile(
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
                palette: palette,
                onTap: () =>
                    Navigator.of(context).pop(quran.juzQuarter(juz, quarter)),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
