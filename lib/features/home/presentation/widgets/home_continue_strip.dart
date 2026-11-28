import 'package:flutter/material.dart';
import 'package:flutter_islamic_icons/flutter_islamic_icons.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:muslim_hub/core/components/hub_card.dart';
import 'package:muslim_hub/core/extensions/number_localization.dart';
import 'package:muslim_hub/core/navigation/app_routes.dart';
import 'package:muslim_hub/core/theme/app_colors.dart';
import 'package:muslim_hub/core/theme/hub_spacing.dart';
import 'package:muslim_hub/core/typography/localized_font.dart';
import 'package:muslim_hub/data/providers/surah_info_provider.dart';
import 'package:muslim_hub/features/quran/hafizi_quran/domain/hafizi_quran_labels.dart';
import 'package:muslim_hub/features/quran/hafizi_quran/application/hifz_routine_service.dart';
import 'package:muslim_hub/features/quran/hafizi_quran/application/hafizi_bookmarks_service.dart';
import 'package:muslim_hub/features/quran/hafizi_quran/data/hafizi_quran_data.dart';
import 'package:muslim_hub/features/quran/application/surah_names_provider.dart';
import 'package:muslim_hub/l10n/app_localization_ext.dart';

/// Full-width horizontal quick-resume card on the Home Screen linking directly
/// to the user's current Hafizi Quran reading or active Sabaq page.
class HomeContinueStrip extends ConsumerWidget {
  const HomeContinueStrip({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isUrdu = Localizations.localeOf(context).languageCode == 'ur';
    final fontFamily = localizedFontFamily(context);
    final accent = HubColors.accentText(isDark);

    final lastPage = ref.watch(sixteenLineLastPageProvider);
    final routine = ref.watch(hifzRoutineProvider);
    final hasSabaq = routine.sabaqPage != null;
    final targetPage = routine.sabaqPage ?? lastPage;
    final printedPage = (targetPage + 1).toLocalizedNumber(context);

    final quran = ref.watch(sixteenLineQuranProvider).asData?.value;
    final surahs = ref.watch(surahInfoProvider);
    final surahNum = quran?.surahForPage(targetPage);
    final juzNum = quran?.juzForPage(targetPage);

    String? surahName;
    if (surahNum != null) {
      surahName = isUrdu
          ? SurahNamesProvider.getUrduName(surahNum)
          : (surahs.isNotEmpty && surahNum <= surahs.length
                ? surahs[surahNum - 1].englishName
                : null);
    }

    final juzPart = juzNum != null
        ? ' · ${context.loc.juz} ${juzNum.toLocalizedNumber(context)}'
        : '';
    final surahPart = surahName != null ? ' · $surahName' : '';
    final subtitle = hasSabaq
        ? (isUrdu
              ? 'آج کا سبق · صفحہ $printedPage$juzPart$surahPart'
              : 'Today\'s Sabaq · Page $printedPage$juzPart$surahPart')
        : (isUrdu
              ? 'تلاوت جاری رکھیں · صفحہ $printedPage$juzPart$surahPart'
              : 'Resume Reading · Page $printedPage$juzPart$surahPart');

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: HubSpacing.lg),
      child: HubCard(
        key: const ValueKey('home-continue-quran'),
        onTap: () => Navigator.of(context).pushNamed(
          AppRoutes.sixteenLineQuran,
          arguments: targetPage,
        ),
        borderRadius: 16,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: Row(
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: HubColors.surfaceElevated(isDark),
                borderRadius: BorderRadius.circular(11),
                border: Border.all(
                  color: HubColors.borderSubtle(isDark),
                  width: 0.6,
                ),
              ),
              alignment: Alignment.center,
              child: Icon(
                FlutterIslamicIcons.solidQuran2,
                size: 19,
                color: accent,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          HafiziQuranLabels.title(context),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontFamily: fontFamily,
                            fontSize: 13.5,
                            fontWeight: FontWeight.w700,
                            height: isUrdu ? 1.4 : 1.2,
                            color: HubColors.textPrimary(isDark),
                          ),
                        ),
                      ),
                      if (hasSabaq) ...[
                        const SizedBox(width: 7),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 7,
                            vertical: 1.5,
                          ),
                          decoration: BoxDecoration(
                            color: accent.withValues(
                              alpha: isDark ? 0.16 : 0.11,
                            ),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            isUrdu ? 'سبق' : 'Sabaq',
                            style: TextStyle(
                              fontFamily: fontFamily,
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                              height: isUrdu ? 1.3 : 1.15,
                              color: accent,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontFamily: fontFamily,
                      fontSize: 11.5,
                      fontWeight: FontWeight.w500,
                      height: isUrdu ? 1.4 : 1.2,
                      color: HubColors.textSecondary(isDark),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: accent.withValues(alpha: isDark ? 0.15 : 0.10),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    isUrdu ? 'کھولیں' : 'Continue',
                    style: TextStyle(
                      fontFamily: fontFamily,
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      height: isUrdu ? 1.3 : 1.15,
                      color: accent,
                    ),
                  ),
                  const SizedBox(width: 2),
                  Icon(
                    isUrdu
                        ? Icons.chevron_left_rounded
                        : Icons.chevron_right_rounded,
                    size: 15,
                    color: accent,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
