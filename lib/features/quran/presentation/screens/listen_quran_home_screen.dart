import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:muslim_hub/core/components/cards/reciter_avatar.dart';
import 'package:muslim_hub/core/components/hub_segmented_tab_bar.dart';
import 'package:muslim_hub/core/design_system/hub_design_system.dart';
import 'package:muslim_hub/core/navigation/hub_page_route.dart';
import 'package:muslim_hub/core/theme/hub_physics.dart';
import 'package:muslim_hub/core/typography/localized_font.dart';
import 'package:muslim_hub/data/models/quran_models.dart';
import 'package:muslim_hub/data/providers/surah_info_provider.dart';
import 'package:muslim_hub/features/quran/application/surah_names_provider.dart';
import 'package:muslim_hub/features/quran/listen/application/listen_quran_controller.dart';
import 'package:muslim_hub/features/quran/listen/data/listen_juz_catalog.dart';
import 'package:muslim_hub/features/quran/listen/data/listen_reciters_catalog.dart';
import 'package:muslim_hub/features/quran/listen/presentation/screens/listen_reciter_selection_screen.dart';
import 'package:muslim_hub/features/quran/listen/presentation/widgets/listen_juz_tile.dart';
import 'package:muslim_hub/features/quran/listen/presentation/widgets/listen_player_dock.dart';
import 'package:muslim_hub/features/quran/listen/presentation/widgets/listen_reciter_hero.dart';
import 'package:muslim_hub/features/quran/listen/presentation/widgets/listen_surah_tile.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';

/// Editorial Listen Quran hub featuring 56+ verified global reciters, full
/// Surah (114) & Juz (30) streaming, and background playback controls.
class ListenQuranHomeScreen extends ConsumerStatefulWidget {
  const ListenQuranHomeScreen(this.surahList, {super.key});

  final List<Surah> surahList;

  @override
  ConsumerState<ListenQuranHomeScreen> createState() =>
      _ListenQuranHomeScreenState();
}

class _ListenQuranHomeScreenState extends ConsumerState<ListenQuranHomeScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _query = '';
  int _selectedTab = 0; // 0 = Surahs, 1 = Juz

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _openReciterScreen() {
    Navigator.of(context).push(
      HubPageRoute<void>(
        transition: HubRouteTransition.sharedAxis,
        builder: (_) => const ListenReciterSelectionScreen(),
      ),
    );
  }

  String _localizedSurahName(SurahInfo info, bool isUrdu) =>
      isUrdu ? SurahNamesProvider.getUrduName(info.number) : info.englishName;

  String _revelationLabel(String type, bool isUrdu) {
    final isMeccan = type.toLowerCase().startsWith('m') &&
        !type.toLowerCase().startsWith('med');
    if (isUrdu) return isMeccan ? 'مکی' : 'مدنی';
    return isMeccan ? 'Meccan' : 'Medinan';
  }

  String _surahRangeForJuz(
    ListenJuzInfo juz,
    List<SurahInfo> infos,
    bool isUrdu,
  ) {
    if (infos.length < 114) {
      return isUrdu
          ? 'سورۃ ${juz.startSurah} تا ${juz.endSurah}'
          : 'Surah ${juz.startSurah} – ${juz.endSurah}';
    }
    final start = _localizedSurahName(infos[juz.startSurah - 1], isUrdu);
    final end = _localizedSurahName(infos[juz.endSurah - 1], isUrdu);
    if (juz.startSurah == juz.endSurah) return start;
    return '$start – $end';
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isUrdu = Localizations.localeOf(context).languageCode == 'ur';
    final surahInfos = ref.watch(surahInfoProvider);
    final reciter = ref.watch(listenSelectedReciterProvider);
    final playerState = ref.watch(listenQuranControllerProvider);
    final controller = ref.read(listenQuranControllerProvider.notifier);

    final q = _query.trim().toLowerCase();

    final filteredSurahs = q.isEmpty
        ? surahInfos
        : surahInfos.where((s) {
            final ur = SurahNamesProvider.getUrduName(s.number);
            return s.englishName.toLowerCase().contains(q) ||
                s.name.contains(q) ||
                ur.contains(q) ||
                '${s.number}' == q;
          }).toList();

    final filteredJuz = q.isEmpty
        ? kListenJuzCatalog
        : kListenJuzCatalog.where((j) {
            return j.nameEn.toLowerCase().contains(q) ||
                j.nameUr.contains(q) ||
                '${j.number}' == q ||
                'juz ${j.number}'.contains(q);
          }).toList();

    final activeSurahNum = playerState.currentSurahNumber ?? 1;
    final activeInfo =
        surahInfos.isNotEmpty && activeSurahNum <= surahInfos.length
        ? surahInfos[activeSurahNum - 1]
        : null;
    final activeTrackTitle = activeInfo != null
        ? '${activeInfo.number}. ${_localizedSurahName(activeInfo, isUrdu)}'
        : (isUrdu ? 'تلاوتِ قرآن' : 'Select a Surah to Listen');

    return Scaffold(
      backgroundColor: HubColors.background(isDark),
      appBar: HubAppBar(
        title: isUrdu ? 'تلاوتِ قرآن' : 'Listen Quran',
        showBackButton: true,
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: HubSpacing.sm),
            child: HubTouchFeedback(
              key: const Key('surah_reciter_picker_button'),
              onTap: _openReciterScreen,
              borderRadius: BorderRadius.circular(19),
              child: Center(
                child: ReciterAvatar(
                  identifier: 'listen_${reciter.id}',
                  imageUrl: reciter.imageUrl,
                  name: reciter.nameEn,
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
            child: CustomScrollView(
              physics: kHubScrollPhysics,
              slivers: [
                // 1. Active Reciter Hero Card -> opens full-screen Choose Reciter
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.only(
                      top: HubSpacing.xs,
                      bottom: HubSpacing.sm,
                    ),
                    child: ListenReciterHero(
                      reciter: reciter,
                      isDark: isDark,
                      isUrdu: isUrdu,
                      onChangeTap: _openReciterScreen,
                    ),
                  ),
                ),

                // 2. Clean Warm Paper Search Bar
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(
                      HubSpacing.lg,
                      0,
                      HubSpacing.lg,
                      HubSpacing.sm,
                    ),
                    child: Container(
                      height: 46,
                      decoration: BoxDecoration(
                        color: HubColors.surface(isDark),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: HubColors.borderSubtle(isDark),
                          width: 1,
                        ),
                      ),
                      child: TextField(
                        controller: _searchController,
                        onChanged: (v) => setState(() => _query = v),
                        textInputAction: TextInputAction.search,
                        style: TextStyle(
                          fontFamily: isUrdu ? urduFontFamily : 'Urbanist',
                          fontSize: 14,
                          color: HubColors.textPrimary(isDark),
                        ),
                        decoration: InputDecoration(
                          hintText: isUrdu
                              ? 'سورت یا پارہ تلاش کریں'
                              : 'Search surah or juz',
                          hintStyle: TextStyle(
                            fontFamily: isUrdu ? urduFontFamily : 'Urbanist',
                            fontSize: 13.5,
                            color: HubColors.textMuted(isDark),
                          ),
                          prefixIcon: Icon(
                            PhosphorIcons.magnifyingGlass,
                            size: 18,
                            color: HubColors.textMuted(isDark),
                          ),
                          suffixIcon: _query.isNotEmpty
                              ? IconButton(
                                  icon: const Icon(
                                    PhosphorIcons.xCircleFill,
                                    size: 18,
                                  ),
                                  color: HubColors.textMuted(isDark),
                                  onPressed: () {
                                    _searchController.clear();
                                    setState(() => _query = '');
                                  },
                                )
                              : null,
                          border: InputBorder.none,
                          contentPadding: const EdgeInsets.symmetric(
                            vertical: 12,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),

                // 3. Surahs / Juz Segmented Switcher
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: HubSpacing.sm),
                    child: HubSegmentedTabBar(
                      margin: const EdgeInsets.symmetric(
                        horizontal: HubSpacing.lg,
                      ),
                      items: [
                        isUrdu ? 'سورتیں (114)' : 'Surahs (114)',
                        isUrdu ? 'پارے (30)' : 'Juz (30)',
                      ],
                      selectedIndex: _selectedTab,
                      onTabSelected: (index) =>
                          setState(() => _selectedTab = index),
                    ),
                  ),
                ),

                // 4. Surah or Juz List
                if (_selectedTab == 0)
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(
                      HubSpacing.lg,
                      0,
                      HubSpacing.lg,
                      HubSpacing.md,
                    ),
                    sliver: SliverList.separated(
                      itemCount: filteredSurahs.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 8),
                      itemBuilder: (context, index) {
                        final info = filteredSurahs[index];
                        final isSelected =
                            playerState.currentSurahNumber == info.number &&
                            playerState.activeJuzNumber == null;
                        return ListenSurahTile(
                          key: ValueKey('listen_surah_${info.number}'),
                          surahNumber: info.number,
                          localizedTitle: _localizedSurahName(info, isUrdu),
                          arabicName: info.name,
                          ayahCount: info.numberOfAyahs,
                          revelationLabel: _revelationLabel(
                            info.revelationType,
                            isUrdu,
                          ),
                          isSelected: isSelected,
                          isPlaying: isSelected && playerState.isPlaying,
                          isBuffering: isSelected && playerState.isBuffering,
                          isDark: isDark,
                          isUrdu: isUrdu,
                          onTap: () => controller.playSurah(info.number),
                        );
                      },
                    ),
                  )
                else
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(
                      HubSpacing.lg,
                      0,
                      HubSpacing.lg,
                      HubSpacing.md,
                    ),
                    sliver: SliverList.separated(
                      itemCount: filteredJuz.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 8),
                      itemBuilder: (context, index) {
                        final juz = filteredJuz[index];
                        final isSelected =
                            playerState.activeJuzNumber == juz.number;
                        return ListenJuzTile(
                          key: ValueKey('listen_juz_${juz.number}'),
                          juz: juz,
                          surahRangeLabel: _surahRangeForJuz(
                            juz,
                            surahInfos,
                            isUrdu,
                          ),
                          isSelected: isSelected,
                          isPlaying: isSelected && playerState.isPlaying,
                          isBuffering: isSelected && playerState.isBuffering,
                          isDark: isDark,
                          isUrdu: isUrdu,
                          onTap: () => controller.playJuz(juz.number),
                        );
                      },
                    ),
                  ),
              ],
            ),
          ),

          // 5. Persistent Warm Paper / Obsidian Player Dock
          ListenPlayerDock(
            state: playerState,
            reciter: reciter,
            trackTitle: activeTrackTitle,
            isDark: isDark,
            isUrdu: isUrdu,
            onTogglePlay: controller.togglePlayPause,
            onSeek: controller.seek,
            onNext: controller.skipNext,
            onPrevious: controller.skipPrevious,
            onCycleSpeed: controller.cycleSpeed,
            onCycleRepeat: controller.cycleRepeatMode,
          ),
        ],
      ),
    );
  }
}
