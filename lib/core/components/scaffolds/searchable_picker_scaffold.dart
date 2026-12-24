import 'package:flutter/material.dart';
import 'package:muslim_hub/core/components/center_loading_view.dart';
import 'package:muslim_hub/core/design_system/hub_design_system.dart';
import 'package:muslim_hub/core/typography/localized_font.dart';
import 'package:muslim_hub/features/settings/presentation/widgets/settings_palette.dart';
import 'package:muslim_hub/features/settings/presentation/widgets/settings_picker.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';

/// Shared searchable list scaffold used across location, reciter, and
/// translation pickers — unified on Muslim Hub's Warm Paper & Antique Gold
/// design system.
class SearchablePickerScaffold extends StatefulWidget {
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
  State<SearchablePickerScaffold> createState() =>
      _SearchablePickerScaffoldState();
}

class _SearchablePickerScaffoldState extends State<SearchablePickerScaffold> {
  final TextEditingController _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      backgroundColor: widget.palette.background,
      appBar: SettingsAppBar(title: widget.title, palette: widget.palette),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 760),
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
                child: Container(
                  height: 48,
                  decoration: BoxDecoration(
                    color: widget.palette.card,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: HubColors.borderSubtle(isDark),
                      width: 1,
                    ),
                  ),
                  child: TextField(
                    controller: _controller,
                    onChanged: (val) {
                      setState(() {});
                      widget.onQueryChanged(val);
                    },
                    cursorColor: widget.palette.accent,
                    textInputAction: TextInputAction.search,
                    style: TextStyle(
                      color: widget.palette.title,
                      fontFamily: localizedFontFamily(context),
                      fontSize: 14.5,
                    ),
                    decoration: InputDecoration(
                      hintText: widget.searchHint,
                      hintStyle: TextStyle(
                        color: widget.palette.subtitle,
                        fontFamily: localizedFontFamily(context),
                        fontSize: 14.5,
                      ),
                      prefixIcon: Icon(
                        PhosphorIcons.magnifyingGlass,
                        size: 18,
                        color: widget.palette.subtitle,
                      ),
                      suffixIcon: _controller.text.isNotEmpty
                          ? IconButton(
                              icon: Icon(
                                PhosphorIcons.x,
                                size: 16,
                                color: widget.palette.subtitle,
                              ),
                              onPressed: () {
                                _controller.clear();
                                setState(() {});
                                widget.onQueryChanged('');
                              },
                            )
                          : null,
                      border: InputBorder.none,
                      contentPadding: const EdgeInsets.symmetric(vertical: 13),
                    ),
                  ),
                ),
              ),
              Expanded(child: widget.child),
            ],
          ),
        ),
      ),
    );
  }
}

class SearchablePickerRow extends StatelessWidget {
  const SearchablePickerRow({
    super.key,
    required this.title,
    this.subtitle,
    this.leading,
    this.trailingTag,
    required this.selected,
    required this.palette,
    required this.onTap,
    this.fontFamily = 'Urbanist',
    this.disableTextScaling = true,
  });

  final String title;
  final String? subtitle;
  final Widget? leading;
  final String? trailingTag;
  final bool selected;
  final SettingsPalette palette;
  final VoidCallback onTap;
  final String fontFamily;
  final bool disableTextScaling;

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

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Semantics(
        button: true,
        selected: selected,
        child: HubTouchFeedback(
          onTap: onTap,
          borderRadius: BorderRadius.circular(15),
          scaleFactor: 0.985,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            curve: Curves.easeOutCubic,
            decoration: BoxDecoration(
              color: bgColor,
              borderRadius: BorderRadius.circular(15),
              border: Border.all(
                color: borderColor,
                width: selected ? 1.0 : 0.85,
              ),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            child: Row(
              children: [
                if (leading != null) ...[
                  leading!,
                  const SizedBox(width: 12),
                ],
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
                              fontSize: 15,
                              fontWeight:
                                  selected ? FontWeight.w700 : FontWeight.w600,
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
                                  fontSize: 15,
                                  fontWeight: selected
                                      ? FontWeight.w700
                                      : FontWeight.w600,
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
                if (trailingTag != null && trailingTag!.isNotEmpty) ...[
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 7,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: HubDesignTokens.linenSurface(isDark),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      trailingTag!,
                      style: TextStyle(
                        color: palette.subtitle,
                        fontFamily: 'Urbanist',
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
                if (selected) ...[
                  const SizedBox(width: 10),
                  Container(
                    width: 22,
                    height: 22,
                    decoration: BoxDecoration(
                      color: checkBg,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.check_rounded,
                      size: 14,
                      color: checkFg,
                    ),
                  ),
                ],
              ],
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

