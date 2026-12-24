import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:muslim_hub/core/typography/localized_font.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:muslim_hub/core/di/di_container.dart';
import 'package:muslim_hub/core/navigation/app_routes.dart';
import 'package:muslim_hub/data/models/quran_models.dart';
import 'package:muslim_hub/data/providers/quran_data_provider.dart';
import 'package:muslim_hub/l10n/app_localization_ext.dart';
import 'package:muslim_hub/features/settings/presentation/widgets/settings_palette.dart';
import 'package:muslim_hub/features/quran/presentation/screens/quran_reader_screen.dart';
import 'package:muslim_hub/features/quran/application/quran_audio_controller.dart';
import 'package:muslim_hub/features/quran/presentation/widgets/hub_surah_list_card.dart';
import 'package:muslim_hub/features/quran/presentation/widgets/quran_bookmarks_tab.dart';
import 'package:muslim_hub/features/quran/presentation/widgets/quran_daily_surahs_strip.dart';
import 'package:muslim_hub/features/quran/presentation/widgets/quran_resume_banner_card.dart';
import 'package:muslim_hub/features/quran/presentation/widgets/quran_player_layout.dart';
import 'package:muslim_hub/core/components/center_loading_view.dart';
import 'package:muslim_hub/core/components/hub_app_bar.dart';
import 'package:muslim_hub/core/components/hub_segmented_tab_bar.dart';
import 'package:muslim_hub/core/extensions/number_localization.dart';
import 'package:muslim_hub/features/quran/application/juz_names_provider.dart';
import 'package:muslim_hub/features/quran/application/surah_names_provider.dart';
import 'package:muslim_hub/core/theme/app_colors.dart';
import 'package:muslim_hub/core/utils/test_environment.dart';
import 'package:muslim_hub/core/theme/hub_physics.dart';
import 'package:muslim_hub/core/components/hub_touch_feedback.dart';

import 'package:muslim_hub/features/quran/application/quran_search_provider.dart';

class ReadQuranHomeScreen extends HookConsumerWidget {
  const ReadQuranHomeScreen({
    super.key,
    this.onBack,
    this.initialTabIndex = 0,
  });

  final VoidCallback? onBack;
  final int initialTabIndex;

  EdgeInsets _contentPadding({required bool playerVisible}) {
    return EdgeInsets.fromLTRB(
      12,
      12,
      12,
      navigationScreenPlayerAwareBottomPadding(playerVisible: playerVisible),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final quranDataValue = ref.watch(quranDataProvider);
    final searchState = ref.watch(quranSearchProvider);
    final player = ref.watch(quranAudioControllerProvider);
    final palette = SettingsPalette.of(context);

    return DefaultTabController(
      length: 3,
      initialIndex: initialTabIndex.clamp(0, 2),
      child: Builder(
        builder: (tabCtx) {
          final tabController = DefaultTabController.of(tabCtx);
          return ListenableBuilder(
            listenable: tabController,
            builder: (context, child) {
              final onSubTab = !searchState.isSearchActive && tabController.index != 0;
              return PopScope(
                canPop: !searchState.isSearchActive && !onSubTab,
                onPopInvokedWithResult: (didPop, _) {
                  if (didPop) return;
                  if (searchState.isSearchActive) {
                    ref.read(quranSearchProvider.notifier).toggleSearch();
                  } else if (onSubTab) {
                    tabController.animateTo(0);
                  }
                },
                child: child!,
              );
            },
            child: Scaffold(
        backgroundColor: palette.background,
        appBar: HubAppBar(
          title: searchState.isSearchActive ? '' : context.loc.quran,
          palette: palette,
          showBackButton: onBack != null,
          onBack: onBack,
          titleWidget: searchState.isSearchActive
              ? _buildAppBarSearchField(context, ref, palette)
              : null,
          actions: [
            Padding(
              padding: const EdgeInsetsDirectional.only(end: 2),
              child: IconButton(
                tooltip: searchState.isSearchActive
                    ? MaterialLocalizations.of(context).closeButtonTooltip
                    : context.loc.search,
                onPressed: () =>
                    ref.read(quranSearchProvider.notifier).toggleSearch(),
                icon: Icon(
                  searchState.isSearchActive
                      ? Icons.close_rounded
                      : Icons.search_rounded,
                  size: 23,
                ),
              ),
            ),
          ],
          bottom: searchState.isSearchActive
              ? null
              : PreferredSize(
                  preferredSize: const Size.fromHeight(52),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                    child: Builder(
                      builder: (tabContext) {
                        final controller = DefaultTabController.of(tabContext);
                        return ListenableBuilder(
                          listenable: controller,
                          builder: (_, _) => HubSegmentedTabBar(
                            items: [
                              context.loc.surah,
                              context.loc.juz,
                              context.loc.bookmarks,
                            ],
                            selectedIndex: controller.index,
                            onTabSelected: controller.animateTo,
                          ),
                        );
                      },
                    ),
                  ),
                ),
        ),
        body: quranDataValue.when(
          data: (quranData) {
            if (searchState.isSearchActive) {
              return _buildSurahList(
                context,
                quranData,
                palette,
                ref: ref,
                player: player,
                query: searchState.searchQuery,
              );
            }
            final isUrdu = Localizations.localeOf(context).languageCode == 'ur';
            final resumeSurahNum =
                (player.playbackScope == QuranPlaybackScope.surah &&
                    player.activePlaybackNumber != null)
                ? player.activePlaybackNumber!
                : (quranData.surah.isNotEmpty
                      ? quranData.surah.first.surahNumber
                      : 1);
            final resumeSurah = quranData.surah
                .where((s) => s.surahNumber == resumeSurahNum)
                .firstOrNull;

            void openSurahByNumber(int surahNumber) {
              final target = quranData.surah
                  .where((s) => s.surahNumber == surahNumber)
                  .firstOrNull;
              if (target == null) return;
              di.appRouter.pushNamed(
                AppRoutes.quranDetails,
                arguments: QuranDetailsArgs(
                  SurahQuranDetailArgs(target, quranData.ayahs),
                ),
              );
            }

            return NestedScrollView(
              physics: kHubScrollPhysics,
              headerSliverBuilder: (context, innerBoxIsScrolled) => [
                SliverToBoxAdapter(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (resumeSurah != null) ...[
                        const SizedBox(height: 8),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          child: QuranResumeBannerCard(
                            key: const ValueKey('read-quran-resume-banner'),
                            eyebrow: isUrdu
                                ? 'پڑھنا جاری رکھیں · سورۃ ${resumeSurah.surahNumber.toLocalizedNumber(context)}'
                                : 'Resume Reading · Surah ${resumeSurah.surahNumber}',
                            title: isUrdu
                                ? SurahNamesProvider.getUrduName(
                                    resumeSurah.surahNumber,
                                  )
                                : resumeSurah.englishName,
                            subtitle: isUrdu
                                ? '${resumeSurah.ayahs.length.toLocalizedNumber(context)} آیات'
                                : '${resumeSurah.ayahs.length} Verses',
                            arabicTitle: resumeSurah.name,
                            onTap: () =>
                                openSurahByNumber(resumeSurah.surahNumber),
                          ),
                        ),
                      ],
                      const SizedBox(height: 12),
                      QuranDailySurahsStrip(
                        onSelectSurah: openSurahByNumber,
                      ),
                      const SizedBox(height: 6),
                    ],
                  ),
                ),
              ],
              body: TabBarView(
                children: [
                  _buildSurahList(
                    context,
                    quranData,
                    palette,
                    ref: ref,
                    player: player,
                  ),
                  _buildJuzList(
                    context,
                    quranData,
                    palette,
                    ref: ref,
                    player: player,
                  ),
                  QuranBookmarksTab(
                    quranData: quranData,
                    palette: palette,
                    padding: _contentPadding(playerVisible: player.isVisible),
                  ),
                ],
              ),
            );
          },
          error: (err, trace) => Center(
            child: Text(
              context.loc.errorLoadingQuranData,
              style: TextStyle(color: palette.title),
            ),
          ),
          loading: () => const CenterLoadingView(),
        ),
      ),
          );
        },
      ),
    );
  }

  Widget _buildAppBarSearchField(
    BuildContext context,
    WidgetRef ref,
    SettingsPalette palette,
  ) {
    final isUrdu = Localizations.localeOf(context).languageCode == 'ur';
    return TextField(
      key: const Key('quran-app-bar-search-field'),
      autofocus: true,
      textInputAction: TextInputAction.search,
      onChanged: (value) =>
          ref.read(quranSearchProvider.notifier).updateQuery(value),
      style: TextStyle(
        color: palette.title,
        fontFamily: isUrdu ? urduFontFamily : 'Urbanist',
        fontSize: 16,
        fontWeight: FontWeight.w500,
      ),

      cursorColor: palette.accent,
      decoration: InputDecoration(
        hintText: isUrdu ? 'سورۃ یا سپارہ تلاش کریں' : 'Search Surah or Juz',
        hintStyle: TextStyle(
          color: palette.subtitle,
          fontFamily: isUrdu ? urduFontFamily : 'Urbanist',
          fontSize: 14.5,
          fontWeight: FontWeight.w400,
        ),
        border: InputBorder.none,
        isDense: true,
        contentPadding: const EdgeInsets.symmetric(vertical: 10),
      ),
    );
  }

  Widget _buildSurahList(
    BuildContext context,
    QuranData quranData,
    SettingsPalette palette, {
    required WidgetRef ref,
    required QuranAudioState player,
    String query = '',
  }) {
    final normalizedQuery = query.trim().toLowerCase();
    final surahList = normalizedQuery.isEmpty
        ? quranData.surah
        : quranData.surah.where((surah) {
            return surah.surahNumber.toString() == normalizedQuery ||
                surah.name.contains(normalizedQuery) ||
                surah.englishName.toLowerCase().contains(normalizedQuery) ||
                surah.englishNameTranslation.toLowerCase().contains(
                  normalizedQuery,
                ) ||
                SurahNamesProvider.getUrduName(
                  surah.surahNumber,
                ).contains(normalizedQuery);
          }).toList();
    final isUrdu = Localizations.localeOf(context).languageCode == 'ur';

    return ListView.separated(
      physics: kHubScrollPhysics,
      padding: _contentPadding(playerVisible: player.isVisible),
      itemCount: surahList.length,
      separatorBuilder: (context, index) => const SizedBox(height: 8),
      itemBuilder: (context, index) {
        final surah = surahList[index];
        final isActive =
            player.isVisible &&
            player.playbackScope == QuranPlaybackScope.surah &&
            player.activePlaybackNumber == surah.surahNumber;
        final controller = ref.read(quranAudioControllerProvider.notifier);
        void openSurah() {
          di.appRouter.pushNamed(
            AppRoutes.quranDetails,
            arguments: QuranDetailsArgs(
              SurahQuranDetailArgs(surah, quranData.ayahs),
            ),
          );
        }

        return HubSurahListCard(
          key: ValueKey('read-quran-surah-${surah.surahNumber}'),
          surahNumber: surah.surahNumber,
          title: isUrdu
              ? SurahNamesProvider.getUrduName(surah.surahNumber)
              : surah.englishName,
          meaning: isUrdu
              ? SurahNamesProvider.getUrduMeaning(surah.surahNumber)
              : surah.englishNameTranslation,
          revelationType: surah.revelationType,
          verseCount: surah.ayahs.length,
          arabicName: surah.name,
          isActive: isActive,
          onTap: openSurah,
          trailing: isActive
              ? _QuranActiveTrailingControl(
                  isAudioPlaying: player.isPlaying,
                  isBusy: player.isLoading || player.isBuffering,
                  isPlaybackComplete: player.isPlaybackComplete,
                  canPlayNextSelection: player.canPlayNextSelection,
                  onTap: () {
                    if (player.isPlaybackComplete &&
                        player.canPlayNextSelection) {
                      controller.playNextSelection();
                    } else {
                      controller.togglePlayPause();
                    }
                  },
                )
              : null,
        );
      },
    );
  }

  Widget _buildJuzList(
    BuildContext context,
    QuranData quranData,
    SettingsPalette palette, {
    required WidgetRef ref,
    required QuranAudioState player,
  }) {
    final juzList = Juz.values;
    final isUrdu = Localizations.localeOf(context).languageCode == 'ur';

    return ListView.separated(
      physics: kHubScrollPhysics,
      padding: _contentPadding(playerVisible: player.isVisible),
      itemCount: juzList.length,
      separatorBuilder: (context, index) => const SizedBox(height: 8),
      itemBuilder: (context, index) {
        final juz = juzList[index];
        final isActive =
            player.isVisible &&
            player.playbackScope == QuranPlaybackScope.juz &&
            player.activePlaybackNumber == juz.number;
        final controller = ref.read(quranAudioControllerProvider.notifier);
        return HubSurahListCard(
          key: ValueKey('read-quran-juz-${juz.number}'),
          surahNumber: juz.number,
          title: isUrdu
              ? JuzNamesProvider.getUrduName(juz.number)
              : JuzNamesProvider.getEnglishName(juz.number),
          customSubtitle: isUrdu
              ? JuzNamesProvider.getUrduOrdinalName(juz.number)
              : 'Juz ${juz.number}',
          arabicName: JuzNamesProvider.getArabicName(juz.number),
          isActive: isActive,
          onTap: () => _openJuz(quranData, juz),
          trailing: isActive
              ? _QuranActiveTrailingControl(
                  isAudioPlaying: player.isPlaying,
                  isBusy: player.isLoading || player.isBuffering,
                  isPlaybackComplete: player.isPlaybackComplete,
                  canPlayNextSelection: player.canPlayNextSelection,
                  onTap: () {
                    if (player.isPlaybackComplete &&
                        player.canPlayNextSelection) {
                      controller.playNextSelection();
                    } else {
                      controller.togglePlayPause();
                    }
                  },
                )
              : null,
        );
      },
    );
  }

  void _openJuz(QuranData quranData, Juz juz) {
    di.appRouter.pushNamed(
      AppRoutes.quranDetails,
      arguments: QuranDetailsArgs(JuzQuranDetailArgs(juz, quranData.ayahs)),
    );
  }
}


class _AnimatedPlayingWave extends StatefulWidget {
  const _AnimatedPlayingWave({required this.color});

  final Color color;

  @override
  State<_AnimatedPlayingWave> createState() => _AnimatedPlayingWaveState();
}

class _AnimatedPlayingWaveState extends State<_AnimatedPlayingWave>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 850),
    );
    if (!isTestBinding) _controller.repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      key: const ValueKey('quran_active_playback_wave'),
      width: 24,
      height: 24,
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, child) => CustomPaint(
          painter: _PlayingWavePainter(
            phase: _controller.value,
            color: widget.color,
          ),
        ),
      ),
    );
  }
}

class _PlayingWavePainter extends CustomPainter {
  const _PlayingWavePainter({required this.phase, required this.color});

  final double phase;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    const barCount = 4;
    const barWidth = 3.0;
    final gap = (size.width - (barCount * barWidth)) / (barCount - 1);
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    for (var index = 0; index < barCount; index++) {
      final wave = (math.sin((phase * math.pi * 2) + (index * 1.25)) + 1) / 2;
      final height = 7 + (wave * (size.height - 9));
      final left = index * (barWidth + gap);
      final rect = Rect.fromLTWH(
        left,
        (size.height - height) / 2,
        barWidth,
        height,
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(rect, const Radius.circular(barWidth / 2)),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(_PlayingWavePainter oldDelegate) {
    return oldDelegate.phase != phase || oldDelegate.color != color;
  }
}

class _QuranActiveTrailingControl extends StatelessWidget {
  const _QuranActiveTrailingControl({
    required this.isAudioPlaying,
    required this.isBusy,
    required this.isPlaybackComplete,
    required this.canPlayNextSelection,
    required this.onTap,
  });

  final bool isAudioPlaying;
  final bool isBusy;
  final bool isPlaybackComplete;
  final bool canPlayNextSelection;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final accent = HubColors.accentText(isDark);

    if (isPlaybackComplete && canPlayNextSelection) {
      return HubTouchFeedback(
        key: const ValueKey('quran_index_next_selection_button'),
        onTap: onTap,
        borderRadius: BorderRadius.circular(999),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            color: HubColors.sagePrimary.withValues(alpha: 0.14),
            borderRadius: BorderRadius.circular(999),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                context.loc.next,
                style: TextStyle(
                  fontFamily: localizedFontFamily(context),
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: accent,
                ),
              ),
              const SizedBox(width: 2),
              Icon(Icons.skip_next_rounded, size: 16, color: accent),
            ],
          ),
        ),
      );
    }

    return HubTouchFeedback(
      key: const ValueKey('quran_active_playback_button'),
      onTap: onTap,
      borderRadius: BorderRadius.circular(999),
      child: Container(
        width: 38,
        height: 38,
        decoration: BoxDecoration(
          color: HubColors.sagePrimary.withValues(alpha: 0.14),
          shape: BoxShape.circle,
        ),
        alignment: Alignment.center,
        child: isBusy
            ? SizedBox.square(
                dimension: 16,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: accent,
                ),
              )
            : isAudioPlaying
            ? _AnimatedPlayingWave(color: accent)
            : Icon(Icons.play_arrow_rounded, size: 22, color: accent),
      ),
    );
  }
}
