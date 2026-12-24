import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:muslim_hub/core/components/hub_app_bar.dart';
import 'package:muslim_hub/core/components/hub_bottom_sheet.dart';
import 'package:muslim_hub/core/components/hub_segmented_tab_bar.dart';
import 'package:muslim_hub/core/extensions/number_localization.dart';
import 'package:muslim_hub/core/navigation/analytics_screen_names.dart';
import 'package:muslim_hub/core/navigation/app_routes.dart';
import 'package:muslim_hub/core/theme/app_colors.dart';
import 'package:muslim_hub/core/theme/hub_physics.dart';
import 'package:muslim_hub/core/typography/localized_font.dart';
import 'package:muslim_hub/core/utils/test_environment.dart';
import 'package:muslim_hub/data/asma_ul_husna/asma_ul_husna_urdu_meanings.dart';
import 'package:muslim_hub/data/asma_ul_husna/asma_un_nabi_urdu_meanings.dart';
import 'package:muslim_hub/data/models/quran_edition.dart';
import 'package:muslim_hub/data/models/quran_models.dart';
import 'package:muslim_hub/data/providers/asma_ul_husna_provider.dart';
import 'package:muslim_hub/data/providers/quran_data_provider.dart';
import 'package:muslim_hub/data/repositories/quran_api_repository.dart';
import 'package:muslim_hub/features/quran/application/quran_audio_controller.dart';
import 'package:muslim_hub/features/quran/application/quran_view_settings.dart';
import 'package:muslim_hub/features/quran/application/surah_names_provider.dart';
import 'package:muslim_hub/features/quran/presentation/screens/quran_navigation_picker_screen.dart';
import 'package:muslim_hub/features/quran/presentation/widgets/quran_player_layout.dart';
import 'package:muslim_hub/features/sacred_share_studio/domain/sacred_share_text_builder.dart';
import 'package:muslim_hub/features/sacred_share_studio/presentation/widgets/sacred_share_card.dart';
import 'package:muslim_hub/features/settings/presentation/widgets/settings_palette.dart';
import 'package:muslim_hub/l10n/app_localization_ext.dart';
import 'package:path_provider/path_provider.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';
import 'package:share_plus/share_plus.dart';

class SacredShareStudioScreen extends ConsumerStatefulWidget {
  const SacredShareStudioScreen({
    super.key,
    this.initialSurahNumber = 1,
    this.initialAyahNumber = 1,
    this.initialAsmaNumber,
    this.initialAsmaCollection = SacredNameCollection.allah,
  });

  final int initialSurahNumber;
  final int initialAyahNumber;
  final int? initialAsmaNumber;
  final SacredNameCollection initialAsmaCollection;

  @override
  ConsumerState<SacredShareStudioScreen> createState() =>
      _SacredShareStudioScreenState();
}

class _SacredShareStudioScreenState
    extends ConsumerState<SacredShareStudioScreen> {
  final _previewKey = GlobalKey();
  late int _surahNumber;
  late int _ayahNumber;
  bool _sharing = false;
  bool _showArabic = true;
  bool _showTranslation = true;
  bool _useUrdu = false;
  bool _initializedLanguage = false;
  String? _translationEditionId;
  SacredPosterTheme _posterTheme = SacredPosterTheme.emeraldSanctuary;
  SacredPosterAspect _posterAspect = SacredPosterAspect.square;

  bool get _isAsmaPicture => widget.initialAsmaNumber != null;

  @override
  void initState() {
    super.initState();
    _surahNumber = widget.initialSurahNumber;
    _ayahNumber = widget.initialAyahNumber;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_initializedLanguage) return;
    _useUrdu = Localizations.localeOf(context).languageCode == 'ur';
    _initializedLanguage = true;
  }

  @override
  Widget build(BuildContext context) {
    final playerVisible = ref.watch(
      quranAudioControllerProvider.select((state) => state.isVisible),
    );
    final palette = SettingsPalette.of(context);
    final quranData = _isAsmaPicture ? null : ref.watch(quranDataProvider);
    final asma = _isAsmaPicture
        ? ref
              .watch(sacredNamesProvider(widget.initialAsmaCollection))
              .where((item) => item.number == widget.initialAsmaNumber)
              .firstOrNull
        : null;
    final asmaTitle = widget.initialAsmaCollection == SacredNameCollection.prophet
        ? context.loc.asmaUnNabiPicture
        : context.loc.asmaPicture;

    return Scaffold(
      backgroundColor: palette.background,
      appBar: HubAppBar(
        title: _isAsmaPicture ? asmaTitle : context.loc.homeAyahPicture,
        palette: palette,
        showBackButton: true,
        actions: [
          IconButton(
            key: const ValueKey('share_ayah_picture_appbar'),
            onPressed: _sharing ? null : _sharePicture,
            icon: Icon(CupertinoIcons.share, color: palette.accent),
          ),
        ],
      ),
      body: asma != null
          ? _buildAsmaContent(
              context,
              asma,
              palette,
              playerVisible: playerVisible,
            )
          : quranData?.when(
                  data: (data) => _buildContent(
                    context,
                    data,
                    palette,
                    playerVisible: playerVisible,
                  ),
                  loading: () => Center(
                    child: SacredShareLoadingIndicator(color: palette.accent),
                  ),
                  error: (_, _) => Center(
                    child: Text(
                      context.loc.unableToLoadQuran,
                      style: TextStyle(
                        color: palette.subtitle,
                        fontFamily: localizedFontFamily(context),
                      ),
                    ),
                  ),
                ) ??
                Center(
                  child: Text(
                    context.loc.unableToLoadAsma,
                    style: TextStyle(
                      color: palette.subtitle,
                      fontFamily: localizedFontFamily(context),
                    ),
                  ),
                ),
    );
  }

  Widget _buildAsmaContent(
    BuildContext context,
    AsmaUlHusna asma,
    SettingsPalette palette, {
    required bool playerVisible,
  }) {
    final isUrdu = Localizations.localeOf(context).languageCode == 'ur';
    final isProphet =
        widget.initialAsmaCollection == SacredNameCollection.prophet;
    final meaning = _useUrdu
        ? (isProphet
                  ? asmaUnNabiUrduMeanings[asma.number]
                  : asmaUlHusnaUrduMeanings[asma.number]) ??
              asma.meaning
        : asma.meaning;
    final description = _useUrdu
        ? (isProphet
              ? asmaUnNabiUrduDescription(asma.number)
              : asmaUlHusnaUrduDescription(asma.number))
        : asma.desc;
    final translation = [
      meaning,
      if (description.trim().isNotEmpty) description,
    ].join('\n\n');

    return _PictureMakerLayout(
      playerVisible: playerVisible,
      aspectRatio: _posterAspect.ratio,
      preview: RepaintBoundary(
        key: _previewKey,
        child: AspectRatio(
          aspectRatio: _posterAspect.ratio,
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 240),
            switchInCurve: Curves.easeOutCubic,
            switchOutCurve: Curves.easeInCubic,
            child: SacredShareCard.asma(
              key: ValueKey('asma_card_${_posterTheme.name}'),
              asma: asma,
              asmaCollection: widget.initialAsmaCollection,
              translation: translation,
              palette: palette,
              posterTheme: _posterTheme,
              showArabic: _showArabic,
              showTranslation: _showTranslation,
              translationEditionId: _useUrdu ? 'ur' : 'en',
              urduMode: _useUrdu,
            ),
          ),
        ),
      ),
      controls: [
        _PosterStyleControls(
          selectedTheme: _posterTheme,
          selectedAspect: _posterAspect,
          onThemeChanged: (theme) => setState(() => _posterTheme = theme),
          onAspectChanged: (aspect) => setState(() => _posterAspect = aspect),
        ),
        const SizedBox(height: 12),
        HubSheetGroupCard(
          children: [
            HubSheetToggleTile(
              key: const ValueKey('ayah_picture_arabic_toggle'),
              icon: PhosphorIcons.textAa,
              title: context.loc.showArabic,
              subtitle: context.loc.includeArabicName,
              value: _showArabic,
              onChanged: (value) {
                if (!value && !_showTranslation) return;
                setState(() => _showArabic = value);
              },
            ),
            HubSheetToggleTile(
              key: const ValueKey('ayah_picture_translation_toggle'),
              icon: PhosphorIcons.quotes,
              title: context.loc.showMeaning,
              subtitle: context.loc.includeNameMeaning,
              value: _showTranslation,
              onChanged: (value) {
                if (!value && !_showArabic) return;
                setState(() => _showTranslation = value);
              },
            ),
            HubSheetToggleTile(
              key: const ValueKey('asma_picture_urdu_toggle'),
              icon: PhosphorIcons.globeSimple,
              title: context.loc.urduMode,
              subtitle: _useUrdu
                  ? context.loc.showingMeaningInUrdu
                  : context.loc.showMeaningInUrdu,
              value: _useUrdu,
              onChanged: (value) => setState(() => _useUrdu = value),
            ),
          ],
        ),
        const SizedBox(height: 14),
        HubSheetPrimaryButton(
          enabled: !_sharing,
          icon: CupertinoIcons.share,
          label: isUrdu ? 'تصویر شیئر کریں' : 'Share Picture',
          onTap: _sharePicture,
        ),
      ],
    );
  }

  Widget _buildContent(
    BuildContext context,
    QuranData data,
    SettingsPalette palette, {
    required bool playerVisible,
  }) {
    final surah = data.surah.firstWhere(
      (item) => item.surahNumber == _surahNumber,
      orElse: () => data.surah.first,
    );
    final ayah = surah.ayahs.firstWhere(
      (item) => item.numberInSurah == _ayahNumber,
      orElse: () => surah.ayahs.first,
    );
    final settings = ref.watch(quranViewSettingsNotifierProvider);
    final editions =
        ref.watch(editionsProvider).value ?? const <QuranEdition>[];
    if (_translationEditionId == null && editions.isNotEmpty) {
      _translationEditionId =
          _firstEditionForMode(editions, _useUrdu)?.identifier ??
          settings.translationEditionId;
    }
    final translationEditionId =
        _translationEditionId ?? settings.translationEditionId;
    final translation = ref.watch(
      quranEditionTextProvider((
        type: QuranFetchType.surah,
        number: surah.surahNumber,
        editionId: translationEditionId,
      )),
    );
    final translationText = translation.value?[ayah.number];
    final isUrdu = Localizations.localeOf(context).languageCode == 'ur';
    final edition = editions
        .where((edition) => edition.identifier == translationEditionId)
        .firstOrNull;
    final editionName = edition == null
        ? null
        : isUrdu
        ? edition.name
        : edition.englishName;

    return _PictureMakerLayout(
      playerVisible: playerVisible,
      aspectRatio: _posterAspect.ratio,
      preview: RepaintBoundary(
        key: _previewKey,
        child: AspectRatio(
          aspectRatio: _posterAspect.ratio,
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 240),
            switchInCurve: Curves.easeOutCubic,
            switchOutCurve: Curves.easeInCubic,
            child: SacredShareCard(
              key: ValueKey('ayah_card_${_posterTheme.name}'),
              ayah: ayah,
              translation: translationText,
              translationEditionId: translationEditionId,
              palette: palette,
              posterTheme: _posterTheme,
              showArabic: _showArabic,
              showTranslation: _showTranslation,
              isLoading: _showTranslation && translation.isLoading,
              urduMode: _useUrdu,
            ),
          ),
        ),
      ),
      controls: [
        _PosterStyleControls(
          selectedTheme: _posterTheme,
          selectedAspect: _posterAspect,
          onThemeChanged: (theme) => setState(() => _posterTheme = theme),
          onAspectChanged: (aspect) => setState(() => _posterAspect = aspect),
        ),
        const SizedBox(height: 12),
        HubSheetGroupCard(
          children: [
            HubSheetToggleTile(
              key: const ValueKey('ayah_picture_arabic_toggle'),
              icon: PhosphorIcons.textAa,
              title: context.loc.showArabic,
              subtitle: context.loc.includeArabicAyah,
              value: _showArabic,
              onChanged: (value) {
                if (!value && !_showTranslation) return;
                setState(() => _showArabic = value);
              },
            ),
            HubSheetToggleTile(
              key: const ValueKey('ayah_picture_translation_toggle'),
              icon: PhosphorIcons.quotes,
              title: context.loc.showTranslation,
              subtitle: context.loc.includeTranslation,
              value: _showTranslation,
              onChanged: (value) {
                if (!value && !_showArabic) return;
                setState(() => _showTranslation = value);
              },
            ),
            HubSheetToggleTile(
              key: const ValueKey('ayah_picture_urdu_toggle'),
              icon: PhosphorIcons.globeSimple,
              title: context.loc.urduMode,
              subtitle: _useUrdu
                  ? context.loc.usingUrduPictureLayout
                  : context.loc.useUrduPictureLayout,
              value: _useUrdu,
              onChanged: (value) {
                setState(() {
                  _useUrdu = value;
                  _translationEditionId = _firstEditionForMode(
                    editions,
                    value,
                  )?.identifier;
                });
              },
            ),
          ],
        ),
        if (_showArabic || _showTranslation) ...[
          const SizedBox(height: 12),
          HubSheetGroupCard(
            children: [
              if (_showArabic) ...[
                HubSheetActionTile(
                  key: const ValueKey('ayah_picture_surah_selector'),
                  icon: PhosphorIcons.bookOpenText,
                  title: isUrdu
                      ? '${surah.surahNumber.toLocalizedNumber(context)} - ${SurahNamesProvider.getUrduName(surah.surahNumber)}'
                      : '${surah.surahNumber} - ${surah.englishName}',
                  subtitle: context.loc.chooseSurah,
                  onTap: () => _chooseSurah(data),
                ),
                HubSheetActionTile(
                  key: const ValueKey('ayah_picture_ayah_selector'),
                  icon: PhosphorIcons.listNumbers,
                  title: context.loc.ayahNumber(
                    ayah.numberInSurah.toLocalizedNumber(context),
                  ),
                  subtitle: context.loc.jumpToAyah,
                  onTap: () => _chooseAyah(surah),
                ),
              ],
              if (_showTranslation)
                HubSheetActionTile(
                  key: const ValueKey('ayah_picture_translation_selector'),
                  icon: PhosphorIcons.translate,
                  title: editionName ?? settings.translationEditionId,
                  subtitle: context.loc.translationEdition,
                  onTap: _chooseTranslationEdition,
                ),
            ],
          ),
        ],
        const SizedBox(height: 14),
        HubSheetPrimaryButton(
          enabled: !_sharing,
          icon: CupertinoIcons.share,
          label: isUrdu ? 'تصویر شیئر کریں' : 'Share Picture',
          onTap: _sharePicture,
        ),
      ],
    );
  }

  Future<void> _chooseSurah(QuranData data) async {
    final selection = await Navigator.of(context).push<QuranSectionSelection>(
      MaterialPageRoute<QuranSectionSelection>(
        settings: const RouteSettings(
          name: AnalyticsScreenNames.quranSectionPicker,
        ),
        builder: (_) => QuranSectionPickerScreen(
          scope: QuranPlaybackScope.surah,
          currentNumber: _surahNumber,
        ),
      ),
    );
    if (!mounted || selection == null) return;
    setState(() {
      _surahNumber = selection.number;
      _ayahNumber = 1;
    });
  }

  Future<void> _chooseAyah(Surah surah) async {
    final ayah = await Navigator.of(context).push<Ayah>(
      MaterialPageRoute<Ayah>(
        settings: const RouteSettings(
          name: AnalyticsScreenNames.quranAyahPicker,
        ),
        builder: (_) => QuranAyahPickerScreen(
          ayahs: surah.ayahs,
          title: context.loc.jumpToAyah,
        ),
      ),
    );
    if (!mounted || ayah == null) return;
    setState(() => _ayahNumber = ayah.numberInSurah);
  }

  QuranEdition? _firstEditionForMode(
    List<QuranEdition> editions,
    bool useUrdu,
  ) {
    final language = useUrdu ? 'ur' : 'en';
    return editions
        .where((edition) => edition.language.toLowerCase() == language)
        .firstOrNull;
  }

  Future<void> _chooseTranslationEdition() async {
    final edition = await Navigator.of(context).push<QuranEdition>(
      MaterialPageRoute<QuranEdition>(
        settings: const RouteSettings(name: AppRoutes.translationSelection),
        builder: (_) => TranslationSelectionScreen(
          selectionOnly: true,
          selectedEditionId: _translationEditionId,
        ),
      ),
    );
    if (!mounted || edition == null) return;
    setState(() => _translationEditionId = edition.identifier);
  }

  Future<void> _sharePicture() async {
    final boundary =
        _previewKey.currentContext?.findRenderObject()
            as RenderRepaintBoundary?;
    if (boundary == null) return;
    setState(() => _sharing = true);
    try {
      // Dynamic ultra-HD zero-blur export: guarantees >= 2160px width across
      // 1:1, 4:5, and 9:16 while capping max height safely at 4096px.
      final size = boundary.size;
      const targetWidth = 2160.0;
      const maxHeight = 4096.0;
      final widthRatio = size.width > 0 ? targetWidth / size.width : 6.0;
      final heightCapRatio = size.height > 0 ? maxHeight / size.height : 10.0;
      final pixelRatio = math.min(widthRatio, heightCapRatio).clamp(4.5, 10.0);

      final image = await boundary.toImage(pixelRatio: pixelRatio);
      final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
      if (bytes == null) return;
      final directory = await getTemporaryDirectory();
      final file = File('${directory.path}/muslim_hub_sacred_poster.png');
      await file.writeAsBytes(bytes.buffer.asUint8List(), flush: true);
      if (!mounted) return;
      final isUrduApp = Localizations.localeOf(context).languageCode == 'ur';
      final box = context.findRenderObject() as RenderBox?;
      await SharePlus.instance.share(
        ShareParams(
          files: [XFile(file.path)],
          text: buildAyahPictureShareText(
            isUrdu: _useUrdu || isUrduApp,
            isAsma: _isAsmaPicture,
            isProphetNames:
                widget.initialAsmaCollection == SacredNameCollection.prophet,
          ),
          sharePositionOrigin: box == null
              ? null
              : box.localToGlobal(Offset.zero) & box.size,
        ),
      );
    } finally {
      if (mounted) setState(() => _sharing = false);
    }
  }
}

class _PosterStyleControls extends StatelessWidget {
  const _PosterStyleControls({
    required this.selectedTheme,
    required this.selectedAspect,
    required this.onThemeChanged,
    required this.onAspectChanged,
  });

  final SacredPosterTheme selectedTheme;
  final SacredPosterAspect selectedAspect;
  final ValueChanged<SacredPosterTheme> onThemeChanged;
  final ValueChanged<SacredPosterAspect> onAspectChanged;

  static const _themeLabelsEn = <SacredPosterTheme, String>{
    SacredPosterTheme.emeraldSanctuary: 'Obsidian',
    SacredPosterTheme.royalParchment: 'Manuscript',
    SacredPosterTheme.midnightObsidian: 'Nocturne',
    SacredPosterTheme.fajrTwilight: 'Dawn',
    SacredPosterTheme.minimalistIvory: 'Editorial',
  };

  static const _themeLabelsUr = <SacredPosterTheme, String>{
    SacredPosterTheme.emeraldSanctuary: 'شبِ زر',
    SacredPosterTheme.royalParchment: 'مصحف',
    SacredPosterTheme.midnightObsidian: 'فلک',
    SacredPosterTheme.fajrTwilight: 'سحر',
    SacredPosterTheme.minimalistIvory: 'سادہ',
  };

  static const _themeIcons = <SacredPosterTheme, IconData>{
    SacredPosterTheme.emeraldSanctuary: PhosphorIcons.frameCorners,
    SacredPosterTheme.royalParchment: PhosphorIcons.bookOpenText,
    SacredPosterTheme.midnightObsidian: PhosphorIcons.moonStars,
    SacredPosterTheme.fajrTwilight: PhosphorIcons.sunHorizon,
    SacredPosterTheme.minimalistIvory: PhosphorIcons.textAlignLeft,
  };

  static const _themeGradients = <SacredPosterTheme, List<Color>>{
    SacredPosterTheme.emeraldSanctuary: [Color(0xFF1A1713), Color(0xFF0A0908)],
    SacredPosterTheme.royalParchment: [Color(0xFFFAF5EA), Color(0xFFEEDFC3)],
    SacredPosterTheme.midnightObsidian: [Color(0xFF101624), Color(0xFF06080D)],
    SacredPosterTheme.fajrTwilight: [Color(0xFF2B2018), Color(0xFF13110F)],
    SacredPosterTheme.minimalistIvory: [Color(0xFFFDFCF9), Color(0xFFF3EDE2)],
  };

  static const _themeAccents = <SacredPosterTheme, Color>{
    SacredPosterTheme.emeraldSanctuary: Color(0xFFE7CE8E),
    SacredPosterTheme.royalParchment: Color(0xFF9A762A),
    SacredPosterTheme.midnightObsidian: Color(0xFFE7CE8E),
    SacredPosterTheme.fajrTwilight: Color(0xFFE7CE8E),
    SacredPosterTheme.minimalistIvory: Color(0xFF9A762A),
  };

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isUrdu = Localizations.localeOf(context).languageCode == 'ur';
    final gold = isDark ? const Color(0xFFE7CE8E) : const Color(0xFF9A762A);
    final surface = isDark ? const Color(0xFF161513) : const Color(0xFFFFFFFF);
    final border = HubColors.borderSubtle(isDark);

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: border, width: 0.9),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: SacredPosterTheme.values.map((posterTheme) {
              final selected = posterTheme == selectedTheme;
              final colors = _themeGradients[posterTheme]!;
              final accent = _themeAccents[posterTheme]!;
              final label = isUrdu
                  ? _themeLabelsUr[posterTheme]!
                  : _themeLabelsEn[posterTheme]!;
              return Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 3),
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () {
                      if (!isTestBinding) HapticFeedback.selectionClick();
                      onThemeChanged(posterTheme);
                    },
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        AnimatedContainer(
                          duration: const Duration(milliseconds: 220),
                          curve: Curves.easeOutCubic,
                          height: 46,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(13),
                            gradient: LinearGradient(
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                              colors: colors,
                            ),
                            border: Border.all(
                              color: selected ? gold : border,
                              width: selected ? 1.8 : 0.9,
                            ),
                          ),
                          child: Center(
                            child: Icon(
                              _themeIcons[posterTheme],
                              size: 18,
                              color: accent,
                            ),
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          label,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontFamily: localizedFontFamily(context),
                            fontSize: 10.5,
                            fontWeight:
                                selected ? FontWeight.w700 : FontWeight.w500,
                            color: selected
                                ? gold
                                : HubColors.textSecondary(isDark),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 12),
          HubSegmentedTabBar(
            items: SacredPosterAspect.values
                .map((a) => '${a.shortLabel} ${a.label}')
                .toList(growable: false),
            selectedIndex: SacredPosterAspect.values.indexOf(selectedAspect),
            onTabSelected: (index) {
              if (!isTestBinding) HapticFeedback.selectionClick();
              onAspectChanged(SacredPosterAspect.values[index]);
            },
          ),
        ],
      ),
    );
  }
}

class _PictureMakerLayout extends StatelessWidget {
  const _PictureMakerLayout({
    required this.preview,
    required this.controls,
    required this.playerVisible,
    required this.aspectRatio,
  });

  final Widget preview;
  final List<Widget> controls;
  final bool playerVisible;
  final double aspectRatio;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final maxPreviewHeight = constraints.maxHeight * 0.48;
      final maxPreviewWidth = math.min(constraints.maxWidth - 28, 760.0);
      final previewWidth = math.min(
        maxPreviewWidth,
        maxPreviewHeight * aspectRatio,
      );
      final previewHeight = previewWidth / aspectRatio;
      return Column(
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Center(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 240),
                  curve: Curves.easeOutCubic,
                  width: previewWidth,
                  height: previewHeight,
                  child: preview,
                ),
              ),
            ),
          ),
          Expanded(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 760),
                child: ListView(
                  key: const ValueKey('picture_maker_controls'),
                  physics: kHubScrollPhysics,
                  padding: EdgeInsets.fromLTRB(
                    14,
                    12,
                    14,
                    quranPlayerAwareBottomPadding(
                      context,
                      playerVisible: playerVisible,
                    ) +
                        16,
                  ),
                  children: controls,
                ),
              ),
            ),
          ),
        ],
      );
    },
  );
}
