import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:muslim_hub/core/components/hub_card.dart';
import 'package:muslim_hub/core/components/hub_section_header.dart';
import 'package:muslim_hub/core/components/hub_toast.dart';
import 'package:muslim_hub/core/components/motion/hub_gold_dust_reveal.dart';
import 'package:muslim_hub/core/components/motion/hub_gold_sheen.dart';
import 'package:muslim_hub/core/navigation/app_routes.dart';
import 'package:muslim_hub/core/providers/current_day_provider.dart';
import 'package:muslim_hub/core/theme/app_colors.dart';
import 'package:muslim_hub/core/theme/hub_spacing.dart';
import 'package:muslim_hub/core/typography/localized_font.dart';
import 'package:muslim_hub/core/utils/test_environment.dart';
import 'package:muslim_hub/data/providers/asma_ul_husna_provider.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';

class _DailyAyahEntry {
  const _DailyAyahEntry({
    required this.surahNumber,
    required this.ayahNumber,
    required this.surahNameEn,
    required this.surahNameUr,
    required this.arabic,
    required this.en,
    required this.ur,
  });

  final int surahNumber;
  final int ayahNumber;
  final String surahNameEn;
  final String surahNameUr;
  final String arabic;
  final String en;
  final String ur;
}

const List<_DailyAyahEntry> _kDailyAyahs = [
  _DailyAyahEntry(
    surahNumber: 94,
    ayahNumber: 6,
    surahNameEn: 'Ash-Sharh',
    surahNameUr: 'الشرح',
    arabic: 'إِنَّ مَعَ الْعُسْرِ يُسْرًا',
    en: 'Indeed, with hardship comes ease.',
    ur: 'بے شک مشکل کے ساتھ آسانی ہے۔',
  ),
  _DailyAyahEntry(
    surahNumber: 2,
    ayahNumber: 286,
    surahNameEn: 'Al-Baqarah',
    surahNameUr: 'البقرہ',
    arabic: 'لَا يُكَلِّفُ اللَّهُ نَفْسًا إِلَّا وُسْعَهَا',
    en: 'Allah does not burden a soul beyond what it can bear.',
    ur: 'اللہ کسی جان پر اس کی طاقت سے زیادہ بوجھ نہیں ڈالتا۔',
  ),
  _DailyAyahEntry(
    surahNumber: 13,
    ayahNumber: 28,
    surahNameEn: 'Ar-Ra\'d',
    surahNameUr: 'الرعد',
    arabic: 'أَلَا بِذِكْرِ اللَّهِ تَطْمَئِنُّ الْقُلُوبُ',
    en: 'Surely, in the remembrance of Allah do hearts find rest.',
    ur: 'خبردار! اللہ کے ذکر ہی سے دلوں کو اطمینان ملتا ہے۔',
  ),
  _DailyAyahEntry(
    surahNumber: 65,
    ayahNumber: 3,
    surahNameEn: 'At-Talaq',
    surahNameUr: 'الطلاق',
    arabic: 'وَمَن يَتَوَكَّلْ عَلَى اللَّهِ فَهُوَ حَسْبُهُ',
    en: 'Whoever relies upon Allah — He is sufficient for him.',
    ur: 'اور جو اللہ پر بھروسہ کرے تو وہ اس کے لیے کافی ہے۔',
  ),
  _DailyAyahEntry(
    surahNumber: 2,
    ayahNumber: 152,
    surahNameEn: 'Al-Baqarah',
    surahNameUr: 'البقرہ',
    arabic: 'فَاذْكُرُونِي أَذْكُرْكُمْ',
    en: 'So remember Me; I will remember you.',
    ur: 'پس تم مجھے یاد کرو، میں تمہیں یاد رکھوں گا۔',
  ),
  _DailyAyahEntry(
    surahNumber: 39,
    ayahNumber: 53,
    surahNameEn: 'Az-Zumar',
    surahNameUr: 'الزمر',
    arabic: 'لَا تَقْنَطُوا مِن رَّحْمَةِ اللَّهِ',
    en: 'Do not despair of the mercy of Allah.',
    ur: 'اللہ کی رحمت سے مایوس نہ ہو۔',
  ),
  _DailyAyahEntry(
    surahNumber: 93,
    ayahNumber: 5,
    surahNameEn: 'Ad-Duha',
    surahNameUr: 'الضحیٰ',
    arabic: 'وَلَسَوْفَ يُعْطِيكَ رَبُّكَ فَتَرْضَىٰ',
    en: 'And your Lord is going to give you, and you will be satisfied.',
    ur: 'اور عنقریب آپ کا رب آپ کو اتنا دے گا کہ آپ راضی ہو جائیں گے۔',
  ),
  _DailyAyahEntry(
    surahNumber: 2,
    ayahNumber: 153,
    surahNameEn: 'Al-Baqarah',
    surahNameUr: 'البقرہ',
    arabic: 'إِنَّ اللَّهَ مَعَ الصَّابِرِينَ',
    en: 'Indeed, Allah is with the patient.',
    ur: 'بے شک اللہ صبر کرنے والوں کے ساتھ ہے۔',
  ),
  _DailyAyahEntry(
    surahNumber: 14,
    ayahNumber: 7,
    surahNameEn: 'Ibrahim',
    surahNameUr: 'ابراہیم',
    arabic: 'لَئِن شَكَرْتُمْ لَأَزِيدَنَّكُمْ',
    en: 'If you are grateful, I will surely increase you in favor.',
    ur: 'اگر تم شکر کرو گے تو میں تمہیں ضرور اور زیادہ دوں گا۔',
  ),
  _DailyAyahEntry(
    surahNumber: 40,
    ayahNumber: 60,
    surahNameEn: 'Ghafir',
    surahNameUr: 'غافر',
    arabic: 'ادْعُونِي أَسْتَجِبْ لَكُمْ',
    en: 'Call upon Me; I will respond to you.',
    ur: 'مجھ سے دعا کرو، میں تمہاری دعا قبول کروں گا۔',
  ),
  _DailyAyahEntry(
    surahNumber: 50,
    ayahNumber: 16,
    surahNameEn: 'Qaf',
    surahNameUr: 'ق',
    arabic: 'وَنَحْنُ أَقْرَبُ إِلَيْهِ مِنْ حَبْلِ الْوَرِيدِ',
    en: 'And We are closer to him than his jugular vein.',
    ur: 'اور ہم اس سے اس کی شہ رگ سے بھی زیادہ قریب ہیں۔',
  ),
  _DailyAyahEntry(
    surahNumber: 3,
    ayahNumber: 139,
    surahNameEn: 'Ali \'Imran',
    surahNameUr: 'آل عمران',
    arabic: 'وَلَا تَهِنُوا وَلَا تَحْزَنُوا',
    en: 'So do not weaken and do not grieve.',
    ur: 'پس کمزور نہ پڑو اور غمگین نہ ہو۔',
  ),
  _DailyAyahEntry(
    surahNumber: 20,
    ayahNumber: 114,
    surahNameEn: 'Ta-Ha',
    surahNameUr: 'طٰہٰ',
    arabic: 'رَّبِّ زِدْنِي عِلْمًا',
    en: 'My Lord, increase me in knowledge.',
    ur: 'اے میرے رب! میرے علم میں اضافہ فرما۔',
  ),
  _DailyAyahEntry(
    surahNumber: 2,
    ayahNumber: 186,
    surahNameEn: 'Al-Baqarah',
    surahNameUr: 'البقرہ',
    arabic: 'فَإِنِّي قَرِيبٌ',
    en: 'Indeed, I am near.',
    ur: 'بے شک میں قریب ہوں۔',
  ),
];

/// Calm, daily-rotating Name of the Day & Ayah of the Day editorial cards
/// for Muslim Hub's Home Sanctuary — with 1-tap Sacred Share Studio actions.
class HomeDailySoulSection extends ConsumerWidget {
  const HomeDailySoulSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final today = ref.watch(currentDayProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isUrdu = Localizations.localeOf(context).languageCode == 'ur';
    final names = ref.watch(asmaUlHusnaProvider);

    final daySeed = today.difference(DateTime(today.year, 1, 1)).inDays.abs();
    final nameIndex = names.isEmpty ? 0 : daySeed % names.length;
    final dailyName = names.isEmpty ? null : names[nameIndex];
    final dailyAyah = _kDailyAyahs[daySeed % _kDailyAyahs.length];

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: HubSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (dailyName != null) ...[
            HubSectionHeader(
              title: isUrdu ? 'آج کا اسمِ مبارک' : 'Name of the Day',
              padding: const EdgeInsets.only(
                left: 4,
                right: 4,
                bottom: HubSpacing.sectionHeaderGap,
              ),
            ),
            _NameOfTheDayCard(
              item: dailyName,
              index: nameIndex,
              isDark: isDark,
              isUrdu: isUrdu,
            ),
            const SizedBox(height: HubSpacing.sectionGap),
          ],
          HubSectionHeader(
            title: isUrdu ? 'آج کی آیتِ مبارکہ' : 'Ayah of the Day',
            padding: const EdgeInsets.only(
              left: 4,
              right: 4,
              bottom: HubSpacing.sectionHeaderGap,
            ),
          ),
          _AyahOfTheDayCard(
            ayah: dailyAyah,
            isDark: isDark,
            isUrdu: isUrdu,
          ),
        ],
      ),
    );
  }
}

class _NameOfTheDayCard extends StatelessWidget {
  const _NameOfTheDayCard({
    required this.item,
    required this.index,
    required this.isDark,
    required this.isUrdu,
  });

  final AsmaUlHusna item;
  final int index;
  final bool isDark;
  final bool isUrdu;

  @override
  Widget build(BuildContext context) {
    final fontFamily = localizedFontFamily(context);
    final gold = isDark ? HubColors.goldSoft : const Color(0xFF9A6B14);

    return HubGoldSheen(
      borderRadius: 18,
      intensity: 0.08,
      child: HubCard(
        key: const ValueKey('home-name-of-day-card'),
        borderRadius: 18,
        padding: const EdgeInsets.fromLTRB(16, 14, 14, 14),
        backgroundColor: isDark
            ? const Color(0xFF16130E)
            : const Color(0xFFFDFAF3),
        borderColor: HubColors.goldAccent.withValues(
          alpha: isDark ? 0.24 : 0.20,
        ),
        onTap: () {
          if (!isTestBinding) HapticFeedback.selectionClick();
          Navigator.of(context).pushNamed(
            AppRoutes.asmaulHusnaDetail,
            arguments: index,
          );
        },
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: HubColors.goldAccent.withValues(
                        alpha: isDark ? 0.14 : 0.11,
                      ),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      isUrdu
                          ? 'اسماء الحسنیٰ · ${item.number}'
                          : 'Asma ul Husna · #${item.number}',
                      style: TextStyle(
                        fontFamily: fontFamily,
                        fontSize: 10.5,
                        fontWeight: FontWeight.w700,
                        color: gold,
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    item.transliteration,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontFamily: 'Urbanist',
                      fontSize: 17,
                      fontWeight: FontWeight.w800,
                      color: HubColors.textPrimary(isDark),
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    item.meaning,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontFamily: fontFamily,
                      fontSize: 12.5,
                      height: 1.35,
                      color: HubColors.textSecondary(isDark),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              mainAxisSize: MainAxisSize.min,
              children: [
                HubGoldDustReveal(
                  seed: item.number,
                  particleCount: 22,
                  delay: const Duration(milliseconds: 140),
                  child: Text(
                    item.name,
                    textDirection: TextDirection.rtl,
                    style: TextStyle(
                      fontFamily: arabicFontFamily,
                      fontSize: 28,
                      fontWeight: FontWeight.w700,
                      height: 1.35,
                      color: gold,
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                InkWell(
                  borderRadius: BorderRadius.circular(999),
                  onTap: () {
                    if (!isTestBinding) HapticFeedback.selectionClick();
                    Navigator.of(context).pushNamed(
                      AppRoutes.ayahPictureMaker,
                      arguments: SacredShareStudioArgs.asma(
                        asmaNumber: item.number,
                      ),
                    );
                  },
                  child: Padding(
                    padding: const EdgeInsets.all(4),
                    child: Icon(
                      PhosphorIcons.shareNetwork,
                      size: 17,
                      color: HubColors.textMuted(isDark),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _AyahOfTheDayCard extends StatelessWidget {
  const _AyahOfTheDayCard({
    required this.ayah,
    required this.isDark,
    required this.isUrdu,
  });

  final _DailyAyahEntry ayah;
  final bool isDark;
  final bool isUrdu;

  @override
  Widget build(BuildContext context) {
    final fontFamily = localizedFontFamily(context);
    final gold = isDark ? HubColors.goldSoft : const Color(0xFF9A6B14);
    final refLabel = isUrdu
        ? 'سورۃ ${ayah.surahNameUr} · آیت ${ayah.ayahNumber}'
        : 'Surah ${ayah.surahNameEn} · ${ayah.surahNumber}:${ayah.ayahNumber}';
    final translation = isUrdu ? ayah.ur : ayah.en;

    return HubGoldSheen(
      borderRadius: 18,
      intensity: 0.08,
      child: HubCard(
        key: const ValueKey('home-ayah-of-day-card'),
        borderRadius: 18,
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
        backgroundColor: isDark
            ? const Color(0xFF16130E)
            : const Color(0xFFFDFAF3),
        borderColor: HubColors.goldAccent.withValues(
          alpha: isDark ? 0.24 : 0.20,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: HubColors.goldAccent.withValues(
                      alpha: isDark ? 0.14 : 0.11,
                    ),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    refLabel,
                    style: TextStyle(
                      fontFamily: fontFamily,
                      fontSize: 10.5,
                      fontWeight: FontWeight.w700,
                      color: gold,
                    ),
                  ),
                ),
                const Spacer(),
                InkWell(
                  borderRadius: BorderRadius.circular(999),
                  onTap: () async {
                    await Clipboard.setData(
                      ClipboardData(
                        text: '${ayah.arabic}\n\n"$translation"\n— $refLabel',
                      ),
                    );
                    if (context.mounted) {
                      showHubToast(
                        context,
                        isUrdu ? 'آیت کاپی ہو گئی' : 'Ayah copied',
                      );
                    }
                  },
                  child: Padding(
                    padding: const EdgeInsets.all(6),
                    child: Icon(
                      PhosphorIcons.copy,
                      size: 16.5,
                      color: HubColors.textMuted(isDark),
                    ),
                  ),
                ),
                InkWell(
                  borderRadius: BorderRadius.circular(999),
                  onTap: () {
                    if (!isTestBinding) HapticFeedback.selectionClick();
                    Navigator.of(context).pushNamed(
                      AppRoutes.ayahPictureMaker,
                      arguments: SacredShareStudioArgs.ayah(
                        surahNumber: ayah.surahNumber,
                        ayahNumber: ayah.ayahNumber,
                      ),
                    );
                  },
                  child: Padding(
                    padding: const EdgeInsets.all(6),
                    child: Icon(
                      PhosphorIcons.shareNetwork,
                      size: 16.5,
                      color: gold,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            HubGoldDustReveal(
              seed: ayah.surahNumber * 100 + ayah.ayahNumber,
              particleCount: 30,
              delay: const Duration(milliseconds: 220),
              replayOnTap: true,
              child: Text(
                ayah.arabic,
                textAlign: TextAlign.right,
                textDirection: TextDirection.rtl,
                style: TextStyle(
                  fontFamily: arabicFontFamily,
                  fontSize: 23,
                  fontWeight: FontWeight.w700,
                  height: 1.75,
                  color: HubColors.textPrimary(isDark),
                ),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              translation,
              style: TextStyle(
                fontFamily: fontFamily,
                fontSize: 13.5,
                height: isUrdu ? 1.55 : 1.4,
                color: HubColors.textSecondary(isDark),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
