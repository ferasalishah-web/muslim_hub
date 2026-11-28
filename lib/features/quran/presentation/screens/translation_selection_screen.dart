import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:muslim_hub/core/components/cards/hub_selection_card.dart';
import 'package:muslim_hub/core/components/cards/language_flag_badge.dart';
import 'package:muslim_hub/core/typography/localized_font.dart';
import 'package:muslim_hub/data/models/quran_edition.dart';
import 'package:muslim_hub/core/components/scaffolds/searchable_picker_scaffold.dart';
import 'package:muslim_hub/features/quran/application/quran_view_settings_provider.dart';
import 'package:muslim_hub/features/quran/presentation/widgets/quran_player_layout.dart';
import 'package:muslim_hub/features/settings/presentation/widgets/settings_palette.dart';
import 'package:muslim_hub/l10n/app_localization_ext.dart';

class TranslationSelectionScreen extends StatefulHookConsumerWidget {
  const TranslationSelectionScreen({
    super.key,
    this.selectionOnly = false,
    this.selectedEditionId,
  });

  final bool selectionOnly;
  final String? selectedEditionId;

  @override
  ConsumerState<TranslationSelectionScreen> createState() =>
      _TranslationSelectionScreenState();
}

class _TranslationSelectionScreenState
    extends ConsumerState<TranslationSelectionScreen> {
  String searchQuery = '';

  final Map<String, Map<String, String>> languageInfo = {
    'en': {'name': 'English', 'flag': '🇬🇧'},
    'ar': {'name': 'Arabic', 'flag': '🇸🇦'},
    'ur': {'name': 'Urdu', 'flag': '🇵🇰'},
    'id': {'name': 'Indonesian', 'flag': '🇮🇩'},
    'tr': {'name': 'Turkish', 'flag': '🇹🇷'},
    'fr': {'name': 'French', 'flag': '🇫🇷'},
    'de': {'name': 'German', 'flag': '🇩🇪'},
    'es': {'name': 'Spanish', 'flag': '🇪🇸'},
    'it': {'name': 'Italian', 'flag': '🇮🇹'},
    'pt': {'name': 'Portuguese', 'flag': '🇵🇹'},
    'ru': {'name': 'Russian', 'flag': '🇷🇺'},
    'zh': {'name': 'Chinese', 'flag': '🇨🇳'},
    'ja': {'name': 'Japanese', 'flag': '🇯🇵'},
    'ko': {'name': 'Korean', 'flag': '🇰🇷'},
    'hi': {'name': 'Hindi', 'flag': '🇮🇳'},
    'bn': {'name': 'Bengali', 'flag': '🇧🇩'},
    'ms': {'name': 'Malay', 'flag': '🇲🇾'},
    'fa': {'name': 'Persian', 'flag': '🇮🇷'},
    'uz': {'name': 'Uzbek', 'flag': '🇺🇿'},
    'sq': {'name': 'Albanian', 'flag': '🇦🇱'},
    'az': {'name': 'Azerbaijani', 'flag': '🇦🇿'},
    'bs': {'name': 'Bosnian', 'flag': '🇧🇦'},
    'dv': {'name': 'Divehi', 'flag': '🇲🇻'},
    'ha': {'name': 'Hausa', 'flag': '🇳🇬'},
    'kk': {'name': 'Kazakh', 'flag': '🇰🇿'},
    'ku': {'name': 'Kurdish', 'flag': '🏳️'},
    'ml': {'name': 'Malayalam', 'flag': '🇮🇳'},
    'nl': {'name': 'Dutch', 'flag': '🇳🇱'},
    'pl': {'name': 'Polish', 'flag': '🇵🇱'},
    'ro': {'name': 'Romanian', 'flag': '🇷🇴'},
    'sd': {'name': 'Sindhi', 'flag': '🇵🇰'},
    'so': {'name': 'Somali', 'flag': '🇸🇴'},
    'sw': {'name': 'Swahili', 'flag': '🇰🇪'},
    'ta': {'name': 'Tamil', 'flag': '🇮🇳'},
    'tg': {'name': 'Tajik', 'flag': '🇹🇯'},
    'th': {'name': 'Thai', 'flag': '🇹🇭'},
    'tt': {'name': 'Tatar', 'flag': '🇷🇺'},
    'ug': {'name': 'Uyghur', 'flag': '🇨🇳'},
    'ps': {'name': 'Pashto', 'flag': '🇦🇫'},
  };

  String getLanguageName(String code) =>
      languageInfo[code.toLowerCase()]?['name'] ?? code.toUpperCase();
  String getLanguageFlag(String code) =>
      languageInfo[code.toLowerCase()]?['flag'] ?? '🌐';

  List<QuranEdition> filterEditions(List<QuranEdition> editions, String query) {
    if (query.isEmpty) return editions;
    final lowerQuery = query.toLowerCase();
    return editions
        .where(
          (edition) =>
              edition.name.toLowerCase().contains(lowerQuery) ||
              edition.englishName.toLowerCase().contains(lowerQuery) ||
              edition.identifier.toLowerCase().contains(lowerQuery) ||
              getLanguageName(
                edition.language,
              ).toLowerCase().contains(lowerQuery),
        )
        .toList();
  }

  Map<String, List<QuranEdition>> groupEditionsByLanguage(
    List<QuranEdition> editions,
  ) {
    final groups = <String, List<QuranEdition>>{};
    for (final edition in editions) {
      final lang = edition.language.toLowerCase();
      groups.putIfAbsent(lang, () => []).add(edition);
    }
    return groups;
  }

  @override
  Widget build(BuildContext context) {
    final palette = SettingsPalette.of(context);
    final isUrdu = Localizations.localeOf(context).languageCode == 'ur';
    final editionsAsync = ref.watch(editionsProvider);
    final settings = ref.watch(quranViewSettingsNotifierProvider);
    final bottomPadding = quranPlayerAwareBottomPadding(
      context,
      playerVisible: QuranPlayerVisibility.of(context),
    );

    return SearchablePickerScaffold(
      title: context.loc.selectTranslation,
      searchHint: context.loc.searchTranslations,
      palette: palette,
      onQueryChanged: (value) => setState(() => searchQuery = value),
      child: editionsAsync.when(
        data: (editions) {
          final filteredEditions = filterEditions(editions, searchQuery);
          final groupedEditions = groupEditionsByLanguage(filteredEditions);
          final sortedLanguages = groupedEditions.keys.toList()
            ..sort((a, b) {
              const priority = {'en': 0, 'ur': 1};
              final aPriority = priority[a] ?? 2;
              final bPriority = priority[b] ?? 2;
              if (aPriority != bPriority) {
                return aPriority.compareTo(bPriority);
              }
              return getLanguageName(a).compareTo(getLanguageName(b));
            });

          if (sortedLanguages.isEmpty) {
            return SearchablePickerEmptyState(
              message: context.loc.noResultsFound,
              palette: palette,
            );
          }

          return ListView.builder(
            padding: EdgeInsets.fromLTRB(12, 8, 12, bottomPadding),
            itemCount: sortedLanguages.length,
            itemBuilder: (context, index) {
              final languageCode = sortedLanguages[index];
              final languageEditions = groupedEditions[languageCode]!;

              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(8, 16, 8, 8),
                    child: Row(
                      children: [
                        Text(
                          getLanguageName(languageCode),
                          style: TextStyle(
                            fontFamily: languageCode == 'ur'
                                ? 'Noto Nastaliq Urdu'
                                : 'Urbanist',
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: palette.accent,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          '(${languageEditions.length})',
                          style: TextStyle(
                            fontSize: 12,
                            color: palette.subtitle,
                          ),
                        ),
                      ],
                    ),
                  ),
                  ...languageEditions.map((edition) {
                    final isSelected =
                        (widget.selectedEditionId ??
                            settings.translationEditionId) ==
                        edition.identifier;
                    final flag = getLanguageFlag(edition.language);
                    final langName = getLanguageName(edition.language);

                    return HubSelectionCard(
                      key: ValueKey('edition_${edition.identifier}'),
                      title: isUrdu ? edition.name : edition.englishName,
                      titleFontFamily: edition.language.toLowerCase() == 'ur'
                          ? urduFontFamily
                          : 'Urbanist',
                      subtitle: '$langName • ${edition.format.toUpperCase()}',
                      subtitleFontFamily: 'Urbanist',
                      badge: edition.format.toUpperCase(),
                      isSelected: isSelected,
                      leading: LanguageFlagBadge(
                        flag: flag,
                        languageCode: edition.language,
                        isSelected: isSelected,
                      ),
                      onTap: () {
                        if (widget.selectionOnly) {
                          Navigator.of(context).pop(edition);
                          return;
                        }
                        ref
                            .read(quranViewSettingsNotifierProvider.notifier)
                            .setTranslationEditionId(edition.identifier);
                        Navigator.of(context).pop();
                      },
                    );
                  }),
                ],
              );
            },
          );
        },
        loading: () => SearchablePickerLoadingState(palette: palette),
        error: (_, _) => SearchablePickerErrorState(
          palette: palette,
          message: context.loc.noResultsFound,
          retryLabel: context.loc.retry,
          onRetry: () => ref.invalidate(editionsProvider),
        ),
      ),
    );
  }
}

