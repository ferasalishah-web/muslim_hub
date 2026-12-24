import 'package:flutter/material.dart';
import 'package:hijri/hijri_calendar.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:muslim_hub/core/components/hub_bottom_sheet.dart';
import 'package:muslim_hub/core/di/di_container.dart';
import 'package:muslim_hub/core/extensions/hijri_date_formatter.dart';
import 'package:muslim_hub/core/providers/app_settings_notifier.dart';
import 'package:muslim_hub/core/theme/app_colors.dart';
import 'package:muslim_hub/core/theme/hub_spacing.dart';
import 'package:muslim_hub/core/typography/localized_font.dart';
import 'package:muslim_hub/data/models/hijri_correction.dart';
import 'package:muslim_hub/data/services/analytics_service.dart';
import 'package:muslim_hub/l10n/app_localization_ext.dart';

final playStoreUri = Uri.parse(
  'https://play.google.com/store/apps/details?id=com.smartailabs.muslim.hub',
);

final feedbackFormUri = Uri.parse('https://forms.gle/cDLne2RtGvfmqrJn9');

final repositoryUri = Uri.parse('https://github.com/smartailabs/muslim_hub');

final reportIssueUri = Uri.parse(
  'https://github.com/smartailabs/muslim_hub/issues/new',
);

void showHijriCorrectionModalSheet(BuildContext context) {
  final isUrdu = Localizations.localeOf(context).languageCode == 'ur';
  HubBottomSheet.show<void>(
    context: context,
    title: context.loc.hijriCorrection,
    subtitle: isUrdu
        ? 'چاند کی رویت کے مطابق ہجری تاریخ ایڈجسٹ کریں'
        : 'Adjust Hijri date based on local moon sighting',
    child: Padding(
      padding: const EdgeInsets.fromLTRB(
        HubSpacing.lg,
        HubSpacing.md,
        HubSpacing.lg,
        HubSpacing.xl,
      ),
      child: Consumer(
        builder: (context, ref, child) {
          final isDark = Theme.of(context).brightness == Brightness.dark;
          final hijriCorrection = ref.watch(
            appSettingsNotifierProvider.select((e) => e.hijriCorrection),
          );
          final analyticsService = ref.read(analyticsServiceProvider);
          final today = DateTime.now();
          final correctionLabels = {
            HijriCorrection.minus2Days: '-2',
            HijriCorrection.minus1Day: '-1',
            HijriCorrection.none: context.loc.auto,
            HijriCorrection.plus1Day: '+1',
            HijriCorrection.plus2Days: '+2',
          };

          return Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (var i = 0; i < HijriCorrection.values.length; i++) ...[
                if (i > 0) const SizedBox(height: 8),
                Builder(
                  builder: (context) {
                    final correction = HijriCorrection.values[i];
                    final selected = correction == hijriCorrection;
                    final adjustedDate = correction.getAdjustedDate(today);
                    final hijriDate = HijriCalendar.fromDate(adjustedDate);
                    final hijriDateString = HijriDateFormatter.formatShort(
                      context,
                      hijriDate,
                    );
                    final badgeText = correctionLabels[correction] ?? '';
                    final gold = isDark
                        ? const Color(0xFFE7CE8E)
                        : const Color(0xFF9A762A);

                    return HubSheetOptionTile(
                      title: hijriDateString,
                      subtitle: correction.getLabel(context),
                      selected: selected,
                      leading: Container(
                        width: 44,
                        height: 40,
                        decoration: BoxDecoration(
                          color: selected
                              ? gold.withValues(alpha: isDark ? 0.22 : 0.16)
                              : (isDark
                                    ? const Color(0xFF221F1A)
                                    : const Color(0xFFF3EDE2)),
                          borderRadius: BorderRadius.circular(11),
                          border: Border.all(
                            color: selected
                                ? gold.withValues(alpha: 0.42)
                                : HubColors.borderSubtle(isDark),
                            width: 0.85,
                          ),
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          badgeText,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontFamily: localizedFontFamily(context),
                            fontSize: badgeText.length > 2 ? 11.5 : 14,
                            fontWeight: FontWeight.w700,
                            color: selected
                                ? gold
                                : HubColors.textPrimary(isDark),
                          ),
                        ),
                      ),
                      onTap: () {
                        analyticsService.logSettingsHijriCorrectionChanged(
                          correction.name,
                        );
                        ref
                            .read(appSettingsNotifierProvider.notifier)
                            .setHijriCorrection(correction);
                        di.appRouter.maybePop();
                      },
                    );
                  },
                ),
              ],
            ],
          );
        },
      ),
    ),
  );
}
