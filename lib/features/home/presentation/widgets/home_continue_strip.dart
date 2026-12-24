import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:muslim_hub/core/design_system/hub_design_system.dart';
import 'package:muslim_hub/core/extensions/number_localization.dart';
import 'package:muslim_hub/core/navigation/app_routes.dart';
import 'package:muslim_hub/data/providers/surah_info_provider.dart';
import 'package:muslim_hub/features/quran/application/surah_names_provider.dart';
import 'package:muslim_hub/features/quran/hafizi_quran/application/hafizi_bookmarks_service.dart';
import 'package:muslim_hub/features/quran/hafizi_quran/application/hifz_routine_service.dart';
import 'package:muslim_hub/features/quran/hafizi_quran/data/hafizi_quran_data.dart';
import 'package:muslim_hub/features/quran/hafizi_quran/domain/hafizi_quran_labels.dart';
import 'package:muslim_hub/features/quran/presentation/widgets/quran_resume_banner_card.dart';

/// Full-width editorial resume card on the Home Screen reusing the exact
/// Holy Quran Hub `QuranResumeBannerCard` design language.
class HomeContinueStrip extends ConsumerWidget {
  const HomeContinueStrip({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isUrdu = Localizations.localeOf(context).languageCode == 'ur';

    final lastPage = ref.watch(sixteenLineLastPageProvider);
    final routine = ref.watch(hifzRoutineProvider);
    final hasSabaq = routine.sabaqPage != null;
    final targetPage = routine.sabaqPage ?? lastPage;
    final printedPageNum = targetPage + 1;
    final printedPage = printedPageNum.toLocalizedNumber(context);

    final quran = ref.watch(sixteenLineQuranProvider).asData?.value;
    final surahs = ref.watch(surahInfoProvider);
    final surahNum = quran?.surahForPage(printedPageNum) ?? 1;
    final juzNum = quran?.juzForPage(printedPageNum) ?? 1;

    final surahTitle = isUrdu
        ? SurahNamesProvider.getUrduName(surahNum)
        : (surahs.isNotEmpty && surahNum <= surahs.length
            ? surahs[surahNum - 1].englishName
            : HafiziQuranLabels.title(context));

    final rawArabic = (surahs.isNotEmpty && surahNum <= surahs.length)
        ? surahs[surahNum - 1].name
        : '';

    final totalPages = quran?.pageCount ?? 548;
    final progress = (printedPageNum / totalPages).clamp(0.01, 1.0);
    final percentDisplay = (progress * 100).round().toLocalizedNumber(context);
    final juzDisplay = juzNum.toLocalizedNumber(context);

    final eyebrow = isUrdu
        ? 'حافظی قرآن · صفحہ $printedPage'
        : 'Hafizi Quran · Page $printedPage';
    final subtitle = isUrdu
        ? 'پارہ $juzDisplay از ۳۰ · $percentDisplay%'
        : 'Juz $juzDisplay of 30 · $percentDisplay%';

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: HubSpacing.lg),
      child: QuranResumeBannerCard(
        key: const ValueKey('home-continue-quran'),
        eyebrow: eyebrow,
        badgeLabel: hasSabaq ? (isUrdu ? 'سبق' : 'Sabaq') : null,
        title: surahTitle,
        subtitle: subtitle,
        arabicTitle: rawArabic,
        progress: progress,
        onTap: () => Navigator.of(context).pushNamed(
          AppRoutes.sixteenLineQuran,
          arguments: targetPage,
        ),
      ),
    );
  }
}
