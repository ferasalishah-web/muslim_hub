import 'package:flutter/material.dart';
import 'package:muslim_hub/core/components/motion/hub_audio_equalizer.dart';
import 'package:muslim_hub/core/design_system/hub_design_system.dart';
import 'package:muslim_hub/core/typography/localized_font.dart';
import 'package:muslim_hub/features/quran/presentation/widgets/hub_surah_list_card.dart';

/// Reusable Surah card for Listen Quran — directly clones [HubSurahListCard]
/// (Golden 8-Point Rub-el-Hizb star emblem + IBM Plex Sans Arabic calligraphy)
/// with live Antique Gold equalizer / buffering indicator when active.
class ListenSurahTile extends StatelessWidget {
  const ListenSurahTile({
    super.key,
    required this.surahNumber,
    required this.localizedTitle,
    required this.arabicName,
    required this.ayahCount,
    required this.revelationLabel,
    required this.isSelected,
    required this.isPlaying,
    required this.isBuffering,
    required this.isDark,
    required this.isUrdu,
    required this.onTap,
  });

  final int surahNumber;
  final String localizedTitle;
  final String arabicName;
  final int ayahCount;
  final String revelationLabel;
  final bool isSelected;
  final bool isPlaying;
  final bool isBuffering;
  final bool isDark;
  final bool isUrdu;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final gold = HubColors.goldIcon(isDark);

    return HubSurahListCard(
      surahNumber: surahNumber,
      title: localizedTitle,
      revelationType: revelationLabel,
      verseCount: ayahCount,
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
                    arabicName.trim().replaceFirst(
                      RegExp(
                        r'^س[\u064B-\u065F\u0670]*و[\u064B-\u065F\u0670]*ر[\u064B-\u065F\u0670]*ة[\u064B-\u065F\u0670]*\s+',
                      ),
                      '',
                    ),
                    style: TextStyle(
                      fontFamily: urduFontFamily,
                      fontSize: 19,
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
