import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:just_audio/just_audio.dart';
import 'package:muslim_hub/core/components/cards/hub_selection_card.dart';
import 'package:muslim_hub/core/components/cards/reciter_avatar.dart';
import 'package:muslim_hub/core/components/hub_app_bar.dart';
import 'package:muslim_hub/core/components/hub_bottom_sheet.dart';
import 'package:muslim_hub/core/components/hub_card.dart';
import 'package:muslim_hub/core/components/hub_touch_feedback.dart';
import 'package:muslim_hub/core/utils/app_logger.dart';
import 'package:muslim_hub/core/theme/app_colors.dart';
import 'package:muslim_hub/core/theme/hub_physics.dart';
import 'package:muslim_hub/core/theme/hub_spacing.dart';
import 'package:muslim_hub/core/typography/localized_font.dart';
import 'package:muslim_hub/data/models/quran_models.dart';
import 'package:muslim_hub/data/static_data/reciters_list.dart';
import 'package:muslim_hub/data/repositories/reciters_repository.dart';
import 'package:muslim_hub/data/services/reciter_image_service.dart';
import 'package:muslim_hub/features/quran/reciters/application/reciter_state_notifier.dart';
import 'package:muslim_hub/features/settings/presentation/widgets/settings_palette.dart';
import 'package:muslim_hub/l10n/app_localization_ext.dart';

class ListenQuranHomeScreen extends StatefulHookConsumerWidget {
  final List<Surah> surahList;

  const ListenQuranHomeScreen(this.surahList, {super.key});

  @override
  ConsumerState<ListenQuranHomeScreen> createState() =>
      _ListenQuranHomeScreenState();
}

class _ListenQuranHomeScreenState extends ConsumerState<ListenQuranHomeScreen> {
  final audioPlayer = AudioPlayer();

  int? currentIndex;
  bool playing = false;

  StreamSubscription? _audioIndexSubscription;
  StreamSubscription? isPlayingSubscription;

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      ref.read(reciterImageServiceProvider).syncAllRecitersInBackground();
    });

    _audioIndexSubscription = audioPlayer.currentIndexStream.listen((index) {
      if (mounted) setState(() => currentIndex = index);
    });

    isPlayingSubscription = audioPlayer.playingStream.listen((isPlaying) {
      if (mounted) setState(() => playing = isPlaying);
    });

    setAudioSource();
  }

  Future<void> setAudioSource() async {
    try {
      final reciter = await ref.read(recitersRepoProvider).getSurahReciter();
      if (!mounted) return;
      final audioSources = widget.surahList.map((surah) {
        final surahLink = reciter.getSurahLink(surah.surahNumber);
        return AudioSource.uri(Uri.parse(surahLink));
      }).toList();

      if (!mounted) return;
      await audioPlayer.setAudioSources(audioSources);
    } catch (e) {
      if (e.toString().contains('Loading interrupted') || !mounted) {
        return;
      }
      Logger.log('Failed to set audio sources: $e');
    }
  }

  void _openReciterPicker(BuildContext context) {
    final isUrdu = Localizations.localeOf(context).languageCode == 'ur';
    HubBottomSheet.show<void>(
      context: context,
      title: context.loc.chooseReciter,
      subtitle:
          '${SurahReciter.values.length} ${isUrdu ? "قراء" : "Reciters"}',
      child: _SurahReciterPickerContent(
        currentReciter: ref.watch(reciterStateNotifierProvider).surahReciter,
        onSelected: (selected) {
          ref.read(recitersRepoProvider).setSurahReciter(selected);
          setAudioSource();
        },
      ),
    );
  }

  @override
  void dispose() {
    _audioIndexSubscription?.cancel();
    isPlayingSubscription?.cancel();
    audioPlayer.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final surahRecitor = ref.watch(reciterStateNotifierProvider).surahReciter;

    return Scaffold(
      backgroundColor: HubColors.background(isDark),
      appBar: HubAppBar(
        title: context.loc.quran,
        showBackButton: true,
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: HubSpacing.sm),
            child: HubTouchFeedback(
              key: const Key('surah_reciter_picker_button'),
              onTap: () => _openReciterPicker(context),
              borderRadius: BorderRadius.circular(19),
              child: Center(
                child: ReciterAvatar(
                  identifier: surahRecitor.identifier,
                  imageUrl: surahRecitor.image,
                  name: surahRecitor.name,
                  size: 38,
                  borderRadius: 19,
                  isSelected: true,
                ),
              ),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.separated(
              physics: kHubScrollPhysics,
              padding: const EdgeInsets.fromLTRB(
                HubSpacing.lg,
                HubSpacing.xs,
                HubSpacing.lg,
                HubSpacing.md,
              ),
              itemCount: widget.surahList.length,
              separatorBuilder: (_, _) => const SizedBox(height: HubSpacing.xs),
              itemBuilder: (context, index) {
                final surah = widget.surahList[index];
                final selected = currentIndex == index;

                return HubCard(
                  onTap: () {
                    audioPlayer
                        .seek(Duration.zero, index: index)
                        .then((_) => audioPlayer.play());
                  },
                  backgroundColor: selected
                      ? HubColors.sagePrimary.withValues(alpha: isDark ? 0.2 : 0.08)
                      : null,
                  borderColor: selected ? HubColors.sagePrimary : null,
                  padding: const EdgeInsets.symmetric(
                    horizontal: HubSpacing.md,
                    vertical: HubSpacing.sm,
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 34,
                        height: 34,
                        decoration: BoxDecoration(
                          color: selected
                              ? HubColors.sagePrimary
                              : HubColors.surfaceElevated(isDark),
                          borderRadius: BorderRadius.circular(HubSpacing.radiusSm),
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          '${surah.surahNumber}',
                          style: TextStyle(
                            fontFamily: 'Urbanist',
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: selected
                                ? Colors.white
                                : HubColors.textSecondary(isDark),
                          ),
                        ),
                      ),
                      const SizedBox(width: HubSpacing.sm),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              surah.englishName,
                              style: TextStyle(
                                fontFamily: 'Urbanist',
                                fontSize: 15,
                                fontWeight: selected
                                    ? FontWeight.w700
                                    : FontWeight.w600,
                                color: selected
                                    ? HubColors.sagePrimary
                                    : HubColors.textPrimary(isDark),
                              ),
                            ),
                            Text(
                              '${surah.ayahs.length} Ayahs',
                              style: TextStyle(
                                fontFamily: 'Urbanist',
                                fontSize: 12,
                                color: HubColors.textSecondary(isDark),
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (selected && playing) ...[
                        const SpinKitWave(
                          color: HubColors.sagePrimary,
                          size: 16,
                        ),
                        const SizedBox(width: HubSpacing.xs),
                      ],
                      Text(
                        surah.name,
                        textDirection: TextDirection.rtl,
                        style: TextStyle(
                          fontFamily: arabicFontFamily,
                          fontSize: 21,
                          fontWeight: FontWeight.w700,
                          color: selected
                              ? HubColors.sagePrimary
                              : HubColors.textPrimary(isDark),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: HubSpacing.lg,
              vertical: HubSpacing.sm,
            ),
            decoration: BoxDecoration(
              color: HubColors.surface(isDark),
              border: Border(
                top: BorderSide(color: HubColors.borderSubtle(isDark)),
              ),
            ),
            child: SafeArea(
              top: false,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  IconButton.filledTonal(
                    onPressed: () {
                      if (audioPlayer.audioSource != null &&
                          currentIndex != null &&
                          currentIndex! > 0) {
                        audioPlayer.seekToPrevious();
                      }
                    },
                    icon: const Icon(Icons.skip_previous_rounded),
                  ),
                  const SizedBox(width: HubSpacing.md),
                  FilledButton(
                    onPressed: () {
                      if (audioPlayer.audioSource != null) {
                        if (playing) {
                          audioPlayer.pause();
                        } else {
                          audioPlayer.play();
                        }
                      }
                    },
                    style: FilledButton.styleFrom(
                      backgroundColor: HubColors.sagePrimary,
                      foregroundColor: Colors.white,
                      shape: const CircleBorder(),
                      padding: const EdgeInsets.all(14),
                    ),
                    child: Icon(
                      playing ? Icons.pause_rounded : Icons.play_arrow_rounded,
                      size: 26,
                    ),
                  ),
                  const SizedBox(width: HubSpacing.md),
                  IconButton.filledTonal(
                    onPressed: () {
                      if (audioPlayer.audioSource != null &&
                          currentIndex != null &&
                          currentIndex! < widget.surahList.length - 1) {
                        audioPlayer.seekToNext();
                      }
                    },
                    icon: const Icon(Icons.skip_next_rounded),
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

class _SurahReciterPickerContent extends StatefulWidget {
  final SurahReciter currentReciter;
  final ValueChanged<SurahReciter> onSelected;

  const _SurahReciterPickerContent({
    required this.currentReciter,
    required this.onSelected,
  });

  @override
  State<_SurahReciterPickerContent> createState() =>
      _SurahReciterPickerContentState();
}

class _SurahReciterPickerContentState extends State<_SurahReciterPickerContent> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final palette = SettingsPalette.of(context);
    final isUrdu = Localizations.localeOf(context).languageCode == 'ur';

    final filtered = SurahReciter.values.where((r) {
      if (_query.trim().isEmpty) return true;
      final q = _query.trim().toLowerCase();
      return r.name.toLowerCase().contains(q) ||
          r.arabicName.contains(q) ||
          r.identifier.toLowerCase().contains(q);
    }).toList();

    return Padding(
      padding: const EdgeInsets.fromLTRB(
        HubSpacing.lg,
        HubSpacing.sm,
        HubSpacing.lg,
        HubSpacing.lg,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            decoration: BoxDecoration(
              color: HubColors.surfaceElevated(isDark),
              borderRadius: BorderRadius.circular(HubSpacing.radiusPill),
              border: Border.all(color: HubColors.borderSubtle(isDark)),
            ),
            child: TextField(
              onChanged: (val) => setState(() => _query = val),
              style: TextStyle(
                color: palette.title,
                fontFamily: isUrdu ? urduFontFamily : latinFontFamily,
              ),
              decoration: InputDecoration(
                hintText: isUrdu
                    ? 'قاری تلاش کریں (انگریزی، عربی)…'
                    : 'Search reciters (e.g. Arkani, Sudais)…',
                hintStyle: TextStyle(
                  color: HubColors.textMuted(isDark),
                  fontFamily: isUrdu ? urduFontFamily : latinFontFamily,
                  fontSize: 14,
                ),
                prefixIcon: Icon(
                  Icons.search_rounded,
                  color: HubColors.textMuted(isDark),
                  size: 20,
                ),
                border: InputBorder.none,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: HubSpacing.md,
                  vertical: 12,
                ),
              ),
            ),
          ),
          const SizedBox(height: HubSpacing.sm),
          if (filtered.isEmpty)
            Padding(
              padding: const EdgeInsets.all(HubSpacing.xxl),
              child: Text(
                context.loc.noResultsFound,
                style: TextStyle(
                  fontFamily: 'Urbanist',
                  color: HubColors.textSecondary(isDark),
                ),
              ),
            )
          else
            ConstrainedBox(
              constraints: BoxConstraints(
                maxHeight: MediaQuery.sizeOf(context).height * 0.55,
              ),
              child: ListView.builder(
                shrinkWrap: true,
                physics: kHubScrollPhysics,
                itemCount: filtered.length,
                itemBuilder: (context, index) {
                  final reciter = filtered[index];
                  final isSelected =
                      reciter.identifier == widget.currentReciter.identifier;
                  return HubSelectionCard(
                    title: isUrdu ? reciter.arabicName : reciter.name,
                    subtitle: isUrdu ? reciter.name : reciter.arabicName,
                    titleFontFamily: isUrdu ? arabicFontFamily : latinFontFamily,
                    subtitleFontFamily: isUrdu ? latinFontFamily : arabicFontFamily,
                    isSelected: isSelected,
                    leading: ReciterAvatar(
                      identifier: reciter.identifier,
                      imageUrl: reciter.image,
                      name: reciter.name,
                      size: 46,
                      borderRadius: HubSpacing.radiusPill,
                      isSelected: isSelected,
                    ),
                    onTap: () {
                      widget.onSelected(reciter);
                      Navigator.of(context).pop();
                    },
                  );
                },
              ),
            ),
        ],
      ),
    );
  }
}
