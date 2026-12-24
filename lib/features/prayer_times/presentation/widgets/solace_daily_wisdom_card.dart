import 'package:adhan/adhan.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:muslim_hub/core/components/hub_toast.dart';
import 'package:muslim_hub/core/design_system/hub_design_system.dart';
import 'package:muslim_hub/core/typography/localized_font.dart';
import 'package:muslim_hub/data/static_data/prayer_daily_wisdom_data.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';
import 'package:share_plus/share_plus.dart';

/// Unified Warm Parchment Editorial Card combining the prayer's Sahih Hadith
/// and concise Prophetic Sunnah note — zero redundant white boxes.
class DailyWisdomCard extends StatelessWidget {
  const DailyWisdomCard({
    super.key,
    required this.wisdom,
    required this.isDark,
    required this.isUrdu,
    this.prayer,
  });

  final PrayerDailyWisdom wisdom;
  final Prayer? prayer;
  final bool isDark;
  final bool isUrdu;

  String _sunnahNote(Prayer? p) {
    return switch (p) {
      Prayer.fajr => isUrdu
          ? 'سنت: فجر کی دو سنتوں میں سورۃ الکافرون اور سورۃ الاخلاص پڑھنا مسنون ہے۔'
          : 'Sunnah: Recite Surah Al-Kafirun & Surah Al-Ikhlas in the 2 Fajr Sunnah rak\'ahs.',
      Prayer.dhuhr => isUrdu
          ? 'سنت: ظہر سے پہلے چار رکعت سنتوں کا اہتمام کریں — یہ آسمان کے دروازے کھلنے کا وقت ہے۔'
          : 'Sunnah: Guard the 4 Sunnah before Dhuhr — an hour when the gates of heaven open.',
      Prayer.asr => isUrdu
          ? 'سنت: عصر سے پہلے چار رکعت سنتیں رحمتِ الٰہی کا باعث ہیں۔'
          : 'Sunnah: Praying 4 voluntary rak\'ahs before Asr brings Allah\'s mercy.',
      Prayer.maghrib => isUrdu
          ? 'سنت: اذان کے فوراً بعد مغرب ادا کریں اور بعد میں دو رکعت سنت مؤکدہ پڑھیں۔'
          : 'Sunnah: Hasten to pray Maghrib upon adhan, followed by 2 Sunnah Mu\'akkadah.',
      Prayer.isha => isUrdu
          ? 'سنت: عشاء کے بعد وتر کو اپنی رات کی آخری نماز بنائیں۔'
          : 'Sunnah: Conclude your night with Witr prayer after Isha.',
      _ => '',
    };
  }

  @override
  Widget build(BuildContext context) {
    final fontFamily = localizedFontFamily(context);
    final goldTint = HubDesignTokens.iconForeground(isDark);
    final sunnah = _sunnahNote(prayer);

    return HubEditorialCard(
      tone: HubEditorialTone.parchment,
      padding: const EdgeInsets.fromLTRB(18, 16, 16, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Top Row: Kicker + Copy & Share Actions
          Row(
            children: [
              Icon(
                wisdom.type == PrayerWisdomType.quran
                    ? PhosphorIcons.bookOpenText
                    : PhosphorIcons.quotes,
                size: 15,
                color: goldTint,
              ),
              const SizedBox(width: 6),
              Text(
                wisdom.type == PrayerWisdomType.quran
                    ? (isUrdu ? 'آیتِ مبارکہ' : 'Holy Quran')
                    : (isUrdu ? 'حدیثِ مبارکہ' : 'Sahih Hadith'),
                style: TextStyle(
                  fontFamily: fontFamily,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: goldTint,
                ),
              ),
              const Spacer(),
              IconButton(
                icon: const Icon(PhosphorIcons.copy, size: 17),
                tooltip: 'Copy',
                color: HubColors.textSecondary(isDark),
                style: IconButton.styleFrom(
                  padding: const EdgeInsets.all(6),
                  minimumSize: Size.zero,
                ),
                onPressed: () {
                  HapticFeedback.lightImpact();
                  final text =
                      '${wisdom.arabicText}\n\n'
                      '${isUrdu ? wisdom.urduTranslation : wisdom.englishTranslation}\n\n'
                      '— ${wisdom.reference} (Muslim Hub)';
                  Clipboard.setData(ClipboardData(text: text));
                  showHubToast(
                    context,
                    isUrdu ? 'متن کاپی ہو گیا' : 'Copied to clipboard',
                  );
                },
              ),
              IconButton(
                icon: const Icon(PhosphorIcons.shareNetwork, size: 17),
                tooltip: 'Share',
                color: HubColors.textSecondary(isDark),
                style: IconButton.styleFrom(
                  padding: const EdgeInsets.all(6),
                  minimumSize: Size.zero,
                ),
                onPressed: () {
                  HapticFeedback.lightImpact();
                  final text =
                      '${wisdom.arabicText}\n\n'
                      '${isUrdu ? wisdom.urduTranslation : wisdom.englishTranslation}\n\n'
                      '— ${wisdom.reference}\n— Muslim Hub';
                  SharePlus.instance.share(ShareParams(text: text));
                },
              ),
            ],
          ),

          const SizedBox(height: 6),

          // Title
          Text(
            isUrdu ? wisdom.titleUr : wisdom.titleEn,
            style: TextStyle(
              fontFamily: fontFamily,
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: HubColors.textPrimary(isDark),
            ),
          ),

          const SizedBox(height: 10),

          // Calligraphic Arabic Hadith/Ayah
          Directionality(
            textDirection: TextDirection.rtl,
            child: Text(
              wisdom.arabicText,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: HubTypography.arabicFontFamily,
                fontFamilyFallback: HubTypography.arabicFontFallback,
                fontSize: 26,
                height: 1.85,
                color: HubColors.textPrimary(isDark),
              ),
            ),
          ),

          const SizedBox(height: 8),

          // Translation
          Text(
            isUrdu ? wisdom.urduTranslation : wisdom.englishTranslation,
            textAlign: isUrdu ? TextAlign.right : TextAlign.left,
            style: TextStyle(
              fontFamily: fontFamily,
              fontSize: 13,
              height: isUrdu ? 1.6 : 1.48,
              color: HubColors.textSecondary(isDark),
            ),
          ),

          const SizedBox(height: 8),

          // Reference
          Align(
            alignment: isUrdu ? Alignment.centerLeft : Alignment.centerRight,
            child: Text(
              '— ${wisdom.reference}',
              style: TextStyle(
                fontFamily: fontFamily,
                fontSize: 11.5,
                fontWeight: FontWeight.w700,
                color: goldTint,
              ),
            ),
          ),

          // Integrated concise Sunnah note
          if (sunnah.isNotEmpty) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
              decoration: BoxDecoration(
                color: HubDesignTokens.parchmentRecess(isDark),
                borderRadius: BorderRadius.circular(11),
              ),
              child: Text(
                sunnah,
                style: TextStyle(
                  fontFamily: fontFamily,
                  fontSize: 12,
                  height: isUrdu ? 1.55 : 1.4,
                  fontWeight: FontWeight.w500,
                  color: HubColors.textSecondary(isDark),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
