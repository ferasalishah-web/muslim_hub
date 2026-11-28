import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:muslim_hub/core/components/scaffolds/searchable_picker_scaffold.dart';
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
  String _query = '';

  @override
  Widget build(BuildContext context) {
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

          return ListView.builder(
            padding: EdgeInsets.fromLTRB(12, 8, 12, bottomPadding),
            itemCount: filtered.length,
            itemBuilder: (context, index) {
              final country = filtered[index];
              return SearchablePickerRow(
                title: country.name,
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
    return query.isEmpty || country.name.toLowerCase().contains(query);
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
            padding: EdgeInsets.fromLTRB(12, 8, 12, bottomPadding),
            itemCount: filtered.length,
            itemBuilder: (context, index) {
              final city = filtered[index];
              return SearchablePickerRow(
                title: city,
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
