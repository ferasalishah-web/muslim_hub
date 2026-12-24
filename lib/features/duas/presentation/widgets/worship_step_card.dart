import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:muslim_hub/core/components/hub_badge.dart';
import 'package:muslim_hub/core/components/hub_segmented_tab_bar.dart';
import 'package:muslim_hub/core/components/hub_toast.dart';
import 'package:muslim_hub/core/design_system/hub_design_system.dart';
import 'package:muslim_hub/core/extensions/number_localization.dart';
import 'package:muslim_hub/core/typography/localized_font.dart';
import 'package:muslim_hub/data/models/worship_guide_models.dart';
import 'package:muslim_hub/data/static_data/worship_guides_data.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';

/// Reusable quiet-luxury step card for Salah, Janazah, Wudu, and Special Prayers.
class WorshipStepCard extends StatelessWidget {
  const WorshipStepCard({
    super.key,
    required this.step,
    required this.number,
    required this.isUrdu,
    this.arabicFontSize = 30.0,
    this.showTransliteration = false,
    this.janazahType = JanazahDeceasedType.adult,
    this.onJanazahTypeChanged,
  });

  final WorshipGuideStep step;
  final int number;
  final bool isUrdu;
  final double arabicFontSize;
  final bool showTransliteration;
  final JanazahDeceasedType janazahType;
  final ValueChanged<JanazahDeceasedType>? onJanazahTypeChanged;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final activeVariant = step.hasJanazahVariants
        ? kJanazahDuaVariants.firstWhere(
            (v) => v.type == janazahType,
            orElse: () => kJanazahDuaVariants.first,
          )
        : null;

    final arabicText = activeVariant?.arabicText ?? step.arabicText;
    final transliteration =
        activeVariant?.transliteration ?? step.transliteration;
    final translation = activeVariant != null
        ? (isUrdu ? activeVariant.translationUr : activeVariant.translationEn)
        : (isUrdu ? step.translationUr : step.translationEn);
    final note = isUrdu ? step.noteUr : step.noteEn;
    final badgeLabel = isUrdu ? step.badgeUr : step.badgeEn;

    return HubCard(
      padding: const EdgeInsets.all(14),
      borderRadius: HubSpacing.radiusLg,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                child: Text(
                  '${number.toLocalizedNumber(context)}- ${isUrdu ? step.titleUr : step.titleEn}',
                  style: TextStyle(
                    color: HubColors.textPrimary(isDark),
                    fontFamily: isUrdu ? urduFontFamily : 'Urbanist',
                    fontSize: 15,
                    height: isUrdu ? 1.6 : 1.25,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              if (step.repeatCount > 1) ...[
                const SizedBox(width: 6),
                HubBadge(
                  label: '${step.repeatCount}×',
                  type: HubBadgeType.success,
                ),
              ],
              if (arabicText != null && arabicText.isNotEmpty) ...[
                const SizedBox(width: 6),
                HubTouchFeedback(
                  onTap: () {
                    Clipboard.setData(ClipboardData(text: arabicText));
                    showHubToast(
                      context,
                      isUrdu ? 'عربی متن کاپی ہو گیا' : 'Arabic text copied',
                    );
                  },
                  borderRadius: BorderRadius.circular(8),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: HubColors.surfaceElevated(isDark),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          PhosphorIcons.copyBold,
                          size: 12,
                          color: HubColors.textMuted(isDark),
                        ),
                        const SizedBox(width: 4),
                        Text(
                          isUrdu ? 'کاپی' : 'Copy',
                          style: TextStyle(
                            fontFamily: isUrdu ? urduFontFamily : 'Urbanist',
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: HubColors.textMuted(isDark),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ],
          ),
          if (badgeLabel != null && badgeLabel.isNotEmpty) ...[
            const SizedBox(height: 8),
            HubBadge(
              label: badgeLabel,
              type: step.badgeType,
            ),
          ],
          if (step.hasJanazahVariants && onJanazahTypeChanged != null) ...[
            const SizedBox(height: 12),
            HubSegmentedTabBar(
              height: 40,
              items: kJanazahDuaVariants
                  .map((v) => isUrdu ? v.labelUr : v.labelEn)
                  .toList(growable: false),
              selectedIndex: JanazahDeceasedType.values.indexOf(janazahType),
              onTabSelected: (index) {
                onJanazahTypeChanged!(JanazahDeceasedType.values[index]);
              },
            ),
          ],
          if (arabicText != null && arabicText.isNotEmpty) ...[
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: Text(
                arabicText,
                textAlign: TextAlign.right,
                textDirection: TextDirection.rtl,
                style: TextStyle(
                  color: HubColors.textPrimary(isDark),
                  fontFamily: arabicFontFamily,
                  fontSize: arabicFontSize,
                  height: 1.75,
                ),
              ),
            ),
          ],
          if (!isUrdu &&
              showTransliteration &&
              transliteration != null &&
              transliteration.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              transliteration,
              style: TextStyle(
                color: HubColors.textMuted(isDark),
                fontFamily: 'Urbanist',
                fontSize: 13.5,
                fontStyle: FontStyle.italic,
                height: 1.45,
              ),
            ),
          ],
          if (translation.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              translation,
              textAlign: isUrdu ? TextAlign.right : TextAlign.left,
              textDirection: isUrdu ? TextDirection.rtl : TextDirection.ltr,
              style: TextStyle(
                color: HubColors.textSecondary(isDark),
                fontFamily: isUrdu ? urduFontFamily : 'Urbanist',
                fontSize: 15.5,
                height: isUrdu ? 1.65 : 1.45,
              ),
            ),
          ],
          if (note != null && note.isNotEmpty) ...[
            const SizedBox(height: 10),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              decoration: BoxDecoration(
                color: HubColors.surfaceElevated(isDark),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                note,
                textAlign: isUrdu ? TextAlign.right : TextAlign.left,
                textDirection: isUrdu ? TextDirection.rtl : TextDirection.ltr,
                style: TextStyle(
                  color: HubColors.textMuted(isDark),
                  fontFamily: isUrdu ? urduFontFamily : 'Urbanist',
                  fontSize: 12.5,
                  height: isUrdu ? 1.6 : 1.35,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Frosted bottom sheet for Arabic font size and transliteration visibility.
class WorshipDisplaySettingsSheet extends StatefulWidget {
  const WorshipDisplaySettingsSheet({
    super.key,
    required this.initialFontSize,
    required this.initialShowTransliteration,
    required this.onFontSizeChanged,
    required this.onTransliterationChanged,
  });

  final double initialFontSize;
  final bool initialShowTransliteration;
  final ValueChanged<double> onFontSizeChanged;
  final ValueChanged<bool> onTransliterationChanged;

  static Future<void> show(
    BuildContext context, {
    required double initialFontSize,
    required bool initialShowTransliteration,
    required ValueChanged<double> onFontSizeChanged,
    required ValueChanged<bool> onTransliterationChanged,
  }) {
    final isUrdu = Localizations.localeOf(context).languageCode == 'ur';
    return HubBottomSheet.show<void>(
      context: context,
      title: isUrdu ? 'نمائش کی ترتیبات' : 'Reading Display',
      subtitle: isUrdu
          ? 'عربی فونٹ سائز اور تلفظ کی ترتیب'
          : 'Adjust Arabic script size & transliteration',
      child: WorshipDisplaySettingsSheet(
        initialFontSize: initialFontSize,
        initialShowTransliteration: initialShowTransliteration,
        onFontSizeChanged: onFontSizeChanged,
        onTransliterationChanged: onTransliterationChanged,
      ),
    );
  }

  @override
  State<WorshipDisplaySettingsSheet> createState() =>
      _WorshipDisplaySettingsSheetState();
}

class _WorshipDisplaySettingsSheetState
    extends State<WorshipDisplaySettingsSheet> {
  late double _fontSize = widget.initialFontSize;
  late bool _showTransliteration = widget.initialShowTransliteration;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isUrdu = Localizations.localeOf(context).languageCode == 'ur';
    final gold = HubColors.goldIcon(isDark);

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          HubSheetGroupCard(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          isUrdu ? 'عربی فونٹ سائز' : 'Arabic Script Size',
                          style: TextStyle(
                            fontFamily: isUrdu ? urduFontFamily : 'Urbanist',
                            fontSize: 14.5,
                            fontWeight: FontWeight.w600,
                            color: HubColors.textPrimary(isDark),
                          ),
                        ),
                        HubBadge(
                          label: '${_fontSize.round()} px',
                          type: HubBadgeType.success,
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    SliderTheme(
                      data: SliderTheme.of(context).copyWith(
                        activeTrackColor: gold,
                        inactiveTrackColor: HubColors.border(isDark),
                        thumbColor: gold,
                        overlayColor: gold.withValues(alpha: 0.16),
                        activeTickMarkColor: Colors.transparent,
                        inactiveTickMarkColor: Colors.transparent,
                        trackHeight: 4,
                      ),
                      child: Slider(
                        value: _fontSize,
                        min: 24,
                        max: 38,
                        divisions: 7,
                        onChanged: (val) {
                          setState(() => _fontSize = val);
                          widget.onFontSizeChanged(val);
                        },
                      ),
                    ),
                  ],
                ),
              ),
              if (!isUrdu)
                HubSheetToggleTile(
                  icon: PhosphorIcons.translate,
                  title: 'Show Transliteration',
                  subtitle: 'Display phonetic Latin pronunciation',
                  value: _showTransliteration,
                  onChanged: (val) {
                    setState(() => _showTransliteration = val);
                    widget.onTransliterationChanged(val);
                  },
                ),
            ],
          ),
        ],
      ),
    );
  }
}

