import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:muslim_hub/core/theme/app_colors.dart';
import 'package:muslim_hub/core/theme/hub_spacing.dart';
import 'package:muslim_hub/core/typography/localized_font.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';

class SacredAyahCanvas extends StatelessWidget {
  const SacredAyahCanvas({
    super.key,
    required this.arabicFontSize,
    required this.translationFontSize,
    required this.showTranslation,
    required this.previewTranslation,
    required this.translationEditionId,
    required this.onPresetSelected,
  });

  final double arabicFontSize;
  final double translationFontSize;
  final bool showTranslation;
  final String? previewTranslation;
  final String translationEditionId;
  final void Function(double arabicSize, double translationSize)
      onPresetSelected;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isUrdu = Localizations.localeOf(context).languageCode == 'ur' ||
        translationEditionId.toLowerCase().startsWith('ur');

    final bgGradient = isDark
        ? const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF141C18), Color(0xFF0D1411)],
          )
        : const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFFFBFDFC), Color(0xFFF2F6F4)],
          );

    final resolvedTranslation = previewTranslation ??
        (isUrdu
            ? 'اللہ کے نام سے جو رحمان و رحیم ہے'
            : 'In the name of God, The Most Gracious, The Dispenser of Grace:');

    final presets = [
      ('Compact', 22.0, 13.0),
      ('Balanced', 28.0, 16.0),
      ('Spacious', 34.0, 18.0),
      ('Grand', 40.0, 22.0),
    ];

    return Container(
      decoration: BoxDecoration(
        gradient: bgGradient,
        borderRadius: BorderRadius.circular(HubSpacing.radiusHero),
        border: Border.all(
          color: isDark ? const Color(0xFF22312A) : const Color(0xFFDFE7E2),
          width: 0.8,
        ),
      ),
      padding: const EdgeInsets.all(HubSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 26,
                    height: 26,
                    decoration: BoxDecoration(
                      color: HubColors.sagePrimary.withValues(alpha: 0.15),
                      shape: BoxShape.circle,
                    ),
                    child: Center(
                      child: PhosphorIcon(
                        PhosphorIcons.bookOpenTextFill,
                        size: 13,
                        color: HubColors.sagePrimary,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'Surah Al-Faatiha • 1:1',
                    style: TextStyle(
                      fontFamily: 'Urbanist',
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: isDark
                          ? const Color(0xFF6EE7B7)
                          : const Color(0xFF055C43),
                      letterSpacing: 0.4,
                    ),
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: isDark
                      ? const Color(0xFF1E2C24)
                      : const Color(0xFFE6F3ED),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: isDark
                        ? const Color(0xFF2D4437)
                        : const Color(0xFFCDE4D7),
                    width: 0.7,
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 5,
                      height: 5,
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        color: Color(0xFF10B981),
                      ),
                    ),
                    const SizedBox(width: 5),
                    Text(
                      'Live Canvas',
                      style: TextStyle(
                        fontFamily: 'Urbanist',
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        color: isDark
                            ? const Color(0xFF6EE7B7)
                            : const Color(0xFF065F46),
                        letterSpacing: 0.5,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Directionality(
            textDirection: TextDirection.rtl,
            child: Text(
              'بِسْمِ ٱللَّهِ ٱلرَّحْمَٰنِ ٱلرَّحِيمِ',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: arabicFontFamily,
                fontSize: arabicFontSize,
                height: 1.85,
                color: isDark
                    ? const Color(0xFF6EE7B7)
                    : const Color(0xFF055C43),
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          if (showTranslation) ...[
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: Container(
                    height: 0.8,
                    color: isDark
                        ? const Color(0xFF26382F)
                        : const Color(0xFFE2E8F0),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  child: PhosphorIcon(
                    PhosphorIcons.sparkleFill,
                    size: 11,
                    color: const Color(0xFFC5A059),
                  ),
                ),
                Expanded(
                  child: Container(
                    height: 0.8,
                    color: isDark
                        ? const Color(0xFF26382F)
                        : const Color(0xFFE2E8F0),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Directionality(
              textDirection: isUrdu ? TextDirection.rtl : TextDirection.ltr,
              child: Text(
                resolvedTranslation,
                textAlign: isUrdu ? TextAlign.right : TextAlign.center,
                style: TextStyle(
                  fontFamily: isUrdu ? 'Noto Nastaliq Urdu' : 'Urbanist',
                  fontSize: translationFontSize,
                  height: 1.5,
                  fontWeight: FontWeight.w400,
                  color: isDark
                      ? const Color(0xFFCBD5E1)
                      : const Color(0xFF475569),
                ),
              ),
            ),
          ],
          const SizedBox(height: 18),
          Row(
            children: [
              Text(
                'PRESETS:',
                style: TextStyle(
                  fontFamily: 'Urbanist',
                  fontSize: 10,
                  fontWeight: FontWeight.w800,
                  color: HubColors.textMuted(isDark),
                  letterSpacing: 0.6,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  physics: const BouncingScrollPhysics(),
                  child: Row(
                    children: presets.map((p) {
                      final (name, aSize, tSize) = p;
                      final isSelected = (arabicFontSize - aSize).abs() < 1.5 &&
                          (translationFontSize - tSize).abs() < 1.5;

                      return Padding(
                        padding: const EdgeInsets.only(right: 6),
                        child: InkWell(
                          onTap: () {
                            HapticFeedback.selectionClick();
                            onPresetSelected(aSize, tSize);
                          },
                          borderRadius: BorderRadius.circular(10),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 5,
                            ),
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? HubColors.sagePrimary
                                  : (isDark
                                      ? const Color(0xFF1A2620)
                                      : const Color(0xFFE8F1EC)),
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(
                                color: isSelected
                                    ? HubColors.sagePrimary
                                    : (isDark
                                        ? const Color(0xFF283A31)
                                        : const Color(0xFFD4E3DB)),
                                width: 0.8,
                              ),
                            ),
                            child: Text(
                              name,
                              style: TextStyle(
                                fontFamily: 'Urbanist',
                                fontSize: 11,
                                fontWeight: isSelected
                                    ? FontWeight.w700
                                    : FontWeight.w500,
                                color: isSelected
                                    ? Colors.white
                                    : (isDark
                                        ? const Color(0xFF94A3B8)
                                        : const Color(0xFF475569)),
                              ),
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

