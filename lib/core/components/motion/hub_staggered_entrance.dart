import 'dart:async';

import 'package:flutter/material.dart';
import 'package:muslim_hub/core/components/hub_bottom_sheet.dart';
import 'package:muslim_hub/core/utils/test_environment.dart';

/// Context-aware motion wrapper for Muslim Hub.
///
/// Follows zero-fatigue motion discipline:
/// - **Main tabs & sub-pages (outside [HubBottomSheet]):** renders [child]
///   instantly at full opacity with zero card-jump flicker on tab switches
///   or Back navigation.
/// - **Summoned [HubBottomSheet] modals:** plays a crisp, one-shot spring
///   cascade (`+14px -> -2px -> 0px`, `300ms`, `28ms` stagger) as the sheet
///   rises, never replaying on back navigation.
class HubStaggeredEntrance extends StatelessWidget {
  const HubStaggeredEntrance({
    super.key,
    required this.child,
    required this.index,
    this.duration = const Duration(milliseconds: 300),
    this.staggerDelay = const Duration(milliseconds: 28),
    this.slideOffset = 14.0,
    this.curve = Curves.easeOutCubic,
  });

  final Widget child;
  final int index;
  final Duration duration;
  final Duration staggerDelay;
  final double slideOffset;
  final Curve curve;

  @override
  Widget build(BuildContext context) {
    if (isTestBinding ||
        MediaQuery.disableAnimationsOf(context) ||
        !HubSheetMotionScope.isInsideSheet(context)) {
      return child;
    }

    return _OneShotSheetCascade(
      index: index,
      duration: duration,
      staggerDelay: staggerDelay,
      slideOffset: slideOffset,
      child: child,
    );
  }
}

class _OneShotSheetCascade extends StatefulWidget {
  const _OneShotSheetCascade({
    required this.child,
    required this.index,
    required this.duration,
    required this.staggerDelay,
    required this.slideOffset,
  });

  final Widget child;
  final int index;
  final Duration duration;
  final Duration staggerDelay;
  final double slideOffset;

  @override
  State<_OneShotSheetCascade> createState() => _OneShotSheetCascadeState();
}

class _OneShotSheetCascadeState extends State<_OneShotSheetCascade>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _translateY;
  late final Animation<double> _scale;
  late final Animation<double> _opacity;
  Timer? _delayTimer;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: widget.duration,
    );

    final startY = widget.slideOffset < 1.0 ? 14.0 : widget.slideOffset;
    _translateY = TweenSequence<double>([
      TweenSequenceItem(
        tween: Tween<double>(
          begin: startY,
          end: -2.0,
        ).chain(CurveTween(curve: Curves.easeOutCubic)),
        weight: 66,
      ),
      TweenSequenceItem(
        tween: Tween<double>(
          begin: -2.0,
          end: 0.0,
        ).chain(CurveTween(curve: Curves.easeOutQuad)),
        weight: 34,
      ),
    ]).animate(_controller);

    _scale = Tween<double>(
      begin: 0.975,
      end: 1.0,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic));

    _opacity = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.0, 0.60, curve: Curves.easeOut),
      ),
    );

    final clampedIndex = widget.index.clamp(0, 6);
    final delayMs = clampedIndex * widget.staggerDelay.inMilliseconds;
    if (delayMs == 0) {
      _controller.forward();
    } else {
      _delayTimer = Timer(Duration(milliseconds: delayMs), () {
        if (mounted) _controller.forward();
      });
    }
  }

  @override
  void dispose() {
    _delayTimer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return Opacity(
          opacity: _opacity.value.clamp(0.0, 1.0),
          child: Transform.translate(
            offset: Offset(0, _translateY.value),
            child: Transform.scale(
              scale: _scale.value,
              alignment: Alignment.center,
              child: child,
            ),
          ),
        );
      },
      child: widget.child,
    );
  }
}
