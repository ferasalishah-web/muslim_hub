import 'dart:async';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:muslim_hub/core/navigation/analytics_screen_names.dart';
import 'package:muslim_hub/core/navigation/app_routes.dart';
import 'package:muslim_hub/core/storage/app_prefs.dart';
import 'package:muslim_hub/core/typography/app_typography.dart';
import 'package:muslim_hub/core/typography/localized_font.dart';
import 'package:muslim_hub/data/models/quran_models.dart';
import 'package:muslim_hub/data/providers/quran_data_provider.dart';
import 'package:muslim_hub/data/providers/surah_info_provider.dart';
import 'package:muslim_hub/data/repositories/quran_api_repository.dart';
import 'package:muslim_hub/data/services/bookmark_service.dart';
import 'package:muslim_hub/l10n/app_localization_ext.dart';
import 'package:muslim_hub/features/settings/presentation/widgets/settings_palette.dart';
import 'package:muslim_hub/features/quran/application/quran_audio_controller.dart';
import 'package:muslim_hub/features/quran/presentation/screens/quran_navigation_picker_screen.dart';
import 'package:muslim_hub/features/quran/presentation/widgets/quran_player_overlay.dart';
import 'package:muslim_hub/features/quran/presentation/widgets/quran_reader_app_bar_title.dart';
import 'package:muslim_hub/features/quran/application/quran_view_settings.dart';
import 'package:muslim_hub/core/components/hub_app_bar.dart';
import 'package:muslim_hub/core/components/hub_toast.dart';
import 'package:muslim_hub/core/extensions/number_localization.dart';
import 'package:muslim_hub/features/quran/application/juz_names_provider.dart';
import 'package:muslim_hub/features/quran/application/surah_names_provider.dart';
import 'package:muslim_hub/features/quran/presentation/widgets/surah_ornate_header.dart';
import 'package:muslim_hub/features/quran/presentation/widgets/ayah_action_sheet.dart';
import 'package:muslim_hub/core/theme/app_colors.dart';
import 'package:muslim_hub/core/theme/hub_physics.dart';
import 'package:scrollable_positioned_list/scrollable_positioned_list.dart';

TextStyle getTranslationTextStyle(
  QuranViewSettings settings,
  Color color, {
  double? customFontSize,
}) {
  final isUrdu =
      settings.translationEditionId.split('.').first.toLowerCase() == 'ur';
  return TextStyle(
    fontFamily: isUrdu ? 'Noto Nastaliq Urdu' : 'Urbanist',
    fontSize: customFontSize ?? settings.translationFontSize,
    color: color,
    height: 1.55,
  );
}

TextStyle getArabicTextStyle(
  QuranViewSettings settings,
  Color color, {
  double? customFontSize,
}) {
  return TextStyle(
    fontFamily: HubTypography.resolveArabicFontFamily(settings.arabicFontFamily),
    fontSize: customFontSize ?? settings.arabicFontSize,
    color: color,
    height: 1.8,
  );
}

bool isRtlEdition(String editionId) {
  final languageCode = editionId.split('.').first.toLowerCase();
  return rtlLanguages.contains(languageCode);
}

typedef _QuranDetailsPlaybackStatus = ({
  bool isVisible,
  bool isComplete,
  QuranPlaybackScope scope,
  int? scopeNumber,
  int currentIndex,
  int totalAyahs,
  Ayah? currentAyah,
  String surahName,
});

sealed class QuranDetailArgs {
  QuranDetailArgs(this.ayahs, this.initialIndex);

  final List<Ayah> ayahs;
  final int initialIndex;

  String get label;
  String get screenAnalyticsName;
}

class SurahQuranDetailArgs extends QuranDetailArgs {
  SurahQuranDetailArgs(this.surah, List<Ayah> allAyahs)
    : super(
        allAyahs,
        allAyahs.indexWhere(
          (ayah) =>
              ayah.surahNumber == surah.surahNumber && ayah.numberInSurah == 1,
        ),
      );

  final Surah surah;

  @override
  String get label => surah.name;

  @override
  String get screenAnalyticsName => 'surah';
}

class JuzQuranDetailArgs extends QuranDetailArgs {
  JuzQuranDetailArgs(this.juz, List<Ayah> allAyahs)
    : super(allAyahs, allAyahs.indexWhere((ayah) => ayah.juz == juz.number));

  final Juz juz;

  @override
  String get label => juz.startWord;

  @override
  String get screenAnalyticsName => 'juz';
}

class QuranReaderScreen extends ConsumerStatefulWidget {
  const QuranReaderScreen({
    super.key,
    required this.args,
    this.initialAyahNumber,
    this.autoPlay = false,
  });

  final QuranDetailArgs args;
  final int? initialAyahNumber;
  final bool autoPlay;

  @override
  ConsumerState<QuranReaderScreen> createState() => _QuranReaderScreenState();
}

class _QuranReaderScreenState extends ConsumerState<QuranReaderScreen> {
  final ItemScrollController _scrollController = ItemScrollController();
  List<_ReaderItem> _readerItems = const [];
  bool _initialActionScheduled = false;
  late QuranDetailArgs _activeArgs;
  int? _pendingInitialAyahNumber;
  int? _pendingGlobalAyahNumber;
  late bool _autoPlayPending;

  @override
  void initState() {
    super.initState();
    _activeArgs = widget.args;
    _pendingInitialAyahNumber = widget.initialAyahNumber;
    _pendingGlobalAyahNumber = null;
    _autoPlayPending = widget.autoPlay;
  }

  @override
  void didUpdateWidget(covariant QuranReaderScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.args == widget.args &&
        oldWidget.initialAyahNumber == widget.initialAyahNumber) {
      return;
    }
    _activeArgs = widget.args;
    _pendingInitialAyahNumber = widget.initialAyahNumber;
    _pendingGlobalAyahNumber = null;
    _autoPlayPending = widget.autoPlay;
    _initialActionScheduled = false;
  }

  @override
  Widget build(BuildContext context) {
    final palette = SettingsPalette.of(context);
    final surahInfo = ref.watch(surahInfoProvider);
    final settings = ref.watch(quranViewSettingsNotifierProvider);
    ref.listen<int?>(
      quranAudioControllerProvider.select((state) => state.currentAyah?.number),
      (previous, current) {
        if (current == null || previous == current) return;
        if (!ref.read(prefsProvider).isQuranAutoScrollEnabled) return;
        _scrollToAyah(current);
      },
    );
    ref.listen<(QuranPlaybackScope, int?)>(
      quranAudioControllerProvider.select(
        (state) => (state.playbackScope, state.activePlaybackNumber),
      ),
      (previous, current) {
        if (current.$2 == null || previous == current) return;
        unawaited(_followPlaybackSelection(current.$1, current.$2!));
      },
    );
    final playbackStatus = ref.watch(
      quranAudioControllerProvider.select(
        (state) => (
          isVisible: state.isVisible,
          isComplete: state.isPlaybackComplete,
          scope: state.playbackScope,
          scopeNumber: state.activePlaybackNumber,
          currentIndex: state.currentIndex,
          totalAyahs: state.ayahs.length,
          currentAyah: state.currentAyah,
          surahName: state.surahName,
        ),
      ),
    );

    return Scaffold(
      backgroundColor: palette.background,
      appBar: HubAppBar(
        title: _screenTitle(context),
        palette: palette,
        showBackButton: true,
        titleWidget: QuranReaderAppBarTitle(
          title: _screenTitle(context),
          subtitle: _screenSubtitle(context, playbackStatus),
          palette: palette,
          onTap: _openSectionPicker,
        ),
        actions: [
          IconButton(
            key: const ValueKey('quran_ayah_picker_action'),
            tooltip: context.loc.jumpToAyah,
            onPressed: _openAyahPicker,
            icon: const Icon(Icons.format_list_numbered_rounded),
          ),
          IconButton(
            tooltip: context.loc.quranViewSettings,
            onPressed: () =>
                Navigator.of(context).pushNamed(AppRoutes.quranViewSettings),
            icon: const Icon(Icons.tune_rounded),
          ),
        ],
      ),
      body: Builder(
        builder: (context) {
          final infos = surahInfo;
          final items = _buildItems(infos);
          _readerItems = items;
          _scheduleInitialAction(items, infos);
          return LayoutBuilder(
            builder: (context, constraints) {
              return ScrollablePositionedList.builder(
                key: ValueKey(_activeSectionKey),
                itemScrollController: _scrollController,
                physics: kHubScrollPhysics,
                padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
                itemCount: items.length,
                itemBuilder: (context, index) => Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 760),
                    child: _buildItem(items[index], settings, palette),
                  ),
                ),
              );
            },
          );
        },
      ),
      bottomNavigationBar: playbackStatus.isVisible
          ? const QuranMiniPlayer(
              includeBottomSafeArea: true,
              onQuranReaderScreen: true,
            )
          : null,
    );
  }

  String _screenTitle(BuildContext context) {
    final args = _activeArgs;
    final isUrdu = Localizations.localeOf(context).languageCode == 'ur';
    if (args is SurahQuranDetailArgs) {
      final number = args.surah.surahNumber.toLocalizedNumber(context);
      final name = isUrdu
          ? SurahNamesProvider.getUrduName(args.surah.surahNumber)
          : args.surah.englishName;
      return '$number. $name';
    }
    final juz = (args as JuzQuranDetailArgs).juz.number;
    return isUrdu
        ? '${context.loc.juz} ${juz.toLocalizedNumber(context)} • ${JuzNamesProvider.getUrduName(juz)}'
        : 'Juz $juz';
  }

  String _screenSubtitle(
    BuildContext context,
    _QuranDetailsPlaybackStatus playback,
  ) {
    final args = _activeArgs;
    final isUrdu = Localizations.localeOf(context).languageCode == 'ur';
    final currentAyah = playback.currentAyah;
    if (playback.isVisible && !playback.isComplete && currentAyah != null) {
      final isCurrentSelection = switch (args) {
        SurahQuranDetailArgs() =>
          playback.scope == QuranPlaybackScope.surah &&
              playback.scopeNumber == args.surah.surahNumber,
        JuzQuranDetailArgs() =>
          playback.scope == QuranPlaybackScope.juz &&
              playback.scopeNumber == args.juz.number,
      };
      if (isCurrentSelection) {
        if (args is JuzQuranDetailArgs) {
          final current = (playback.currentIndex + 1).toLocalizedNumber(
            context,
          );
          final total = playback.totalAyahs.toLocalizedNumber(context);
          final surahName = isUrdu
              ? SurahNamesProvider.getUrduName(currentAyah.surahNumber)
              : playback.surahName;
          final ayah = currentAyah.numberInSurah.toLocalizedNumber(context);
          return '${context.loc.ayahProgress(current, total)} • $surahName $ayah';
        }
        final current = currentAyah.numberInSurah.toLocalizedNumber(context);
        final total = playback.totalAyahs.toLocalizedNumber(context);
        final juz = currentAyah.juz.toLocalizedNumber(context);
        return '${context.loc.ayahProgress(current, total)} • ${context.loc.juz} $juz';
      }
    }
    if (args is SurahQuranDetailArgs && args.surah.ayahs.isNotEmpty) {
      final juz = args.surah.ayahs.first.juz.toLocalizedNumber(context);
      return '${context.loc.juz} $juz';
    }
    return context.loc.quran;
  }

  List<_ReaderItem> _buildItems(List<SurahInfo> infos) {
    final args = _activeArgs;
    if (args is SurahQuranDetailArgs) {
      final info = _findInfo(infos, args.surah.surahNumber);
      final ayahs = args.ayahs
          .where((ayah) => ayah.surahNumber == args.surah.surahNumber)
          .toList(growable: false);
      return [
        _ReaderItem.header(info),
        ...ayahs.map((ayah) => _ReaderItem.ayah(ayah, info)),
      ];
    }

    final juz = (args as JuzQuranDetailArgs).juz.number;
    final ayahs = args.ayahs
        .where((ayah) => ayah.juz == juz)
        .toList(growable: false);
    final items = <_ReaderItem>[];
    int? previousSurah;
    for (final ayah in ayahs) {
      final info = _findInfo(infos, ayah.surahNumber);
      if (previousSurah != ayah.surahNumber) {
        items.add(_ReaderItem.header(info));
        previousSurah = ayah.surahNumber;
      }
      items.add(_ReaderItem.ayah(ayah, info));
    }
    return items;
  }

  SurahInfo _findInfo(List<SurahInfo> infos, int surahNumber) {
    return infos.firstWhere((info) => info.number == surahNumber);
  }

  void _scheduleInitialAction(List<_ReaderItem> items, List<SurahInfo> infos) {
    if (_initialActionScheduled) return;
    _initialActionScheduled = true;
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;
      final targetAyah = _pendingInitialAyahNumber;
      final targetGlobalAyah = _pendingGlobalAyahNumber;
      if (targetAyah != null || targetGlobalAyah != null) {
        final index = items.indexWhere(
          (item) => targetGlobalAyah != null
              ? item.ayah?.number == targetGlobalAyah
              : item.ayah?.numberInSurah == targetAyah,
        );
        if (index >= 0 && _scrollController.isAttached) {
          _scrollController.jumpTo(index: index, alignment: 0.08);
        }
      }
      if (_autoPlayPending) {
        final firstAyah = items
            .map((item) => item.ayah)
            .whereType<Ayah>()
            .firstOrNull;
        if (firstAyah != null) {
          final info = _findInfo(infos, firstAyah.surahNumber);
          final targetItem = targetAyah == null && targetGlobalAyah == null
              ? firstAyah
              : items
                    .map((item) => item.ayah)
                    .whereType<Ayah>()
                    .firstWhere(
                      (ayah) => targetGlobalAyah != null
                          ? ayah.number == targetGlobalAyah
                          : ayah.numberInSurah == targetAyah,
                      orElse: () => firstAyah,
                    );
          await _playFrom(info, targetItem);
        }
      }
      _pendingInitialAyahNumber = null;
      _pendingGlobalAyahNumber = null;
      _autoPlayPending = false;
    });
  }

  void _scrollToAyah(int globalAyahNumber) {
    final index = _readerItems.indexWhere(
      (item) => item.ayah?.number == globalAyahNumber,
    );
    if (index < 0) return;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_scrollController.isAttached) return;
      _scrollController.scrollTo(
        index: index,
        alignment: 0.12,
        duration: const Duration(milliseconds: 380),
        curve: Curves.easeOutCubic,
      );
    });
  }

  Widget _buildItem(
    _ReaderItem item,
    QuranViewSettings settings,
    SettingsPalette palette,
  ) {
    if (item.isHeader) {
      final isSurahPlaying = ref.watch(
        quranAudioControllerProvider.select(
          (s) =>
              s.isPlaying &&
              s.playbackScope == QuranPlaybackScope.surah &&
              s.activePlaybackNumber == item.info.number,
        ),
      );
      return Padding(
        padding: const EdgeInsets.only(bottom: 24),
        child: SurahOrnateHeader(
          info: item.info,
          isPlaying: isSurahPlaying,
          onPlay: () {
            if (isSurahPlaying) {
              ref.read(quranAudioControllerProvider.notifier).togglePlayPause();
            } else {
              _playFrom(
                item.info,
                _readerItems
                    .map((readerItem) => readerItem.ayah)
                    .whereType<Ayah>()
                    .firstWhere((ayah) => ayah.surahNumber == item.info.number),
              );
            }
          },
        ),
      );
    }
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: _AyahCard(
        ayah: item.ayah!,
        info: item.info,
        settings: settings,
        palette: palette,
        onPlay: () => _playFrom(item.info, item.ayah!),
      ),
    );
  }

  Future<void> _playFrom(SurahInfo info, Ayah startAyah) async {
    final controller = ref.read(quranAudioControllerProvider.notifier);
    try {
      final args = _activeArgs;
      if (args is JuzQuranDetailArgs) {
        await controller.playJuz(
          juzNumber: args.juz.number,
          startAyahGlobalNumber: startAyah.number,
        );
      } else {
        final surahAyahs = args.ayahs
            .where((ayah) => ayah.surahNumber == info.number)
            .toList(growable: false);
        await controller.playSurah(
          surahNumber: info.number,
          surahName: info.englishName,
          surahArabicName: info.name,
          ayahs: surahAyahs,
          startAyahNumber: startAyah.numberInSurah,
        );
      }
    } catch (_) {
      if (!mounted) return;
      showHubToast(
        context,
        'Unable to play Quran audio right now.',
        type: HubToastType.error,
      );
    }
  }

  Future<void> _followPlaybackSelection(
    QuranPlaybackScope scope,
    int number,
  ) async {
    final currentNumber = switch (_activeArgs) {
      SurahQuranDetailArgs(:final surah) => surah.surahNumber,
      JuzQuranDetailArgs(:final juz) => juz.number,
    };
    final currentScope = _activeArgs is JuzQuranDetailArgs
        ? QuranPlaybackScope.juz
        : QuranPlaybackScope.surah;
    if (scope == currentScope && number == currentNumber) return;

    try {
      final data = await ref.read(quranDataProvider.future);
      if (!mounted) return;
      final nextArgs = scope == QuranPlaybackScope.juz
          ? JuzQuranDetailArgs(Juz.values[number - 1], data.ayahs)
          : SurahQuranDetailArgs(
              data.surah.firstWhere((surah) => surah.surahNumber == number),
              data.ayahs,
            );
      _setActiveArgs(nextArgs);
    } catch (_) {
      // Keep the currently rendered section if Quran data is unavailable.
    }
  }

  Future<void> _openSectionPicker() async {
    final scope = _activeArgs is JuzQuranDetailArgs
        ? QuranPlaybackScope.juz
        : QuranPlaybackScope.surah;
    final currentNumber = switch (_activeArgs) {
      SurahQuranDetailArgs(:final surah) => surah.surahNumber,
      JuzQuranDetailArgs(:final juz) => juz.number,
    };
    final selection = await Navigator.of(context).push<QuranSectionSelection>(
      MaterialPageRoute(
        settings: const RouteSettings(
          name: AnalyticsScreenNames.quranSectionPicker,
        ),
        builder: (_) => QuranSectionPickerScreen(
          scope: scope,
          currentNumber: currentNumber,
        ),
      ),
    );
    if (selection == null || !mounted) return;

    try {
      final data = await ref.read(quranDataProvider.future);
      if (!mounted) return;
      final nextArgs = selection.scope == QuranPlaybackScope.juz
          ? JuzQuranDetailArgs(Juz.values[selection.number - 1], data.ayahs)
          : SurahQuranDetailArgs(
              data.surah.firstWhere(
                (surah) => surah.surahNumber == selection.number,
              ),
              data.ayahs,
            );
      _setActiveArgs(nextArgs);
    } catch (_) {
      _showLoadError();
    }
  }

  Future<void> _openAyahPicker() async {
    final ayahs = _activeSectionAyahs;
    if (ayahs.isEmpty) return;
    final selectedAyah = await Navigator.of(context).push<Ayah>(
      MaterialPageRoute(
        settings: const RouteSettings(
          name: AnalyticsScreenNames.quranAyahPicker,
        ),
        builder: (_) =>
            QuranAyahPickerScreen(ayahs: ayahs, title: context.loc.jumpToAyah),
      ),
    );
    if (selectedAyah == null || !mounted) return;
    _scrollToAyah(selectedAyah.number);
    final player = ref.read(quranAudioControllerProvider);
    if (!player.isPlaying) return;
    final info = _readerItems
        .firstWhere((item) => item.ayah?.number == selectedAyah.number)
        .info;
    await _playFrom(info, selectedAyah);
  }

  List<Ayah> get _activeSectionAyahs {
    return _sectionAyahs(_activeArgs);
  }

  void _setActiveArgs(QuranDetailArgs args) {
    final firstAyah = _sectionAyahs(args).firstOrNull;
    setState(() {
      _activeArgs = args;
      _readerItems = const [];
      _pendingInitialAyahNumber = null;
      _pendingGlobalAyahNumber = firstAyah?.number;
      _autoPlayPending = false;
      _initialActionScheduled = false;
    });
  }

  String get _activeSectionKey => switch (_activeArgs) {
    SurahQuranDetailArgs(:final surah) => 'surah-${surah.surahNumber}',
    JuzQuranDetailArgs(:final juz) => 'juz-${juz.number}',
  };

  List<Ayah> _sectionAyahs(QuranDetailArgs args) {
    if (args is SurahQuranDetailArgs) {
      return args.ayahs
          .where((ayah) => ayah.surahNumber == args.surah.surahNumber)
          .toList(growable: false);
    }
    final juzNumber = (args as JuzQuranDetailArgs).juz.number;
    return args.ayahs
        .where((ayah) => ayah.juz == juzNumber)
        .toList(growable: false);
  }

  void _showLoadError() {
    showHubToast(
      context,
      'Unable to load Quran sections.',
      type: HubToastType.error,
    );
  }
}

class _AyahCard extends ConsumerWidget {
  const _AyahCard({
    required this.ayah,
    required this.info,
    required this.settings,
    required this.palette,
    required this.onPlay,
  });

  final Ayah ayah;
  final SurahInfo info;
  final QuranViewSettings settings;
  final SettingsPalette palette;
  final VoidCallback onPlay;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final player = ref.watch(quranAudioControllerProvider);
    final isCurrent = player.currentAyah?.number == ayah.number;
    final bookmarkService = ref.watch(bookmarkServiceProvider);
    ref.watch(bookmarksStateProvider);
    final isBookmarked = bookmarkService.isBookmarked(
      ayah.surahNumber,
      ayah.numberInSurah,
    );
    final translation = ref.watch(
      quranEditionTextProvider((
        type: QuranFetchType.surah,
        number: ayah.surahNumber,
        editionId: settings.translationEditionId,
      )),
    );
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardColor = isCurrent
        ? (isDark ? const Color(0xFF132820) : const Color(0xFFF0FDF4))
        : palette.card;
    final isUrdu = Localizations.localeOf(context).languageCode == 'ur';
    final reference = isUrdu
        ? 'القرآن ${ayah.surahNumber.toLocalizedNumber(context)}:${ayah.numberInSurah.toLocalizedNumber(context)}'
        : '${ayah.surahNumber}:${ayah.numberInSurah}';

    return GestureDetector(
      onLongPress: () {
        showAyahActionSheet(
          context: context,
          ayah: ayah,
          info: info,
          translationText: translation.asData?.value[ayah.number],
          isBookmarked: isBookmarked,
          onToggleBookmark: () => bookmarkService.toggleBookmark(
            ayah.surahNumber,
            ayah.numberInSurah,
          ),
          onPlay: onPlay,
        );
      },
      onTap: isCurrent && player.isPlaying
          ? ref.read(quranAudioControllerProvider.notifier).togglePlayPause
          : onPlay,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        decoration: BoxDecoration(
          color: cardColor,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isCurrent
                ? HubColors.sagePrimary.withValues(alpha: 0.7)
                : HubColors.borderSubtle(isDark),
            width: isCurrent ? 1.5 : 1,
          ),
          boxShadow: isCurrent
              ? [
                  BoxShadow(
                    color: HubColors.sagePrimary.withValues(
                      alpha: isDark ? 0.2 : 0.1,
                    ),
                    blurRadius: 12,
                    offset: const Offset(0, 3),
                  ),
                ]
              : null,
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.all(14),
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
                          color: isCurrent
                              ? HubColors.sagePrimary
                              : HubColors.sagePrimary.withValues(
                                  alpha: isDark ? 0.2 : 0.1,
                                ),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          reference,
                          style: TextStyle(
                            color: isCurrent
                                ? Colors.white
                                : HubColors.sagePrimary,
                            fontFamily: isUrdu
                                ? 'Noto Nastaliq Urdu'
                                : 'Urbanist',
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      const Spacer(),
                      if (isCurrent)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 2.5,
                          ),
                          decoration: BoxDecoration(
                            color: HubColors.sagePrimary.withValues(
                              alpha: 0.15,
                            ),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                width: 6,
                                height: 6,
                                decoration: BoxDecoration(
                                  color: HubColors.accentText(isDark),
                                  shape: BoxShape.circle,
                                ),
                              ),
                              const SizedBox(width: 5),
                              Text(
                                player.isPlaying
                                    ? context.loc.playing
                                    : context.loc.paused,
                                style: TextStyle(
                                  color: HubColors.accentText(isDark),
                                  fontFamily: localizedFontFamily(context),
                                  fontWeight: FontWeight.w700,
                                  fontSize: 11,
                                ),
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  MediaQuery.withNoTextScaling(
                    child: Directionality(
                      textDirection: TextDirection.rtl,
                      child: Text(
                        _displayArabicText(context, ayah),
                        textAlign: TextAlign.right,
                        style: getArabicTextStyle(settings, palette.title),
                      ),
                    ),
                  ),
                  if (settings.showTranslation) ...[
                    const SizedBox(height: 10),
                    translation.when(
                      data: (values) {
                        final value = values[ayah.number];
                        if (value == null || value.isEmpty) {
                          return const SizedBox.shrink();
                        }
                        final rtl = isRtlEdition(settings.translationEditionId);
                        return MediaQuery.withNoTextScaling(
                          child: Directionality(
                            textDirection: rtl
                                ? TextDirection.rtl
                                : TextDirection.ltr,
                            child: Text(
                              value,
                              textAlign: rtl ? TextAlign.right : TextAlign.left,
                              style: getTranslationTextStyle(
                                settings,
                                palette.subtitle,
                              ),
                            ),
                          ),
                        );
                      },
                      loading: () => LinearProgressIndicator(
                        minHeight: 2,
                        color: HubColors.sagePrimary,
                        backgroundColor: HubColors.sagePrimary.withValues(
                          alpha: 0.2,
                        ),
                      ),
                      error: (_, _) => const SizedBox.shrink(),
                    ),
                  ],
                ],
              ),
            ),
            Divider(height: 1, color: HubColors.borderSubtle(isDark)),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              child: Row(
                children: [
                  IconButton(
                    tooltip: context.loc.playFromAyah,
                    onPressed: isCurrent && player.isPlaying
                        ? ref
                              .read(quranAudioControllerProvider.notifier)
                              .togglePlayPause
                        : onPlay,
                    icon: Icon(
                      isCurrent && player.isPlaying
                          ? CupertinoIcons.pause_fill
                          : CupertinoIcons.play_fill,
                      size: 20,
                      color: isCurrent ? HubColors.sagePrimary : palette.title,
                    ),
                  ),
                  IconButton(
                    tooltip: isBookmarked
                        ? context.loc.removeBookmark
                        : context.loc.bookmarkAyah,
                    onPressed: () => bookmarkService.toggleBookmark(
                      ayah.surahNumber,
                      ayah.numberInSurah,
                    ),
                    icon: Icon(
                      isBookmarked
                          ? CupertinoIcons.bookmark_fill
                          : CupertinoIcons.bookmark,
                      size: 20,
                      color: isBookmarked
                          ? HubColors.sagePrimary
                          : palette.subtitle,
                    ),
                  ),
                  IconButton(
                    tooltip: context.loc.shareAyah,
                    onPressed: () => Navigator.of(context).pushNamed(
                      AppRoutes.ayahPictureMaker,
                      arguments: SacredShareStudioArgs.ayah(
                        surahNumber: ayah.surahNumber,
                        ayahNumber: ayah.numberInSurah,
                      ),
                    ),
                    icon: Icon(
                      CupertinoIcons.share,
                      size: 20,
                      color: palette.subtitle,
                    ),
                  ),
                  const Spacer(),
                  IconButton(
                    tooltip: 'More actions',
                    onPressed: () {
                      showAyahActionSheet(
                        context: context,
                        ayah: ayah,
                        info: info,
                        translationText: translation.asData?.value[ayah.number],
                        isBookmarked: isBookmarked,
                        onToggleBookmark: () => bookmarkService.toggleBookmark(
                          ayah.surahNumber,
                          ayah.numberInSurah,
                        ),
                        onPlay: onPlay,
                      );
                    },
                    icon: Icon(
                      CupertinoIcons.ellipsis,
                      size: 20,
                      color: palette.subtitle,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _displayArabicText(BuildContext context, Ayah ayah) {
    String text = ayah.text;
    if (ayah.surahNumber != 1 && ayah.numberInSurah == 1) {
      const bismillah = 'بِسْمِ ٱللَّهِ ٱلرَّحْمَٰنِ ٱلرَّحِيمِ';
      text = text.replaceFirst(bismillah, '').trim();
    }
    final verseNum = ayah.numberInSurah.toLocalizedNumber(context);
    return '$text ﴿$verseNum﴾';
  }
}

class _ReaderItem {
  const _ReaderItem.header(this.info) : ayah = null;
  const _ReaderItem.ayah(this.ayah, this.info);

  final Ayah? ayah;
  final SurahInfo info;

  bool get isHeader => ayah == null;
}
