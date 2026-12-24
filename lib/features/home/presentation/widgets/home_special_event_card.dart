import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:hijri/hijri_calendar.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:muslim_hub/core/design_system/hub_design_system.dart';
import 'package:muslim_hub/core/navigation/app_routes.dart';
import 'package:muslim_hub/core/providers/app_settings_notifier.dart';
import 'package:muslim_hub/core/typography/localized_font.dart';
import 'package:muslim_hub/core/utils/test_environment.dart';
import 'package:muslim_hub/data/models/hijri_correction.dart';
import 'package:muslim_hub/data/providers/quran_data_provider.dart';
import 'package:muslim_hub/features/home/application/home_provider.dart';
import 'package:muslim_hub/features/home/presentation/widgets/home_event_dialog.dart';
import 'package:muslim_hub/features/quran/presentation/screens/quran_reader_screen.dart';

/// Seasonal Event Editorial Card on Home (Eid > Ramadan > Friday).
/// Built on [HubEditorialCard] with calm Warm Parchment / Soft Sage Mist
/// surfaces, strict non-overlapping typography + spot artwork, and 12px rhythm.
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
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
              child: switch (firstEvent) {
                HomeEvent.eid => _EidBanner(isDark: isDark, hijri: hijri),
                HomeEvent.ramadan => _RamadanBanner(isDark: isDark, hijri: hijri),
                HomeEvent.friday => _FridayBanner(isDark: isDark),
              },
            ),
    );
  }
}

class _EditorialEventBanner extends StatelessWidget {
  const _EditorialEventBanner({
    required this.isDark,
    required this.tone,
    required this.art,
    required this.kicker,
    required this.title,
    required this.quote,
    required this.ctaLabel,
    required this.onTap,
  });

  final bool isDark;
  final HubEditorialTone tone;
  final HubEditorialArt art;
  final String kicker;
  final String title;
  final String quote;
  final String ctaLabel;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isUrdu = Localizations.localeOf(context).languageCode == 'ur';
    final fontFamily = localizedFontFamily(context);

    return HubEditorialCard(
      tone: tone,
      art: art,
      onTap: () {
        if (!isTestBinding) HapticFeedback.lightImpact();
        onTap();
      },
      padding: const EdgeInsets.fromLTRB(18, 16, 16, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            kicker,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontFamily: fontFamily,
              fontSize: 11.5,
              fontWeight: FontWeight.w700,
              color: HubDesignTokens.iconForeground(isDark),
              height: isUrdu ? 1.4 : 1.2,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontFamily: fontFamily,
              fontSize: 18,
              fontWeight: FontWeight.w800,
              letterSpacing: isUrdu ? 0 : -0.3,
              color: HubColors.textPrimary(isDark),
              height: isUrdu ? 1.4 : 1.15,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            quote,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontFamily: fontFamily,
              fontSize: 12,
              fontWeight: FontWeight.w500,
              height: isUrdu ? 1.55 : 1.38,
              color: HubColors.textSecondary(isDark),
            ),
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 7.5),
            decoration: BoxDecoration(
              color: HubDesignTokens.primaryButtonBg(isDark),
              borderRadius: BorderRadius.circular(999),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Flexible(
                  child: Text(
                    ctaLabel,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontFamily: fontFamily,
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: HubDesignTokens.primaryButtonFg(isDark),
                      height: isUrdu ? 1.35 : 1.15,
                    ),
                  ),
                ),
                const SizedBox(width: 4),
                Icon(
                  HubIcons.chevron(context),
                  size: 13,
                  color: HubDesignTokens.primaryButtonFg(isDark)
                      .withValues(alpha: 0.85),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _FridayBanner extends ConsumerWidget {
  const _FridayBanner({required this.isDark});

  final bool isDark;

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
    return _EditorialEventBanner(
      isDark: isDark,
      tone: HubEditorialTone.sageMist,
      art: HubEditorialArt.mushaf,
      kicker: isUrdu ? 'سنتِ جمعہ' : 'Friday Sunnah',
      title: isUrdu ? 'جمعہ مبارک' : 'Jumu\'ah Mubarak',
      quote: isUrdu
          ? 'جمعہ کے دن سورۃ الکہف پڑھیں، اگلے جمعہ تک نور کی برکت پائیں۔'
          : 'Read Surah Al-Kahf today for a light that shines until next Friday.',
      ctaLabel: isUrdu ? 'سورۃ الکہف پڑھیں' : 'Read Surah Al-Kahf',
      onTap: () => _openSurahKahf(context, ref),
    );
  }
}

class _RamadanBanner extends StatelessWidget {
  const _RamadanBanner({required this.isDark, required this.hijri});

  final bool isDark;
  final HijriCalendar hijri;

  @override
  Widget build(BuildContext context) {
    final isUrdu = Localizations.localeOf(context).languageCode == 'ur';
    final dayLabel = hijri.hMonth == 9
        ? (isUrdu ? 'رمضان · دن ${hijri.hDay}' : 'Ramadan · Day ${hijri.hDay}')
        : (isUrdu ? 'ماہِ رمضان المبارک' : 'Blessed Month of Ramadan');

    return _EditorialEventBanner(
      isDark: isDark,
      tone: HubEditorialTone.parchment,
      art: HubEditorialArt.crescent,
      kicker: dayLabel,
      title: isUrdu ? 'رمضان مبارک' : 'Ramadan Mubarak',
      quote: isUrdu
          ? 'رحمت، مغفرت اور قرآن کا بابرکت مہینہ — اپنی عبادات کو تازہ کریں۔'
          : 'A blessed month of mercy, reflection, and daily Quran recitation.',
      ctaLabel: isUrdu ? 'رمضان کیلنڈر دیکھیں' : 'Open Ramadan Calendar',
      onTap: () => Navigator.of(context).pushNamed(AppRoutes.ramadanCalendar),
    );
  }
}

class _EidBanner extends StatelessWidget {
  const _EidBanner({required this.isDark, required this.hijri});

  final bool isDark;
  final HijriCalendar hijri;

  @override
  Widget build(BuildContext context) {
    final isUrdu = Localizations.localeOf(context).languageCode == 'ur';
    final kind = resolveEidKind(hijri);
    final isFitr = kind == EidKind.fitr;

    return _EditorialEventBanner(
      isDark: isDark,
      tone: HubEditorialTone.parchment,
      art: HubEditorialArt.lantern,
      kicker: isFitr
          ? (isUrdu ? 'یکم تا ۳ شوال' : 'Eid al-Fitr')
          : (isUrdu ? '۱۰ تا ۱۳ ذوالحجہ' : 'Eid al-Adha'),
      title: isFitr
          ? (isUrdu ? 'عید الفطر مبارک' : 'Eid al-Fitr Mubarak')
          : (isUrdu ? 'عید الاضحیٰ مبارک' : 'Eid al-Adha Mubarak'),
      quote: isUrdu
          ? 'تکبیرات، عید کی سنتیں اور نمازِ عید گائیڈ کے لیے ٹیپ کریں۔'
          : 'Tap for Eid Takbeerat, morning Sunnahs & the Eid prayer guide.',
      ctaLabel: isUrdu ? 'عید گائیڈ و تکبیرات' : 'Eid Takbeerat & Guide',
      onTap: () => showEidCelebrationSheet(context, kind: kind),
    );
  }
}
