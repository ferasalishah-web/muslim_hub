import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_islamic_icons/flutter_islamic_icons.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:muslim_hub/core/components/hub_app_bar.dart';
import 'package:muslim_hub/core/components/hub_badge.dart';
import 'package:muslim_hub/core/components/hub_card.dart';
import 'package:muslim_hub/core/components/hub_toast.dart';
import 'package:muslim_hub/core/extensions/number_localization.dart';
import 'package:muslim_hub/core/theme/app_colors.dart';
import 'package:muslim_hub/core/theme/hub_physics.dart';
import 'package:muslim_hub/core/theme/hub_spacing.dart';
import 'package:muslim_hub/core/typography/localized_font.dart';
import 'package:muslim_hub/data/models/daily_prayer.dart';
import 'package:muslim_hub/l10n/app_localization_ext.dart';

class PrayerDetailScreen extends HookConsumerWidget {
  final DailyPrayer prayer;

  const PrayerDetailScreen({super.key, required this.prayer});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isUrdu = Localizations.localeOf(context).languageCode == 'ur';

    return Scaffold(
      backgroundColor: HubColors.background(isDark),
      appBar: HubAppBar(
        title: context.loc.dailyPrayer,
        showBackButton: true,
        actions: [
          IconButton(
            onPressed: () => _copyPrayer(context, prayer),
            icon: Icon(
              Icons.copy_outlined,
              color: HubColors.textPrimary(isDark),
            ),
            tooltip: 'Copy Prayer',
          ),
          const SizedBox(width: HubSpacing.xs),
        ],
      ),
      body: SingleChildScrollView(
        physics: kHubScrollPhysics,
        padding: const EdgeInsets.fromLTRB(
          HubSpacing.lg,
          HubSpacing.sm,
          HubSpacing.lg,
          HubSpacing.xxl,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _buildCounterCard(context, isDark),
            const SizedBox(height: HubSpacing.md),
            _buildArabicCard(isDark),
            const SizedBox(height: HubSpacing.sm),
            _buildTransliterationCard(isDark),
            const SizedBox(height: HubSpacing.sm),
            _buildTranslationCard(isDark, isUrdu),
            if (prayer.reference != null) ...[
              const SizedBox(height: HubSpacing.sm),
              _buildReferenceCard(isDark),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildCounterCard(BuildContext context, bool isDark) {
    return HubCard(
      borderRadius: HubSpacing.radiusHero,
      padding: HubSpacing.cardPadding,
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: HubColors.sagePrimary.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(HubSpacing.radiusMd),
            ),
            alignment: Alignment.center,
            child: const Icon(
              FlutterIslamicIcons.prayer,
              color: HubColors.sagePrimary,
              size: 26,
            ),
          ),
          const SizedBox(width: HubSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  prayer.recommendedCount != null && prayer.recommendedCount! > 1
                      ? 'Recommended Recitation'
                      : 'Daily Prayer',
                  style: TextStyle(
                    fontFamily: 'Urbanist',
                    color: HubColors.textPrimary(isDark),
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 3),
                if (prayer.recommendedCount != null && prayer.recommendedCount! > 1)
                  HubBadge(
                    label: '${prayer.recommendedCount!.toLocalizedNumber(context)} times',
                    type: HubBadgeType.success,
                  )
                else
                  Text(
                    'Authentic Supplication from Sunnah',
                    style: TextStyle(
                      fontFamily: 'Urbanist',
                      color: HubColors.textSecondary(isDark),
                      fontSize: 12.5,
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildArabicCard(bool isDark) {
    return HubCard(
      padding: HubSpacing.cardPadding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _buildSectionHeader(Icons.translate_rounded, 'ARABIC', isDark),
          const SizedBox(height: HubSpacing.sm),
          Text(
            prayer.arabicText,
            style: TextStyle(
              fontFamily: arabicFontFamily,
              fontSize: 22,
              height: 1.75,
              color: HubColors.textPrimary(isDark),
            ),
            textAlign: TextAlign.right,
            textDirection: TextDirection.rtl,
          ),
        ],
      ),
    );
  }

  Widget _buildTransliterationCard(bool isDark) {
    return HubCard(
      padding: HubSpacing.cardPadding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSectionHeader(Icons.text_fields_rounded, 'TRANSLITERATION', isDark),
          const SizedBox(height: HubSpacing.sm),
          Text(
            prayer.transliteration,
            style: TextStyle(
              fontFamily: 'Urbanist',
              fontSize: 14.5,
              height: 1.55,
              fontStyle: FontStyle.italic,
              color: HubColors.textSecondary(isDark),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTranslationCard(bool isDark, bool isUrdu) {
    return HubCard(
      padding: HubSpacing.cardPadding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _buildSectionHeader(
            Icons.language_rounded,
            isUrdu ? 'اردو ترجمہ' : 'ENGLISH TRANSLATION',
            isDark,
          ),
          const SizedBox(height: HubSpacing.sm),
          Text(
            isUrdu ? prayer.urduTranslation : prayer.englishTranslation,
            textDirection: isUrdu ? TextDirection.rtl : TextDirection.ltr,
            style: TextStyle(
              fontSize: 14.5,
              height: isUrdu ? 1.7 : 1.55,
              color: HubColors.textPrimary(isDark),
              fontFamily: isUrdu ? 'Noto Nastaliq Urdu' : 'Urbanist',
            ),
          ),
          if (!isUrdu) ...[
            const SizedBox(height: HubSpacing.md),
            Divider(color: HubColors.borderSubtle(isDark)),
            const SizedBox(height: HubSpacing.sm),
            _buildSectionHeader(Icons.language_rounded, 'URDU TRANSLATION', isDark),
            const SizedBox(height: HubSpacing.xs),
            Text(
              prayer.urduTranslation,
              textDirection: TextDirection.rtl,
              style: TextStyle(
                fontSize: 14.5,
                height: 1.65,
                color: HubColors.textPrimary(isDark),
                fontFamily: 'Noto Nastaliq Urdu',
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildSectionHeader(IconData icon, String label, bool isDark) {
    final accentColor = HubColors.accentText(isDark);
    return Row(
      children: [
        Icon(icon, size: 16, color: accentColor),
        const SizedBox(width: HubSpacing.xs),
        Text(
          label,
          style: TextStyle(
            fontFamily: 'Urbanist',
            fontSize: 11.5,
            fontWeight: FontWeight.w700,
            color: accentColor,
            letterSpacing: 1.0,
          ),
        ),
      ],
    );
  }

  Widget _buildReferenceCard(bool isDark) {
    return HubCard(
      isElevated: true,
      padding: HubSpacing.cardPadding,
      child: Row(
        children: [
          const Icon(
            Icons.book_outlined,
            size: 20,
            color: HubColors.goldAccent,
          ),
          const SizedBox(width: HubSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'REFERENCE',
                  style: TextStyle(
                    fontFamily: 'Urbanist',
                    fontSize: 10.5,
                    fontWeight: FontWeight.w700,
                    color: HubColors.textMuted(isDark),
                    letterSpacing: 0.8,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  prayer.reference!,
                  style: TextStyle(
                    fontFamily: 'Urbanist',
                    fontSize: 13.5,
                    color: HubColors.textPrimary(isDark),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _copyPrayer(BuildContext context, DailyPrayer prayer) {
    final text =
        '''${prayer.arabicText}

Transliteration: ${prayer.transliteration}

English: ${prayer.englishTranslation}

Urdu: ${prayer.urduTranslation}

${prayer.reference != null ? 'Reference: ${prayer.reference}' : ''}''';
    Clipboard.setData(ClipboardData(text: text));

    showHubToast(context, 'Prayer copied to clipboard');
  }
}
