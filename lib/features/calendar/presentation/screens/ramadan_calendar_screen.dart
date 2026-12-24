import 'package:clock/clock.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_islamic_icons/flutter_islamic_icons.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:intl/intl.dart' hide TextDirection;
import 'package:muslim_hub/core/providers/app_settings_notifier.dart';
import 'package:muslim_hub/core/theme/app_theme.dart';
import 'package:muslim_hub/core/components/hub_app_bar.dart';
import 'package:muslim_hub/core/components/hub_badge.dart';
import 'package:muslim_hub/core/components/hub_bottom_sheet.dart';
import 'package:muslim_hub/core/components/hub_card.dart';
import 'package:muslim_hub/core/extensions/number_localization.dart';
import 'package:muslim_hub/core/theme/app_colors.dart';
import 'package:muslim_hub/core/theme/hub_physics.dart';
import 'package:muslim_hub/core/theme/hub_spacing.dart';
import 'package:muslim_hub/core/typography/localized_font.dart';
import 'package:muslim_hub/data/models/ramadan_day_info.dart';
import 'package:muslim_hub/data/providers/ramadan_providers.dart';
import 'package:muslim_hub/data/static_data/ramadan_ashra_duas.dart';
import 'package:muslim_hub/features/calendar/presentation/widgets/ramadan_calendar_view.dart';
import 'package:muslim_hub/features/calendar/presentation/widgets/ramadan_day_tile.dart';
import 'package:muslim_hub/features/calendar/presentation/widgets/ramadan_grid_tile.dart';
import 'package:muslim_hub/features/calendar/presentation/widgets/ramadan_settings_sheet.dart';
import 'package:muslim_hub/features/prayer_times/application/prayer_times_settings.dart';
import 'package:muslim_hub/features/prayer_times/application/user_location_notifier.dart';
import 'package:muslim_hub/features/quran/application/quran_audio_controller.dart';
import 'package:muslim_hub/features/quran/presentation/widgets/quran_player_layout.dart';
import 'package:muslim_hub/l10n/app_localization_ext.dart';

class RamadanCalendarScreen extends ConsumerStatefulWidget {
  const RamadanCalendarScreen({super.key});

  @override
  ConsumerState<RamadanCalendarScreen> createState() =>
      _RamadanCalendarScreenState();
}

class _RamadanCalendarScreenState extends ConsumerState<RamadanCalendarScreen> {
  final ScrollController _scrollController = ScrollController();
  bool _hasScrolledToToday = false;

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToToday(
    List<RamadanDayInfo> ramadanDays,
    DateTime today,
    RamadanViewMode viewMode,
  ) {
    if (_hasScrolledToToday) return;
    _hasScrolledToToday = true;

    final todayIndex = ramadanDays.indexWhere(
      (info) => _isSameDay(info.date, today),
    );

    if (todayIndex <= 0) return;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scrollController.hasClients) return;

      double targetOffset;
      if (viewMode == RamadanViewMode.list) {
        targetOffset = todayIndex * (84.0 + 12.0);
      } else {
        final row = todayIndex ~/ 2;
        final screenWidth = MediaQuery.of(context).size.width;
        final itemWidth = (screenWidth - 12 * 3) / 2;
        final itemHeight = itemWidth / 0.85;
        targetOffset = row * (itemHeight + 12);
      }

      final maxScroll = _scrollController.position.maxScrollExtent;
      targetOffset = targetOffset.clamp(0.0, maxScroll);

      _scrollController.animateTo(
        targetOffset,
        duration: const Duration(milliseconds: 600),
        curve: Curves.easeOutCubic,
      );
    });
  }

  bool _isSameDay(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }

  @override
  Widget build(BuildContext context) {
    final userLocation = ref.watch(userLocationNotifierProvider);

    final timeFormat = ref.watch(
      prayerTimesSettingsNotifierProvider.select((s) => s.timeFormat),
    );
    final theme = context.mainTheme;
    final colorScheme = Theme.of(context).colorScheme;
    final viewModeIndex = ref.watch(
      appSettingsNotifierProvider.select((s) => s.ramadanViewMode),
    );
    final viewMode = RamadanViewMode
        .values[viewModeIndex.clamp(0, RamadanViewMode.values.length - 1)];

    final ramadanDays = ref.watch(ramadanDaysProvider);
    final today = clock.now();
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final playerVisible = ref.watch(
      quranAudioControllerProvider.select((state) => state.isVisible),
    );
    final bottomPadding = quranPlayerAwareBottomPadding(
      context,
      playerVisible: playerVisible,
    );

    if (ramadanDays.isNotEmpty) {
      _scrollToToday(ramadanDays, today, viewMode);
    }

    return Scaffold(
      backgroundColor: HubColors.background(isDark),
      appBar: HubAppBar(
        title: context.loc.ramadanCalendarTitle,
        showBackButton: true,
        actions: [
          IconButton(
            tooltip: 'Ashra Duas',
            icon: Icon(
              Icons.menu_book_rounded,
              color: HubColors.textPrimary(isDark),
            ),
            onPressed: () => _showAshraDuasSheet(context),
          ),
          IconButton(
            icon: Icon(
              Icons.settings_outlined,
              color: HubColors.textPrimary(isDark),
            ),
            onPressed: () => showRamadanSettingsSheet(context),
          ),
          const SizedBox(width: HubSpacing.xs),
        ],
      ),
      body: userLocation == null
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.location_off_outlined,
                      size: 48,
                      color: colorScheme.onSurfaceVariant,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      context.loc.locationRequiredTitle,
                      style: Theme.of(context).textTheme.titleMedium,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      context.loc.locationRequiredDescription,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 16),
                    FilledButton.icon(
                      onPressed: () {
                        ref
                            .read(userLocationNotifierProvider.notifier)
                            .updateUserLocation();
                      },
                      icon: const Icon(CupertinoIcons.location),
                      label: Text(context.loc.grantLocationPermission),
                    ),
                  ],
                ),
              ),
            )
          : Column(
              children: [
                if (ramadanDays.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(
                      HubSpacing.lg,
                      HubSpacing.sm,
                      HubSpacing.lg,
                      HubSpacing.xs,
                    ),
                    child: _RamadanSummaryBanner(
                      ramadanDays: ramadanDays,
                      today: today,
                      cityName: userLocation.city,
                      isDark: isDark,
                    ),
                  ),
                Expanded(
                  child: switch (viewMode) {
                    RamadanViewMode.grid => GridView.builder(
                        controller: _scrollController,
                        physics: kHubScrollPhysics,
                        padding: EdgeInsets.fromLTRB(
                          HubSpacing.lg,
                          HubSpacing.sm,
                          HubSpacing.lg,
                          bottomPadding,
                        ),
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 2,
                              childAspectRatio: 0.85,
                              crossAxisSpacing: HubSpacing.sm,
                              mainAxisSpacing: HubSpacing.sm,
                            ),
                        itemCount: ramadanDays.length,
                        itemBuilder: (context, index) {
                          final info = ramadanDays[index];
                          final isToday = _isSameDay(info.date, today);

                          return RamadanGridTile(
                            info: info,
                            isToday: isToday,
                            timeFormat: timeFormat,
                            theme: theme,
                            colorScheme: colorScheme,
                          );
                        },
                      ),
                    RamadanViewMode.calendar => RamadanCalendarView(
                        ramadanDays: ramadanDays,
                        today: today,
                        colorScheme: colorScheme,
                      ),
                    RamadanViewMode.list => ListView.separated(
                        controller: _scrollController,
                        physics: kHubScrollPhysics,
                        padding: EdgeInsets.fromLTRB(
                          HubSpacing.lg,
                          HubSpacing.sm,
                          HubSpacing.lg,
                          bottomPadding,
                        ),
                        itemCount: ramadanDays.length,
                        separatorBuilder: (context, index) =>
                            const SizedBox(height: HubSpacing.sm),
                        itemBuilder: (context, index) {
                          final info = ramadanDays[index];
                          final isToday = _isSameDay(info.date, today);

                          return RamadanDayTile(
                            info: info,
                            isToday: isToday,
                            timeFormat: timeFormat,
                            theme: theme,
                            colorScheme: colorScheme,
                          );
                        },
                      ),
                  },
                ),
              ],
            ),
    );
  }

  void _showAshraDuasSheet(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    HubBottomSheet.show<void>(
      context: context,
      title: 'Ramadan Ashra Duas',
      subtitle: 'Mercy, Forgiveness & Salvation',
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: kRamadanAshras
              .map(
                (item) => Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: HubCard(
                    padding: const EdgeInsets.all(14),
                    borderRadius: HubSpacing.radiusLg,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Text(
                                item.name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontFamily: 'Urbanist',
                                  fontSize: 15,
                                  fontWeight: FontWeight.w700,
                                  color: HubColors.textPrimary(isDark),
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            HubBadge(
                              label: 'Days ${item.days}',
                              type: HubBadgeType.success,
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        SizedBox(
                          width: double.infinity,
                          child: Text(
                            item.dua.arabic,
                            textAlign: TextAlign.right,
                            textDirection: TextDirection.rtl,
                            style: TextStyle(
                              fontFamily: arabicFontFamily,
                              fontSize: 24,
                              height: 1.75,
                              color: HubColors.textPrimary(isDark),
                            ),
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          item.dua.translation,
                          style: TextStyle(
                            fontFamily: 'Urbanist',
                            fontSize: 13.5,
                            color: HubColors.textSecondary(isDark),
                            height: 1.4,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              )
              .toList(growable: false),
        ),
      ),
    );
  }
}

class _RamadanSummaryBanner extends StatelessWidget {
  const _RamadanSummaryBanner({
    required this.ramadanDays,
    required this.today,
    required this.cityName,
    required this.isDark,
  });

  final List<RamadanDayInfo> ramadanDays;
  final DateTime today;
  final String? cityName;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    final language = Localizations.localeOf(context).languageCode;
    final isUrdu = language == 'ur';
    final first = ramadanDays.first;
    final hYear = first.hijriDate.hYear;
    final todayClean = DateTime(today.year, today.month, today.day);
    final firstClean = DateTime(
      first.date.year,
      first.date.month,
      first.date.day,
    );
    final daysUntilStart = firstClean.difference(todayClean).inDays;

    final title = isUrdu
        ? 'رمضان المبارک ${hYear.toLocalizedNumber(context)} ھ'
        : 'Ramadan $hYear AH';
    final span =
        '${DateFormat('d MMM', language).format(first.date)} · ${DateFormat('d MMM yyyy', language).format(ramadanDays.last.date)}';
    final subtitle = cityName != null && cityName!.trim().isNotEmpty
        ? '$span · $cityName'
        : span;
    final badgeLabel = daysUntilStart > 0
        ? context.loc.hijriInDays(daysUntilStart)
        : '${ramadanDays.length} ${isUrdu ? "دن" : "Days"}';

    return HubCard(
      key: const ValueKey('ramadan_summary_banner'),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      borderRadius: HubSpacing.radiusLg,
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: HubColors.goldAccent.withValues(
                alpha: isDark ? 0.16 : 0.12,
              ),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: HubColors.goldAccent.withValues(
                  alpha: isDark ? 0.30 : 0.24,
                ),
                width: 0.85,
              ),
            ),
            alignment: Alignment.center,
            child: Icon(
              FlutterIslamicIcons.ramadan,
              color: isDark ? HubColors.goldSoft : const Color(0xFF9A6B14),
              size: 21,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontFamily: 'Urbanist',
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    color: HubColors.textPrimary(isDark),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontFamily: 'Urbanist',
                    fontSize: 12,
                    color: HubColors.textSecondary(isDark),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          HubBadge(
            label: badgeLabel,
            type: daysUntilStart > 0
                ? HubBadgeType.warning
                : HubBadgeType.success,
          ),
        ],
      ),
    );
  }
}
