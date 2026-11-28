import 'package:flutter/material.dart';
import 'package:muslim_hub/core/theme/app_colors.dart';
import 'package:muslim_hub/core/typography/localized_font.dart';

/// Scrollable Hadith & Sunnah guide list rendered inside [HubDialog].
class AmalSunnahGuideContent extends StatelessWidget {
  const AmalSunnahGuideContent({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isUrdu = Localizations.localeOf(context).languageCode == 'ur';

    final items = [
      (
        isUrdu ? '12 سننِ رواتب کی فضیلت' : '12 Sunan al-Rawatib',
        'مَنْ صَلَّى فِي يَوْمٍ وَلَيْلَةٍ ثِنْتَيْ عَشْرَةَ رَكْعَةً بُنِيَ لَهُ بَيْتٌ فِي الْجَنَّةِ',
        isUrdu
            ? 'جس نے دن رات میں 12 رکعتیں ادا کیں، اس کے لیے جنت میں گھر بنایا جائے گا۔ (صحیح مسلم 728)'
            : 'Whoever prays twelve Rak\'at during the day and night, a house will be built for him in Paradise. (Sahih Muslim 728)',
      ),
      (
        isUrdu ? 'باجماعت نماز کا ثواب' : 'Prayer in Congregation',
        'صَلَاةُ الْجَمَاعَةِ تَفْضُلُ صَلَاةَ الْفَذِّ بِسَبْعٍ وَعِشْرِينَ دَرَجَةً',
        isUrdu
            ? 'باجماعت نماز اکیلے پڑھنے پر ستائیس درجے فضیلت رکھتی ہے۔ (صحیح بخاری 645)'
            : 'Prayer in congregation is twenty-seven times better than prayer alone. (Sahih al-Bukhari 645)',
      ),
      (
        isUrdu ? 'قیام اللیل (تہجد)' : 'Tahajjud (Night Prayer)',
        'أَفْضَلُ الصَّلَاةِ بَعْدَ الْفَرِيضَةِ صَلَاةُ اللَّيْلِ',
        isUrdu
            ? 'فرض کے بعد سب سے افضل نماز رات کی نماز ہے۔ (صحیح مسلم 1163)'
            : 'The best prayer after the obligatory prayers is the night prayer. (Sahih Muslim 1163)',
      ),
      (
        isUrdu ? 'تلاوتِ قرآن کا اجر' : 'Reciting the Qur\'an',
        'مَنْ قَرَأَ حَرْفًا مِنْ كِتَابِ اللَّهِ فَلَهُ بِهِ حَسَنَةٌ',
        isUrdu
            ? 'جس نے اللہ کی کتاب کا ایک حرف پڑھا، اس کے لیے ایک نیکی ہے جو دس گنا ہے۔ (جامع ترمذی 2910)'
            : 'Whoever reads a single letter from the Book of Allah will have a good deed multiplied by ten. (Tirmidhi 2910)',
      ),
      (
        isUrdu ? 'پیر اور جمعرات کا روزہ' : 'Fasting Monday & Thursday',
        'تُعْرَضُ الأَعْمَالُ يَوْمَ الاِثْنَيْنِ وَالْخَمِيسِ',
        isUrdu
            ? 'اعمال پیر اور جمعرات کو پیش کیے جاتے ہیں، اور مجھے پسند ہے کہ میرے اعمال روزے کی حالت میں پیش ہوں۔ (ترمذی 747)'
            : 'Deeds are presented on Monday and Thursday, and I love that my deeds be presented while I am fasting. (Tirmidhi 747)',
      ),
    ];

    return ConstrainedBox(
      constraints: const BoxConstraints(maxHeight: 360),
      child: ListView.separated(
        shrinkWrap: true,
        itemCount: items.length,
        separatorBuilder: (_, _) =>
            Divider(color: HubColors.borderSubtle(isDark), height: 20),
        itemBuilder: (context, index) {
          final item = items[index];
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                item.$1,
                style: TextStyle(
                  fontFamily: isUrdu ? urduFontFamily : latinFontFamily,
                  fontSize: 13,
                  height: isUrdu ? 1.5 : 1.25,
                  fontWeight: FontWeight.w700,
                  color: HubColors.goldAccent,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                item.$2,
                textDirection: TextDirection.rtl,
                style: TextStyle(
                  fontFamily: arabicFontFamily,
                  fontSize: 16,
                  color: HubColors.accentText(isDark),
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                item.$3,
                style: TextStyle(
                  fontFamily: isUrdu ? urduFontFamily : latinFontFamily,
                  fontSize: 11.5,
                  color: HubColors.textSecondary(isDark),
                  height: 1.35,
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
