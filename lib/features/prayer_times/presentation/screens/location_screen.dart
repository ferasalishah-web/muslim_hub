import 'package:flutter/material.dart';
import 'package:flutter/widget_previews.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:muslim_hub/data/services/worldwide_place_search_service.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';
import 'package:muslim_hub/l10n/app_localization_ext.dart';
import 'package:muslim_hub/features/prayer_times/presentation/widgets/hub_location_setup_panel.dart';
import 'package:muslim_hub/features/settings/presentation/widgets/settings_palette.dart';
import 'package:muslim_hub/features/settings/presentation/widgets/settings_picker.dart';
import 'package:muslim_hub/core/typography/localized_font.dart';
import 'package:muslim_hub/core/design_system/hub_design_system.dart';

class LocationScreen extends ConsumerWidget {
  const LocationScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return SettingsPickerScaffold(
      title: context.loc.location,
      itemCount: 1,
      itemBuilder: (context, index, palette) =>
          const HubLocationSetupPanel(logAnalytics: true),
    );
  }
}

class LocationOptionCard extends StatelessWidget {
  const LocationOptionCard({
    super.key,
    required this.icon,
    required this.title,
    required this.description,
    required this.selected,
    required this.palette,
    required this.onTap,
    this.loading = false,
    this.expandedContent,
  });

  final IconData icon;
  final String title;
  final String description;
  final bool selected;
  final bool loading;
  final SettingsPalette palette;
  final VoidCallback onTap;
  final Widget? expandedContent;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgColor = selected
        ? (isDark ? const Color(0xFF221F1A) : const Color(0xFFF5EFE4))
        : palette.card;
    final borderColor = selected
        ? HubColors.goldAccent.withValues(alpha: isDark ? 0.42 : 0.38)
        : HubColors.borderSubtle(isDark);
    final checkBg = isDark ? const Color(0xFFE2C67E) : const Color(0xFF9A762A);
    final checkFg = isDark ? const Color(0xFF161513) : Colors.white;

    return Semantics(
      button: true,
      selected: selected,
      label: title,
      child: HubTouchFeedback(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        scaleFactor: 0.985,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOutCubic,
          decoration: BoxDecoration(
            color: bgColor,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: borderColor,
              width: selected ? 1.0 : 0.85,
            ),
          ),
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  HubIconBadge(
                    icon: icon,
                    size: 40,
                    iconSize: 20,
                    borderRadius: 12,
                  ),
                  const SizedBox(width: 13),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          style: TextStyle(
                            color: palette.title,
                            fontFamily: localizedFontFamily(context),
                            fontSize: 15,
                            height: 1.25,
                            fontWeight:
                                selected ? FontWeight.w700 : FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          description,
                          style: TextStyle(
                            color: palette.subtitle,
                            fontFamily: localizedFontFamily(context),
                            fontSize: 13,
                            height: 1.4,
                            fontWeight: FontWeight.w400,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  if (loading)
                    SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: checkBg,
                      ),
                    )
                  else if (selected)
                    Container(
                      width: 24,
                      height: 24,
                      decoration: BoxDecoration(
                        color: checkBg,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.check_rounded,
                        size: 14.5,
                        color: checkFg,
                      ),
                    )
                  else
                    Container(
                      width: 22,
                      height: 22,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: HubColors.textMuted(
                            isDark,
                          ).withValues(alpha: 0.32),
                          width: 1.3,
                        ),
                      ),
                    ),
                ],
              ),
              if (expandedContent != null) ...[
                const SizedBox(height: 16),
                expandedContent!,
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class ManualLocationSelector extends StatelessWidget {
  const ManualLocationSelector({
    super.key,
    required this.country,
    required this.city,
    required this.loading,
    required this.onSelectedSurface,
    required this.palette,
    required this.title,
    required this.countryPlaceholder,
    required this.cityPlaceholder,
    required this.onCountryTap,
    required this.onCityTap,
    this.searchController,
    this.searchingPlaces = false,
    this.placeResults = const [],
    this.onPlaceQueryChanged,
    this.onPlaceSelected,
  });

  final String? country;
  final String? city;
  final bool loading;
  final bool onSelectedSurface;
  final SettingsPalette palette;
  final String title;
  final String countryPlaceholder;
  final String cityPlaceholder;
  final VoidCallback onCountryTap;
  final VoidCallback onCityTap;
  final TextEditingController? searchController;
  final bool searchingPlaces;
  final List<WorldwidePlace> placeResults;
  final ValueChanged<String>? onPlaceQueryChanged;
  final ValueChanged<WorldwidePlace>? onPlaceSelected;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isUrdu = Localizations.localeOf(context).languageCode == 'ur';
    final fontFamily = localizedFontFamily(context);
    final hasQuery = (searchController?.text.trim().length ?? 0) >= 2;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // 1. Universal Worldwide Village / Town / City Search
        if (searchController != null && onPlaceQueryChanged != null) ...[
          Container(
            height: 46,
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF161513) : Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: HubColors.borderSubtle(isDark),
                width: 1,
              ),
            ),
            child: TextField(
              controller: searchController,
              onChanged: onPlaceQueryChanged,
              cursorColor: palette.accent,
              textInputAction: TextInputAction.search,
              style: TextStyle(
                color: palette.title,
                fontFamily: fontFamily,
                fontSize: 13.5,
              ),
              decoration: InputDecoration(
                hintText: isUrdu
                    ? 'گاؤں، قصبہ یا شہر تلاش کریں'
                    : 'Search city, town, or village',
                hintStyle: TextStyle(
                  color: palette.subtitle,
                  fontFamily: fontFamily,
                  fontSize: 13.5,
                ),
                prefixIcon: Icon(
                  PhosphorIcons.magnifyingGlass,
                  size: 17,
                  color: palette.subtitle,
                ),
                suffixIcon: searchingPlaces
                    ? Padding(
                        padding: const EdgeInsets.all(13),
                        child: SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: palette.accent,
                          ),
                        ),
                      )
                    : (searchController!.text.isNotEmpty
                        ? IconButton(
                            icon: Icon(
                              PhosphorIcons.x,
                              size: 15,
                              color: palette.subtitle,
                            ),
                            onPressed: () {
                              searchController!.clear();
                              onPlaceQueryChanged!('');
                            },
                          )
                        : null),
                border: InputBorder.none,
                contentPadding: const EdgeInsets.symmetric(vertical: 12),
              ),
            ),
          ),
          if (placeResults.isNotEmpty) ...[
            const SizedBox(height: 8),
            Container(
              decoration: BoxDecoration(
                color: isDark ? const Color(0xFF161513) : Colors.white,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: HubColors.borderSubtle(isDark),
                  width: 0.9,
                ),
              ),
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Column(
                children: [
                  for (final place in placeResults.take(6))
                    InkWell(
                      onTap: () => onPlaceSelected?.call(place),
                      borderRadius: BorderRadius.circular(10),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 9,
                        ),
                        child: Row(
                          children: [
                            if (place.flagEmoji.isNotEmpty) ...[
                              Text(
                                place.flagEmoji,
                                style: const TextStyle(fontSize: 16),
                              ),
                              const SizedBox(width: 10),
                            ] else ...[
                              Icon(
                                HubIcons.location,
                                size: 16,
                                color: palette.accent,
                              ),
                              const SizedBox(width: 10),
                            ],
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    place.name,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      color: palette.title,
                                      fontFamily: 'Urbanist',
                                      fontSize: 14,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  if (place.subtitle.isNotEmpty)
                                    Text(
                                      place.subtitle,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        color: palette.subtitle,
                                        fontFamily: 'Urbanist',
                                        fontSize: 11.5,
                                      ),
                                    ),
                                ],
                              ),
                            ),
                            Icon(
                              HubIcons.chevron(context),
                              size: 14,
                              color: palette.subtitle.withValues(alpha: 0.5),
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ] else if (hasQuery && !searchingPlaces) ...[
            Padding(
              padding: const EdgeInsets.only(top: 8, left: 2),
              child: Text(
                isUrdu
                    ? 'کوئی نتیجہ نہیں ملا — نیچے سے ملک اور شہر منتخب کریں'
                    : 'No live match — browse offline by country & city below',
                style: TextStyle(
                  color: palette.subtitle,
                  fontFamily: fontFamily,
                  fontSize: 11.5,
                ),
              ),
            ),
          ],
          const SizedBox(height: 14),
        ],

        // 2. Offline Country & City Fallback
        Text(
          searchController != null
              ? (isUrdu ? 'یا آف لائن منتخب کریں' : 'Or browse offline')
              : title,
          style: TextStyle(
            color: palette.subtitle,
            fontFamily: fontFamily,
            fontSize: 12,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 8),
        ManualLocationField(
          value: country,
          placeholder: countryPlaceholder,
          palette: palette,
          onSelectedSurface: onSelectedSurface,
          onTap: onCountryTap,
        ),
        const SizedBox(height: 8),
        ManualLocationField(
          value: city,
          placeholder: cityPlaceholder,
          palette: palette,
          onSelectedSurface: onSelectedSurface,
          enabled: country != null && !loading,
          loading: loading,
          onTap: onCityTap,
        ),
      ],
    );
  }
}

class ManualLocationField extends StatelessWidget {
  const ManualLocationField({
    super.key,
    required this.value,
    required this.placeholder,
    required this.palette,
    required this.onSelectedSurface,
    required this.onTap,
    this.enabled = true,
    this.loading = false,
  });

  final String? value;
  final String placeholder;
  final SettingsPalette palette;
  final bool onSelectedSurface;
  final VoidCallback onTap;
  final bool enabled;
  final bool loading;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Opacity(
      opacity: enabled ? 1 : 0.5,
      child: InkWell(
        onTap: enabled ? onTap : null,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          decoration: BoxDecoration(
            color: isDark ? const Color(0xFF161513) : Colors.white,
            border: Border.all(
              color: HubColors.borderSubtle(isDark),
              width: 1,
            ),
            borderRadius: BorderRadius.circular(12),
          ),
          height: 48,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14),
            child: Row(
              children: [
                Expanded(
                  child: value == null
                      ? Text(
                          placeholder,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: palette.subtitle,
                            fontFamily: localizedFontFamily(context),
                            fontSize: 14,
                            fontWeight: FontWeight.w400,
                          ),
                        )
                      : MediaQuery.withNoTextScaling(
                          child: Text(
                            value!,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: palette.title,
                              fontFamily: 'Urbanist',
                              fontSize: 14,
                            ),
                          ),
                        ),
                ),
                if (loading)
                  SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: palette.accent,
                    ),
                  )
                else
                  Icon(
                    Icons.keyboard_arrow_down_rounded,
                    color: palette.subtitle,
                    size: 22,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

@Preview(
  name: 'Location settings cards',
  group: 'Settings',
  size: Size(390, 620),
)
Widget locationSettingsCardsPreview() {
  return MaterialApp(
    theme: ThemeData(useMaterial3: true, fontFamily: 'Urbanist'),
    home: Builder(
      builder: (context) {
        final palette = SettingsPalette.of(context);
        return Scaffold(
          backgroundColor: palette.background,
          body: SafeArea(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                LocationOptionCard(
                  icon: Icons.my_location_outlined,
                  title: 'Allow Location',
                  description: 'Automatically updates prayer times.',
                  selected: false,
                  palette: palette,
                  onTap: () {},
                ),
                const SizedBox(height: 12),
                LocationOptionCard(
                  icon: Icons.location_on_outlined,
                  title: 'Manual Location',
                  description:
                      'Manually select the country and city. Update the location if you change city.',
                  selected: true,
                  palette: palette,
                  onTap: () {},
                  expandedContent: ManualLocationSelector(
                    country: 'Pakistan',
                    city: 'Jhelum',
                    loading: false,
                    onSelectedSurface: true,
                    palette: palette,
                    title: 'Select Location',
                    countryPlaceholder: 'Select Country',
                    cityPlaceholder: 'Select City',
                    onCountryTap: () {},
                    onCityTap: () {},
                  ),
                ),
              ],
            ),
          ),
        );
      },
    ),
  );
}
