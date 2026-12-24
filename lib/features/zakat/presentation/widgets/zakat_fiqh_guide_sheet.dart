import 'package:flutter/material.dart';
import 'package:muslim_hub/core/design_system/hub_design_system.dart';
import 'package:muslim_hub/core/typography/localized_font.dart';

/// Opens a humanized English & Urdu Fiqh & Nisab guidance sheet.
Future<void> showZakatFiqhGuideSheet(BuildContext context) {
  final isDark = Theme.of(context).brightness == Brightness.dark;
  final isUrdu = isUrduLocale(context);
  final font = localizedFontFamily(context);

  final sections = isUrdu
      ? [
          (
            'زکوٰۃ کس پر فرض ہے؟',
            'ہر بالغ اور عاقل مسلمان پر جس کے پاس ایک قمری سال (حول) تک نصاب کے برابر یا اس سے زائد قابلِ زکوٰۃ مال موجود ہو۔',
          ),
          (
            'سونا بمقابلہ چاندی کا نصاب',
            'چاندی کا نصاب ۵۲.۵ تولہ (۶۱۲.۳۶ گرام) اور سونے کا نصاب ۷.۵ تولہ (۸۷.۴۸ گرام) ہے۔ مستحقین کی بہتری کے لیے چاندی کا نصاب زیادہ محتاط سمجھا جاتا ہے۔',
          ),
          (
            'زکوٰۃ کے ۸ مستحقین (سورۃ التوبہ ۹:۶۰)',
            'فقراء، مساکین، عاملینِ زکوٰۃ، تالیفِ قلب، گردنیں آزاد کرانے، مقروض افراد، فی سبیل اللہ، اور مسافر۔',
          ),
        ]
      : [
          (
            'Who Is Required to Pay Zakat?',
            'Every adult Muslim who owns net zakatable wealth equal to or above the Nisab threshold for one full lunar year (Hawl) pays 2.5% of that net wealth.',
          ),
          (
            'Silver vs. Gold Nisab',
            'Silver Nisab is 52.5 tolas (612.36g) and Gold Nisab is 7.5 tolas (87.48g). Silver Nisab is widely recommended by scholars (including the Hanafi school) as it benefits more people in need.',
          ),
          (
            'The 8 Recipients (Surah At-Tawbah 9:60)',
            'The poor, the needy, Zakat administrators, those whose hearts are inclined to Islam, freeing captives, those in debt, in the cause of Allah, and the stranded traveler.',
          ),
        ];

  return HubBottomSheet.show<void>(
    context: context,
    title: isUrdu ? 'زکوٰۃ اور نصاب رہنمائی' : 'Zakat & Nisab Guide',
    child: Padding(
      padding: const EdgeInsets.fromLTRB(
        HubSpacing.lg,
        HubSpacing.md,
        HubSpacing.lg,
        HubSpacing.xl,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var i = 0; i < sections.length; i++) ...[
            if (i > 0) const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: isDark
                    ? const Color(0xFF221F1A)
                    : const Color(0xFFF5EFE4),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: HubColors.goldAccent.withValues(
                    alpha: isDark ? 0.24 : 0.20,
                  ),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    sections[i].$1,
                    style: TextStyle(
                      fontFamily: font,
                      fontSize: 14.5,
                      fontWeight: FontWeight.w700,
                      color: HubColors.textPrimary(isDark),
                      height: isUrdu ? 1.5 : 1.25,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    sections[i].$2,
                    style: TextStyle(
                      fontFamily: font,
                      fontSize: 12.5,
                      color: HubColors.textSecondary(isDark),
                      height: isUrdu ? 1.6 : 1.45,
                    ),
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 16),
          HubSheetPrimaryButton(
            label: isUrdu ? 'سمجھ آ گئی' : 'Got It',
            onTap: () => Navigator.of(context).pop(),
          ),
        ],
      ),
    ),
  );
}

