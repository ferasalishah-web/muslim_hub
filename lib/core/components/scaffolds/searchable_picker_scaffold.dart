import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:muslim_hub/core/components/center_loading_view.dart';
import 'package:muslim_hub/core/typography/localized_font.dart';
import 'package:muslim_hub/features/settings/presentation/widgets/settings_palette.dart';
import 'package:muslim_hub/features/settings/presentation/widgets/settings_picker.dart';

/// Shared searchable list scaffold used across location, reciter, and
/// translation pickers.
class SearchablePickerScaffold extends StatelessWidget {
  const SearchablePickerScaffold({
    super.key,
    required this.title,
    required this.searchHint,
    required this.palette,
    required this.onQueryChanged,
    required this.child,
  });

  final String title;
  final String searchHint;
  final SettingsPalette palette;
  final ValueChanged<String> onQueryChanged;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: palette.background,
      appBar: SettingsAppBar(title: title, palette: palette),
      body: Center(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 12, 12, 8),
              child: SizedBox(
                height: 52,
                child: TextField(
                  onChanged: onQueryChanged,
                  cursorColor: palette.accent,
                  textInputAction: TextInputAction.search,
                  style: TextStyle(
                    color: palette.title,
                    fontFamily: localizedFontFamily(context),
                    fontSize: 15,
                  ),
                  decoration: InputDecoration(
                    hintText: searchHint,
                    hintStyle: TextStyle(color: palette.subtitle),
                    suffixIcon: Icon(
                      Icons.search_rounded,
                      color: palette.subtitle,
                    ),
                    border: _searchBorder(palette.divider),
                    enabledBorder: _searchBorder(palette.divider),
                    focusedBorder: _searchBorder(palette.accent, width: 1.5),
                    contentPadding: const EdgeInsetsDirectional.only(
                      start: 16,
                      end: 8,
                    ),
                  ),
                ),
              ),
            ),
            Expanded(child: child),
          ],
        ),
      ),
    );
  }

  OutlineInputBorder _searchBorder(Color color, {double width = 1}) {
    return OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: BorderSide(color: color, width: width),
    );
  }
}

class SearchablePickerRow extends StatelessWidget {
  const SearchablePickerRow({
    super.key,
    required this.title,
    this.subtitle,
    required this.selected,
    required this.palette,
    required this.onTap,
    this.fontFamily = 'Urbanist',
    this.disableTextScaling = true,
  });

  final String title;
  final String? subtitle;
  final bool selected;
  final SettingsPalette palette;
  final VoidCallback onTap;
  final String fontFamily;
  final bool disableTextScaling;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          child: SizedBox(
            height: subtitle == null ? 56 : 64,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: Row(
                children: [
                  Expanded(
                    child: _SearchablePickerTextScaling(
                      disableTextScaling: disableTextScaling,
                      child: subtitle == null
                          ? Text(
                              title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: palette.title,
                                fontFamily: fontFamily,
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                              ),
                            )
                          : Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  title,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    color: palette.title,
                                    fontFamily: fontFamily,
                                    fontSize: 16,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  subtitle!,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    color: palette.subtitle,
                                    fontFamily: 'Urbanist',
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
                    ),
                  ),
                  if (selected) ...[
                    const SizedBox(width: 12),
                    Container(
                      width: 24,
                      height: 24,
                      decoration: BoxDecoration(
                        color: palette.accent,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        CupertinoIcons.check_mark,
                        size: 15,
                        color: palette.checkForeground,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _SearchablePickerTextScaling extends StatelessWidget {
  const _SearchablePickerTextScaling({
    required this.disableTextScaling,
    required this.child,
  });

  final bool disableTextScaling;
  final Widget child;

  @override
  Widget build(BuildContext context) =>
      disableTextScaling ? MediaQuery.withNoTextScaling(child: child) : child;
}

class SearchablePickerLoadingState extends StatelessWidget {
  const SearchablePickerLoadingState({super.key, required this.palette});

  final SettingsPalette palette;

  @override
  Widget build(BuildContext context) {
    return CenterLoadingView(color: palette.accent);
  }
}

class SearchablePickerEmptyState extends StatelessWidget {
  const SearchablePickerEmptyState({
    super.key,
    required this.message,
    required this.palette,
  });

  final String message;
  final SettingsPalette palette;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Text(
        message,
        style: TextStyle(color: palette.subtitle, fontFamily: 'Urbanist'),
      ),
    );
  }
}

class SearchablePickerErrorState extends StatelessWidget {
  const SearchablePickerErrorState({
    super.key,
    required this.palette,
    required this.message,
    required this.retryLabel,
    required this.onRetry,
  });

  final SettingsPalette palette;
  final String message;
  final String retryLabel;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.cloud_off_outlined, color: palette.subtitle, size: 36),
            const SizedBox(height: 12),
            Text(
              message,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: palette.subtitle,
                fontFamily: 'Urbanist',
                fontSize: 14,
              ),
            ),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: onRetry,
              style: FilledButton.styleFrom(
                backgroundColor: palette.accent,
                foregroundColor: palette.checkForeground,
              ),
              child: Text(retryLabel),
            ),
          ],
        ),
      ),
    );
  }
}

