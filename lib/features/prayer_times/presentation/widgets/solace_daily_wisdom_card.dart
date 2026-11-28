import 'package:flutter/material.dart';
import 'package:muslim_hub/core/theme/app_colors.dart';
import 'package:muslim_hub/core/typography/localized_font.dart';
import 'package:muslim_hub/data/static_data/prayer_daily_wisdom_data.dart';
import 'package:flutter/services.dart';
import 'package:muslim_hub/core/components/hub_toast.dart';
import 'package:share_plus/share_plus.dart';

class DailyWisdomCard extends StatelessWidget {
  const DailyWisdomCard({
    super.key,
    required this.wisdom,
    required this.isDark,
    required this.isUrdu,
  });

  final PrayerDailyWisdom wisdom;
  final bool isDark;
  final bool isUrdu;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: HubColors.surface(isDark),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: HubColors.borderSubtle(isDark), width: 0.8),
      ),
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    wisdom.type == PrayerWisdomType.quran
                        ? Icons.menu_book_rounded
                        : Icons.format_quote_rounded,
                    size: 15,
                    color: HubColors.goldAccent,
                  ),
                  const SizedBox(width: 5),
                  Text(
                    wisdom.type == PrayerWisdomType.quran
                        ? (isUrdu ? 'آیتِ مبارکہ' : 'Holy Quran')
                        : (isUrdu ? 'حدیثِ مبارکہ' : 'Sahih Hadith'),
                    style: TextStyle(
                      fontFamily: 'Urbanist',
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: isDark ? HubColors.goldSoft : HubColors.goldAccent,
                    ),
                  ),
                ],
              ),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    icon: const Icon(Icons.copy_outlined, size: 17),
                    tooltip: 'Copy',
                    color: HubColors.textMuted(isDark),
                    style: IconButton.styleFrom(
                      padding: const EdgeInsets.all(6),
                      minimumSize: Size.zero,
                    ),
                    onPressed: () {
                      HapticFeedback.lightImpact();
                      final text =
                          '${wisdom.arabicText}\n\n'
                          '${isUrdu ? wisdom.urduTranslation : wisdom.englishTranslation}\n\n'
                          '— ${wisdom.reference}\n(Shared from Muslim Hub)';
                      Clipboard.setData(ClipboardData(text: text));
                      showHubToast(
                        context,
                        isUrdu ? 'متن کاپی ہو گیا' : 'Copied to clipboard',
                      );
                    },
                  ),
                  IconButton(
                    icon: const Icon(Icons.share_outlined, size: 17),
                    tooltip: 'Share',
                    color: HubColors.textMuted(isDark),
                    style: IconButton.styleFrom(
                      padding: const EdgeInsets.all(6),
                      minimumSize: Size.zero,
                    ),
                    onPressed: () {
                      HapticFeedback.lightImpact();
                      final text =
                          '${wisdom.arabicText}\n\n'
                          '${isUrdu ? wisdom.urduTranslation : wisdom.englishTranslation}\n\n'
                          '— ${wisdom.reference}\n\nShared from Muslim Hub';
                      SharePlus.instance.share(ShareParams(text: text));
                    },
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            isUrdu ? wisdom.titleUr : wisdom.titleEn,
            style: TextStyle(
              fontFamily: 'Urbanist',
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: HubColors.textPrimary(isDark),
            ),
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF101715) : const Color(0xFFF5F8F6),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Text(
              wisdom.arabicText,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: arabicFontFamily,
                fontSize: 21,
                height: 1.85,
                color: HubColors.textPrimary(isDark),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            isUrdu ? wisdom.urduTranslation : wisdom.englishTranslation,
            textAlign: isUrdu ? TextAlign.right : TextAlign.left,
            style: TextStyle(
              fontFamily: 'Urbanist',
              fontSize: 13.5,
              height: 1.5,
              color: HubColors.textSecondary(isDark),
            ),
          ),
          const SizedBox(height: 10),
          Align(
            alignment: isUrdu ? Alignment.centerLeft : Alignment.centerRight,
            child: Text(
              '— ${wisdom.reference}',
              style: const TextStyle(
                fontFamily: 'Urbanist',
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: HubColors.sagePrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

