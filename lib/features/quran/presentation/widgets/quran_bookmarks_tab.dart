import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:muslim_hub/core/components/artwork/hub_art_primitives.dart';
import 'package:muslim_hub/core/di/di_container.dart';
import 'package:muslim_hub/core/navigation/app_routes.dart';
import 'package:muslim_hub/core/theme/app_colors.dart';
import 'package:muslim_hub/data/models/quran_models.dart';
import 'package:muslim_hub/data/services/bookmark_service.dart';
import 'package:muslim_hub/l10n/app_localization_ext.dart';
import 'package:muslim_hub/features/settings/presentation/widgets/settings_palette.dart';
import 'package:muslim_hub/features/quran/presentation/screens/quran_reader_screen.dart';
import 'package:muslim_hub/features/quran/application/quran_view_settings.dart';
import 'package:muslim_hub/core/extensions/number_localization.dart';
import 'package:muslim_hub/features/quran/hafizi_quran/domain/hafizi_quran_labels.dart';
import 'package:muslim_hub/features/quran/hafizi_quran/application/hafizi_bookmarks_service.dart';
import 'package:muslim_hub/features/quran/application/surah_names_provider.dart';

const _bismillah = 'بِسْمِ ٱللَّهِ ٱلرَّحْمَٰنِ ٱلرَّحِيمِ';

/// The Bookmarks tab of the Quran screen: bookmarked ayahs in mushaf order,
/// each opening the reader at that ayah.
class QuranBookmarksTab extends ConsumerWidget {
  const QuranBookmarksTab({
    super.key,
    required this.quranData,
    required this.palette,
    required this.padding,
  });

  final QuranData quranData;
  final SettingsPalette palette;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.watch(bookmarksStateProvider);
    final pageBookmarks = ref.watch(sixteenLineBookmarksProvider);
    final bookmarkService = ref.watch(bookmarkServiceProvider);
    final ayahBookmarks = _resolve(bookmarkService.getBookmarks());

    if (ayahBookmarks.isEmpty && pageBookmarks.isEmpty) {
      return BookmarkEmptyArch(palette: palette);
    }

    final isUrdu = Localizations.localeOf(context).languageCode == 'ur';
    final items = <Widget>[];

    if (pageBookmarks.isNotEmpty) {
      if (ayahBookmarks.isNotEmpty) {
        items.add(
          _SectionLabel(
            label: HafiziQuranLabels.bookmarksSectionTitle(context),
            palette: palette,
          ),
        );
      }
      for (final b in pageBookmarks) {
        items.add(
          HafiziBookmarkCard(
            bookmark: b,
            palette: palette,
            onOpen: () => di.appRouter.pushNamed(
              AppRoutes.sixteenLineQuran,
              arguments: b.page,
            ),
            onRemove: () => ref
                .read(sixteenLineBookmarksProvider.notifier)
                .removeBookmark(b.page),
          ),
        );
      }
    }

    if (ayahBookmarks.isNotEmpty) {
      if (pageBookmarks.isNotEmpty) {
        items.add(
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: _SectionLabel(
              label: isUrdu ? 'محفوظ آیات' : 'Bookmarked Ayahs',
              palette: palette,
            ),
          ),
        );
      }
      for (final (surah, ayah) in ayahBookmarks) {
        items.add(
          _BookmarkCard(
            surah: surah,
            ayah: ayah,
            palette: palette,
            onOpen: () => di.appRouter.pushNamed(
              AppRoutes.quranDetails,
              arguments: QuranDetailsArgs(
                SurahQuranDetailArgs(surah, quranData.ayahs),
                initialAyahNumber: ayah.numberInSurah,
              ),
            ),
            onRemove: () => bookmarkService.removeBookmark(
              surah.surahNumber,
              ayah.numberInSurah,
            ),
          ),
        );
      }
    }

    return ListView.separated(
      key: const Key('quran-bookmarks-list'),
      physics: const BouncingScrollPhysics(),
      padding: padding,
      itemCount: items.length,
      separatorBuilder: (context, index) => const SizedBox(height: 8),
      itemBuilder: (context, index) => items[index],
    );
  }

  /// Turns stored "surah:ayah" keys into ayahs, sorted by surah then ayah and
  /// skipping any that no longer resolve.
  List<(Surah, Ayah)> _resolve(List<String> keys) {
    final surahs = {for (final s in quranData.surah) s.surahNumber: s};
    final resolved = <(Surah, Ayah)>[];
    for (final key in keys) {
      final parts = key.split(':');
      if (parts.length != 2) continue;
      final surah = surahs[int.tryParse(parts[0])];
      final ayahNumber = int.tryParse(parts[1]);
      if (surah == null || ayahNumber == null) continue;
      final ayah = surah.ayahs
          .where((a) => a.numberInSurah == ayahNumber)
          .firstOrNull;
      if (ayah != null) resolved.add((surah, ayah));
    }
    resolved.sort(
      (a, b) => a.$1.surahNumber != b.$1.surahNumber
          ? a.$1.surahNumber.compareTo(b.$1.surahNumber)
          : a.$2.numberInSurah.compareTo(b.$2.numberInSurah),
    );
    return resolved;
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel({required this.label, required this.palette});

  final String label;
  final SettingsPalette palette;

  @override
  Widget build(BuildContext context) {
    final isUrdu = Localizations.localeOf(context).languageCode == 'ur';
    return Padding(
      padding: const EdgeInsets.only(bottom: 2, left: 2, right: 2),
      child: Text(
        label,
        style: TextStyle(
          fontFamily: isUrdu ? 'Noto Nastaliq Urdu' : 'Urbanist',
          fontSize: 12.5,
          fontWeight: FontWeight.w700,
          color: palette.subtitle,
          letterSpacing: isUrdu ? 0 : 0.3,
        ),
      ),
    );
  }
}

/// Reusable card for a saved 16-Line Mushaf page bookmark.
class HafiziBookmarkCard extends StatelessWidget {
  const HafiziBookmarkCard({
    super.key,
    required this.bookmark,
    required this.palette,
    required this.onOpen,
    required this.onRemove,
  });

  final HafizBookmark bookmark;
  final SettingsPalette palette;
  final VoidCallback onOpen;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final isUrdu = Localizations.localeOf(context).languageCode == 'ur';
    final fontFamily = isUrdu ? 'Noto Nastaliq Urdu' : 'Urbanist';
    final printedPage = (bookmark.page + 1).toLocalizedNumber(context);
    final juz = bookmark.juzNumber.toLocalizedNumber(context);
    final categoryLabel = bookmark.type == HafizBookmarkType.general
        ? HafiziQuranLabels.title(context)
        : (isUrdu
            ? bookmark.type.getUrduTitle()
            : bookmark.type.getEnglishTitle());

    return Material(
      key: ValueKey('sixteen-line-bookmark-${bookmark.page}'),
      color: palette.card,
      borderRadius: BorderRadius.circular(12),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onOpen,
        child: Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(12, 8, 4, 10),
          child: Row(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: bookmark.type.color.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Center(
                  child: Icon(
                    Icons.menu_book_rounded,
                    color: bookmark.type.color,
                    size: 19,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      bookmark.surahName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontFamily: fontFamily,
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: palette.title,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${context.loc.juz} $juz · ${context.loc.sixteenLinePageNumber(printedPage)} · $categoryLabel',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontFamily: fontFamily,
                        fontSize: 12.5,
                        color: palette.subtitle,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                tooltip: context.loc.removeBookmark,
                onPressed: onRemove,
                icon: Icon(
                  Icons.bookmark_rounded,
                  color: palette.accent,
                  size: 22,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _BookmarkCard extends ConsumerWidget {
  const _BookmarkCard({
    required this.surah,
    required this.ayah,
    required this.palette,
    required this.onOpen,
    required this.onRemove,
  });

  final Surah surah;
  final Ayah ayah;
  final SettingsPalette palette;
  final VoidCallback onOpen;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(quranViewSettingsNotifierProvider);
    final isUrdu = Localizations.localeOf(context).languageCode == 'ur';
    final fontFamily = isUrdu ? 'Noto Nastaliq Urdu' : 'Urbanist';
    final surahName = isUrdu
        ? SurahNamesProvider.getUrduName(surah.surahNumber)
        : surah.englishName;
    var text = ayah.text;
    if (surah.surahNumber != 1 && ayah.numberInSurah == 1) {
      text = text.replaceAll(_bismillah, '').trim();
    }

    return Material(
      key: ValueKey('bookmark-${surah.surahNumber}:${ayah.numberInSurah}'),
      color: palette.card,
      borderRadius: BorderRadius.circular(12),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onOpen,
        child: Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(12, 6, 4, 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text.rich(
                      TextSpan(
                        children: [
                          TextSpan(
                            text: surahName,
                            style: TextStyle(
                              color: palette.title,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          TextSpan(
                            text:
                                '  ·  ${context.loc.ayahNumber(ayah.numberInSurah.toLocalizedNumber(context))}',
                            style: TextStyle(color: palette.subtitle),
                          ),
                        ],
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontFamily: fontFamily, fontSize: 15),
                    ),
                  ),
                  IconButton(
                    tooltip: context.loc.removeBookmark,
                    onPressed: onRemove,
                    icon: Icon(
                      Icons.bookmark_rounded,
                      color: palette.accent,
                      size: 22,
                    ),
                  ),
                ],
              ),
              Padding(
                padding: const EdgeInsetsDirectional.only(end: 8),
                child: Text(
                  text,
                  textDirection: TextDirection.rtl,
                  textAlign: TextAlign.right,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: getArabicTextStyle(
                    settings,
                    palette.title,
                    customFontSize: 22,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Reusable empty-bookmarks state framed in the app's Islamic Mihrab Arch.
class BookmarkEmptyArch extends StatelessWidget {
  const BookmarkEmptyArch({
    super.key,
    required this.palette,
    this.subtitle,
  });

  final SettingsPalette palette;
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    final isUrdu = Localizations.localeOf(context).languageCode == 'ur';
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final fontFamily = isUrdu ? 'Noto Nastaliq Urdu' : 'Urbanist';
    return Center(
      key: const Key('quran-bookmarks-empty'),
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              width: 108,
              height: 128,
              child: CustomPaint(
                painter: _BookmarkMihrabArchPainter(
                  primary: palette.accent,
                  isDark: isDark,
                ),
                child: Center(
                  child: Padding(
                    padding: const EdgeInsets.only(top: 14),
                    child: Icon(
                      Icons.bookmark_rounded,
                      size: 36,
                      color: palette.accent,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 18),
            Text(
              context.loc.noBookmarksYet,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: palette.title,
                fontFamily: fontFamily,
                fontSize: 17,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              subtitle ?? context.loc.bookmarkAyahsPrompt,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: palette.subtitle,
                fontFamily: fontFamily,
                fontSize: 14,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BookmarkMihrabArchPainter extends CustomPainter {
  const _BookmarkMihrabArchPainter({
    required this.primary,
    required this.isDark,
  });

  final Color primary;
  final bool isDark;

  @override
  void paint(Canvas canvas, Size size) {
    HubArtPrimitives.drawMihrabNiche(
      canvas,
      Offset.zero & size,
      gold: HubColors.goldAccent,
      primary: primary,
      isDark: isDark,
      cornerRadius: 16,
    );
  }

  @override
  bool shouldRepaint(_BookmarkMihrabArchPainter oldDelegate) =>
      oldDelegate.primary != primary || oldDelegate.isDark != isDark;
}
