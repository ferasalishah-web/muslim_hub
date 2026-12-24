import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:muslim_hub/core/components/hub_toast.dart';
import 'package:muslim_hub/core/design_system/hub_design_system.dart';
import 'package:muslim_hub/core/extensions/number_localization.dart';
import 'package:muslim_hub/features/quran/hafizi_quran/application/hafizi_bookmarks_service.dart';
import 'package:muslim_hub/features/quran/hafizi_quran/application/hifz_routine_service.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';

/// Unified [HubBottomSheet] for bookmarking a Hafizi Mushaf page or pinning it
/// to the user's Sabaq, Sabqi, or Manzil Hifz routine.
abstract final class HafiziBookmarkSheet {
  static Future<void> show({
    required BuildContext context,
    required WidgetRef ref,
    required int page,
    required int juzNumber,
    required String surahName,
    required String Function(int page) surahNameForPage,
  }) async {
    final isUrdu = Localizations.localeOf(context).languageCode == 'ur';
    final printedPage = (page + 1).toLocalizedNumber(context);
    final bookmarks = ref.read(sixteenLineBookmarksProvider);
    final isGeneralBookmarked = bookmarks.any(
      (b) => b.page == page && b.type == HafizBookmarkType.general,
    );
    final routine = ref.read(hifzRoutineProvider);
    final notifier = ref.read(sixteenLineBookmarksProvider.notifier);
    final routineNotifier = ref.read(hifzRoutineProvider.notifier);

    await HubBottomSheet.show<void>(
      context: context,
      title: isUrdu
          ? 'صفحہ $printedPage · $surahName'
          : 'Page $printedPage · $surahName',
      subtitle: isUrdu
          ? 'نشانی محفوظ کریں یا حفظ کے مقام پر مقرر کریں'
          : 'Save a bookmark or pin to Sabaq, Sabqi & Manzil',
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            HubSheetGroupCard(
              children: [
                if (routine.sabaqPage == page)
                  HubSheetActionTile(
                    icon: PhosphorIcons.checkCircle,
                    title: isUrdu
                        ? 'آج کا سبق مکمل نشان زد کریں'
                        : 'Mark Today\'s Sabaq Complete',
                    subtitle: isUrdu
                        ? 'مکمل کر کے اگلے صفحے پر منتقل کریں'
                        : 'Log today\'s lesson & advance page',
                    showChevron: false,
                    onTap: () async {
                      Navigator.of(context).pop();
                      await routineNotifier.completeSabaqToday(
                        surahNameForPage: surahNameForPage,
                      );
                      if (!context.mounted) return;
                      showHubToast(
                        context,
                        isUrdu
                            ? 'ماشاءاللہ! آج کا سبق مکمل ہو گیا'
                            : 'MashaAllah! Sabaq logged & advanced',
                      );
                    },
                  ),
                HubSheetActionTile(
                  icon: isGeneralBookmarked
                      ? PhosphorIcons.bookmarkSimpleFill
                      : PhosphorIcons.bookmarkSimple,
                  title: isGeneralBookmarked
                      ? (isUrdu ? 'عام نشانی ہٹائیں' : 'Remove Page Bookmark')
                      : (isUrdu
                            ? 'صفحہ بطور نشانی محفوظ کریں'
                            : 'Save Page Bookmark'),
                  subtitle: isGeneralBookmarked
                      ? (isUrdu ? 'یہ صفحہ محفوظ ہے' : 'Currently bookmarked')
                      : (isUrdu
                            ? 'بعد میں فوری واپسی کے لیے'
                            : 'Return to this page anytime'),
                  trailingValue: isGeneralBookmarked
                      ? (isUrdu ? 'محفوظ' : 'Saved')
                      : null,
                  showChevron: false,
                  onTap: () async {
                    Navigator.of(context).pop();
                    if (isGeneralBookmarked) {
                      await notifier.removeBookmark(page);
                      if (!context.mounted) return;
                      showHubToast(
                        context,
                        isUrdu ? 'نشانی ہٹا دی گئی' : 'Bookmark removed',
                        type: HubToastType.info,
                      );
                    } else {
                      await notifier.saveBookmark(
                        page: page,
                        surahName: surahName,
                        juzNumber: juzNumber,
                        type: HafizBookmarkType.general,
                      );
                      if (!context.mounted) return;
                      showHubToast(
                        context,
                        isUrdu
                            ? 'صفحہ $printedPage محفوظ ہو گیا'
                            : 'Page $printedPage bookmarked',
                      );
                    }
                  },
                ),
              ],
            ),
            const SizedBox(height: 12),
            HubSheetGroupCard(
              children: [
                HubSheetActionTile(
                  icon: PhosphorIcons.bookOpenText,
                  title: isUrdu
                      ? 'اس صفحے کو سبق مقرر کریں'
                      : 'Set as Sabaq (New Lesson)',
                  trailingValue: routine.sabaqPage == page
                      ? (isUrdu ? 'فعال' : 'Active')
                      : null,
                  showChevron: false,
                  onTap: () async {
                    Navigator.of(context).pop();
                    await routineNotifier.setSabaqPage(
                      page,
                      surahName: surahName,
                      juzNumber: juzNumber,
                    );
                    if (!context.mounted) return;
                    showHubToast(
                      context,
                      isUrdu
                          ? 'سبق صفحہ $printedPage پر مقرر ہو گیا'
                          : 'Sabaq set to Page $printedPage',
                    );
                  },
                ),
                HubSheetActionTile(
                  icon: PhosphorIcons.clockCounterClockwise,
                  title: isUrdu
                      ? 'اس صفحے کو سبقی مقرر کریں'
                      : 'Set as Sabqi (Recent Review)',
                  trailingValue: routine.sabqiCustomPage == page
                      ? (isUrdu ? 'فعال' : 'Active')
                      : null,
                  showChevron: false,
                  onTap: () async {
                    Navigator.of(context).pop();
                    await routineNotifier.setSabqiCustomPage(
                      page,
                      surahName: surahName,
                      juzNumber: juzNumber,
                    );
                    if (!context.mounted) return;
                    showHubToast(
                      context,
                      isUrdu
                          ? 'سبقی صفحہ $printedPage پر مقرر ہو گئی'
                          : 'Sabqi set to Page $printedPage',
                    );
                  },
                ),
                HubSheetActionTile(
                  icon: PhosphorIcons.medal,
                  title: isUrdu
                      ? 'اس صفحے کو منزل مقرر کریں'
                      : 'Set as Manzil (Major Revision)',
                  trailingValue: routine.manzilCustomPage == page
                      ? (isUrdu ? 'فعال' : 'Active')
                      : null,
                  showChevron: false,
                  onTap: () async {
                    Navigator.of(context).pop();
                    await routineNotifier.setManzilCustomPage(
                      page,
                      surahName: surahName,
                      juzNumber: juzNumber,
                    );
                    if (!context.mounted) return;
                    showHubToast(
                      context,
                      isUrdu
                          ? 'منزل صفحہ $printedPage پر مقرر ہو گئی'
                          : 'Manzil set to Page $printedPage',
                    );
                  },
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
