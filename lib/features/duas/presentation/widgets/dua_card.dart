import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';
import 'package:muslim_hub/core/components/hub_touch_feedback.dart';
import 'package:muslim_hub/core/theme/app_colors.dart';
import 'package:muslim_hub/core/typography/localized_font.dart';
import 'package:muslim_hub/data/models/dua_item.dart';
import 'package:muslim_hub/features/duas/presentation/screens/dua_detail_screen.dart';
import 'package:muslim_hub/features/duas/application/duas_providers.dart';

/// Standalone Dribbble-inspired card for individual Duas.
/// Follows quiet-luxury aesthetic: stroke-free soft tinted icon badges,
/// authentic Arabic calligraphy (`Kitab`), and tactile haptics.
class DuaCard extends ConsumerWidget {
  final DuaItem dua;
  final VoidCallback? onTap;

  const DuaCard({
    super.key,
    required this.dua,
    this.onTap,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isUrdu = Localizations.localeOf(context).languageCode == 'ur';
    final isFavorite = ref.watch(favoriteDuaIdsProvider).contains(dua.id);

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 7),
      child: HubTouchFeedback(
        onTap: onTap ??
            () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => DuaDetailScreen(dua: dua),
                ),
              );
            },
        borderRadius: BorderRadius.circular(20),
        scaleFactor: 0.98,
        child: Container(
          decoration: BoxDecoration(
            color: isDark ? HubColors.darkSurface : HubColors.lightSurface,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: isDark
                  ? HubColors.darkBorderSubtle
                  : HubColors.sagePrimary.withValues(alpha: 0.14),
              width: 0.9,
            ),
            boxShadow: isDark
                ? null
                : [
                    BoxShadow(
                      color: const Color(0xFF043B2B).withValues(alpha: 0.045),
                      blurRadius: 16,
                      offset: const Offset(0, 5),
                    ),
                  ],
          ),
          clipBehavior: Clip.antiAlias,
          child: Stack(
            children: [
              // Signature vertical Emerald-to-Gold manuscript spine accent
              Positioned(
                top: 16,
                bottom: 16,
                left: 0,
                width: 3.5,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    borderRadius: const BorderRadius.horizontal(
                      right: Radius.circular(4),
                    ),
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        HubColors.sagePrimary,
                        HubColors.goldAccent.withValues(alpha: 0.85),
                      ],
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(18, 15, 16, 15),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Top Row: Clean editorial reference + Bookmark
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            dua.reference ?? '',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 11.5,
                              color: HubColors.textMuted(isDark),
                              fontWeight: FontWeight.w600,
                              letterSpacing: 0.1,
                            ),
                          ),
                        ),

                        // Favorite Bookmark button
                        GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTap: () {
                            HapticFeedback.lightImpact();
                            ref
                                .read(favoriteDuaIdsProvider.notifier)
                                .toggleFavorite(dua.id);
                          },
                          child: Padding(
                            padding: const EdgeInsets.all(4),
                            child: Icon(
                              isFavorite
                                  ? PhosphorIcons.bookmarkSimpleFill
                                  : PhosphorIcons.bookmarkSimple,
                              size: 20,
                              color: isFavorite
                                  ? HubColors.sagePrimary
                                  : HubColors.textMuted(isDark),
                            ),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 8),

                    // Title (English primary + clean Urdu Nastaleeq secondary)
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          dua.titleEn,
                          style: TextStyle(
                            fontFamily: 'Urbanist',
                            fontSize: 15.5,
                            fontWeight: FontWeight.w700,
                            color: HubColors.textPrimary(isDark),
                            height: 1.28,
                          ),
                        ),
                        if (dua.titleUr.isNotEmpty) ...[
                          const SizedBox(height: 3),
                          Directionality(
                            textDirection: TextDirection.rtl,
                            child: Text(
                              dua.titleUr,
                              textAlign:
                                  isUrdu ? TextAlign.right : TextAlign.left,
                              style: const TextStyle(
                                fontFamily: 'Noto Nastaliq Urdu',
                                fontSize: 14.5,
                                color: HubColors.sagePrimary,
                                height: 1.55,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),

                    const SizedBox(height: 12),

                    // Delicate Manuscript Hairline Divider
                    _ManuscriptHairline(isDark: isDark),

                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      child: Hero(
                        tag: 'dua-arabic-${dua.id}',
                        child: Material(
                          color: Colors.transparent,
                          child: Directionality(
                            textDirection: TextDirection.rtl,
                            child: Text(
                              dua.cleanArabicText,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              textAlign: TextAlign.right,
                              style: TextStyle(
                                fontFamily: arabicFontFamily,
                                fontSize: 20,
                                height: 1.8,
                                color: isDark
                                    ? HubColors.darkTextPrimary
                                    : const Color(0xFF0B3B2E),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),

                    _ManuscriptHairline(isDark: isDark),

                    const SizedBox(height: 10),

                    // Translation Preview + subtle Read cue
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Expanded(
                          child: Text(
                            isUrdu && dua.urduTranslation.isNotEmpty
                                ? dua.urduTranslation
                                : dua.englishTranslation,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 12.5,
                              fontFamily:
                                  isUrdu ? 'Noto Nastaliq Urdu' : 'Urbanist',
                              height: isUrdu ? 1.75 : 1.45,
                              color: HubColors.textSecondary(isDark),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Icon(
                          isUrdu
                              ? Icons.arrow_back_ios_new_rounded
                              : Icons.arrow_forward_ios_rounded,
                          size: 12,
                          color: HubColors.accentText(isDark).withValues(alpha: 0.8),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ManuscriptHairline extends StatelessWidget {
  const _ManuscriptHairline({required this.isDark});

  final bool isDark;

  @override
  Widget build(BuildContext context) {
    final tint = (isDark ? HubColors.goldAccent : HubColors.sagePrimary)
        .withValues(alpha: isDark ? 0.22 : 0.16);
    return Container(
      height: 1,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Colors.transparent,
            tint,
            tint,
            Colors.transparent,
          ],
          stops: const [0.0, 0.18, 0.82, 1.0],
        ),
      ),
    );
  }
}
