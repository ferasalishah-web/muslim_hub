import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Tactile interactive wrapper providing subtle spring scale-down on tap
/// and optional light haptic feedback. Gives the app an alive, responsive feel.
class HubTouchFeedback extends StatefulWidget {
  const HubTouchFeedback({
    super.key,
    required this.child,
    required this.onTap,
    this.onLongPress,
    this.borderRadius,
    this.enableHaptics = true,
    this.scaleFactor = 0.965,
    this.behavior = HitTestBehavior.opaque,
    this.clipContent = false,
  });

  final Widget child;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final BorderRadius? borderRadius;
  final bool enableHaptics;
  final double scaleFactor;
  final HitTestBehavior behavior;
  final bool clipContent;

  @override
  State<HubTouchFeedback> createState() => _HubTouchFeedbackState();
}

class _HubTouchFeedbackState extends State<HubTouchFeedback>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _scaleAnimation;
  late final Animation<double> _opacityAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 95),
      reverseDuration: const Duration(milliseconds: 200),
    );
    _scaleAnimation = Tween<double>(
      begin: 1.0,
      end: widget.scaleFactor,
    ).animate(
      CurvedAnimation(
        parent: _controller,
        curve: Curves.easeOutCubic,
        reverseCurve: Curves.easeOutBack,
      ),
    );
    _opacityAnimation = Tween<double>(
      begin: 1.0,
      end: 0.90,
    ).animate(
      CurvedAnimation(
        parent: _controller,
        curve: Curves.easeOut,
      ),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _onTapDown(TapDownDetails _) {
    if (widget.onTap != null || widget.onLongPress != null) {
      if (!MediaQuery.disableAnimationsOf(context)) {
        _controller.forward();
      }
      if (widget.enableHaptics) {
        HapticFeedback.selectionClick();
      }
    }
  }

  void _onTapUp(TapUpDetails _) {
    _controller.reverse();
  }

  void _onTapCancel() {
    _controller.reverse();
  }

  @override
  Widget build(BuildContext context) {
    final clipBorderRadius = widget.borderRadius ?? BorderRadius.circular(16);

    return MouseRegion(
      cursor: (widget.onTap != null || widget.onLongPress != null)
          ? SystemMouseCursors.click
          : SystemMouseCursors.basic,
      child: GestureDetector(
        behavior: widget.behavior,
        onTapDown: _onTapDown,
        onTapUp: _onTapUp,
        onTapCancel: _onTapCancel,
        onTap: widget.onTap,
        onLongPress: () {
          _controller.reverse();
          if (widget.enableHaptics) {
            HapticFeedback.mediumImpact();
          }
          widget.onLongPress?.call();
        },
        child: AnimatedBuilder(
          animation: _controller,
          builder: (context, child) => Opacity(
            opacity: _opacityAnimation.value,
            child: Transform.scale(
              scale: _scaleAnimation.value,
              child: child,
            ),
          ),
          child: widget.clipContent
              ? ClipRRect(
                  borderRadius: clipBorderRadius,
                  child: widget.child,
                )
              : widget.child,
        ),
      ),
    );
  }
}

