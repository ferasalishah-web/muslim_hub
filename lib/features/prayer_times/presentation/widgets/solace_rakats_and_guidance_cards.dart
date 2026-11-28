import 'package:adhan/adhan.dart';
import 'package:flutter/material.dart';
import 'package:muslim_hub/core/navigation/app_routes.dart';
import 'package:muslim_hub/core/theme/app_colors.dart';
import 'package:muslim_hub/features/prayer_times/application/prayer_solace_logic.dart';

class RakatGuideCard extends StatelessWidget {
  const RakatGuideCard({
    super.key,
    required this.prayer,
    required this.isDark,
    required this.isUrdu,
  });

  final Prayer prayer;
  final bool isDark;
  final bool isUrdu;

  @override
  Widget build(BuildContext context) {
    final list = PrayerSolaceLogic.getRakatList(prayer, isUrdu);

    return Container(
      decoration: BoxDecoration(
        color: HubColors.surface(isDark),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: HubColors.borderSubtle(isDark), width: 0.8),
      ),
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.checklist_rounded,
                color: HubColors.sagePrimary,
                size: 18,
              ),
              const SizedBox(width: 8),
              Text(
                isUrdu ? 'رکعتوں کی مسنون ترتیب' : 'Prescribed Rak\'ahs',
                style: TextStyle(
                  fontFamily: 'Urbanist',
                  fontSize: 15.5,
                  fontWeight: FontWeight.w700,
                  color: HubColors.textPrimary(isDark),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ...list.map((item) {
            return Container(
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                color: item.isFard
                    ? HubColors.sagePrimary.withValues(
                        alpha: isDark ? 0.16 : 0.08,
                      )
                    : (isDark
                        ? const Color(0xFF101715)
                        : const Color(0xFFF7FAF8)),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: item.isFard
                      ? HubColors.sagePrimary.withValues(alpha: 0.35)
                      : HubColors.borderSubtle(isDark),
                ),
              ),
              child: Row(
                children: [
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: List.generate(
                      item.count,
                      (i) => Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 1.5),
                        child: Icon(
                          Icons.circle,
                          size: 7,
                          color: item.isFard
                              ? HubColors.sagePrimary
                              : HubColors.textMuted(isDark),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      item.title,
                      style: TextStyle(
                        fontFamily: 'Urbanist',
                        fontSize: 13.5,
                        fontWeight: item.isFard
                            ? FontWeight.w700
                            : FontWeight.w500,
                        color: item.isFard
                            ? HubColors.sagePrimary
                            : HubColors.textPrimary(isDark),
                      ),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 7,
                      vertical: 2.5,
                    ),
                    decoration: BoxDecoration(
                      color: item.isFard
                          ? HubColors.sagePrimary.withValues(alpha: 0.15)
                          : HubColors.borderSubtle(isDark),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      item.stage,
                      style: TextStyle(
                        fontFamily: 'Urbanist',
                        fontSize: 10.5,
                        fontWeight: FontWeight.w600,
                        color: item.isFard
                            ? HubColors.sagePrimary
                            : HubColors.textSecondary(isDark),
                      ),
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }
}

class SunnahAdviceCard extends StatelessWidget {
  const SunnahAdviceCard({
    super.key,
    required this.prayer,
    required this.isDark,
    required this.isUrdu,
  });

  final Prayer prayer;
  final bool isDark;
  final bool isUrdu;

  String _getSunnahAdvice(Prayer prayer, bool isUrdu) {
    return switch (prayer) {
      Prayer.fajr => isUrdu
          ? 'نبی کریم ﷺ فجر کی سنتوں میں پہلی رکعت میں سورۃ الکافرون اور دوسری میں سورۃ الاخلاص تلاوت فرماتے تھے۔'
          : 'The Prophet (PBUH) recited Surah Al-Kafirun in the 1st rakah and Surah Al-Ikhlas in the 2nd of Fajr Sunnah.',
      Prayer.dhuhr => isUrdu
          ? 'رسول اللہ ﷺ ظہر سے پہلے چار رکعت سنتوں کو کبھی ترک نہیں فرماتے تھے، اور فرماتے: یہ وہ وقت ہے جب آسمان کے دروازے کھولے جاتے ہیں۔'
          : 'The Prophet (PBUH) never omitted the 4 Sunnah before Dhuhr, stating: "This is an hour when the gates of heaven open."',
      Prayer.asr => isUrdu
          ? 'رسول اللہ ﷺ نے فرمایا: اللہ اس شخص پر رحم فرمائے جس نے عصر سے پہلے چار رکعت سنتیں پڑھیں۔'
          : 'The Prophet (PBUH) said: "May Allah have mercy upon a person who prays four Rakahs before Asr."',
      Prayer.maghrib => isUrdu
          ? 'مغرب کی نماز کے بعد دو رکعت سنت مؤکدہ پڑھنا نبی ﷺ کی سنت مبارکہ ہے اور اس میں جلدی کرنا مستحب ہے۔'
          : 'Hasten to perform Maghrib upon adhan, followed by 2 Sunnah Mu\'akkadah rakahs.',
      Prayer.isha => isUrdu
          ? 'عشاء کی نماز کے بعد وتر کی ادائیگی مسنون ہے، اور وتر رات کی آخری نماز ہونی چاہیے۔'
          : 'Perform Witr as the concluding prayer of your night. The Prophet (PBUH) valued congregation in Isha greatly.',
      _ => '',
    };
  }

  @override
  Widget build(BuildContext context) {
    final advice = _getSunnahAdvice(prayer, isUrdu);
    if (advice.isEmpty) return const SizedBox.shrink();

    return Container(
      decoration: BoxDecoration(
        color: HubColors.surface(isDark),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: HubColors.borderSubtle(isDark), width: 0.8),
      ),
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.lightbulb_outline_rounded,
                color: HubColors.goldAccent,
                size: 17,
              ),
              const SizedBox(width: 8),
              Text(
                isUrdu ? 'سنتِ نبوی و مسنون طریقہ' : 'Prophetic Sunnah & Guidance',
                style: TextStyle(
                  fontFamily: 'Urbanist',
                  fontSize: 15.5,
                  fontWeight: FontWeight.w700,
                  color: HubColors.textPrimary(isDark),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            advice,
            style: TextStyle(
              fontFamily: 'Urbanist',
              fontSize: 13,
              height: 1.5,
              color: HubColors.textSecondary(isDark),
            ),
          ),
        ],
      ),
    );
  }
}

class PostSalahCard extends StatelessWidget {
  const PostSalahCard({
    super.key,
    required this.isDark,
    required this.isUrdu,
  });

  final bool isDark;
  final bool isUrdu;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(18),
      onTap: () {
        Navigator.of(context).pushNamed(AppRoutes.dhikr);
      },
      child: Container(
        decoration: BoxDecoration(
          color: HubColors.surface(isDark),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: HubColors.borderSubtle(isDark), width: 0.8),
        ),
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: HubColors.sagePrimary.withValues(alpha: 0.12),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.fingerprint_rounded,
                color: HubColors.sagePrimary,
                size: 22,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    isUrdu ? 'نماز کے بعد کے مسنون اذکار' : 'Post-Salah Adhkar',
                    style: TextStyle(
                      fontFamily: 'Urbanist',
                      fontSize: 14.5,
                      fontWeight: FontWeight.w700,
                      color: HubColors.textPrimary(isDark),
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    isUrdu
                        ? 'آیت الکرسی اور تسبیحاتِ فاطمہ (۳۳-۳۳-۳۴)'
                        : 'Ayat al-Kursi & Tasbih of Fatimah (33-33-34)',
                    style: TextStyle(
                      fontFamily: 'Urbanist',
                      fontSize: 11.5,
                      color: HubColors.textSecondary(isDark),
                    ),
                  ),
                ],
              ),
            ),
            Text(
              isUrdu ? 'کھولیں' : 'Open',
              style: const TextStyle(
                fontFamily: 'Urbanist',
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: HubColors.sagePrimary,
              ),
            ),
            const SizedBox(width: 4),
            const Icon(
              Icons.chevron_right_rounded,
              size: 16,
              color: HubColors.sagePrimary,
            ),
          ],
        ),
      ),
    );
  }
}

