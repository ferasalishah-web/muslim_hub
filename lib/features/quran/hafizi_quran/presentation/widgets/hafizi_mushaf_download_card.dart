import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:muslim_hub/core/components/hub_touch_feedback.dart';
import 'package:muslim_hub/core/extensions/number_localization.dart';
import 'package:muslim_hub/core/theme/app_colors.dart';
import 'package:muslim_hub/features/quran/hafizi_quran/application/hafizi_mushaf_download_controller.dart';

/// World-class, reusable 16-Line Mushaf offline download card with exact MB
/// telemetry, animated gradient progress bar, Pause/Resume controls, and
/// WorkManager background continuation for lifetime offline reading.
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
    final fontFamily = isUrdu ? 'Noto Nastaliq Urdu' : 'Urbanist';

    final status = state.status;
    final progress = status.progress.clamp(0.0, 1.0);
    final percent = (progress * 100).round();
    final dlMb = state.exactDownloadedMb.toStringAsFixed(1);
    final totalMb = state.estimatedTotalMb.toStringAsFixed(1);
    final downloadedPagesStr = status.downloadedPages.toLocalizedNumber(context);
    final totalPagesStr = status.totalPages.toLocalizedNumber(context);

    final title = state.isComplete
        ? (isUrdu ? 'مکمل مصحف آف لائن محفوظ ہے' : '16-Line Mushaf · Offline Ready')
        : state.isDownloading
            ? (isUrdu ? 'آف لائن مصحف ڈاؤن لوڈ ہو رہا ہے...' : 'Downloading 16-Line Mushaf')
            : state.isPaused
                ? (isUrdu ? 'ڈاؤن لوڈ روکا گیا' : 'Download Paused')
                : (isUrdu ? 'آف لائن مصحف ڈاؤن لوڈ' : 'Offline Mushaf Download');

    final subtitle = state.isComplete
        ? (isUrdu
            ? 'آف لائن مطالعہ کے لیے محفوظ · $dlMb MB ($downloadedPagesStr / $totalPagesStr صفحات)'
            : 'Saved on device · $dlMb MB ($downloadedPagesStr / $totalPagesStr pages)')
        : state.isDownloading
            ? (isUrdu
                ? '$dlMb MB / ~$totalMb MB · بیک گراؤنڈ میں جاری'
                : '$dlMb MB / ~$totalMb MB · Continues in background')
            : state.isPaused
                ? (isUrdu
                    ? '$dlMb MB / ~$totalMb MB محفوظ · $downloadedPagesStr / $totalPagesStr صفحات'
                    : '$dlMb MB / ~$totalMb MB saved · $downloadedPagesStr / $totalPagesStr pages')
                : (isUrdu
                    ? 'بغیر انٹرنیٹ پڑھنے کے لیے $totalPagesStr صفحات (~$totalMb MB) ڈاؤن لوڈ کریں'
                    : 'Download $totalPagesStr pages (~$totalMb MB) to read offline');

    final showProgressBar =
        state.isDownloading || state.isPaused || (status.downloadedPages > 0 && !state.isComplete);

    final accent = HubColors.accentText(isDark);

    return Container(
      key: const ValueKey('mushaf-offline-download-card'),
      decoration: BoxDecoration(
        color: HubColors.surface(isDark),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: HubColors.borderSubtle(isDark),
          width: 0.9,
        ),
        boxShadow: isDark
            ? null
            : [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.03),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
      ),
      padding: EdgeInsets.symmetric(
        horizontal: 15,
        vertical: compact ? 12 : 14,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Container(
                width: compact ? 38 : 42,
                height: compact ? 38 : 42,
                decoration: BoxDecoration(
                  color: accent.withValues(alpha: isDark ? 0.14 : 0.09),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: accent.withValues(alpha: isDark ? 0.28 : 0.18),
                    width: 0.8,
                  ),
                ),
                child: Icon(
                  state.isComplete
                      ? Icons.offline_pin_rounded
                      : state.isDownloading
                          ? Icons.downloading_rounded
                          : Icons.cloud_download_outlined,
                  color: accent,
                  size: compact ? 20 : 22,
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
                              fontFamily: fontFamily,
                              fontSize: compact ? 14 : 15,
                              fontWeight: FontWeight.w700,
                              color: HubColors.textPrimary(isDark),
                              height: isUrdu ? 1.55 : 1.25,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            subtitle,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontFamily: fontFamily,
                              fontSize: compact ? 11.5 : 12,
                              color: HubColors.textSecondary(isDark),
                              height: isUrdu ? 1.6 : 1.35,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    if (!state.isComplete)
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
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(6),
                          child: TweenAnimationBuilder<double>(
                            tween: Tween<double>(begin: 0, end: progress),
                            duration: const Duration(milliseconds: 280),
                            curve: Curves.easeOutCubic,
                            builder: (context, animVal, _) {
                              return Stack(
                                children: [
                                  Container(
                                    height: 7,
                                    color: HubColors.sagePrimary.withValues(
                                      alpha: isDark ? 0.18 : 0.12,
                                    ),
                                  ),
                                  FractionallySizedBox(
                                    widthFactor: animVal.clamp(0.02, 1.0),
                                    child: Container(
                                      height: 7,
                                      decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(6),
                                        gradient: const LinearGradient(
                                          colors: [
                                            HubColors.sagePrimary,
                                            HubColors.goldAccent,
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              );
                            },
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Text(
                        '${percent.toLocalizedNumber(context)}%',
                        style: TextStyle(
                          fontFamily: 'Urbanist',
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                          color: HubColors.sagePrimary,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        '$downloadedPagesStr / $totalPagesStr ${isUrdu ? 'صفحات' : 'pages'}',
                        style: TextStyle(
                          fontFamily: fontFamily,
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: HubColors.textMuted(isDark),
                        ),
                      ),
                      Text(
                        '$dlMb MB / ~$totalMb MB',
                        style: TextStyle(
                          fontFamily: 'Urbanist',
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: HubColors.textSecondary(isDark),
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                    ],
                  ),
                ],

                if (state.errorMessage != null && !state.isDownloading) ...[
                  const SizedBox(height: 6),
                  Text(
                    state.errorMessage!,
                    style: const TextStyle(
                      fontFamily: 'Urbanist',
                      fontSize: 11.5,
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

    return HubTouchFeedback(
      onTap: onPressed,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: isDownloading
              ? HubColors.sagePrimary.withValues(alpha: 0.14)
              : HubColors.sagePrimary,
          borderRadius: BorderRadius.circular(12),
          border: isDownloading
              ? Border.all(
                  color: HubColors.sagePrimary.withValues(alpha: 0.35),
                  width: 0.9,
                )
              : null,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 16,
              color: isDownloading ? HubColors.sagePrimary : Colors.white,
            ),
            const SizedBox(width: 4),
            Text(
              label,
              style: TextStyle(
                fontFamily: isUrdu ? 'Noto Nastaliq Urdu' : 'Urbanist',
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: isDownloading ? HubColors.sagePrimary : Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
