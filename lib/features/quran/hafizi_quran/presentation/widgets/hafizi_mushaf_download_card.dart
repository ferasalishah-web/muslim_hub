import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:muslim_hub/core/components/hub_icon_badge.dart';
import 'package:muslim_hub/core/components/hub_touch_feedback.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';
import 'package:muslim_hub/core/extensions/number_localization.dart';
import 'package:muslim_hub/core/design_system/hub_design_tokens.dart';
import 'package:muslim_hub/core/theme/app_colors.dart';
import 'package:muslim_hub/core/typography/localized_font.dart';
import 'package:muslim_hub/features/quran/hafizi_quran/application/hafizi_mushaf_download_controller.dart';

/// Slim, single-row 16-Line Mushaf offline download strip with exact MB
/// telemetry, Pause/Resume controls, and auto-hide once 100% downloaded.
class HafiziMushafDownloadCard extends ConsumerWidget {
  const HafiziMushafDownloadCard({
    super.key,
    this.compact = false,
  });

  final bool compact;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(hafiziMushafDownloadProvider);
    if (!state.isInitialized || state.isComplete) {
      return const SizedBox.shrink();
    }
    final controller = ref.read(hafiziMushafDownloadProvider.notifier);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isUrdu = Localizations.localeOf(context).languageCode == 'ur';
    final fontFamily = isUrdu ? urduFontFamily : 'Urbanist';

    final status = state.status;
    final progress = status.progress.clamp(0.0, 1.0);
    final percent = (progress * 100).round();
    final percentStr = percent.toLocalizedNumber(context);
    final dlMb = state.exactDownloadedMb.toStringAsFixed(1);
    final totalMb = state.estimatedTotalMb.toStringAsFixed(1);
    final downloadedPagesStr = status.downloadedPages.toLocalizedNumber(context);
    final totalPagesStr = status.totalPages.toLocalizedNumber(context);

    final showProgressBar =
        state.isDownloading ||
        state.isPaused ||
        (status.downloadedPages > 0 && !state.isComplete);

    final title = state.isDownloading
        ? (isUrdu ? 'آف لائن مصحف · $percentStr%' : 'Offline Mushaf · $percentStr%')
        : state.isPaused
            ? (isUrdu
                ? 'ڈاؤن لوڈ رکا ہوا · $percentStr%'
                : 'Offline Mushaf · $percentStr%')
            : (isUrdu ? 'آف لائن مصحف' : 'Offline Mushaf');

    final subtitle = showProgressBar
        ? (isUrdu
            ? '$downloadedPagesStr/$totalPagesStr صفحات · $dlMb MB'
            : '$downloadedPagesStr/$totalPagesStr pages · $dlMb MB')
        : (isUrdu
            ? '$totalPagesStr صفحات (~$totalMb MB) محفوظ کریں'
            : 'Save $totalPagesStr pages (~$totalMb MB)');

    return Container(
      key: const ValueKey('mushaf-offline-download-card'),
      decoration: BoxDecoration(
        color: HubColors.surface(isDark),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: HubColors.borderSubtle(isDark),
          width: 0.85,
        ),
        boxShadow: isDark
            ? null
            : [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.025),
                  blurRadius: 10,
                  offset: const Offset(0, 3),
                ),
              ],
      ),
      padding: const EdgeInsets.fromLTRB(14, 12, 12, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              HubIconBadge(
                icon: state.isDownloading
                    ? PhosphorIcons.arrowCircleDown
                    : PhosphorIcons.cloudArrowDown,
                size: 38,
                iconSize: 20,
              ),
              const SizedBox(width: 11),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontFamily: fontFamily,
                        fontSize: 13.5,
                        fontWeight: FontWeight.w700,
                        color: HubColors.textPrimary(isDark),
                        height: isUrdu ? 1.45 : 1.2,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontFamily: fontFamily,
                        fontSize: 11.5,
                        color: HubColors.textSecondary(isDark),
                        height: isUrdu ? 1.45 : 1.2,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              _ActionButton(
                isDownloading: state.isDownloading,
                isPaused: state.isPaused || status.downloadedPages > 0,
                isUrdu: isUrdu,
                onPressed: () {
                  HapticFeedback.lightImpact();
                  if (state.isDownloading) {
                    controller.pauseDownload();
                  } else {
                    controller.startDownload();
                  }
                },
              ),
            ],
          ),
          if (showProgressBar) ...[
            const SizedBox(height: 10),
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: TweenAnimationBuilder<double>(
                tween: Tween<double>(begin: 0, end: progress),
                duration: const Duration(milliseconds: 280),
                curve: Curves.easeOutCubic,
                builder: (context, animVal, _) {
                  return Stack(
                    children: [
                      Container(
                        height: 4,
                        color: HubColors.goldIcon(isDark).withValues(
                          alpha: isDark ? 0.18 : 0.14,
                        ),
                      ),
                      FractionallySizedBox(
                        widthFactor: animVal.clamp(0.02, 1.0),
                        child: Container(
                          height: 4,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(4),
                            color: HubColors.goldIcon(isDark),
                          ),
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
          ],
          if (state.errorMessage != null && !state.isDownloading) ...[
            const SizedBox(height: 6),
            Text(
              state.errorMessage!,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontFamily: 'Urbanist',
                fontSize: 11,
                color: Color(0xFFD97706),
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _ActionButton extends StatelessWidget {
  const _ActionButton({
    required this.isDownloading,
    required this.isPaused,
    required this.isUrdu,
    required this.onPressed,
  });

  final bool isDownloading;
  final bool isPaused;
  final bool isUrdu;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final label = isDownloading
        ? (isUrdu ? 'روکیں' : 'Pause')
        : isPaused
            ? (isUrdu ? 'جاری رکھیں' : 'Resume')
            : (isUrdu ? 'ڈاؤن لوڈ' : 'Download');

    final icon = isDownloading
        ? Icons.pause_rounded
        : isPaused
            ? Icons.play_arrow_rounded
            : Icons.download_rounded;

    final isDark = Theme.of(context).brightness == Brightness.dark;
    final gold = HubColors.goldIcon(isDark);
    final btnBg = HubDesignTokens.primaryButtonBg(isDark);
    final btnFg = HubDesignTokens.primaryButtonFg(isDark);

    return HubTouchFeedback(
      onTap: onPressed,
      borderRadius: BorderRadius.circular(999),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6.5),
        decoration: BoxDecoration(
          color: isDownloading ? HubColors.goldSurface(isDark) : btnBg,
          borderRadius: BorderRadius.circular(999),
          border: isDownloading
              ? Border.all(
                  color: HubColors.goldBorder(isDark),
                  width: 0.9,
                )
              : null,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 14,
              color: isDownloading ? gold : btnFg,
            ),
            const SizedBox(width: 4),
            Text(
              label,
              style: TextStyle(
                fontFamily: isUrdu ? urduFontFamily : 'Urbanist',
                fontSize: 11.5,
                fontWeight: FontWeight.w700,
                color: isDownloading ? gold : btnFg,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
