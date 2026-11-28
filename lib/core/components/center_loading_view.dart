import 'package:flutter/material.dart';
import 'package:muslim_hub/core/theme/app_colors.dart';

class CenterLoadingView extends StatelessWidget {
  const CenterLoadingView({
    super.key,
    this.color,
    this.size,
  });

  final Color? color;
  final double? size;

  @override
  Widget build(BuildContext context) {
    final spinner = CircularProgressIndicator(
      color: color ?? HubColors.sagePrimary,
      strokeWidth: 2.8,
    );
    return Center(
      child: size != null
          ? SizedBox(width: size, height: size, child: spinner)
          : spinner,
    );
  }
}
