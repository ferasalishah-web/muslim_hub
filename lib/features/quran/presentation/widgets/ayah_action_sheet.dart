import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:muslim_hub/core/components/hub_bottom_sheet.dart';
import 'package:muslim_hub/core/components/hub_toast.dart';
import 'package:muslim_hub/core/navigation/app_routes.dart';
import 'package:muslim_hub/core/theme/app_colors.dart';
import 'package:muslim_hub/core/typography/localized_font.dart';
import 'package:muslim_hub/data/models/quran_models.dart';
import 'package:muslim_hub/data/providers/surah_info_provider.dart';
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

  HubBottomSheet.show(
    context: context,
    title: 'Surah ${info.englishName} • ${ayah.surahNumber}:${ayah.numberInSurah}',
    child: Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Preview snippet
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: HubColors.surfaceElevated(isDark),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: HubColors.borderSubtle(isDark),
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
                  style: const TextStyle(
                    fontFamily: arabicFontFamily,
                    fontSize: 18,
                    height: 1.5,
                  ),
                ),
                if (translationText != null && translationText.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Text(
                    translationText,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 12,
                      color: HubColors.textMuted(isDark),
                      height: 1.35,
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Action 1: Play Audio
          _ActionTile(
            icon: PhosphorIcons.playCircleFill,
            title: 'Recite from this Ayah',
            subtitle: 'Listen to recitation from this verse onward',
            iconColor: HubColors.sagePrimary,
            onTap: () {
              Navigator.of(context).pop();
              onPlay();
            },
          ),

          // Action 2: Bookmark
          _ActionTile(
            icon: isBookmarked ? PhosphorIcons.bookmarkSimpleFill : PhosphorIcons.bookmarkSimple,
            title: isBookmarked ? 'Remove Bookmark' : 'Save to Bookmarks',
            subtitle: isBookmarked ? 'Currently saved in your bookmarks' : 'Keep your place for quick reading later',
            iconColor: isBookmarked ? HubColors.goldAccent : null,
            onTap: () {
              Navigator.of(context).pop();
              onToggleBookmark();
            },
          ),

          // Action 3: Ayah Studio Picture Maker
          _ActionTile(
            icon: PhosphorIcons.paintBrushBroadFill,
            title: 'Create Ayah Quote Card',
            subtitle: 'Design a beautiful shareable Islamic card',
            iconColor: const Color(0xFF6366F1),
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

          // Action 4: Copy Verse
          _ActionTile(
            icon: PhosphorIcons.copyFill,
            title: 'Copy Verse & Translation',
            subtitle: 'Copy to clipboard for messaging and notes',
            onTap: () {
              Navigator.of(context).pop();
              final copyStr = '${ayah.text}\n\n${translationText ?? ""}\n[Surah ${info.englishName} ${ayah.surahNumber}:${ayah.numberInSurah}]';
              Clipboard.setData(ClipboardData(text: copyStr));
              showHubToast(context, 'Ayah copied to clipboard');
            },
          ),
        ],
      ),
    ),
  );
}

class _ActionTile extends StatelessWidget {
  const _ActionTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.iconColor,
  });

  final PhosphorIconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  final Color? iconColor;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primary = iconColor ?? HubColors.sagePrimary;

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          splashColor: primary.withValues(alpha: 0.1),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: HubColors.borderSubtle(isDark),
                width: 0.8,
              ),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: primary.withValues(alpha: isDark ? 0.2 : 0.1),
                    shape: BoxShape.circle,
                  ),
                  child: PhosphorIcon(icon, size: 20, color: primary),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: HubColors.textPrimary(isDark),
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        subtitle,
                        style: TextStyle(
                          fontSize: 11,
                          color: HubColors.textMuted(isDark),
                        ),
                      ),
                    ],
                  ),
                ),
                PhosphorIcon(
                  PhosphorIcons.caretRight,
                  size: 16,
                  color: HubColors.textMuted(isDark),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
