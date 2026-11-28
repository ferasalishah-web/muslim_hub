import 'package:flutter/material.dart';
import 'package:muslim_hub/features/settings/presentation/widgets/settings_palette.dart';
import 'package:toastification/toastification.dart';

const hubToastKey = ValueKey('hub-toast');

enum HubToastType { success, info, warning, error }

void showHubToast(
  BuildContext context,
  String message, {
  HubToastType type = HubToastType.success,
}) {
  final palette = SettingsPalette.of(context);

  toastification.dismissAll(delayForAnimation: false);
  toastification.show(
    context: context,
    type: switch (type) {
      HubToastType.success => ToastificationType.success,
      HubToastType.info => ToastificationType.info,
      HubToastType.warning => ToastificationType.warning,
      HubToastType.error => ToastificationType.error,
    },
    style: ToastificationStyle.minimal,
    alignment: Alignment.topCenter,
    title: Text(message, key: hubToastKey),
    primaryColor: palette.accent,
    backgroundColor: palette.card,
    foregroundColor: palette.title,
    borderSide: BorderSide(color: palette.divider, width: 1.5),
    autoCloseDuration: const Duration(seconds: 2),
  );
}

