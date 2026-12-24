import 'package:flutter/material.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';
import 'package:muslim_hub/core/theme/app_colors.dart';
import 'package:muslim_hub/core/typography/localized_font.dart';

/// Clean Warm Paper search bar for filtering Duas in Arabic, Urdu, or English.
class DuaSearchBar extends StatelessWidget {
  const DuaSearchBar({
    super.key,
    required this.controller,
    required this.focusNode,
    required this.isDark,
    required this.isUrdu,
    required this.query,
    required this.onChanged,
    required this.onClear,
  });

  final TextEditingController controller;
  final FocusNode focusNode;
  final bool isDark;
  final bool isUrdu;
  final String query;
  final ValueChanged<String> onChanged;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 48,
      decoration: BoxDecoration(
        color: HubColors.surface(isDark),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: HubColors.borderSubtle(isDark),
          width: 1,
        ),
      ),
      child: TextField(
        controller: controller,
        focusNode: focusNode,
        onChanged: onChanged,
        textInputAction: TextInputAction.search,
        style: TextStyle(
          fontFamily: isUrdu ? urduFontFamily : 'Urbanist',
          fontSize: 14,
          fontWeight: FontWeight.w500,
          color: HubColors.textPrimary(isDark),
        ),
        decoration: InputDecoration(
          hintText: isUrdu
              ? 'عربی، اردو یا انگریزی میں دعا تلاش کریں'
              : 'Search duas in Arabic, Urdu, or English',
          hintStyle: TextStyle(
            fontFamily: isUrdu ? urduFontFamily : 'Urbanist',
            fontSize: 13.5,
            fontWeight: FontWeight.w500,
            color: HubColors.textMuted(isDark),
          ),
          prefixIcon: Icon(
            PhosphorIcons.magnifyingGlass,
            size: 19,
            color: HubColors.textMuted(isDark),
          ),
          suffixIcon: query.isNotEmpty
              ? IconButton(
                  tooltip: isUrdu ? 'صاف کریں' : 'Clear search',
                  icon: const Icon(PhosphorIcons.xCircleFill, size: 18),
                  color: HubColors.textMuted(isDark),
                  onPressed: onClear,
                )
              : null,
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(vertical: 13),
        ),
      ),
    );
  }
}
