import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_islamic_icons/flutter_islamic_icons.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:muslim_hub/core/components/hub_card.dart';
import 'package:muslim_hub/core/components/hub_section_header.dart';
import 'package:muslim_hub/core/components/motion/hub_staggered_entrance.dart';
import 'package:muslim_hub/core/navigation/app_routes.dart';
import 'package:muslim_hub/core/navigation/hub_page_route.dart';
import 'package:muslim_hub/core/theme/app_colors.dart';
import 'package:muslim_hub/core/typography/localized_font.dart';
import 'package:muslim_hub/core/utils/test_environment.dart';
import 'package:muslim_hub/features/qibla/presentation/screens/qibla_screen.dart';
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
        title: isUrdu ? 'مسنون دعائیں' : 'Duas & Azkar',
        subtitle: isUrdu ? 'حصن المسلم' : 'Hisn al-Muslim',
        icon: FlutterIslamicIcons.solidPrayingPerson,
        onTap: () => Navigator.of(context).pushNamed(AppRoutes.duas),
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
        title: isUrdu ? 'ذکر و تسبیح' : 'Dhikr & Tasbeeh',
        subtitle: isUrdu ? 'روزانہ اذکار' : 'Daily Counter',
        icon: PhosphorIcons.handsPrayingBold,
        onTap: () => Navigator.of(context).pushNamed(AppRoutes.dhikr),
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
        subtitle: isUrdu ? 'اللہ کے نام' : 'Asma ul-Husna',
        icon: FlutterIslamicIcons.solidAllah,
        onTap: () => Navigator.of(context).pushNamed(AppRoutes.asmaulHusna),
      ),
    ];

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          HubSectionHeader(
            title: isUrdu ? 'اہم سہولیات' : 'Essentials',
            padding: EdgeInsets.zero,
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

class _QuickHubTile extends StatefulWidget {
  final QuickHubItem item;
  final bool isDark;

  const _QuickHubTile({required this.item, required this.isDark});

  @override
  State<_QuickHubTile> createState() => _QuickHubTileState();
}

class _QuickHubTileState extends State<_QuickHubTile> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final isDark = widget.isDark;
    final item = widget.item;
    return Semantics(
      button: true,
      label: '${item.title}, ${item.subtitle}',
      excludeSemantics: true,
      child: GestureDetector(
        onTapDown: (_) {
          if (!isTestBinding) HapticFeedback.selectionClick();
          setState(() => _pressed = true);
        },
        onTapUp: (_) {
          setState(() => _pressed = false);
          item.onTap();
        },
        onTapCancel: () => setState(() => _pressed = false),
        child: AnimatedScale(
          scale: _pressed ? 0.96 : 1.0,
          duration: const Duration(milliseconds: 160),
          curve: Curves.easeOutCubic,
          child: HubCard(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 10),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                AnimatedSlide(
                  offset: _pressed ? const Offset(0, -0.08) : Offset.zero,
                  duration: const Duration(milliseconds: 180),
                  curve: Curves.easeOutBack,
                  child: AnimatedScale(
                    scale: _pressed ? 1.09 : 1.0,
                    duration: const Duration(milliseconds: 180),
                    curve: Curves.easeOutBack,
                    child: Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: _pressed
                            ? HubColors.sagePrimary.withValues(
                                alpha: isDark ? 0.22 : 0.12,
                              )
                            : HubColors.surfaceElevated(isDark),
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: _pressed
                              ? HubColors.sagePrimary.withValues(alpha: 0.45)
                              : HubColors.borderSubtle(isDark),
                          width: _pressed ? 1.0 : 0.6,
                        ),
                      ),
                      child: Icon(
                        item.icon,
                        size: 20,
                        color: HubColors.accentText(isDark),
                      ),
                    ),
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
        ),
      ),
    );
  }
}
