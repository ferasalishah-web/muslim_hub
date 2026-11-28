import 'package:flutter/cupertino.dart' show CupertinoIcons;
import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:muslim_hub/features/quran/application/quran_audio_controller.dart';
import 'package:muslim_hub/features/quran/presentation/widgets/quran_player_layout.dart';
import 'package:muslim_hub/data/providers/asma_ul_husna_provider.dart';
import 'package:muslim_hub/core/navigation/analytics_screen_names.dart';
import 'package:muslim_hub/core/navigation/app_routes.dart';
import 'package:muslim_hub/l10n/app_localization_ext.dart';
import 'package:muslim_hub/features/settings/presentation/widgets/settings_palette.dart';
import 'package:muslim_hub/features/asma_ul_husna/presentation/screens/asma_ul_husna_detail_screen.dart';
import 'package:muslim_hub/core/components/hub_app_bar.dart';
import 'package:muslim_hub/core/theme/hub_physics.dart';
import 'package:muslim_hub/core/extensions/number_localization.dart';
import 'package:muslim_hub/core/typography/localized_font.dart';

class AsmaulHusnaScreen extends ConsumerWidget {
  const AsmaulHusnaScreen({
    super.key,
    this.collection = SacredNameCollection.allah,
  });

  final SacredNameCollection collection;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final playerVisible = ref.watch(
      quranAudioControllerProvider.select((state) => state.isVisible),
    );
    final palette = SettingsPalette.of(context);
    final asmaList = ref.watch(sacredNamesProvider(collection));
    final title = collection == SacredNameCollection.prophet
        ? context.loc.asmaUnNabi
        : context.loc.asmaulhusna;
    final detailRouteName = collection == SacredNameCollection.prophet
        ? AnalyticsScreenNames.asmaUnNabiDetail
        : AnalyticsScreenNames.asmaulHusnaDetail;

    return Scaffold(
      backgroundColor: palette.background,
      appBar: HubAppBar(
        title: title,
        palette: palette,
        showBackButton: true,
      ),
      body: LayoutBuilder(
        builder: (context, constraints) => Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 760),
            child: ListView.builder(
              physics: kHubScrollPhysics,
              padding: EdgeInsets.fromLTRB(
                12,
                12,
                12,
                quranPlayerAwareBottomPadding(
                  context,
                  playerVisible: playerVisible,
                ),
              ),
              itemCount: asmaList.length,
              itemBuilder: (context, index) => Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: _AsmaCard(
                  item: asmaList[index],
                  collection: collection,
                  palette: palette,
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      settings: RouteSettings(
                        name: detailRouteName,
                      ),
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
    final meaning = asmaMeaning(context, item, collection: collection);
    final description = asmaDescription(context, item, collection: collection);
    final heroTag = sacredNameHeroTag(item.number, collection: collection);
    return Material(
      key: ValueKey('asma_name_${item.number}'),
      color: palette.card,
      borderRadius: BorderRadius.circular(12),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          InkWell(
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    '${item.number.toLocalizedNumber(context)}- ${item.transliteration}',
                    style: TextStyle(
                      color: palette.title,
                      fontFamily: localizedFontFamily(context),
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 12),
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
                            color: palette.title,
                            fontFamily: arabicFontFamily,
                            fontSize: 32,
                            height: 1.6,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    meaning,
                    style: TextStyle(
                      color: palette.title,
                      fontFamily: localizedFontFamily(context),
                      fontSize: 16,
                      height: 1.4,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  if (description.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(
                      description,
                      style: TextStyle(
                        color: palette.subtitle,
                        fontFamily: localizedFontFamily(context),
                        fontSize: 14,
                        height: 1.4,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
          Divider(height: 1, color: palette.divider),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
            child: Row(
              children: [
                IconButton(
                  tooltip: 'Share name',
                  onPressed: () => Navigator.of(context).pushNamed(
                    AppRoutes.ayahPictureMaker,
                    arguments: SacredShareStudioArgs.asma(
                      asmaNumber: item.number,
                      asmaCollection: collection,
                    ),
                  ),
                  icon: const Icon(CupertinoIcons.share, size: 22),
                  color: palette.title,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
