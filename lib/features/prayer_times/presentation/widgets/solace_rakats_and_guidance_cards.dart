import 'package:adhan/adhan.dart';
import 'package:flutter/material.dart';
import 'package:muslim_hub/core/design_system/hub_design_system.dart';
import 'package:muslim_hub/core/navigation/app_routes.dart';
import 'package:muslim_hub/core/typography/localized_font.dart';
import 'package:muslim_hub/features/prayer_times/application/prayer_solace_logic.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';

/// Clean Prescribed Rak'ahs card — Warm Parchment highlight on Fard/Wajib rows,
/// crisp Warm Paper on Sunnah/Nafl, zero muddy grey boxes or harsh dark strokes.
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
    final fontFamily = localizedFontFamily(context);
    final goldTint = HubDesignTokens.iconForeground(isDark);
    final fardBg = isDark ? const Color(0xFF221F1A) : const Color(0xFFF5EFE4);
    final fardBorder =
        HubColors.goldAccent.withValues(alpha: isDark ? 0.36 : 0.32);

    return HubCard(
      borderRadius: 18,
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const HubIconBadge(
                icon: PhosphorIcons.listChecks,
                size: 32,
                iconSize: 16,
                borderRadius: 9,
              ),
              const SizedBox(width: 10),
              Text(
                isUrdu ? 'رکعتوں کی مسنون ترتیب' : 'Prescribed Rak\'ahs',
                style: TextStyle(
                  fontFamily: fontFamily,
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: HubColors.textPrimary(isDark),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          for (final item in list)
            Container(
              margin: const EdgeInsets.only(bottom: 7),
              padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 11),
              decoration: BoxDecoration(
                color: item.isFard ? fardBg : Colors.transparent,
                borderRadius: BorderRadius.circular(13),
                border: Border.all(
                  color: item.isFard
                      ? fardBorder
                      : HubColors.borderSubtle(isDark),
                  width: 0.85,
                ),
              ),
              child: Row(
                children: [
                  SizedBox(
                    width: 42,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: List.generate(
                        item.count,
                        (_) => Padding(
                          padding: const EdgeInsets.only(right: 3),
                          child: Container(
                            width: 6.5,
                            height: 6.5,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: item.isFard
                                  ? goldTint
                                  : HubColors.textMuted(isDark)
                                      .withValues(alpha: 0.55),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      item.title,
                      style: TextStyle(
                        fontFamily: fontFamily,
                        fontSize: 13.5,
                        fontWeight:
                            item.isFard ? FontWeight.w700 : FontWeight.w500,
                        color: HubColors.textPrimary(isDark),
                      ),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 9,
                      vertical: 3.5,
                    ),
                    decoration: BoxDecoration(
                      color: item.isFard
                          ? HubColors.goldSurface(isDark)
                          : HubDesignTokens.linenSurface(isDark),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      item.stage,
                      style: TextStyle(
                        fontFamily: fontFamily,
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: item.isFard
                            ? goldTint
                            : HubColors.textSecondary(isDark),
                      ),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

/// Clean Post-Salah Adhkar shortcut row using unified [HubIconBadge].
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
    final fontFamily = localizedFontFamily(context);
    return HubCard(
      borderRadius: 18,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
      onTap: () => Navigator.of(context).pushNamed(AppRoutes.dhikr),
      child: Row(
        children: [
          const HubIconBadge(
            icon: HubIcons.tasbeeh,
            size: 40,
            iconSize: 20,
            borderRadius: 12,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isUrdu ? 'نماز کے بعد کے مسنون اذکار' : 'Post-Salah Adhkar',
                  style: TextStyle(
                    fontFamily: fontFamily,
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
                    fontFamily: fontFamily,
                    fontSize: 12,
                    color: HubColors.textSecondary(isDark),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Icon(
            HubIcons.chevron(context),
            size: 16,
            color: HubColors.textMuted(isDark),
          ),
        ],
      ),
    );
  }
}
