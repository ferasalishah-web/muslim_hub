import 'package:flutter/material.dart';
import 'package:flutter_islamic_icons/flutter_islamic_icons.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:muslim_hub/core/components/hub_card.dart';
import 'package:muslim_hub/core/components/motion/hub_staggered_entrance.dart';
import 'package:muslim_hub/core/navigation/app_routes.dart';
import 'package:muslim_hub/core/navigation/hub_page_route.dart';
import 'package:muslim_hub/core/theme/app_colors.dart';
import 'package:muslim_hub/core/typography/localized_font.dart';
import 'package:muslim_hub/features/qibla/presentation/screens/qibla_screen.dart';
import 'package:muslim_hub/features/quran/presentation/screens/read_quran_home_screen.dart';
import 'package:muslim_hub/features/quran/hafizi_quran/domain/hafizi_quran_labels.dart';
import 'package:muslim_hub/features/quran/hafizi_quran/application/hafizi_bookmarks_service.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';

class QuickHubItem {
  final String title;
  final String subtitle;
  final IconData icon;
  final VoidCallback onTap;

  const QuickHubItem({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.onTap,
  });
}

class HomeQuickHub extends ConsumerWidget {
  const HomeQuickHub({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isUrdu = Localizations.localeOf(context).languageCode == 'ur';

    final items = [
      QuickHubItem(
        title: HafiziQuranLabels.title(context),
        subtitle: HafiziQuranLabels.shortSubtitle(context),
        icon: FlutterIslamicIcons.solidQuran2,
        onTap: () {
          final lastPage = ref.read(sixteenLineLastPageProvider);
          Navigator.of(context).pushNamed(
            AppRoutes.sixteenLineQuranIndex,
            arguments: {'page': lastPage, 'standalone': true},
          );
        },
      ),
      QuickHubItem(
        title: isUrdu ? 'القرآن الکریم' : 'Holy Quran',
        subtitle: isUrdu ? 'تلاوت و سماعت' : 'Read & Listen',
        icon: FlutterIslamicIcons.solidQuran,
        onTap: () {
          Navigator.of(context).push(
            HubPageRoute<void>(
              builder: (ctx) => ReadQuranHomeScreen(
                onBack: () => Navigator.of(ctx).pop(),
              ),
            ),
          );
        },
      ),
      QuickHubItem(
        title: isUrdu ? 'ذکر و تسبیح' : 'Dhikr & Tasbeeh',
        subtitle: isUrdu ? 'روزانہ اذکار' : 'Daily Remembrances',
        icon: PhosphorIcons.handsPrayingBold,
        onTap: () => Navigator.of(context).pushNamed(AppRoutes.dhikr),
      ),
      QuickHubItem(
        title: isUrdu ? 'قبلہ نما' : 'Qibla Finder',
        subtitle: isUrdu ? 'درست سمت' : 'Accurate Compass',
        icon: FlutterIslamicIcons.solidKaaba,
        onTap: () {
          Navigator.of(context).push(
            HubPageRoute<void>(
              builder: (ctx) => QiblaScreen(
                onBack: () => Navigator.of(ctx).pop(),
              ),
            ),
          );
        },
      ),
      QuickHubItem(
        title: isUrdu ? 'مسنون دعائیں' : 'Daily Duas',
        subtitle: isUrdu ? 'حصن المسلم' : 'Hisn al-Muslim',
        icon: FlutterIslamicIcons.solidPrayingPerson,
        onTap: () => Navigator.of(context).pushNamed(AppRoutes.duas),
      ),
      QuickHubItem(
        title: isUrdu ? 'طریقۂ نماز' : 'Prayer Guide',
        subtitle: isUrdu ? 'مکمل رہنمائی' : 'Step by Step',
        icon: FlutterIslamicIcons.prayer,
        onTap: () => Navigator.of(context).pushNamed(AppRoutes.completeNamazGuide),
      ),
      QuickHubItem(
        title: isUrdu ? 'اسلامی کیلنڈر' : 'Calendar',
        subtitle: isUrdu ? 'ہجری و ایام' : 'Hijri & Events',
        icon: PhosphorIcons.calendarDotsBold,
        onTap: () => Navigator.of(context).pushNamed(AppRoutes.hijriCalendar),
      ),
      QuickHubItem(
        title: isUrdu ? 'اسماء الحسنیٰ' : '99 Names',
        subtitle: isUrdu ? 'أسماء الله الحسنى' : 'Asma ul-Husna',
        icon: FlutterIslamicIcons.solidAllah,
        onTap: () => Navigator.of(context).pushNamed(AppRoutes.asmaulHusna),
      ),
      QuickHubItem(
        title: isUrdu ? 'اسماء النبی ﷺ' : 'Prophet Names',
        subtitle: isUrdu ? 'نامِ محمد ﷺ' : "Asma'un Nabi ﷺ",
        icon: FlutterIslamicIcons.solidMohammad,
        onTap: () => Navigator.of(context).pushNamed(AppRoutes.asmaUnNabi),
      ),
    ];

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                isUrdu ? 'اہم عبادات اور سہولیات' : 'Explore & Essentials',
                style: TextStyle(
                  fontFamily: localizedFontFamily(context),
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  height: isUrdu ? 1.5 : 1.25,
                  color: HubColors.textPrimary(isDark),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          GridView.builder(
            padding: EdgeInsets.zero,
            clipBehavior: Clip.none,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: items.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              crossAxisSpacing: 10,
              mainAxisSpacing: 10,
              childAspectRatio: 0.95,
            ),
            itemBuilder: (context, index) {
              final item = items[index];
              return HubStaggeredEntrance(
                index: index,
                child: _QuickHubTile(item: item, isDark: isDark),
              );
            },
          ),
        ],
      ),
    );
  }
}

class _QuickHubTile extends StatelessWidget {
  final QuickHubItem item;
  final bool isDark;

  const _QuickHubTile({required this.item, required this.isDark});

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: '${item.title}, ${item.subtitle}',
      excludeSemantics: true,
      child: HubCard(
      onTap: item.onTap,
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 10),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: HubColors.surfaceElevated(isDark),
              shape: BoxShape.circle,
              border: Border.all(
                color: HubColors.borderSubtle(isDark),
                width: 0.6,
              ),
            ),
            child: Icon(
              item.icon,
              size: 20,
              color: HubColors.accentText(isDark),
            ),
          ),
          const SizedBox(height: 8),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              item.title,
              maxLines: 1,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: localizedFontFamily(context),
                fontSize: 12,
                fontWeight: FontWeight.w700,
                height: isUrduLocale(context) ? 1.45 : 1.2,
                color: HubColors.textPrimary(isDark),
              ),
            ),
          ),
          const SizedBox(height: 2),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              item.subtitle,
              maxLines: 1,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: localizedFontFamily(context),
                fontSize: 10,
                fontWeight: FontWeight.w500,
                height: isUrduLocale(context) ? 1.45 : 1.2,
                color: HubColors.textMuted(isDark),
              ),
            ),
          ),
        ],
      ),
      ),
    );
  }
}
