import 'package:flutter/material.dart';
import 'package:muslim_hub/core/extensions/number_localization.dart';
import 'package:muslim_hub/data/models/quran_models.dart';
import 'package:muslim_hub/data/providers/asma_ul_husna_provider.dart';
import 'package:muslim_hub/features/quran/application/quran_view_settings.dart';
import 'package:muslim_hub/features/quran/domain/quran_arabic_normalizer.dart';
import 'package:muslim_hub/features/sacred_share_studio/presentation/widgets/templates/celestial_night_template.dart';
import 'package:muslim_hub/features/sacred_share_studio/presentation/widgets/templates/illuminated_parchment_template.dart';
import 'package:muslim_hub/features/sacred_share_studio/presentation/widgets/templates/madinah_dawn_template.dart';
import 'package:muslim_hub/features/sacred_share_studio/presentation/widgets/templates/obsidian_gold_template.dart';
import 'package:muslim_hub/features/sacred_share_studio/presentation/widgets/templates/sacred_template_data.dart';
import 'package:muslim_hub/features/sacred_share_studio/presentation/widgets/templates/swiss_editorial_template.dart';
import 'package:muslim_hub/features/settings/presentation/widgets/settings_palette.dart';

export 'package:muslim_hub/features/sacred_share_studio/presentation/widgets/templates/sacred_template_data.dart'
    show SacredShareLoadingIndicator;

/// Five handcrafted museum-grade poster templates for Sacred Share Studio:
/// - [emeraldSanctuary]: Obsidian Gold (double hairline frame & corner stars)
/// - [royalParchment]: Illuminated Manuscript (warm alabaster parchment)
/// - [midnightObsidian]: Celestial Nocturne (midnight sky & frosted sanctuary)
/// - [fajrTwilight]: Madinah Dawn (warm amber twilight & horizon silhouette)
/// - [minimalistIvory]: Swiss Editorial (gallery paper & antique gold spine)
enum SacredPosterTheme {
  emeraldSanctuary,
  royalParchment,
  midnightObsidian,
  fajrTwilight,
  minimalistIvory,
}

/// Supported social-ready poster aspect ratios.
enum SacredPosterAspect {
  square(1.0, '1:1', 'Square'),
  portrait(4 / 5, '4:5', 'Portrait'),
  story(9 / 16, '9:16', 'Story');

  const SacredPosterAspect(this.ratio, this.shortLabel, this.label);
  final double ratio;
  final String shortLabel;
  final String label;
}

class SacredShareCard extends StatelessWidget {
  const SacredShareCard({
    super.key,
    required this.ayah,
    required this.translation,
    required this.translationEditionId,
    required this.palette,
    this.showArabic = true,
    this.showTranslation = true,
    this.isLoading = false,
    this.urduMode = false,
    this.posterTheme = SacredPosterTheme.emeraldSanctuary,
  }) : asma = null,
       asmaCollection = SacredNameCollection.allah;

  const SacredShareCard.asma({
    super.key,
    required this.asma,
    required this.translation,
    required this.palette,
    this.asmaCollection = SacredNameCollection.allah,
    this.translationEditionId = 'en',
    this.showArabic = true,
    this.showTranslation = true,
    this.urduMode = false,
    this.posterTheme = SacredPosterTheme.emeraldSanctuary,
  }) : ayah = null,
       isLoading = false;

  final Ayah? ayah;
  final AsmaUlHusna? asma;
  final SacredNameCollection asmaCollection;
  final String? translation;
  final String translationEditionId;
  final SettingsPalette palette;
  final bool showArabic;
  final bool showTranslation;
  final bool isLoading;
  final bool urduMode;
  final SacredPosterTheme posterTheme;

  String _toUrduDigits(int value) {
    const digits = ['۰', '۱', '۲', '۳', '۴', '۵', '۶', '۷', '۸', '۹'];
    return value
        .toString()
        .split('')
        .map((c) => digits[int.parse(c)])
        .join();
  }

  String _buildReferenceLabel(BuildContext context) {
    if (asma != null) {
      final numStr = urduMode
          ? _toUrduDigits(asma!.number)
          : asma!.number.toLocalizedNumber(context);
      if (asmaCollection == SacredNameCollection.prophet) {
        return urduMode ? 'اسماء النبی ﷺ $numStr' : 'Asma-un-Nabi ﷺ ${asma!.number}';
      }
      return urduMode ? 'اسماء الحسنیٰ $numStr' : "Asma'ul Husna ${asma!.number}";
    }
    final a = ayah!;
    if (urduMode) {
      return 'القرآن ${_toUrduDigits(a.surahNumber)}:${_toUrduDigits(a.numberInSurah)}';
    }
    return "Qur'an ${a.surahNumber}:${a.numberInSurah}";
  }

  @override
  Widget build(BuildContext context) {
    final rawArabic = asma?.name ?? ayah!.text;
    final arabicText = QuranArabicNormalizer.normalizeForIndoPak(rawArabic);
    final translationText = translation?.trim() ?? '';
    final translationIsRtl = isRtlEdition(translationEditionId);

    final data = SacredTemplateData(
      arabicText: arabicText,
      translationText: translationText,
      referenceLabel: _buildReferenceLabel(context),
      watermarkLabel: 'MUSLIM HUB',
      hasArabic: showArabic && arabicText.trim().isNotEmpty,
      hasTranslation: showTranslation && translationText.isNotEmpty,
      translationIsRtl: translationIsRtl,
      isLoading: isLoading,
      urduMode: urduMode,
    );

    final template = switch (posterTheme) {
      SacredPosterTheme.emeraldSanctuary => ObsidianGoldTemplate(data: data),
      SacredPosterTheme.royalParchment =>
        IlluminatedParchmentTemplate(data: data),
      SacredPosterTheme.midnightObsidian => CelestialNightTemplate(data: data),
      SacredPosterTheme.fajrTwilight => MadinahDawnTemplate(data: data),
      SacredPosterTheme.minimalistIvory => SwissEditorialTemplate(data: data),
    };

    return KeyedSubtree(
      key: const ValueKey('ayah_picture_preview'),
      child: template,
    );
  }
}
