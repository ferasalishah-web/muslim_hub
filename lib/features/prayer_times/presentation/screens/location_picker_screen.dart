import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:muslim_hub/core/components/scaffolds/searchable_picker_scaffold.dart';
import 'package:muslim_hub/core/design_system/hub_design_system.dart';
import 'package:muslim_hub/core/typography/localized_font.dart';
import 'package:muslim_hub/data/services/country_city_service.dart';
import 'package:muslim_hub/features/quran/presentation/widgets/quran_player_layout.dart';
import 'package:muslim_hub/features/settings/presentation/widgets/settings_palette.dart';
import 'package:muslim_hub/l10n/app_localization_ext.dart';

class CountryPickerScreen extends ConsumerStatefulWidget {
  const CountryPickerScreen({
    super.key,
    this.selectedCountryCode,
    this.selectedCountryName,
  });

  final String? selectedCountryCode;
  final String? selectedCountryName;

  @override
  ConsumerState<CountryPickerScreen> createState() =>
      _CountryPickerScreenState();
}

class _CountryPickerScreenState extends ConsumerState<CountryPickerScreen> {
  static const List<String> _popularCodes = [
    'PK',
    'SA',
    'AE',
    'GB',
    'US',
    'IN',
    'TR',
    'ID',
  ];

  String _query = '';

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isUrdu = Localizations.localeOf(context).languageCode == 'ur';
    final palette = SettingsPalette.of(context);
    final countries = ref.watch(countriesProvider);
    final bottomPadding = quranPlayerAwareBottomPadding(
      context,
      playerVisible: QuranPlayerVisibility.of(context),
    );

    return SearchablePickerScaffold(
      title: context.loc.selectCountry,
      searchHint: context.loc.search,
      palette: palette,
      onQueryChanged: (value) => setState(() => _query = value),
      child: countries.when(
        data: (values) {
          final filtered = values.where(_matchesQuery).toList();
          if (filtered.isEmpty) {
            return SearchablePickerEmptyState(
              message: context.loc.noResultsFound,
              palette: palette,
            );
          }

          final showPopular = _query.trim().isEmpty;
          final popular = showPopular
              ? _popularCodes
                  .map(
                    (code) => values.cast<CountryOption?>().firstWhere(
                      (c) => c?.code == code,
                      orElse: () => null,
                    ),
                  )
                  .whereType<CountryOption>()
                  .toList()
              : const <CountryOption>[];

          return ListView.builder(
            padding: EdgeInsets.fromLTRB(16, 4, 16, bottomPadding),
            itemCount: filtered.length + (popular.isNotEmpty ? 1 : 0),
            itemBuilder: (context, index) {
              if (popular.isNotEmpty && index == 0) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: 14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(bottom: 8, left: 2),
                        child: Text(
                          isUrdu ? 'مقبول ممالک' : 'Popular',
                          style: TextStyle(
                            color: palette.subtitle,
                            fontFamily: localizedFontFamily(context),
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          for (final country in popular)
                            _PopularCountryChip(
                              country: country,
                              selected: _isSelected(country),
                              isDark: isDark,
                              onTap: () => Navigator.of(context).pop(country),
                            ),
                        ],
                      ),
                    ],
                  ),
                );
              }

              final country = filtered[index - (popular.isNotEmpty ? 1 : 0)];
              return SearchablePickerRow(
                title: country.name,
                trailingTag: country.code,
                leading: _FlagBadge(
                  emoji: country.emoji,
                  code: country.code,
                  isDark: isDark,
                ),
                selected: _isSelected(country),
                palette: palette,
                onTap: () => Navigator.of(context).pop(country),
              );
            },
          );
        },
        loading: () => SearchablePickerLoadingState(palette: palette),
        error: (error, stackTrace) => SearchablePickerErrorState(
          palette: palette,
          message: context.loc.locationDataLoadError,
          retryLabel: context.loc.retry,
          onRetry: () => ref.invalidate(countriesProvider),
        ),
      ),
    );
  }

  bool _matchesQuery(CountryOption country) {
    final query = _query.trim().toLowerCase();
    return query.isEmpty ||
        country.name.toLowerCase().contains(query) ||
        country.code.toLowerCase().contains(query);
  }

  bool _isSelected(CountryOption country) {
    final selectedCode = widget.selectedCountryCode?.trim().toUpperCase();
    if (selectedCode != null && selectedCode.isNotEmpty) {
      return country.code == selectedCode;
    }

    final selectedName = widget.selectedCountryName?.trim().toLowerCase();
    return selectedName != null &&
        selectedName.isNotEmpty &&
        country.name.toLowerCase() == selectedName;
  }
}

class _PopularCountryChip extends StatelessWidget {
  const _PopularCountryChip({
    required this.country,
    required this.selected,
    required this.isDark,
    required this.onTap,
  });

  final CountryOption country;
  final bool selected;
  final bool isDark;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return HubTouchFeedback(
      onTap: onTap,
      borderRadius: BorderRadius.circular(999),
      scaleFactor: 0.96,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
        decoration: BoxDecoration(
          color: selected
              ? (isDark ? const Color(0xFF221F1A) : const Color(0xFFF5EFE4))
              : HubColors.surface(isDark),
          borderRadius: BorderRadius.circular(999),
          border: Border.all(
            color: selected
                ? HubColors.goldAccent.withValues(alpha: 0.45)
                : HubColors.borderSubtle(isDark),
            width: 0.9,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (country.emoji.isNotEmpty) ...[
              Text(country.emoji, style: const TextStyle(fontSize: 14)),
              const SizedBox(width: 6),
            ],
            Text(
              country.name,
              style: TextStyle(
                color: HubColors.textPrimary(isDark),
                fontFamily: 'Urbanist',
                fontSize: 12.5,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FlagBadge extends StatelessWidget {
  const _FlagBadge({
    required this.emoji,
    required this.code,
    required this.isDark,
  });

  final String emoji;
  final String code;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 36,
      height: 36,
      decoration: BoxDecoration(
        color: HubDesignTokens.linenSurface(isDark),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: HubColors.borderSubtle(isDark),
          width: 0.8,
        ),
      ),
      alignment: Alignment.center,
      child: emoji.isNotEmpty
          ? Text(emoji, style: const TextStyle(fontSize: 18))
          : Text(
              code,
              style: TextStyle(
                color: HubColors.textSecondary(isDark),
                fontFamily: 'Urbanist',
                fontSize: 11,
                fontWeight: FontWeight.w700,
              ),
            ),
    );
  }
}

class CityPickerScreen extends ConsumerStatefulWidget {
  const CityPickerScreen({super.key, required this.country, this.selectedCity});

  final CountryOption country;
  final String? selectedCity;

  @override
  ConsumerState<CityPickerScreen> createState() => _CityPickerScreenState();
}

class _CityPickerScreenState extends ConsumerState<CityPickerScreen> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final palette = SettingsPalette.of(context);
    final cities = ref.watch(citiesProvider(widget.country.code));
    final bottomPadding = quranPlayerAwareBottomPadding(
      context,
      playerVisible: QuranPlayerVisibility.of(context),
    );

    return SearchablePickerScaffold(
      title: context.loc.selectCity,
      searchHint: context.loc.search,
      palette: palette,
      onQueryChanged: (value) => setState(() => _query = value),
      child: cities.when(
        data: (values) {
          final availableCities = _includeSelectedCity(values);
          final filtered = availableCities.where(_matchesQuery).toList();
          if (filtered.isEmpty) {
            return SearchablePickerEmptyState(
              message: context.loc.noResultsFound,
              palette: palette,
            );
          }

          return ListView.builder(
            padding: EdgeInsets.fromLTRB(16, 4, 16, bottomPadding),
            itemCount: filtered.length,
            itemBuilder: (context, index) {
              final city = filtered[index];
              return SearchablePickerRow(
                title: city,
                leading: const HubIconBadge(
                  icon: HubIcons.location,
                  size: 36,
                  iconSize: 17,
                  borderRadius: 10,
                ),
                selected:
                    city.toLowerCase() == widget.selectedCity?.toLowerCase(),
                palette: palette,
                onTap: () => Navigator.of(context).pop(city),
              );
            },
          );
        },
        loading: () => SearchablePickerLoadingState(palette: palette),
        error: (error, stackTrace) => SearchablePickerErrorState(
          palette: palette,
          message: context.loc.locationDataLoadError,
          retryLabel: context.loc.retry,
          onRetry: () => ref.invalidate(citiesProvider(widget.country.code)),
        ),
      ),
    );
  }

  List<String> _includeSelectedCity(List<String> cities) {
    final selectedCity = widget.selectedCity?.trim();
    if (selectedCity == null || selectedCity.isEmpty) return cities;
    final containsSelected = cities.any(
      (city) => city.toLowerCase() == selectedCity.toLowerCase(),
    );
    return containsSelected ? cities : [selectedCity, ...cities];
  }

  bool _matchesQuery(String city) {
    final query = _query.trim().toLowerCase();
    return query.isEmpty || city.toLowerCase().contains(query);
  }
}
