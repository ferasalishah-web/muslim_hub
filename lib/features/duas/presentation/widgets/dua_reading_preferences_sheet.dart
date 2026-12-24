import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:muslim_hub/core/components/hub_bottom_sheet.dart';
import 'package:muslim_hub/core/components/hub_touch_feedback.dart';
import 'package:muslim_hub/core/design_system/hub_design_tokens.dart';
import 'package:muslim_hub/core/theme/app_colors.dart';
import 'package:muslim_hub/core/typography/localized_font.dart';
import 'package:muslim_hub/features/duas/application/duas_providers.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';

/// Opens the Reading & Translation Preferences Sheet
/// (Arabic Font Size + Auto/English/Urdu/Both Translation + Pronunciation).
void showDuaReadingPreferencesSheet(
  BuildContext context,
  bool isDark,
) {
  final isUrdu = Localizations.localeOf(context).languageCode == 'ur';
  HubBottomSheet.show<void>(
    context: context,
    title: isUrdu ? 'پڑھائی اور ترجمہ' : 'Reading & Translation',
    subtitle: isUrdu
        ? 'عربی فونٹ، ترجمہ اور تلفظ کی ترتیب'
        : 'Arabic size, translation language & pronunciation',
    child: Consumer(
      builder: (context, ref, _) {
        final size = ref.watch(duaArabicFontSizeProvider);
        final mode = ref.watch(duaTranslationModeProvider);
        final showTranslit = ref.watch(duaShowTransliterationProvider);
        final activeBg = HubDesignTokens.primaryButtonBg(isDark);
        final activeFg = HubDesignTokens.primaryButtonFg(isDark);
        final gold =
            isDark ? const Color(0xFFE7CE8E) : const Color(0xFF9A762A);

        return Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Arabic Font Size Card
              HubSheetGroupCard(
                padding: const EdgeInsets.all(14),
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        isUrdu ? 'عربی فونٹ سائز' : 'Arabic Font Size',
                        style: TextStyle(
                          fontFamily: localizedFontFamily(context),
                          fontSize: 14.5,
                          fontWeight: FontWeight.w700,
                          color: HubColors.textPrimary(isDark),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: isDark
                              ? const Color(0xFF221F1A)
                              : const Color(0xFFF3EDE2),
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          '${size.toInt()} pt',
                          style: TextStyle(
                            fontFamily: 'Urbanist',
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                            color: gold,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: HubSheetSecondaryButton(
                          icon: Icons.remove_rounded,
                          label: isUrdu ? 'چھوٹا' : 'Smaller',
                          onTap: () {
                            HapticFeedback.selectionClick();
                            ref
                                .read(duaArabicFontSizeProvider.notifier)
                                .decrease();
                          },
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: HubSheetPrimaryButton(
                          icon: Icons.add_rounded,
                          label: isUrdu ? 'بڑا' : 'Larger',
                          onTap: () {
                            HapticFeedback.selectionClick();
                            ref
                                .read(duaArabicFontSizeProvider.notifier)
                                .increase();
                          },
                        ),
                      ),
                    ],
                  ),
                ],
              ),

              const SizedBox(height: 12),

              // Translation Language Card
              HubSheetGroupCard(
                padding: const EdgeInsets.all(14),
                children: [
                  Text(
                    isUrdu ? 'ترجمے کی زبان' : 'Translation Language',
                    style: TextStyle(
                      fontFamily: localizedFontFamily(context),
                      fontSize: 14.5,
                      fontWeight: FontWeight.w700,
                      color: HubColors.textPrimary(isDark),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      for (var i = 0; i < DuaTranslationMode.values.length; i++) ...[
                        if (i > 0) const SizedBox(width: 6),
                        Expanded(
                          child: Builder(
                            builder: (context) {
                              final m = DuaTranslationMode.values[i];
                              final selected = m == mode;
                              return HubTouchFeedback(
                                key: ValueKey('dua_trans_mode_${m.name}'),
                                onTap: () {
                                  HapticFeedback.selectionClick();
                                  ref
                                      .read(duaTranslationModeProvider.notifier)
                                      .setMode(m);
                                },
                                borderRadius: BorderRadius.circular(12),
                                child: AnimatedContainer(
                                  duration: const Duration(milliseconds: 200),
                                  curve: Curves.easeOutCubic,
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 10,
                                  ),
                                  decoration: BoxDecoration(
                                    color: selected
                                        ? activeBg
                                        : (isDark
                                              ? const Color(0xFF221F1A)
                                              : const Color(0xFFF3EDE2)),
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(
                                      color: selected
                                          ? activeBg
                                          : HubColors.borderSubtle(isDark),
                                      width: 0.9,
                                    ),
                                  ),
                                  alignment: Alignment.center,
                                  child: Text(
                                    m.label(isUrdu: isUrdu),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontFamily: m == DuaTranslationMode.urdu ||
                                              (isUrdu &&
                                                  m !=
                                                      DuaTranslationMode
                                                          .english)
                                          ? urduFontFamily
                                          : 'Urbanist',
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.w700,
                                      color: selected
                                          ? activeFg
                                          : HubColors.textPrimary(isDark),
                                    ),
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                      ],
                    ],
                  ),
                ],
              ),

              const SizedBox(height: 12),

              // Pronunciation Toggle Card
              HubSheetGroupCard(
                children: [
                  HubSheetToggleTile(
                    icon: PhosphorIcons.translate,
                    title: isUrdu
                        ? 'تلفظ (Transliteration)'
                        : 'Show Pronunciation',
                    subtitle: isUrdu
                        ? 'دعا یاد کرنے میں مدد کے لیے'
                        : 'Helpful when learning and memorizing',
                    value: showTranslit,
                    onChanged: (_) {
                      ref
                          .read(duaShowTransliterationProvider.notifier)
                          .toggle();
                    },
                  ),
                ],
              ),
            ],
          ),
        );
      },
    ),
  );
}
