import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';
import 'package:share_plus/share_plus.dart';
import 'package:muslim_hub/core/components/hub_app_bar.dart';
import 'package:muslim_hub/core/components/hub_bottom_sheet.dart';
import 'package:muslim_hub/core/components/hub_card.dart';
import 'package:muslim_hub/core/components/hub_toast.dart';
import 'package:muslim_hub/core/components/hub_touch_feedback.dart';
import 'package:muslim_hub/core/constants/app_branding.dart';
import 'package:muslim_hub/core/theme/app_colors.dart';
import 'package:muslim_hub/core/theme/hub_spacing.dart';
import 'package:muslim_hub/core/typography/localized_font.dart';
import 'package:muslim_hub/data/models/dua_item.dart';
import 'package:muslim_hub/features/duas/application/duas_providers.dart';

/// Comprehensive, world-class Dua Detail Screen.
/// Features authentic Arabic calligraphy (`Kitab`),
/// Urdu Nastaleeq (`Noto Nastaliq Urdu`), scalable fonts,
/// interactive Tasbih counter, Hadith references, virtues, and rich sharing.
class DuaDetailScreen extends ConsumerWidget {
  final DuaItem dua;

  const DuaDetailScreen({
    super.key,
    required this.dua,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isUrdu = Localizations.localeOf(context).languageCode == 'ur';
    final isFavorite = ref.watch(favoriteDuaIdsProvider).contains(dua.id);
    final arabicFontSize = ref.watch(duaArabicFontSizeProvider);

    return Scaffold(
      backgroundColor: HubColors.background(isDark),
      appBar: HubAppBar(
        title: dua.titleEn,
        titleWidget: Text(
          isUrdu && dua.titleUr.isNotEmpty ? dua.titleUr : dua.titleEn,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontFamily: isUrdu ? 'Noto Nastaliq Urdu' : 'Urbanist',
            fontSize: 16.5,
            height: isUrdu ? 1.55 : 1.25,
            fontWeight: FontWeight.w700,
            color: HubColors.textPrimary(isDark),
          ),
        ),
        showBackButton: true,
        onBack: () => Navigator.of(context).pop(),
        actions: [
          // Font zoom button
          IconButton(
            tooltip: 'Adjust Font Size',
            icon: const Icon(PhosphorIcons.textAaBold, size: 21),
            color: HubColors.textPrimary(isDark),
            onPressed: () => _showFontSizeSheet(context, ref, isDark),
          ),

          // Favorite toggle
          IconButton(
            tooltip: isFavorite ? 'Remove from Saved' : 'Save Dua',
            icon: Icon(
              isFavorite
                  ? PhosphorIcons.bookmarkSimpleFill
                  : PhosphorIcons.bookmarkSimple,
              size: 21,
              color: isFavorite
                  ? HubColors.sagePrimary
                  : HubColors.textPrimary(isDark),
            ),
            onPressed: () {
              HapticFeedback.lightImpact();
              ref.read(favoriteDuaIdsProvider.notifier).toggleFavorite(dua.id);
            },
          ),

          // Share
          IconButton(
            tooltip: 'Share Dua',
            icon: const Icon(PhosphorIcons.shareNetworkBold, size: 21),
            color: HubColors.textPrimary(isDark),
            onPressed: () => _shareDua(context, dua),
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        children: [
          // 0. Full Crisp Dua Title Header (never squished in AppBar)
          Padding(
            padding: const EdgeInsets.only(bottom: 12, left: 2, right: 2),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  dua.titleEn,
                  style: TextStyle(
                    fontFamily: 'Urbanist',
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: HubColors.textPrimary(isDark),
                    height: 1.25,
                  ),
                ),
                if (dua.titleUr.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Directionality(
                    textDirection: TextDirection.rtl,
                    child: Text(
                      dua.titleUr,
                      textAlign: isUrdu ? TextAlign.right : TextAlign.left,
                      style: const TextStyle(
                        fontFamily: 'Noto Nastaliq Urdu',
                        fontSize: 15.5,
                        color: HubColors.sagePrimary,
                        height: 1.65,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),

          // 1. Arabic Calligraphy Card
          HubCard(
            padding: const EdgeInsets.all(HubSpacing.xlCompact),
            borderRadius: HubSpacing.radiusHero,
            backgroundColor: isDark
                ? HubColors.darkSurface
                : const Color(0xFFFCFDFD),
            borderColor: isDark
                ? HubColors.darkBorderSubtle
                : HubColors.sagePrimary.withValues(alpha: 0.15),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Top micro actions: Copy Arabic
                Align(
                  alignment: Alignment.centerRight,
                  child: HubTouchFeedback(
                    onTap: () {
                      Clipboard.setData(ClipboardData(text: dua.arabicText));
                      showHubToast(context, 'Arabic text copied');
                    },
                    borderRadius: BorderRadius.circular(8),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: HubColors.surfaceElevated(isDark),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            PhosphorIcons.copyBold,
                            size: 13,
                            color: HubColors.textMuted(isDark),
                          ),
                          const SizedBox(width: 4),
                          Text(
                            'Copy',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: HubColors.textMuted(isDark),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 16),

                // Authentic Calligraphy
                Hero(
                  tag: 'dua-arabic-${dua.id}',
                  child: Material(
                    color: Colors.transparent,
                    child: Directionality(
                      textDirection: TextDirection.rtl,
                      child: Text(
                        dua.cleanArabicText,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontFamily: arabicFontFamily,
                          fontSize: arabicFontSize,
                          height: 2.2,
                          color: isDark
                              ? HubColors.darkTextPrimary
                              : const Color(0xFF064E3B),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),

          // 3. Urdu Translation Section
          if (dua.urduTranslation.isNotEmpty) ...[
            const SizedBox(height: 12),
            _SectionContainer(
              title: 'اردو ترجمہ',
              titleFontFamily: 'Noto Nastaliq Urdu',
              isTitleRtl: true,
              isDark: isDark,
              child: Directionality(
                textDirection: TextDirection.rtl,
                child: Text(
                  dua.urduTranslation,
                  style: TextStyle(
                    fontFamily: 'Noto Nastaliq Urdu',
                    fontSize: 17.5,
                    height: 2.05,
                    color: HubColors.textPrimary(isDark),
                  ),
                ),
              ),
            ),
          ],

          // 4. English Translation Section
          if (dua.englishTranslation.isNotEmpty) ...[
            const SizedBox(height: 12),
            _SectionContainer(
              title: 'English Translation',
              isDark: isDark,
              child: Text(
                dua.englishTranslation,
                style: TextStyle(
                  fontSize: 14,
                  height: 1.5,
                  color: HubColors.textPrimary(isDark),
                ),
              ),
            ),
          ],

          // 6. Virtues & Context Section ("فضائل و برکات")
          if ((dua.virtueEn != null && dua.virtueEn!.isNotEmpty) ||
              (dua.virtueUr != null && dua.virtueUr!.isNotEmpty)) ...[
            const SizedBox(height: 14),
            HubCard(
              padding: const EdgeInsets.all(16),
              borderRadius: 18,
              backgroundColor: isDark
                  ? HubColors.darkSurface
                  : const Color(0xFFECFDF5),
              borderColor: HubColors.sagePrimary.withValues(alpha: 0.25),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: HubColors.sagePrimary.withValues(alpha: 0.12),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          PhosphorIcons.sparkleFill,
                          size: 16,
                          color: HubColors.sagePrimary,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        isUrdu ? 'فضیلت و فوائد' : 'Virtues & Significance',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: HubColors.sagePrimary,
                          fontFamily:
                              isUrdu ? 'Noto Nastaliq Urdu' : 'Urbanist',
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  if (dua.virtueUr != null && dua.virtueUr!.isNotEmpty)
                    Directionality(
                      textDirection: TextDirection.rtl,
                      child: Text(
                        dua.virtueUr!,
                        style: TextStyle(
                          fontFamily: 'Noto Nastaliq Urdu',
                          fontSize: 15.5,
                          height: 1.95,
                          color: isDark
                              ? HubColors.darkTextPrimary
                              : const Color(0xFF064E3B),
                        ),
                      ),
                    ),
                  if (dua.virtueEn != null && dua.virtueEn!.isNotEmpty) ...[
                    if (dua.virtueUr != null && dua.virtueUr!.isNotEmpty)
                      const SizedBox(height: 6),
                    Text(
                      dua.virtueEn!,
                      style: TextStyle(
                        fontSize: 13,
                        height: 1.45,
                        color: isDark
                            ? HubColors.darkTextSecondary
                            : const Color(0xFF047857),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],

          // 7. Hadith Reference Card
          if (dua.reference != null && dua.reference!.isNotEmpty) ...[
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: HubColors.surfaceElevated(isDark),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Row(
                children: [
                  Icon(
                    PhosphorIcons.bookBookmarkBold,
                    size: 16,
                    color: HubColors.textMuted(isDark),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Reference: ${dua.reference!}',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: HubColors.textSecondary(isDark),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],

          const SizedBox(height: 24),

          // 8. Bottom Action Bar (Full Copy & Share)
          Row(
            children: [
              Expanded(
                child: HubTouchFeedback(
                  onTap: () {
                    _copyFullDua(context, dua);
                  },
                  borderRadius: BorderRadius.circular(16),
                  child: Container(
                    height: 48,
                    decoration: BoxDecoration(
                      color: HubColors.surfaceElevated(isDark),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: HubColors.borderSubtle(isDark),
                      ),
                    ),
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            PhosphorIcons.copyBold,
                            size: 18,
                            color: HubColors.textPrimary(isDark),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            'Copy Full Dua',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: HubColors.textPrimary(isDark),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: HubTouchFeedback(
                  onTap: () => _shareDua(context, dua),
                  borderRadius: BorderRadius.circular(16),
                  child: Container(
                    height: 48,
                    decoration: BoxDecoration(
                      color: HubColors.sagePrimary,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: HubColors.sagePrimary.withValues(alpha: 0.28),
                          blurRadius: 10,
                          offset: const Offset(0, 3),
                        ),
                      ],
                    ),
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    child: const FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            PhosphorIcons.shareNetworkBold,
                            size: 18,
                            color: Colors.white,
                          ),
                          SizedBox(width: 8),
                          Text(
                            'Share Dua',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 32),
        ],
      ),
    );
  }

  void _showFontSizeSheet(BuildContext context, WidgetRef ref, bool isDark) {
    HubBottomSheet.show<void>(
      context: context,
      title: 'Arabic Font Size',
      subtitle: 'Adjust Arabic script size for optimal readability',
      child: Consumer(
        builder: (context, ref, _) {
          final currentSize = ref.watch(duaArabicFontSizeProvider);
          return Padding(
            padding: const EdgeInsets.fromLTRB(
              HubSpacing.lg,
              HubSpacing.xlCompact,
              HubSpacing.lg,
              HubSpacing.xl,
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                IconButton.filledTonal(
                  onPressed: () {
                    ref
                        .read(duaArabicFontSizeProvider.notifier)
                        .decrease();
                  },
                  icon: const Icon(PhosphorIcons.minusBold),
                ),
                const SizedBox(width: HubSpacing.xl),
                Text(
                  '${currentSize.toInt()} pt',
                  style: const TextStyle(
                    fontFamily: 'Urbanist',
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    color: HubColors.sagePrimary,
                  ),
                ),
                const SizedBox(width: HubSpacing.xl),
                IconButton.filledTonal(
                  onPressed: () {
                    ref
                        .read(duaArabicFontSizeProvider.notifier)
                        .increase();
                  },
                  icon: const Icon(PhosphorIcons.plusBold),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  void _copyFullDua(BuildContext context, DuaItem item) {
    final buffer = StringBuffer();
    buffer.writeln(item.titleEn);
    if (item.titleUr.isNotEmpty) buffer.writeln(item.titleUr);
    buffer.writeln();
    buffer.writeln(item.cleanArabicText);
    buffer.writeln();
    if (item.transliteration.isNotEmpty) {
      buffer.writeln(item.transliteration);
      buffer.writeln();
    }
    if (item.englishTranslation.isNotEmpty) {
      buffer.writeln('English: ${item.englishTranslation}');
    }
    if (item.urduTranslation.isNotEmpty) {
      buffer.writeln('Urdu: ${item.urduTranslation}');
    }
    if (item.reference != null && item.reference!.isNotEmpty) {
      buffer.writeln();
      buffer.writeln('Source: ${item.reference!}');
    }
    buffer.writeln();
    buffer.writeln('Muslim Hub · ${AppBranding.playStoreUrl}');

    Clipboard.setData(ClipboardData(text: buffer.toString()));
    showHubToast(context, 'Full Dua copied to clipboard');
  }

  void _shareDua(BuildContext context, DuaItem item) {
    final buffer = StringBuffer();
    buffer.writeln('*${item.titleEn}*');
    if (item.titleUr.isNotEmpty) buffer.writeln(item.titleUr);
    buffer.writeln();
    buffer.writeln(item.cleanArabicText);
    buffer.writeln();
    if (item.transliteration.isNotEmpty) {
      buffer.writeln('_${item.transliteration}_');
      buffer.writeln();
    }
    if (item.englishTranslation.isNotEmpty) {
      buffer.writeln(item.englishTranslation);
    }
    if (item.urduTranslation.isNotEmpty) {
      if (item.englishTranslation.isNotEmpty) buffer.writeln();
      buffer.writeln(item.urduTranslation);
    }
    if (item.reference != null && item.reference!.isNotEmpty) {
      buffer.writeln();
      buffer.writeln('Reference: ${item.reference!}');
    }
    if (item.recommendedCount > 1) {
      buffer.writeln('Recommended: ${item.recommendedCount}x');
    }
    buffer.writeln();
    buffer.writeln('Read more authentic Duas & Azkar on ${AppBranding.appName}:');
    buffer.write(AppBranding.playStoreUrl);

    SharePlus.instance.share(
      ShareParams(
        text: buffer.toString(),
        subject: item.titleEn,
      ),
    );
  }
}

class _SectionContainer extends StatelessWidget {
  final String title;
  final String? titleFontFamily;
  final bool isTitleRtl;
  final Widget child;
  final bool isDark;

  const _SectionContainer({
    required this.title,
    this.titleFontFamily,
    this.isTitleRtl = false,
    required this.child,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? HubColors.darkSurface : HubColors.lightSurface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: isDark
              ? HubColors.darkBorderSubtle
              : HubColors.sagePrimary.withValues(alpha: 0.12),
          width: 0.9,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Directionality(
            textDirection: isTitleRtl ? TextDirection.rtl : TextDirection.ltr,
            child: Text(
              title,
              style: TextStyle(
                fontSize: isTitleRtl ? 14 : 12.5,
                fontWeight: FontWeight.w700,
                color: HubColors.sagePrimary,
                fontFamily: titleFontFamily ?? 'Urbanist',
                letterSpacing: isTitleRtl ? 0 : 0.3,
                height: isTitleRtl ? 1.6 : 1.2,
              ),
            ),
          ),
          const SizedBox(height: 8),
          child,
        ],
      ),
    );
  }
}
