import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';
import 'package:muslim_hub/core/components/hub_toast.dart';
import 'package:muslim_hub/core/design_system/hub_design_system.dart';
import 'package:muslim_hub/core/typography/localized_font.dart';
import 'package:muslim_hub/data/models/dua_item.dart';

/// Editorial Warm Parchment Arabic Manuscript Card with 1-tap Active Recall
/// ("Memorize") mode and tactile Copy action.
class DuaManuscriptCard extends StatefulWidget {
  const DuaManuscriptCard({
    super.key,
    required this.dua,
    required this.isDark,
    required this.isUrdu,
    required this.arabicFontSize,
  });

  final DuaItem dua;
  final bool isDark;
  final bool isUrdu;
  final double arabicFontSize;

  @override
  State<DuaManuscriptCard> createState() => _DuaManuscriptCardState();
}

class _DuaManuscriptCardState extends State<DuaManuscriptCard> {
  bool _memorizeMode = false;
  bool _peeking = false;

  @override
  Widget build(BuildContext context) {
    final isDark = widget.isDark;
    final isUrdu = widget.isUrdu;
    final gold = HubColors.goldIcon(isDark);
    final isHiddenForPractice = _memorizeMode && !_peeking;

    return HubEditorialCard(
      tone: HubEditorialTone.parchment,
      borderRadius: 22,
      padding: const EdgeInsets.fromLTRB(18, 14, 18, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Quiet Toolbar: Memorize (Active Recall) + Copy
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              HubTouchFeedback(
                key: const ValueKey('dua_memorize_toggle'),
                onTap: () {
                  HapticFeedback.selectionClick();
                  setState(() {
                    _memorizeMode = !_memorizeMode;
                    _peeking = false;
                  });
                },
                borderRadius: BorderRadius.circular(999),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 220),
                  curve: Curves.easeOutCubic,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 11,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: _memorizeMode
                        ? HubColors.goldSurface(isDark)
                        : HubColors.surface(isDark),
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(
                      color: _memorizeMode
                          ? HubColors.goldBorder(isDark)
                          : HubDesignTokens.parchmentBorder(isDark),
                      width: 0.9,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        _memorizeMode
                            ? PhosphorIcons.eyeSlashBold
                            : PhosphorIcons.graduationCap,
                        size: 14,
                        color: _memorizeMode
                            ? gold
                            : HubColors.textSecondary(isDark),
                      ),
                      const SizedBox(width: 5),
                      Text(
                        isUrdu ? 'یاد کریں' : 'Memorize',
                        style: TextStyle(
                          fontFamily: isUrdu ? urduFontFamily : 'Urbanist',
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                          color: _memorizeMode
                              ? gold
                              : HubColors.textSecondary(isDark),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              HubTouchFeedback(
                onTap: () {
                  Clipboard.setData(
                    ClipboardData(text: widget.dua.arabicText),
                  );
                  showHubToast(
                    context,
                    isUrdu ? 'عربی متن کاپی ہو گیا' : 'Arabic text copied',
                  );
                },
                borderRadius: BorderRadius.circular(999),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 11,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: HubColors.surface(isDark),
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(
                      color: HubDesignTokens.parchmentBorder(isDark),
                      width: 0.9,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        PhosphorIcons.copy,
                        size: 13.5,
                        color: HubColors.textSecondary(isDark),
                      ),
                      const SizedBox(width: 5),
                      Text(
                        isUrdu ? 'کاپی' : 'Copy',
                        style: TextStyle(
                          fontFamily: isUrdu ? urduFontFamily : 'Urbanist',
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                          color: HubColors.textSecondary(isDark),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 16),

          // Quiet Antique Gold Hairline Rule
          Container(
            height: 1,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Colors.transparent,
                  HubColors.goldBorder(isDark),
                  Colors.transparent,
                ],
                stops: const [0.05, 0.5, 0.95],
              ),
            ),
          ),

          const SizedBox(height: 20),

          // Arabic Calligraphy with Active Recall Tap-to-Peek
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: _memorizeMode
                ? () {
                    HapticFeedback.selectionClick();
                    setState(() => _peeking = !_peeking);
                  }
                : null,
            child: Stack(
              alignment: Alignment.center,
              children: [
                AnimatedOpacity(
                  duration: const Duration(milliseconds: 240),
                  curve: Curves.easeOutCubic,
                  opacity: isHiddenForPractice ? 0.08 : 1.0,
                  child: Directionality(
                    textDirection: TextDirection.rtl,
                    child: Text(
                      widget.dua.cleanArabicText,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontFamily: HubTypography.arabicFontFamily,
                        fontFamilyFallback: HubTypography.arabicFontFallback,
                        fontSize: widget.arabicFontSize,
                        height: 1.95,
                        color: isDark
                            ? const Color(0xFFF7F3EA)
                            : HubColors.lightTextPrimary,
                      ),
                    ),
                  ),
                ),
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 220),
                  switchInCurve: Curves.easeOutBack,
                  transitionBuilder: (child, anim) => ScaleTransition(
                    scale: Tween<double>(begin: 0.9, end: 1.0).animate(anim),
                    child: FadeTransition(opacity: anim, child: child),
                  ),
                  child: isHiddenForPractice
                      ? Container(
                          key: const ValueKey('peek_pill'),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: HubColors.surface(isDark),
                            borderRadius: BorderRadius.circular(999),
                            border: Border.all(
                              color: HubColors.goldBorder(isDark),
                              width: 0.9,
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                PhosphorIcons.eyeBold,
                                size: 15,
                                color: gold,
                              ),
                              const SizedBox(width: 6),
                              Text(
                                isUrdu
                                    ? 'عربی دیکھنے کے لیے ٹیپ کریں'
                                    : 'Tap to peek Arabic',
                                style: TextStyle(
                                  fontFamily: isUrdu
                                      ? urduFontFamily
                                      : 'Urbanist',
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w600,
                                  color: HubColors.textPrimary(isDark),
                                ),
                              ),
                            ],
                          ),
                        )
                      : const SizedBox.shrink(key: ValueKey('peek_empty')),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
