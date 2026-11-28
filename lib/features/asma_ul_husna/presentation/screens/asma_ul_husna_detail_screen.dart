import 'package:flutter/cupertino.dart' show CupertinoIcons;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:muslim_hub/core/components/artwork/hub_illustrated_hero.dart';
import 'package:muslim_hub/core/components/hub_app_bar.dart';
import 'package:muslim_hub/core/components/hub_card.dart';
import 'package:muslim_hub/core/components/hub_toast.dart';
import 'package:muslim_hub/core/components/hub_touch_feedback.dart';
import 'package:muslim_hub/core/extensions/number_localization.dart';
import 'package:muslim_hub/core/navigation/app_routes.dart';
import 'package:muslim_hub/core/theme/app_colors.dart';
import 'package:muslim_hub/core/theme/hub_spacing.dart';
import 'package:muslim_hub/core/typography/localized_font.dart';
import 'package:muslim_hub/data/asma_ul_husna/asma_ul_husna_urdu_meanings.dart';
import 'package:muslim_hub/data/asma_ul_husna/asma_un_nabi_urdu_meanings.dart';
import 'package:muslim_hub/data/providers/asma_ul_husna_provider.dart';
import 'package:muslim_hub/features/quran/application/quran_audio_controller.dart';
import 'package:muslim_hub/features/quran/presentation/widgets/quran_player_layout.dart';
import 'package:muslim_hub/features/settings/presentation/widgets/settings_palette.dart';
import 'package:muslim_hub/l10n/app_localization_ext.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';

bool _isUrdu(BuildContext context) =>
    Localizations.localeOf(context).languageCode == 'ur';

String sacredNameHeroTag(
  int number, {
  SacredNameCollection collection = SacredNameCollection.allah,
}) => collection == SacredNameCollection.prophet
    ? 'prophet-asma-name-$number'
    : 'asma-name-$number';

String asmaMeaning(
  BuildContext context,
  AsmaUlHusna item, {
  SacredNameCollection collection = SacredNameCollection.allah,
}) {
  if (!_isUrdu(context)) return item.meaning;
  return switch (collection) {
    SacredNameCollection.allah =>
      asmaUlHusnaUrduMeanings[item.number] ?? item.meaning,
    SacredNameCollection.prophet =>
      asmaUnNabiUrduMeanings[item.number] ?? item.meaning,
  };
}

String asmaDescription(
  BuildContext context,
  AsmaUlHusna item, {
  SacredNameCollection collection = SacredNameCollection.allah,
}) {
  if (!_isUrdu(context)) return item.desc;
  return switch (collection) {
    SacredNameCollection.allah => asmaUlHusnaUrduDescription(item.number),
    SacredNameCollection.prophet => asmaUnNabiUrduDescription(item.number),
  };
}

/// One name per page; swipe between all 99 names.
class AsmaulHusnaDetailScreen extends ConsumerStatefulWidget {
  const AsmaulHusnaDetailScreen({
    super.key,
    required this.initialIndex,
    this.collection = SacredNameCollection.allah,
  });

  final int initialIndex;
  final SacredNameCollection collection;

  @override
  ConsumerState<AsmaulHusnaDetailScreen> createState() =>
      _AsmaulHusnaDetailScreenState();
}

class _AsmaulHusnaDetailScreenState
    extends ConsumerState<AsmaulHusnaDetailScreen> {
  late final _pages = PageController(initialPage: widget.initialIndex);
  late int _index = widget.initialIndex;

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final palette = SettingsPalette.of(context);
    final names = ref.watch(sacredNamesProvider(widget.collection));
    final current = names[_index];
    return Scaffold(
      backgroundColor: palette.background,
      appBar: HubAppBar(
        title:
            '${current.number.toLocalizedNumber(context)} / '
            '${names.length.toLocalizedNumber(context)}',
        palette: palette,
        showBackButton: true,
        actions: [
          IconButton(
            tooltip: 'Share name',
            onPressed: () => Navigator.of(context).pushNamed(
              AppRoutes.ayahPictureMaker,
              arguments: SacredShareStudioArgs.asma(
                asmaNumber: current.number,
                asmaCollection: widget.collection,
              ),
            ),
            icon: const Icon(CupertinoIcons.share, size: 22),
            color: palette.title,
          ),
        ],
      ),
      body: PageView.builder(
        key: const ValueKey('asma_detail_pages'),
        controller: _pages,
        itemCount: names.length,
        onPageChanged: (index) => setState(() => _index = index),
        itemBuilder: (context, index) => _AsmaDetailPage(
          item: names[index],
          collection: widget.collection,
          palette: palette,
        ),
      ),
    );
  }
}

class _AsmaDetailPage extends ConsumerWidget {
  const _AsmaDetailPage({
    required this.item,
    required this.collection,
    required this.palette,
  });

  final AsmaUlHusna item;
  final SacredNameCollection collection;
  final SettingsPalette palette;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final playerVisible = ref.watch(
      quranAudioControllerProvider.select((state) => state.isVisible),
    );
    final description = asmaDescription(context, item, collection: collection);
    final fontFamily = localizedFontFamily(context);
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 760),
        child: ListView(
          padding: EdgeInsets.fromLTRB(
            12,
            12,
            12,
            quranPlayerAwareBottomPadding(
              context,
              playerVisible: playerVisible,
            ),
          ),
          children: [
            HubIllustratedHero(
              sceneType: HubSceneType.asmaUlHusna,
              emeraldSignature: true,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
              borderRadius: HubSpacing.radiusHero,
              child: Builder(
                builder: (ctx) {
                  final hero = HubHeroPalette.of(ctx);
                  return Column(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 3.5),
                        decoration: BoxDecoration(
                          color: hero.badgeBg,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: hero.badgeBorder,
                            width: 0.8,
                          ),
                        ),
                        child: Text(
                          item.number.toLocalizedNumber(context),
                          style: TextStyle(
                            color: hero.gold,
                            fontFamily: fontFamily,
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Hero(
                        tag: sacredNameHeroTag(
                          item.number,
                          collection: collection,
                        ),
                        child: Material(
                          color: Colors.transparent,
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              item.name,
                              maxLines: 1,
                              textDirection: TextDirection.rtl,
                              style: TextStyle(
                                color: hero.arabic,
                                fontFamily: arabicFontFamily,
                                fontSize: 64,
                                height: 1.5,
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        item.transliteration,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: hero.primary,
                          fontFamily: latinFontFamily,
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
            const SizedBox(height: 12),
            _DetailSection(
              palette: palette,
              icon: PhosphorIcons.sparkleFill,
              title: context.loc.asmaulhusnaMeaning,
              child: Text(
                asmaMeaning(context, item, collection: collection),
                style: TextStyle(
                  color: palette.title,
                  fontFamily: fontFamily,
                  fontSize: 22,
                  height: 1.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            if (description.isNotEmpty) ...[
              const SizedBox(height: 10),
              _DetailSection(
                palette: palette,
                icon: PhosphorIcons.bookOpenTextBold,
                title: context.loc.asmaulhusnaExplanation,
                child: Text(
                  description,
                  style: TextStyle(
                    color: palette.subtitle,
                    fontFamily: fontFamily,
                    fontSize: 15.5,
                    height: 1.6,
                  ),
                ),
              ),
            ],
            const SizedBox(height: 14),
            _CopyNameActionCard(
              item: item,
              collection: collection,
              palette: palette,
            ),
          ],
        ),
      ),
    );
  }
}

class _DetailSection extends StatelessWidget {
  const _DetailSection({
    required this.palette,
    required this.icon,
    required this.title,
    required this.child,
  });

  final SettingsPalette palette;
  final PhosphorIconData icon;
  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return HubCard(
      padding: const EdgeInsets.all(16),
      borderRadius: HubSpacing.radiusLg,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              PhosphorIcon(
                icon,
                size: 15,
                color: HubColors.accentText(isDark),
              ),
              const SizedBox(width: 6),
              Text(
                title,
                style: TextStyle(
                  color: HubColors.accentText(isDark),
                  fontFamily: localizedFontFamily(context),
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          child,
        ],
      ),
    );
  }
}

class _CopyNameActionCard extends StatelessWidget {
  const _CopyNameActionCard({
    required this.item,
    required this.collection,
    required this.palette,
  });

  final AsmaUlHusna item;
  final SacredNameCollection collection;
  final SettingsPalette palette;

  @override
  Widget build(BuildContext context) {
    final isUrdu = _isUrdu(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return HubTouchFeedback(
      onTap: () {
        Clipboard.setData(
          ClipboardData(
            text:
                '${item.name} — ${item.transliteration} (${asmaMeaning(context, item, collection: collection)})',
          ),
        );
        showHubToast(
          context,
          isUrdu ? 'نام کاپی ہو گیا' : 'Name copied to clipboard',
        );
      },
      borderRadius: BorderRadius.circular(HubSpacing.radiusLg),
      child: HubCard(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
        borderRadius: HubSpacing.radiusLg,
        backgroundColor: HubColors.surfaceElevated(isDark),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const PhosphorIcon(
              PhosphorIcons.copyBold,
              size: 16,
              color: HubColors.sagePrimary,
            ),
            const SizedBox(width: 8),
            Text(
              isUrdu ? 'نام اور معنی کاپی کریں' : 'Copy Name & Meaning',
              style: TextStyle(
                color: palette.title,
                fontFamily: localizedFontFamily(context),
                fontSize: 13.5,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
