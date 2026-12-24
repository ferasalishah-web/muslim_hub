import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:muslim_hub/core/design_system/hub_design_system.dart';
import 'package:muslim_hub/core/typography/localized_font.dart';
import 'package:muslim_hub/core/typography/runtime_clock_font_loader.dart';
import 'package:muslim_hub/features/quran/listen/application/listen_quran_controller.dart';
import 'package:muslim_hub/features/quran/listen/data/listen_reciters_catalog.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';

/// Persistent Warm Obsidian & Illuminated Antique Gold audio player dock for
/// Listen Quran with scrubbable timeline, speed, repeat, and Prev/Play/Next.
class ListenPlayerDock extends StatelessWidget {
  const ListenPlayerDock({
    super.key,
    required this.state,
    required this.reciter,
    required this.trackTitle,
    required this.isDark,
    required this.isUrdu,
    required this.onTogglePlay,
    required this.onSeek,
    required this.onNext,
    required this.onPrevious,
    required this.onCycleSpeed,
    required this.onCycleRepeat,
  });

  final ListenQuranState state;
  final ListenReciter reciter;
  final String trackTitle;
  final bool isDark;
  final bool isUrdu;
  final VoidCallback onTogglePlay;
  final ValueChanged<Duration> onSeek;
  final VoidCallback onNext;
  final VoidCallback onPrevious;
  final VoidCallback onCycleSpeed;
  final VoidCallback onCycleRepeat;

  @override
  Widget build(BuildContext context) {
    final gold = HubColors.goldIcon(isDark);
    final buttonBg = HubDesignTokens.primaryButtonBg(isDark);
    final buttonFg = HubDesignTokens.primaryButtonFg(isDark);
    final totalMs = state.duration.inMilliseconds.clamp(0, 1 << 30);
    final posMs = state.position.inMilliseconds.clamp(
      0,
      totalMs > 0 ? totalMs : 1,
    );
    final sliderValue = totalMs > 0 ? posMs / totalMs : 0.0;

    return Container(
      decoration: BoxDecoration(
        color: HubColors.surface(isDark),
        border: Border(
          top: BorderSide(color: HubColors.borderSubtle(isDark), width: 1),
        ),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Track title + Reciter + Error indicator
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          trackTitle,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontFamily: isUrdu ? urduFontFamily : 'Urbanist',
                            fontSize: 14,
                            fontWeight: FontWeight.w800,
                            color: HubColors.textPrimary(isDark),
                          ),
                        ),
                        Text(
                          state.errorMessage ?? reciter.nameEn,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontFamily: 'Urbanist',
                            fontSize: 11.5,
                            fontWeight: FontWeight.w500,
                            color: state.errorMessage != null
                                ? HubColors.error
                                : HubColors.textMuted(isDark),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Text(
                    '${_fmt(state.position)} / ${_fmt(state.duration)}',
                    style: TextStyle(
                      fontFamily: RuntimeClockFontLoader.family,
                      fontFamilyFallback: const ['Urbanist'],
                      fontSize: 11.5,
                      fontWeight: FontWeight.w700,
                      color: HubColors.textSecondary(isDark),
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ],
              ),

              // Scrubbable Antique Gold timeline
              SliderTheme(
                data: SliderTheme.of(context).copyWith(
                  trackHeight: 3,
                  thumbShape: const RoundSliderThumbShape(
                    enabledThumbRadius: 5.5,
                  ),
                  overlayShape: const RoundSliderOverlayShape(
                    overlayRadius: 12,
                  ),
                ),
                child: Slider(
                  value: sliderValue.clamp(0.0, 1.0),
                  activeColor: gold,
                  inactiveColor: HubColors.borderSubtle(isDark),
                  onChanged: totalMs > 0
                      ? (v) => onSeek(Duration(milliseconds: (v * totalMs).round()))
                      : null,
                ),
              ),

              // Controls row: Speed | Prev | Play/Pause | Next | Repeat
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _MiniControlPill(
                    label: '${state.speed}x',
                    isActive: state.speed != 1.0,
                    gold: gold,
                    isDark: isDark,
                    onTap: () {
                      HapticFeedback.selectionClick();
                      onCycleSpeed();
                    },
                  ),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        tooltip: isUrdu ? 'پچھلی سورت' : 'Previous',
                        onPressed: onPrevious,
                        icon: Icon(
                          PhosphorIcons.skipBackFill,
                          size: 20,
                          color: HubColors.textPrimary(isDark),
                        ),
                      ),
                      const SizedBox(width: 8),
                      HubTouchFeedback(
                        onTap: () {
                          HapticFeedback.lightImpact();
                          onTogglePlay();
                        },
                        borderRadius: BorderRadius.circular(999),
                        child: Container(
                          width: 48,
                          height: 48,
                          decoration: BoxDecoration(
                            color: buttonBg,
                            shape: BoxShape.circle,
                          ),
                          alignment: Alignment.center,
                          child: state.isBuffering
                              ? SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2.2,
                                    color: buttonFg,
                                  ),
                                )
                              : Icon(
                                  state.isPlaying
                                      ? Icons.pause_rounded
                                      : Icons.play_arrow_rounded,
                                  size: 26,
                                  color: buttonFg,
                                ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      IconButton(
                        tooltip: isUrdu ? 'اگلی سورت' : 'Next',
                        onPressed: onNext,
                        icon: Icon(
                          PhosphorIcons.skipForwardFill,
                          size: 20,
                          color: HubColors.textPrimary(isDark),
                        ),
                      ),
                    ],
                  ),
                  _MiniControlPill(
                    icon: switch (state.repeatMode) {
                      ListenRepeatMode.repeatOne => PhosphorIcons.repeatOnceBold,
                      ListenRepeatMode.autoNext => PhosphorIcons.repeatBold,
                      ListenRepeatMode.off => PhosphorIcons.repeat,
                    },
                    isActive: state.repeatMode != ListenRepeatMode.off,
                    gold: gold,
                    isDark: isDark,
                    onTap: () {
                      HapticFeedback.selectionClick();
                      onCycleRepeat();
                    },
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  static String _fmt(Duration d) {
    final totalSecs = d.inSeconds;
    final mins = (totalSecs ~/ 60).toString().padLeft(2, '0');
    final secs = (totalSecs % 60).toString().padLeft(2, '0');
    return '$mins:$secs';
  }
}

class _MiniControlPill extends StatelessWidget {
  const _MiniControlPill({
    this.label,
    this.icon,
    required this.isActive,
    required this.gold,
    required this.isDark,
    required this.onTap,
  });

  final String? label;
  final IconData? icon;
  final bool isActive;
  final Color gold;
  final bool isDark;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return HubTouchFeedback(
      onTap: onTap,
      borderRadius: BorderRadius.circular(999),
      child: Container(
        height: 32,
        padding: const EdgeInsets.symmetric(horizontal: 11),
        decoration: BoxDecoration(
          color: isActive
              ? HubColors.goldSurface(isDark)
              : HubDesignTokens.parchmentSurface(isDark),
          borderRadius: BorderRadius.circular(999),
          border: Border.all(
            color: isActive
                ? HubColors.goldBorder(isDark)
                : HubDesignTokens.parchmentBorder(isDark),
            width: 0.9,
          ),
        ),
        alignment: Alignment.center,
        child: icon != null
            ? Icon(
                icon,
                size: 16,
                color: isActive ? gold : HubColors.textSecondary(isDark),
              )
            : Text(
                label ?? '',
                style: TextStyle(
                  fontFamily: RuntimeClockFontLoader.family,
                  fontFamilyFallback: const ['Urbanist'],
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                  color: isActive ? gold : HubColors.textSecondary(isDark),
                ),
              ),
      ),
    );
  }
}

