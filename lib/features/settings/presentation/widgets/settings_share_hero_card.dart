import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_islamic_icons/flutter_islamic_icons.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:muslim_hub/core/design_system/hub_design_system.dart';
import 'package:muslim_hub/core/typography/localized_font.dart';
import 'package:muslim_hub/core/utils/test_environment.dart';
import 'package:muslim_hub/data/services/analytics_service.dart';
import 'package:muslim_hub/features/settings/presentation/widgets/settings_sheets.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';
import 'package:share_plus/share_plus.dart';

/// Builds a warm, humanized, dash-free share message strictly localized to
/// Pure English (`isUrdu == false`) or Pure Urdu (`isUrdu == true`).
String buildShareAppMessage({required bool isUrdu}) {
  final link = playStoreUri.toString();
  if (isUrdu) {
    return 'السلام علیکم!\n\n'
        'میں اپنی روزمرہ نمازوں، تلاوتِ قرآن اور مسنون دعاؤں کے لیے مسلم ہب استعمال کر رہا ہوں اور واقعی دل کو بہت سکون ملا ہے۔ '
        'سوچا صدقہ جاریہ کی نیت سے آپ کے ساتھ بھی شیئر کروں۔ '
        'اللہ تعالیٰ ہماری تمام عبادات قبول فرمائے اور آپ کی زندگی میں برکت عطا فرمائے۔\n\n'
        'مسلم ہب ڈاؤن لوڈ کریں:\n$link';
  }
  return 'Assalamu Alaikum!\n\n'
      'I have been using Muslim Hub for my daily prayers, Quran recitation, and authentic duas, and it has brought real calm to my routine. '
      'Thought of sharing it with you as a small Sadaqah Jariyah. '
      'May Allah accept our good deeds and fill your days with barakah.\n\n'
      'Download Muslim Hub:\n$link';
}

/// Refined Warm Parchment / Smoked Obsidian Editorial Sadaqah Jariyah card.
///
/// Full-width balanced composition: lantern badge + title & reference header,
/// centered DigitalKhattIndoPak Hadith inside a quiet recessed manuscript panel,
/// concise translation, and a clean full-width Obsidian / Champagne Gold CTA.
class SettingsShareHeroCard extends ConsumerWidget {
  const SettingsShareHeroCard({super.key});

  Future<void> _shareApp(WidgetRef ref, {required bool isUrdu}) async {
    if (!isTestBinding) {
      HapticFeedback.lightImpact();
    }
    ref.read(analyticsServiceProvider).logSettingsShareAppTapped();
    await SharePlus.instance.share(
      ShareParams(
        text: buildShareAppMessage(isUrdu: isUrdu),
        subject: isUrdu ? 'مسلم ہب' : 'Muslim Hub',
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isUrdu = Localizations.localeOf(context).languageCode == 'ur';
    final fontFamily = localizedFontFamily(context);
    final goldTint = HubDesignTokens.iconForeground(isDark);

    return HubEditorialCard(
      tone: HubEditorialTone.parchment,
      onTap: () => _shareApp(ref, isUrdu: isUrdu),
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          // 1. Header Row: Lantern Emblem + Sadaqah Jariyah + Reference Pill
          Row(
            children: [
              const HubIconBadge(
                icon: FlutterIslamicIcons.lantern,
                size: 32,
                iconSize: 16,
                borderRadius: 9,
              ),
              const SizedBox(width: 9),
              Expanded(
                child: Text(
                  isUrdu ? 'صدقہ جاریہ' : 'Sadaqah Jariyah',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: goldTint,
                    fontFamily: fontFamily,
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    height: isUrdu ? 1.45 : 1.2,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                decoration: BoxDecoration(
                  color: HubDesignTokens.parchmentRecess(isDark),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  isUrdu ? 'صحیح مسلم ۱۸۹۳' : 'Sahih Muslim 1893',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: HubColors.textSecondary(isDark),
                    fontFamily: fontFamily,
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    height: isUrdu ? 1.35 : 1.15,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 14),

          // 2. Centered Full-Width Arabic Hadith in Quiet Recessed Panel
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
            decoration: BoxDecoration(
              color: HubDesignTokens.parchmentRecess(isDark),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: HubDesignTokens.parchmentBorder(isDark),
                width: 0.85,
              ),
            ),
            child: Column(
              children: [
                Directionality(
                  textDirection: TextDirection.rtl,
                  child: Text(
                    '«مَنْ دَلَّ عَلَى خَيْرٍ فَلَهُ مِثْلُ أَجْرِ فَاعِلِهِ»',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: HubColors.textPrimary(isDark),
                      fontFamily: HubTypography.arabicFontFamily,
                      fontFamilyFallback: HubTypography.arabicFontFallback,
                      fontSize: 24,
                      height: 1.75,
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  isUrdu
                      ? 'جس نے کسی نیکی کی رہنمائی کی، اسے نیکی کرنے والے کے برابر اجر ملے گا۔'
                      : '“Whoever guides someone to goodness earns a reward like the one who did it.”',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: HubColors.textSecondary(isDark),
                    fontFamily: fontFamily,
                    fontSize: 12.5,
                    height: isUrdu ? 1.6 : 1.42,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 14),

          // 3. Full-Width Tactile Obsidian / Champagne Gold Share CTA
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: HubDesignTokens.primaryButtonBg(isDark),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  PhosphorIcons.shareNetwork,
                  color: HubDesignTokens.primaryButtonFg(isDark),
                  size: 15.5,
                ),
                const SizedBox(width: 8),
                Flexible(
                  child: Text(
                    isUrdu ? 'مسلم ہب شیئر کریں' : 'Share Muslim Hub',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: HubDesignTokens.primaryButtonFg(isDark),
                      fontFamily: fontFamily,
                      fontSize: 13.5,
                      fontWeight: FontWeight.w700,
                      height: isUrdu ? 1.4 : 1.15,
                    ),
                  ),
                ),
                const SizedBox(width: 5),
                Icon(
                  HubIcons.chevron(context),
                  color: HubDesignTokens.primaryButtonFg(isDark)
                      .withValues(alpha: 0.85),
                  size: 13.5,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
