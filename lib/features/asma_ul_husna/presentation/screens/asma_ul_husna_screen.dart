import 'package:flutter/cupertino.dart' show CupertinoIcons;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:muslim_hub/core/components/hub_app_bar.dart';
import 'package:muslim_hub/core/components/hub_card.dart';
import 'package:muslim_hub/core/components/hub_segmented_tab_bar.dart';
import 'package:muslim_hub/core/extensions/number_localization.dart';
import 'package:muslim_hub/core/navigation/analytics_screen_names.dart';
import 'package:muslim_hub/core/navigation/app_routes.dart';
import 'package:muslim_hub/core/theme/app_colors.dart';
import 'package:muslim_hub/core/theme/hub_physics.dart';
import 'package:muslim_hub/core/theme/hub_spacing.dart';
import 'package:muslim_hub/core/typography/app_typography.dart';
import 'package:muslim_hub/core/typography/localized_font.dart';
import 'package:muslim_hub/core/utils/test_environment.dart';
import 'package:muslim_hub/data/providers/asma_ul_husna_provider.dart';
import 'package:muslim_hub/features/asma_ul_husna/presentation/screens/asma_ul_husna_detail_screen.dart';
import 'package:muslim_hub/features/quran/application/quran_audio_controller.dart';
import 'package:muslim_hub/features/quran/presentation/widgets/quran_player_layout.dart';
import 'package:muslim_hub/features/settings/presentation/widgets/settings_palette.dart';
import 'package:muslim_hub/l10n/app_localization_ext.dart';

class AsmaulHusnaScreen extends ConsumerStatefulWidget {
  const AsmaulHusnaScreen({
    super.key,
    this.collection = SacredNameCollection.allah,
  });

  final SacredNameCollection collection;

  @override
  ConsumerState<AsmaulHusnaScreen> createState() => _AsmaulHusnaScreenState();
}

class _AsmaulHusnaScreenState extends ConsumerState<AsmaulHusnaScreen> {
  late int _selectedIndex;
  late final PageController _pageController;

  @override
  void initState() {
    super.initState();
    _selectedIndex = widget.collection == SacredNameCollection.prophet ? 1 : 0;
    _pageController = PageController(initialPage: _selectedIndex);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _selectTab(int index) {
    if (index == _selectedIndex) return;
    if (!isTestBinding) HapticFeedback.selectionClick();
    setState(() => _selectedIndex = index);
    _pageController.animateToPage(
      index,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeOutCubic,
    );
  }

  @override
  Widget build(BuildContext context) {
    final playerVisible = ref.watch(
      quranAudioControllerProvider.select((state) => state.isVisible),
    );
    final palette = SettingsPalette.of(context);
    final isUrdu = isUrduLocale(context);
    final fontFamily = localizedFontFamily(context);

    final isProphet = _selectedIndex == 1;
    final title = isProphet ? context.loc.asmaUnNabi : context.loc.asmaulhusna;

    return Scaffold(
      backgroundColor: palette.background,
      appBar: HubAppBar(
        title: title,
        palette: palette,
        showBackButton: true,
        // Minimal fixed-height animated title matching HubAppBar's 17px w600
        // sub-page spec with forced strut so `ﷺ` ligature never shifts layout.
        titleWidget: SizedBox(
          height: isUrdu ? 30 : 24,
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 220),
            switchInCurve: Curves.easeOutCubic,
            switchOutCurve: Curves.easeInCubic,
            layoutBuilder: (currentChild, previousChildren) => Stack(
              alignment: AlignmentDirectional.centerStart,
              children: [
                ...previousChildren,
                ?currentChild,
              ],
            ),
            child: Align(
              key: ValueKey('asma_header_$_selectedIndex'),
              alignment: AlignmentDirectional.centerStart,
              child: Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                strutStyle: StrutStyle(
                  fontFamily: fontFamily,
                  fontSize: 17,
                  height: isUrdu ? 1.5 : 1.2,
                  forceStrutHeight: true,
                ),
                style: TextStyle(
                  color: palette.title,
                  fontFamily: fontFamily,
                  fontSize: 17,
                  fontWeight: FontWeight.w600,
                  height: isUrdu ? 1.5 : 1.2,
                  letterSpacing: isUrdu ? 0 : -0.25,
                ),
              ),
            ),
          ),
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(52),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: HubSegmentedTabBar(
              items: [
                isUrdu ? 'اسماء الحسنیٰ' : 'Asma-ul-Husna',
                isUrdu ? 'اسماء النبی ﷺ' : 'Asma-un-Nabi ﷺ',
              ],
              selectedIndex: _selectedIndex,
              onTabSelected: _selectTab,
            ),
          ),
        ),
      ),
      body: PageView(
        controller: _pageController,
        physics: kHubScrollPhysics,
        onPageChanged: (index) {
          if (index != _selectedIndex) {
            if (!isTestBinding) HapticFeedback.selectionClick();
            setState(() => _selectedIndex = index);
          }
        },
        children: [
          _SacredNamesListPage(
            collection: SacredNameCollection.allah,
            palette: palette,
            playerVisible: playerVisible,
          ),
          _SacredNamesListPage(
            collection: SacredNameCollection.prophet,
            palette: palette,
            playerVisible: playerVisible,
          ),
        ],
      ),
    );
  }
}

class _SacredNamesListPage extends ConsumerWidget {
  const _SacredNamesListPage({
    required this.collection,
    required this.palette,
    required this.playerVisible,
  });

  final SacredNameCollection collection;
  final SettingsPalette palette;
  final bool playerVisible;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final asmaList = ref.watch(sacredNamesProvider(collection));
    final detailRouteName = collection == SacredNameCollection.prophet
        ? AnalyticsScreenNames.asmaUnNabiDetail
        : AnalyticsScreenNames.asmaulHusnaDetail;

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 760),
        child: ListView.builder(
          key: PageStorageKey('sacred_names_${collection.name}'),
          physics: kHubScrollPhysics,
          padding: EdgeInsets.fromLTRB(
            14,
            10,
            14,
            quranPlayerAwareBottomPadding(
              context,
              playerVisible: playerVisible,
            ),
          ),
          itemCount: asmaList.length,
          itemBuilder: (context, index) => Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: _AsmaCard(
              item: asmaList[index],
              collection: collection,
              palette: palette,
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  settings: RouteSettings(name: detailRouteName),
                  builder: (_) => AsmaulHusnaDetailScreen(
                    initialIndex: index,
                    collection: collection,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _AsmaCard extends StatelessWidget {
  const _AsmaCard({
    required this.item,
    required this.collection,
    required this.palette,
    required this.onTap,
  });

  final AsmaUlHusna item;
  final SacredNameCollection collection;
  final SettingsPalette palette;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final meaning = asmaMeaning(context, item, collection: collection);
    final description = asmaDescription(context, item, collection: collection);
    final heroTag = sacredNameHeroTag(item.number, collection: collection);
    final gold = HubColors.goldIcon(isDark);

    return HubCard(
      key: ValueKey('asma_name_${collection.name}_${item.number}'),
      onTap: onTap,
      borderRadius: HubSpacing.radiusHero,
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: HubColors.goldSurface(isDark),
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(
                    color: HubColors.goldBorder(isDark),
                    width: 0.8,
                  ),
                ),
                child: Text(
                  item.number.toLocalizedNumber(context),
                  style: TextStyle(
                    color: gold,
                    fontFamily: localizedFontFamily(context),
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ),
              if (!isUrduLocale(context)) ...[
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    item.transliteration,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: HubColors.textPrimary(isDark),
                      fontFamily: localizedFontFamily(context),
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ] else
                const Spacer(),
              IconButton(
                tooltip: isUrduLocale(context)
                    ? 'شیئر کارڈ بنائیں'
                    : 'Share Name Card',
                visualDensity: VisualDensity.compact,
                onPressed: () => Navigator.of(context).pushNamed(
                  AppRoutes.ayahPictureMaker,
                  arguments: SacredShareStudioArgs.asma(
                    asmaNumber: item.number,
                    asmaCollection: collection,
                  ),
                ),
                icon: Icon(
                  CupertinoIcons.share,
                  size: 19,
                  color: HubColors.textSecondary(isDark),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Hero(
            tag: heroTag,
            child: Material(
              color: Colors.transparent,
              child: Directionality(
                textDirection: TextDirection.rtl,
                child: Text(
                  item.name,
                  textAlign: TextAlign.right,
                  style: TextStyle(
                    color: HubColors.textPrimary(isDark),
                    fontFamily: arabicFontFamily,
                    fontFamilyFallback: HubTypography.arabicFontFallback,
                    fontSize: 32,
                    height: 1.65,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            meaning,
            style: TextStyle(
              color: HubColors.textPrimary(isDark),
              fontFamily: localizedFontFamily(context),
              fontSize: 15.5,
              height: 1.4,
              fontWeight: FontWeight.w600,
            ),
          ),
          if (description.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(
              description,
              style: TextStyle(
                color: HubColors.textSecondary(isDark),
                fontFamily: localizedFontFamily(context),
                fontSize: 13.5,
                height: 1.45,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
