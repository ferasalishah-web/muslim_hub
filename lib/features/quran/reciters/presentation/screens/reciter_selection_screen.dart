import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:muslim_hub/core/components/cards/hub_selection_card.dart';
import 'package:muslim_hub/core/typography/localized_font.dart';
import 'package:muslim_hub/core/components/cards/reciter_avatar.dart';
import 'package:muslim_hub/data/static_data/reciters_list.dart';
import 'package:muslim_hub/data/repositories/reciters_repository.dart';
import 'package:muslim_hub/data/services/reciter_image_service.dart';
import 'package:muslim_hub/core/components/scaffolds/searchable_picker_scaffold.dart';
import 'package:muslim_hub/features/quran/application/quran_audio_controller.dart';
import 'package:muslim_hub/features/quran/presentation/widgets/quran_player_layout.dart';
import 'package:muslim_hub/features/quran/reciters/application/reciter_state_notifier.dart';
import 'package:muslim_hub/features/settings/presentation/widgets/settings_palette.dart';
import 'package:muslim_hub/l10n/app_localization_ext.dart';

/// Screen allowing the user to browse and select their preferred Qur'an reciter.
///
/// Features authentic portrait avatars, dual English + Arabic calligraphy names,
/// instant search filtering, and quiet-luxury card selection styling.
class ReciterSelectionScreen extends ConsumerStatefulWidget {
  const ReciterSelectionScreen({super.key});

  @override
  ConsumerState<ReciterSelectionScreen> createState() =>
      _ReciterSelectionScreenState();
}

class _ReciterSelectionScreenState extends ConsumerState<ReciterSelectionScreen> {
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      ref.read(reciterImageServiceProvider).syncAllRecitersInBackground();
    });
  }

  @override
  Widget build(BuildContext context) {
    final palette = SettingsPalette.of(context);
    final selectedReciter = ref.watch(reciterStateNotifierProvider).reciter;
    final playerVisible = ref.watch(
      quranAudioControllerProvider.select((state) => state.isVisible),
    );
    final isUrdu = Localizations.localeOf(context).languageCode == 'ur';
    final bottomPadding = quranPlayerAwareBottomPadding(
      context,
      playerVisible: playerVisible,
    );

    final isSearching = _searchQuery.trim().isNotEmpty;
    final sortedReciters = [...kAllRecitersList]..sort(
      (a, b) => a.englishName
          .toLowerCase()
          .compareTo(b.englishName.toLowerCase()),
    );

    final filteredReciters = sortedReciters.where((reciter) {
      if (!isSearching) return true;
      final q = _searchQuery.trim().toLowerCase();
      return reciter.englishName.toLowerCase().contains(q) ||
          reciter.name.contains(q) ||
          reciter.identifier.toLowerCase().contains(q);
    }).toList();

    final otherReciters = sortedReciters
        .where((r) => r.identifier != selectedReciter.identifier)
        .toList();

    return SearchablePickerScaffold(
      title: context.loc.chooseReciter,
      searchHint: isUrdu
          ? 'قاری تلاش کریں (انگریزی، عربی)…'
          : 'Search 20+ Reciters (English, Arabic)…',
      palette: palette,
      onQueryChanged: (query) => setState(() => _searchQuery = query),
      child: isSearching
          ? (filteredReciters.isEmpty
              ? SearchablePickerEmptyState(
                  message: context.loc.noResultsFound,
                  palette: palette,
                )
              : ListView.builder(
                  padding: EdgeInsets.fromLTRB(14, 8, 14, bottomPadding),
                  itemCount: filteredReciters.length,
                  itemBuilder: (context, index) {
                    final reciter = filteredReciters[index];
                    final isSelected =
                        reciter.identifier == selectedReciter.identifier;
                    return _buildReciterCard(
                      reciter: reciter,
                      isSelected: isSelected,
                      isRecent: false,
                      isUrdu: isUrdu,
                    );
                  },
                ))
          : ListView(
              padding: EdgeInsets.fromLTRB(14, 8, 14, bottomPadding),
              children: [
                _buildSectionHeader(
                  title: isUrdu ? 'حالیہ' : 'Recent',
                  palette: palette,
                  isUrdu: isUrdu,
                ),
                _buildReciterCard(
                  reciter: selectedReciter,
                  isSelected: true,
                  isRecent: true,
                  isUrdu: isUrdu,
                ),
                _buildSectionHeader(
                  title: isUrdu ? 'تمام قراء' : 'All Reciters (A–Z)',
                  palette: palette,
                  isUrdu: isUrdu,
                  count: otherReciters.length,
                ),
                ...otherReciters.map((reciter) {
                  return _buildReciterCard(
                    reciter: reciter,
                    isSelected: false,
                    isRecent: false,
                    isUrdu: isUrdu,
                  );
                }),
              ],
            ),
    );
  }

  Widget _buildSectionHeader({
    required String title,
    required SettingsPalette palette,
    required bool isUrdu,
    int? count,
  }) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 12, 4, 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            title,
            style: TextStyle(
              fontFamily: isUrdu ? urduFontFamily : latinFontFamily,
              fontSize: 12,
              fontWeight: FontWeight.w700,
              letterSpacing: isUrdu ? 0 : 0.8,
              color: palette.subtitle.withValues(alpha: 0.8),
            ),
          ),
          if (count != null)
            Text(
              '$count',
              style: TextStyle(
                fontFamily: 'Urbanist',
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: palette.subtitle.withValues(alpha: 0.6),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildReciterCard({
    required Reciter reciter,
    required bool isSelected,
    required bool isRecent,
    required bool isUrdu,
  }) {
    return HubSelectionCard(
      key: ValueKey(
        isRecent
            ? 'recent_reciter_${reciter.identifier}'
            : 'reciter_${reciter.identifier}',
      ),
      title: isUrdu ? reciter.name : reciter.englishName,
      titleFontFamily: isUrdu ? arabicFontFamily : latinFontFamily,
      subtitle: isUrdu ? reciter.englishName : reciter.name,
      subtitleFontFamily: isUrdu ? latinFontFamily : arabicFontFamily,
      badge: isRecent
          ? (isUrdu ? 'حالیہ' : 'Recent')
          : '${reciter.bitrate} kbps',
      isSelected: isSelected,
      leading: ReciterAvatar(
        identifier: reciter.identifier,
        imageUrl: reciter.imageUrl,
        assetPath: reciter.assetPath,
        name: reciter.englishName,
        isSelected: isSelected,
      ),
      onTap: () async {
        if (isSelected) return;
        await ref.read(recitersRepoProvider).setReciter(reciter);
        await ref
            .read(quranAudioControllerProvider.notifier)
            .reloadCurrentSelection();
      },
    );
  }
}
