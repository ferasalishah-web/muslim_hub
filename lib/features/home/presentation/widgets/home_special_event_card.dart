import 'package:flutter/material.dart';
import 'package:hijri/hijri_calendar.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:muslim_hub/core/providers/app_settings_notifier.dart';
import 'package:muslim_hub/core/components/artwork/hub_illustrated_hero.dart';
import 'package:muslim_hub/core/components/hub_touch_feedback.dart';
import 'package:muslim_hub/core/navigation/app_routes.dart';
import 'package:muslim_hub/core/theme/app_colors.dart';
import 'package:muslim_hub/core/theme/hub_spacing.dart';
import 'package:muslim_hub/core/typography/localized_font.dart';
import 'package:muslim_hub/data/models/hijri_correction.dart';
import 'package:muslim_hub/data/providers/quran_data_provider.dart';
import 'package:muslim_hub/features/home/application/home_provider.dart';
import 'package:muslim_hub/features/home/presentation/widgets/home_event_dialog.dart';
import 'package:muslim_hub/features/quran/presentation/screens/quran_reader_screen.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';

class HomeSpecialEventCard extends ConsumerWidget {
  const HomeSpecialEventCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final now = ref.watch(homeLiveTimeProvider).value ?? DateTime.now();
    final hijriCorrection = ref.watch(
      appSettingsNotifierProvider.select((v) => v.hijriCorrection),
    );
    final hijri = HijriCalendar.fromDate(now.getAdjusted(hijriCorrection));
    final eventPreviews = ref.watch(
      appSettingsNotifierProvider.select((v) => v.eventPreviews),
    );

    final events = homeEventsOn(now, hijri, eventPreviews);
    final firstEvent = events.isEmpty ? null : events.first.event;

    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 260),
      switchInCurve: Curves.easeOutCubic,
      switchOutCurve: Curves.easeIn,
      child: firstEvent == null
          ? const SizedBox.shrink(key: ValueKey('no-event'))
          : Padding(
              key: ValueKey<HomeEvent>(firstEvent),
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: switch (firstEvent) {
                HomeEvent.friday => _FridayBanner(isDark: isDark),
                HomeEvent.ramadan => _RamadanBanner(isDark: isDark, hijri: hijri),
                HomeEvent.eid => _EidBanner(isDark: isDark, hijri: hijri),
              },
            ),
    );
  }
}

/// A world-class Jumu'ah Mubarak hero card designed for Muslim Hub.
/// Active strictly for 24 hours on Friday (12:00 AM to 11:59 PM).
/// 1-tap on the card or primary CTA directly opens Surah Al-Kahf (Surah 18).
class _FridayBanner extends ConsumerWidget {
  final bool isDark;

  const _FridayBanner({required this.isDark});

  Future<void> _openSurahKahf(BuildContext context, WidgetRef ref) async {
    try {
      final quranData = await ref.read(quranDataProvider.future);
      final kahf = quranData.surah.firstWhere((s) => s.surahNumber == 18);
      if (!context.mounted) return;
      Navigator.of(context).pushNamed(
        AppRoutes.quranDetails,
        arguments: QuranDetailsArgs(
          SurahQuranDetailArgs(kahf, quranData.ayahs),
        ),
      );
    } catch (_) {
      if (!context.mounted) return;
      Navigator.of(context).pushNamed(AppRoutes.readQuranHome);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isUrdu = Localizations.localeOf(context).languageCode == 'ur';

    return HubTouchFeedback(
      onTap: () => _openSurahKahf(context, ref),
      borderRadius: BorderRadius.circular(HubSpacing.radiusHero),
      scaleFactor: 0.98,
      child: HubIllustratedHero(
        sceneType: HubSceneType.jumaMubarak,
        padding: const EdgeInsets.all(16),
        borderRadius: HubSpacing.radiusHero,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Top Row: FRIDAY SUNNAH Badge (Clean, zero nested button bloat)
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4.5,
                  ),
                  decoration: BoxDecoration(
                    color: HubColors.sagePrimary
                        .withValues(alpha: isDark ? 0.22 : 0.09),
                    borderRadius: BorderRadius.circular(HubSpacing.radiusSm),
                    border: Border.all(
                      color: HubColors.sagePrimary
                          .withValues(alpha: isDark ? 0.35 : 0.18),
                      width: 0.8,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        PhosphorIcons.sparkleFill,
                        color: isDark
                            ? const Color(0xFFFDE68A)
                            : const Color(0xFFD97706),
                        size: 13,
                      ),
                      const SizedBox(width: 5),
                      Text(
                        isUrdu ? 'جمعہ کی سنت' : 'FRIDAY SUNNAH',
                        style: TextStyle(
                          color: isDark
                              ? const Color(0xFF6EE7B7)
                              : HubColors.sagePrimary,
                          fontFamily: localizedFontFamily(context),
                          fontSize: 10,
                          fontWeight: FontWeight.w800,
                          height: isUrdu ? 1.5 : 1.2,
                          letterSpacing: isUrdu ? 0 : 0.8,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),

            const SizedBox(height: 14),

            // Center: Jumu'ah Mubarak Title & Calligraphy
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                if (!isUrdu) ...[
                  Flexible(
                    child: Text(
                      "Jumu'ah Mubarak",
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: HubColors.textPrimary(isDark),
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.3,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                ],
                Text(
                  'جمعہ مبارک',
                  style: TextStyle(
                    fontFamily: localizedFontFamily(context),
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    height: 1.55,
                    color: isDark
                        ? const Color(0xFF6EE7B7)
                        : HubColors.sagePrimary,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 10),

            // Authentic Prophetic Hadith Calligraphy in majestic Quranic font
            Directionality(
              textDirection: TextDirection.rtl,
              child: Text(
                '«مَنْ قَرَأَ سُورَةَ الْكَهْفِ يَوْمَ الْجُمُعَةِ أَضَاءَ لَهُ مِنَ النُّورِ مَا بَيْنَ الْجُمُعَتَيْنِ»',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: isDark
                      ? const Color(0xFFFDE68A)
                      : const Color(0xFF064E3B),
                  fontFamily: arabicFontFamily,
                  fontSize: 19.5,
                  height: 1.7,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),

            const SizedBox(height: 8),

            // Prophetic Virtue translation
            Text(
              isUrdu
                  ? 'جس نے جمعہ کے دن سورۃ الکہف پڑھی، اس کے لیے دونوں جمعوں کے درمیان نور روشن کر دیا جائے گا۔'
                  : '“Whoever reads Surah Al-Kahf on Friday, Allah will illuminate for him light between the two Fridays.”',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: HubColors.textSecondary(isDark),
                fontFamily: localizedFontFamily(context),
                fontSize: 12,
                height: isUrdu ? 1.65 : 1.4,
              ),
            ),

            const SizedBox(height: 16),

            // High-Contrast Royal Emerald CTA: Read Surah Al-Kahf
            ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 46),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: HubColors.sagePrimary,
                  borderRadius: BorderRadius.circular(14),
                  boxShadow: [
                    BoxShadow(
                      color: HubColors.sagePrimary.withValues(alpha: 0.28),
                      blurRadius: 10,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      PhosphorIcons.bookOpenTextBold,
                      color: Colors.white,
                      size: 17,
                    ),
                    const SizedBox(width: 8),
                    Flexible(
                      child: Text(
                        isUrdu
                            ? 'سورۃ الکہف تلاوت کریں'
                            : 'Read Surah Al-Kahf (سورة الكهف)',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: Colors.white,
                          fontFamily: localizedFontFamily(context),
                          fontSize: 13.5,
                          fontWeight: FontWeight.w700,
                          height: isUrdu ? 1.5 : 1.25,
                          letterSpacing: isUrdu ? 0 : 0.2,
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    Icon(
                      isUrdu
                          ? Icons.arrow_back_rounded
                          : Icons.arrow_forward_rounded,
                      color: Colors.white,
                      size: 16,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// An ultra-worldclass, festive Eid hero card with Takbeerat calligraphy and luminous crescents.
class _EidBanner extends StatelessWidget {
  final bool isDark;
  final HijriCalendar hijri;

  const _EidBanner({required this.isDark, required this.hijri});

  @override
  Widget build(BuildContext context) {
    final isUrdu = Localizations.localeOf(context).languageCode == 'ur';
    final isEidFitr = hijri.hMonth == 10;
    final eidName = isUrdu
        ? (isEidFitr ? 'عید الفطر' : 'عید الاضحیٰ')
        : (isEidFitr ? 'Eid al-Fitr' : 'Eid al-Adha');

    return HubIllustratedHero(
      sceneType: HubSceneType.eidCelebration,
      padding: const EdgeInsets.all(16),
      borderRadius: HubSpacing.radiusHero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Top Row: EID MUBARAK badge
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4.5,
                ),
                decoration: BoxDecoration(
                  color: isDark
                      ? const Color(0xFFFDE68A).withValues(alpha: 0.15)
                      : const Color(0xFFD97706).withValues(alpha: 0.10),
                  borderRadius: BorderRadius.circular(HubSpacing.radiusSm),
                  border: Border.all(
                    color: isDark
                        ? const Color(0xFFFDE68A).withValues(alpha: 0.35)
                        : const Color(0xFFD97706).withValues(alpha: 0.25),
                    width: 0.8,
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      PhosphorIcons.sparkleFill,
                      color: isDark
                          ? const Color(0xFFFDE68A)
                          : const Color(0xFFD97706),
                      size: 13,
                    ),
                    const SizedBox(width: 5),
                    Text(
                      isUrdu ? 'مبارک دن' : 'BLESSED CELEBRATION',
                      style: TextStyle(
                        color: isDark
                            ? const Color(0xFFFDE68A)
                            : const Color(0xFFB45309),
                        fontFamily: localizedFontFamily(context),
                        fontSize: 10,
                        fontWeight: FontWeight.w800,
                        height: isUrdu ? 1.5 : 1.2,
                        letterSpacing: isUrdu ? 0 : 0.8,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                decoration: BoxDecoration(
                  color: HubColors.sagePrimary
                      .withValues(alpha: isDark ? 0.20 : 0.08),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  eidName,
                  style: TextStyle(
                    fontFamily: localizedFontFamily(context),
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    height: isUrdu ? 1.5 : 1.2,
                    color: isDark
                        ? const Color(0xFF6EE7B7)
                        : HubColors.sagePrimary,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 14),

          // Eid Title
          Text(
            isUrdu ? '$eidName مبارک!' : '$eidName Mubarak!',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: localizedFontFamily(context),
              fontSize: 20,
              fontWeight: FontWeight.w800,
              height: isUrdu ? 1.55 : 1.2,
              color: HubColors.textPrimary(isDark),
              letterSpacing: isUrdu ? 0 : -0.3,
            ),
          ),

          const SizedBox(height: 8),

          // Sacred Calligraphy: Taqabbal Allahu Minna wa Minkum
          Directionality(
            textDirection: TextDirection.rtl,
            child: Text(
              '«تَقَبَّلَ اللَّهُ مِنَّا وَمِنْكُمْ»',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: isDark
                    ? const Color(0xFFFDE68A)
                    : const Color(0xFF064E3B),
                fontFamily: arabicFontFamily,
                fontSize: 20,
                fontWeight: FontWeight.w500,
                height: 1.65,
              ),
            ),
          ),

          const SizedBox(height: 6),

          Text(
            isUrdu
                ? 'اللہ تعالیٰ ہماری اور آپ کی عبادات قبول فرمائے۔ عید کی خوشیاں مبارک!'
                : 'May Allah accept from us and from you righteous deeds and supplications.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 12.5,
              color: HubColors.textSecondary(isDark),
              fontFamily: localizedFontFamily(context),
              height: isUrdu ? 1.65 : 1.4,
            ),
          ),

          const SizedBox(height: 16),

          // Festive action
          ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 46),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              decoration: BoxDecoration(
                color: HubColors.sagePrimary,
                borderRadius: BorderRadius.circular(14),
                boxShadow: [
                  BoxShadow(
                    color: HubColors.sagePrimary.withValues(alpha: 0.28),
                    blurRadius: 10,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    PhosphorIcons.handsPrayingBold,
                    color: Colors.white,
                    size: 16,
                  ),
                  const SizedBox(width: 8),
                  Flexible(
                    child: Text(
                      isUrdu ? 'تکبیراتِ تشریق پڑھیں' : 'Takbeerat & Eid Duas',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: Colors.white,
                        fontFamily: localizedFontFamily(context),
                        fontSize: 13.5,
                        height: isUrdu ? 1.5 : 1.25,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// A clean, quiet-luxury Ramadan Kareem card.
class _RamadanBanner extends StatelessWidget {
  final bool isDark;
  final HijriCalendar hijri;

  const _RamadanBanner({required this.isDark, required this.hijri});

  @override
  Widget build(BuildContext context) {
    final isUrdu = isUrduLocale(context);
    return HubIllustratedHero(
      sceneType: HubSceneType.ramadanFasting,
      padding: const EdgeInsets.all(16),
      borderRadius: HubSpacing.radiusHero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4.5,
                ),
                decoration: BoxDecoration(
                  color: HubColors.sagePrimary
                      .withValues(alpha: isDark ? 0.22 : 0.09),
                  borderRadius: BorderRadius.circular(HubSpacing.radiusSm),
                  border: Border.all(
                    color: HubColors.sagePrimary
                        .withValues(alpha: isDark ? 0.35 : 0.18),
                    width: 0.8,
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      PhosphorIcons.moonStarsFill,
                      color: isDark
                          ? const Color(0xFFFDE68A)
                          : const Color(0xFFD97706),
                      size: 13,
                    ),
                    const SizedBox(width: 5),
                    Text(
                      isUrdu ? 'رمضان کریم' : 'RAMADAN KAREEM',
                      style: TextStyle(
                        color: isDark
                            ? const Color(0xFF6EE7B7)
                            : HubColors.sagePrimary,
                        fontFamily: localizedFontFamily(context),
                        fontSize: 10,
                        fontWeight: FontWeight.w800,
                        height: isUrdu ? 1.5 : 1.2,
                        letterSpacing: isUrdu ? 0 : 0.8,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                decoration: BoxDecoration(
                  color: isDark
                      ? Colors.white.withValues(alpha: 0.08)
                      : HubColors.sagePrimary.withValues(alpha: 0.06),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  isUrdu ? '۳۰ میں سے ${hijri.hDay} واں دن' : 'Day ${hijri.hDay} of 30',
                  style: TextStyle(
                    fontFamily: localizedFontFamily(context),
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    height: isUrdu ? 1.5 : 1.2,
                    color: isDark
                        ? const Color(0xFFD1FAE5)
                        : HubColors.sagePrimary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            isUrdu ? 'رحمت اور قرآنِ مجید کا بابرکت مہینہ' : 'The Month of Mercy & the Holy Qur’an',
            style: TextStyle(
              fontFamily: localizedFontFamily(context),
              fontSize: 16,
              fontWeight: FontWeight.w700,
              height: isUrdu ? 1.55 : 1.25,
              color: HubColors.textPrimary(isDark),
            ),
          ),
          const SizedBox(height: 14),
          InkWell(
            onTap: () {
              Navigator.of(context).pushNamed(AppRoutes.ramadanCalendar);
            },
            borderRadius: BorderRadius.circular(14),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 44),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                decoration: BoxDecoration(
                  color: HubColors.sagePrimary,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      PhosphorIcons.calendarDotsBold,
                      color: Colors.white,
                      size: 16,
                    ),
                    const SizedBox(width: 8),
                    Flexible(
                      child: Text(
                        isUrdu
                            ? 'رمضان کیلنڈر اور اوقات دیکھیں'
                            : 'View Ramadan Calendar & Timings',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: Colors.white,
                          fontFamily: localizedFontFamily(context),
                          fontSize: 13,
                          height: isUrdu ? 1.5 : 1.25,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
