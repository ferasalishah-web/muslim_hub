import 'package:flutter/material.dart';

/// A performance-optimized [IndexedStack] wrapper that lazily constructs child
/// tabs only upon their first visit while keeping tab switches instantaneous
/// with zero opacity drop or blanking flash.
class FadeIndexedStack extends StatefulWidget {
  const FadeIndexedStack({
    super.key,
    required this.index,
    required this.children,
    this.duration = const Duration(milliseconds: 200),
    this.curve = Curves.easeOutCubic,
  });

  final int index;
  final List<Widget> children;
  final Duration duration;
  final Curve curve;

  @override
  State<FadeIndexedStack> createState() => _FadeIndexedStackState();
}

class _FadeIndexedStackState extends State<FadeIndexedStack> {
  final Set<int> _activatedIndices = <int>{};

  @override
  void initState() {
    super.initState();
    _activatedIndices.add(widget.index);
  }

  @override
  void didUpdateWidget(FadeIndexedStack oldWidget) {
    super.didUpdateWidget(oldWidget);
    _activatedIndices.add(widget.index);
  }

  @override
  Widget build(BuildContext context) {
    _activatedIndices.add(widget.index);

    final children = List<Widget>.generate(
      widget.children.length,
      (i) {
        if (_activatedIndices.contains(i)) {
          return TickerMode(
            enabled: i == widget.index,
            child: RepaintBoundary(child: widget.children[i]),
          );
        }
        return const SizedBox.shrink();
      },
    );

    return IndexedStack(
      index: widget.index,
      children: children,
    );
  }
}
