import 'dart:async';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:muslim_hub/core/components/hub_toast.dart';
import 'package:muslim_hub/core/navigation/analytics_screen_names.dart';
import 'package:muslim_hub/data/models/user_location.dart';
import 'package:muslim_hub/data/services/analytics_service.dart';
import 'package:muslim_hub/data/services/country_city_service.dart';
import 'package:muslim_hub/data/services/worldwide_place_search_service.dart';
import 'package:muslim_hub/features/prayer_times/application/user_location_notifier.dart';
import 'package:muslim_hub/features/prayer_times/presentation/screens/location_picker_screen.dart';
import 'package:muslim_hub/features/prayer_times/presentation/screens/location_screen.dart';
import 'package:muslim_hub/features/settings/presentation/widgets/settings_palette.dart';
import 'package:muslim_hub/l10n/app_localization_ext.dart';

/// Unified, reusable Village-First Auto GPS & Manual Worldwide Village/Town/City
/// Location selector shared across both Onboarding Step 3 and Settings -> Location.
class HubLocationSetupPanel extends ConsumerStatefulWidget {
  const HubLocationSetupPanel({
    super.key,
    this.initiallyExpandManual = false,
    this.logAnalytics = false,
    this.onLocationUpdated,
  });

  /// When true, expands the manual village/town search card immediately if no
  /// automatic location is selected.
  final bool initiallyExpandManual;

  /// Whether to log settings analytics events on location changes.
  final bool logAnalytics;

  /// Optional callback fired whenever location is updated (auto or manual).
  final ValueChanged<UserLocation>? onLocationUpdated;

  @override
  ConsumerState<HubLocationSetupPanel> createState() =>
      _HubLocationSetupPanelState();
}

class _HubLocationSetupPanelState extends ConsumerState<HubLocationSetupPanel> {
  bool _manualExpanded = false;
  bool _updatingAutomatic = false;
  bool _updatingManual = false;
  String? _country;
  String? _countryCode;
  String? _city;

  final TextEditingController _placeSearchController = TextEditingController();
  Timer? _searchDebounce;
  bool _searchingPlaces = false;
  List<WorldwidePlace> _placeResults = const [];

  @override
  void initState() {
    super.initState();
    final location = ref.read(userLocationNotifierProvider);
    _country = location?.country;
    _countryCode = location?.countryCode;
    _city = location?.city;
    if (location?.source == UserLocationSource.manual ||
        widget.initiallyExpandManual) {
      _manualExpanded = true;
    }
  }

  @override
  void dispose() {
    _searchDebounce?.cancel();
    _placeSearchController.dispose();
    super.dispose();
  }

  void _onPlaceQueryChanged(String value) {
    _searchDebounce?.cancel();
    final trimmed = value.trim();
    if (trimmed.length < 2) {
      setState(() {
        _searchingPlaces = false;
        _placeResults = const [];
      });
      return;
    }
    setState(() => _searchingPlaces = true);
    _searchDebounce = Timer(const Duration(milliseconds: 420), () async {
      final results = await ref
          .read(worldwidePlaceSearchServiceProvider)
          .search(trimmed);
      if (!mounted) return;
      if (_placeSearchController.text.trim() != trimmed) return;
      setState(() {
        _searchingPlaces = false;
        _placeResults = results;
      });
    });
  }

  Future<void> _selectWorldwidePlace(WorldwidePlace place) async {
    if (_updatingManual) return;
    setState(() => _updatingManual = true);

    final updated = await ref
        .read(userLocationNotifierProvider.notifier)
        .setExactManualLocation(
          latitude: place.latitude,
          longitude: place.longitude,
          city: place.name,
          country: place.country,
          countryCode: place.countryCode,
        );
    if (!mounted) return;
    setState(() {
      _updatingManual = false;
      if (updated) {
        _city = place.name;
        _country = place.country;
        _countryCode = place.countryCode;
        _placeSearchController.clear();
        _placeResults = const [];
      }
    });
    if (updated) {
      if (widget.logAnalytics) {
        ref.read(analyticsServiceProvider).logSettingsLocationChangedToManual();
      }
      final loc = ref.read(userLocationNotifierProvider);
      if (loc != null) widget.onLocationUpdated?.call(loc);
      showHubToast(context, context.loc.locationUpdated);
    } else {
      showHubToast(context, context.loc.locationNotFound);
    }
  }

  Future<void> _useAutomaticLocation() async {
    if (_updatingAutomatic) return;
    setState(() => _updatingAutomatic = true);

    LocationUpdateResult result = LocationUpdateResult.failed;
    try {
      result = await ref
          .read(userLocationNotifierProvider.notifier)
          .updateUserLocationWithStatus();
    } catch (_) {
      result = LocationUpdateResult.failed;
    }

    if (!mounted) return;
    setState(() => _updatingAutomatic = false);
    final isUrdu = Localizations.localeOf(context).languageCode == 'ur';
    switch (result) {
      case LocationUpdateResult.success:
        final location = ref.read(userLocationNotifierProvider);
        setState(() {
          _country = location?.country;
          _countryCode = location?.countryCode;
          _city = location?.city;
        });
        if (widget.logAnalytics) {
          ref
              .read(analyticsServiceProvider)
              .logSettingsLocationChangedToAutomatic();
        }
        if (location != null) widget.onLocationUpdated?.call(location);
        showHubToast(context, context.loc.locationUpdated);
      case LocationUpdateResult.serviceDisabled:
        showHubToast(
          context,
          isUrdu
              ? 'براہ کرم لوکیشن (GPS) آن کریں اور دوبارہ کوشش کریں'
              : 'Please turn on Location (GPS) to detect your village.',
        );
        await Geolocator.openLocationSettings();
      case LocationUpdateResult.permissionDenied:
      case LocationUpdateResult.permissionDeniedForever:
        showHubToast(context, context.loc.locationPermissionDenied);
      case LocationUpdateResult.failed:
        showHubToast(
          context,
          isUrdu
              ? 'لوکیشن نہیں مل سکی، دستی طور پر تلاش کریں'
              : 'Could not detect GPS location. Try manual search.',
        );
    }
  }

  Future<void> _chooseCountry() async {
    final country = await Navigator.of(context).push<CountryOption>(
      MaterialPageRoute<CountryOption>(
        settings: const RouteSettings(name: AnalyticsScreenNames.countryPicker),
        builder: (context) => CountryPickerScreen(
          selectedCountryCode: _countryCode,
          selectedCountryName: _country,
        ),
      ),
    );
    if (!mounted || country == null) return;

    final countryChanged = country.code != _countryCode;
    setState(() {
      _country = country.name;
      _countryCode = country.code;
      if (countryChanged) _city = null;
      _manualExpanded = true;
    });
  }

  Future<void> _chooseCity() async {
    if (_country == null || _updatingManual) return;
    final country = await _resolveSelectedCountry();
    if (!mounted || country == null) return;

    final city = await Navigator.of(context).push<String>(
      MaterialPageRoute<String>(
        settings: const RouteSettings(name: AnalyticsScreenNames.cityPicker),
        builder: (context) =>
            CityPickerScreen(country: country, selectedCity: _city),
      ),
    );
    if (!mounted || city == null) return;

    setState(() => _updatingManual = true);
    final updated = await ref
        .read(userLocationNotifierProvider.notifier)
        .setManualLocation(
          country: country.name,
          countryCode: country.code,
          city: city,
        );
    if (!mounted) return;
    setState(() {
      _updatingManual = false;
      if (updated) {
        _city = city;
        _country = country.name;
        _countryCode = country.code;
      }
    });
    if (updated) {
      if (widget.logAnalytics) {
        ref.read(analyticsServiceProvider).logSettingsLocationChangedToManual();
      }
      final loc = ref.read(userLocationNotifierProvider);
      if (loc != null) widget.onLocationUpdated?.call(loc);
      showHubToast(context, context.loc.locationUpdated);
    } else {
      showHubToast(context, context.loc.locationNotFound);
    }
  }

  Future<CountryOption?> _resolveSelectedCountry() async {
    final countryName = _country;
    if (countryName == null) return null;

    final countryCode = _countryCode;
    if (countryCode != null && countryCode.isNotEmpty) {
      return CountryOption(name: countryName, code: countryCode, emoji: '');
    }

    setState(() => _updatingManual = true);
    try {
      final countries = await ref.read(countriesProvider.future);
      final normalizedName = countryName.trim().toLowerCase();
      for (final country in countries) {
        if (country.name.toLowerCase() == normalizedName) {
          if (mounted) {
            setState(() {
              _country = country.name;
              _countryCode = country.code;
            });
          }
          return country;
        }
      }
    } catch (_) {
      if (mounted) showHubToast(context, context.loc.locationDataLoadError);
      return null;
    } finally {
      if (mounted) setState(() => _updatingManual = false);
    }

    if (mounted) await _chooseCountry();
    final resolvedCode = _countryCode;
    final resolvedName = _country;
    if (resolvedCode == null || resolvedName == null) return null;
    return CountryOption(name: resolvedName, code: resolvedCode, emoji: '');
  }

  @override
  Widget build(BuildContext context) {
    final location = ref.watch(userLocationNotifierProvider);
    final source = location?.source;
    final palette = SettingsPalette.of(context);

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        LocationOptionCard(
          key: const ValueKey('hub_location_auto_card'),
          icon: Icons.my_location_outlined,
          title: context.loc.allowLocation,
          description: context.loc.allowLocationDescription,
          selected: location != null && source == UserLocationSource.automatic,
          loading: _updatingAutomatic,
          palette: palette,
          onTap: _useAutomaticLocation,
        ),
        const SizedBox(height: 10),
        LocationOptionCard(
          key: const ValueKey('hub_location_manual_card'),
          icon: CupertinoIcons.location_slash,
          title: context.loc.manualLocation,
          description: context.loc.manualLocationDescription,
          selected: source == UserLocationSource.manual,
          palette: palette,
          onTap: () => setState(() => _manualExpanded = !_manualExpanded),
          expandedContent: _manualExpanded
              ? ManualLocationSelector(
                  country: _country,
                  city: _city,
                  loading: _updatingManual,
                  onSelectedSurface: source == UserLocationSource.manual,
                  palette: palette,
                  title: context.loc.selectLocation,
                  countryPlaceholder: context.loc.selectCountry,
                  cityPlaceholder: context.loc.selectCity,
                  onCountryTap: _chooseCountry,
                  onCityTap: _chooseCity,
                  searchController: _placeSearchController,
                  searchingPlaces: _searchingPlaces,
                  placeResults: _placeResults,
                  onPlaceQueryChanged: _onPlaceQueryChanged,
                  onPlaceSelected: _selectWorldwidePlace,
                )
              : null,
        ),
      ],
    );
  }
}

