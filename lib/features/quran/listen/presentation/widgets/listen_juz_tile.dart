import 'package:flutter/material.dart';
import 'package:muslim_hub/core/components/motion/hub_audio_equalizer.dart';
import 'package:muslim_hub/core/design_system/hub_design_system.dart';
import 'package:muslim_hub/core/typography/localized_font.dart';
import 'package:muslim_hub/features/quran/application/juz_names_provider.dart';
import 'package:muslim_hub/features/quran/listen/data/listen_juz_catalog.dart';
import 'package:muslim_hub/features/quran/presentation/widgets/hub_surah_list_card.dart';

/// Reusable Juz card for Listen Quran — directly clones [HubSurahListCard]
/// (matching Quran Reader & Hafizi Quran Index with the Golden Rub-el-Hizb
/// star emblem and Arabic Juz calligraphy) plus live playback indicator.
class ListenJuzTile extends StatelessWidget {
  const ListenJuzTile({
    super.key,
    required this.juz,
    required this.surahRangeLabel,
    required this.isSelected,
    required this.isPlaying,
    required this.isBuffering,
    required this.isDark,
    required this.isUrdu,
    required this.onTap,
  });

  final ListenJuzInfo juz;
  final String surahRangeLabel;
  final bool isSelected;
  final bool isPlaying;
  final bool isBuffering;
  final bool isDark;
  final bool isUrdu;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final gold = HubColors.goldIcon(isDark);
    final arabicName = JuzNamesProvider.getArabicName(juz.number);
    final title = isUrdu
        ? JuzNamesProvider.getUrduName(juz.number)
        : JuzNamesProvider.getEnglishName(juz.number);
    final subtitle = isUrdu
        ? '${JuzNamesProvider.getUrduOrdinalName(juz.number)} · $surahRangeLabel'
        : 'Juz ${juz.number} · $surahRangeLabel';

    return HubSurahListCard(
      surahNumber: juz.number,
      title: title,
      customSubtitle: subtitle,
      arabicName: arabicName,
      isActive: isSelected,
      onTap: onTap,
      trailing: isSelected
          ? Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (isBuffering)
                  SizedBox(
                    width: 15,
                    height: 15,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: gold,
                    ),
                  )
                else
                  HubAudioEqualizer(
                    isPlaying: isPlaying,
                    color: gold,
                    size: 14,
                  ),
                const SizedBox(width: 8),
                Directionality(
                  textDirection: TextDirection.rtl,
                  child: Text(
                    arabicName,
                    style: TextStyle(
                      fontFamily: urduFontFamily,
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      color: gold,
                      height: 1.35,
                    ),
                  ),
                ),
              ],
            )
          : null,
    );
  }
}
