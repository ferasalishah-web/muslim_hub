import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:muslim_hub/core/components/hub_bottom_sheet.dart';
import 'package:muslim_hub/core/components/hub_toast.dart';
import 'package:muslim_hub/core/extensions/number_localization.dart';
import 'package:muslim_hub/core/navigation/app_routes.dart';
import 'package:muslim_hub/core/theme/app_colors.dart';
import 'package:muslim_hub/core/typography/app_typography.dart';
import 'package:muslim_hub/core/typography/localized_font.dart';
import 'package:muslim_hub/data/models/quran_models.dart';
import 'package:muslim_hub/data/providers/surah_info_provider.dart';
import 'package:muslim_hub/features/quran/application/surah_names_provider.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';

void showAyahActionSheet({
  required BuildContext context,
  required Ayah ayah,
  required SurahInfo info,
  required String? translationText,
  required bool isBookmarked,
  required VoidCallback onToggleBookmark,
  required VoidCallback onPlay,
}) {
  final isDark = Theme.of(context).brightness == Brightness.dark;
  final isUrdu = isUrduLocale(context);
  final surahLabel = isUrdu
      ? 'سورۃ ${SurahNamesProvider.getUrduName(info.number)}'
      : 'Surah ${info.englishName}';
  final refStr =
      '${ayah.surahNumber.toLocalizedNumber(context)}:${ayah.numberInSurah.toLocalizedNumber(context)}';

  HubBottomSheet.show(
    context: context,
    title: '$surahLabel • $refStr',
    child: Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Warm Parchment Ayah Preview Card
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: isDark
                  ? const Color(0xFF221F1A)
                  : const Color(0xFFF5EFE4),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                color: HubColors.goldAccent.withValues(
                  alpha: isDark ? 0.24 : 0.20,
                ),
                width: 1,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  ayah.text,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  textDirection: TextDirection.rtl,
                  textAlign: TextAlign.right,
                  style: TextStyle(
                    fontFamily: arabicFontFamily,
                    fontFamilyFallback: HubTypography.arabicFontFallback,
                    fontSize: 20,
                    height: 1.65,
                    color: HubColors.textPrimary(isDark),
                  ),
                ),
                if (translationText != null && translationText.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Text(
                    translationText,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    textAlign: isUrdu ? TextAlign.right : TextAlign.left,
                    style: TextStyle(
                      fontFamily: localizedFontFamily(context),
                      fontSize: 12.5,
                      color: HubColors.textSecondary(isDark),
                      height: isUrdu ? 1.55 : 1.38,
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 14),

          // Unified Grouped Warm Paper Actions Card
          HubSheetGroupCard(
            children: [
              HubSheetActionTile(
                icon: PhosphorIcons.playCircle,
                title: isUrdu ? 'اس آیت سے تلاوت سنیں' : 'Recite from this Ayah',
                subtitle: isUrdu
                    ? 'اس آیت کریمہ سے آگے تلاوت شروع کریں'
                    : 'Listen to recitation from this verse onward',
                onTap: () {
                  Navigator.of(context).pop();
                  onPlay();
                },
              ),
              HubSheetActionTile(
                icon: isBookmarked
                    ? PhosphorIcons.bookmarkSimpleFill
                    : PhosphorIcons.bookmarkSimple,
                title: isBookmarked
                    ? (isUrdu ? 'بک مارک ہٹائیں' : 'Remove Bookmark')
                    : (isUrdu ? 'بک مارک محفوظ کریں' : 'Save to Bookmarks'),
                subtitle: isBookmarked
                    ? (isUrdu
                          ? 'آپ کے بک مارکس میں محفوظ ہے'
                          : 'Currently saved in your bookmarks')
                    : (isUrdu
                          ? 'بعد میں جلد پڑھنے کے لیے محفوظ کریں'
                          : 'Keep your place for quick reading later'),
                onTap: () {
                  Navigator.of(context).pop();
                  onToggleBookmark();
                },
              ),
              HubSheetActionTile(
                icon: PhosphorIcons.paintBrushBroad,
                title: isUrdu
                    ? 'خوبصورت قرآنی پوسٹر بنائیں'
                    : 'Create Ayah Quote Card',
                subtitle: isUrdu
                    ? 'شیئر کرنے کے لیے دلکش اسلامی کارڈ ڈیزائن کریں'
                    : 'Design a shareable Islamic quote card',
                onTap: () {
                  Navigator.of(context).pop();
                  Navigator.of(context).pushNamed(
                    AppRoutes.ayahPictureMaker,
                    arguments: SacredShareStudioArgs.ayah(
                      surahNumber: ayah.surahNumber,
                      ayahNumber: ayah.numberInSurah,
                    ),
                  );
                },
              ),
              HubSheetActionTile(
                icon: PhosphorIcons.copy,
                title: isUrdu
                    ? 'آیت اور ترجمہ کاپی کریں'
                    : 'Copy Verse & Translation',
                subtitle: isUrdu
                    ? 'پیغامات اور نوٹس کے لیے کلپ بورڈ پر کاپی کریں'
                    : 'Copy to clipboard for messaging and notes',
                onTap: () {
                  Navigator.of(context).pop();
                  final copyStr =
                      '${ayah.text}\n\n${translationText ?? ""}\n[$surahLabel $refStr]';
                  Clipboard.setData(ClipboardData(text: copyStr));
                  showHubToast(
                    context,
                    isUrdu ? 'آیت کاپی ہو گئی' : 'Ayah copied to clipboard',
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
