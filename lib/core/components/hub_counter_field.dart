import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:muslim_hub/core/theme/app_colors.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';

class HubCounterField extends StatelessWidget {
  const HubCounterField({
    super.key,
    required this.value,
    required this.onChanged,
    this.min = 0,
    this.max = 9999,
    this.unit = '',
  });

  final int value;
  final ValueChanged<int> onChanged;
  final int min;
  final int max;
  final String unit;

  void _decrement() {
    if (value > min) {
      HapticFeedback.lightImpact();
      onChanged(value - 1);
    }
  }

  void _increment() {
    if (value < max) {
      HapticFeedback.lightImpact();
      onChanged(value + 1);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 3),
      decoration: BoxDecoration(
        color: HubColors.surfaceElevated(isDark),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: HubColors.borderSubtle(isDark),
          width: 0.8,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _ActionButton(
            icon: PhosphorIcons.minus,
            isEnabled: value > min,
            isDark: isDark,
            onTap: _decrement,
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10),
            child: Text(
              unit.isEmpty ? '$value' : '$value $unit',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: HubColors.textPrimary(isDark),
              ),
            ),
          ),
          _ActionButton(
            icon: PhosphorIcons.plus,
            isEnabled: value < max,
            isDark: isDark,
            onTap: _increment,
          ),
        ],
      ),
    );
  }
}

class _ActionButton extends StatelessWidget {
  const _ActionButton({
    required this.icon,
    required this.isEnabled,
    required this.isDark,
    required this.onTap,
  });

  final PhosphorIconData icon;
  final bool isEnabled;
  final bool isDark;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: isEnabled ? onTap : null,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        width: 28,
        height: 28,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: isEnabled
              ? HubColors.surface(isDark)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
        ),
        child: PhosphorIcon(
          icon,
          size: 14,
          color: isEnabled
              ? HubColors.textPrimary(isDark)
              : HubColors.textMuted(isDark),
        ),
      ),
    );
  }
}

