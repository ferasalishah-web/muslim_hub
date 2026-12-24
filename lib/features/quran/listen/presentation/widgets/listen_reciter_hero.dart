import 'package:flutter/material.dart';
import 'package:muslim_hub/core/components/cards/reciter_avatar.dart';
import 'package:muslim_hub/core/design_system/hub_design_system.dart';
import 'package:muslim_hub/core/typography/localized_font.dart';
import 'package:muslim_hub/features/quran/listen/data/listen_reciters_catalog.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';

/// Warm Parchment editorial banner spotlighting the selected Quran reciter with
/// a clean swap icon opening the full-screen 56+ Reciters picker.
class ListenReciterHero extends StatelessWidget {
  const ListenReciterHero({
    super.key,
    required this.reciter,
    required this.isDark,
    required this.isUrdu,
    required this.onChangeTap,
  });

  final ListenReciter reciter;
  final bool isDark;
  final bool isUrdu;
  final VoidCallback onChangeTap;

  @override
  Widget build(BuildContext context) {
    final buttonBg = HubDesignTokens.primaryButtonBg(isDark);
    final buttonFg = HubDesignTokens.primaryButtonFg(isDark);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: HubSpacing.lg),
      child: HubEditorialCard(
        tone: HubEditorialTone.parchment,
        borderRadius: 20,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
        onTap: onChangeTap,
        child: Row(
          children: [
            ReciterAvatar(
              identifier: 'listen_${reciter.id}',
              imageUrl: reciter.imageUrl,
              fallbackImageUrl: reciter.fallbackImageUrl,
              name: reciter.nameEn,
              size: 48,
              borderRadius: 14,
              isSelected: true,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    reciter.nameEn,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontFamily: 'Urbanist',
                      fontSize: 15.5,
                      fontWeight: FontWeight.w800,
                      color: HubColors.textPrimary(isDark),
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    reciter.nameAr,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontFamily: urduFontFamily,
                      fontSize: 13.5,
                      color: HubColors.textSecondary(isDark),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 10),
            Tooltip(
              message: isUrdu ? 'قاری تبدیل کریں' : 'Change reciter',
              child: Container(
                key: const ValueKey('listen_reciter_swap_icon'),
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: buttonBg,
                  borderRadius: BorderRadius.circular(12),
                ),
                alignment: Alignment.center,
                child: Icon(
                  PhosphorIcons.arrowsLeftRightBold,
                  size: 18,
                  color: buttonFg,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
