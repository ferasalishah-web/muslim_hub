import 'package:flutter/material.dart';

/// A quiet-luxury badge displaying a country flag and/or language code
/// for Qur'an translation editions and language selectors.
class LanguageFlagBadge extends StatelessWidget {
  const LanguageFlagBadge({
    super.key,
    required this.flag,
    this.languageCode,
    this.size = 44.0,
    this.borderRadius = 12.0,
    this.isSelected = false,
  });

  final String flag;
  final String? languageCode;
  final double size;
  final double borderRadius;
  final bool isSelected;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final bgColor = isSelected
        ? const Color(0xFF047857).withValues(alpha: isDark ? 0.25 : 0.12)
        : (isDark ? const Color(0xFF1E2824) : const Color(0xFFF1F5F3));

    final borderColor = isSelected
        ? const Color(0xFF047857)
        : (isDark ? Colors.white12 : const Color(0xFFE2E8F0));

    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      curve: Curves.easeOutCubic,
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(borderRadius),
        border: Border.all(
          color: borderColor,
          width: isSelected ? 1.4 : 0.8,
        ),
      ),
      child: Center(
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Padding(
            padding: const EdgeInsets.all(3.0),
            child: languageCode != null && languageCode!.isNotEmpty
                ? Column(
                    mainAxisSize: MainAxisSize.min,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        flag,
                        style: TextStyle(
                          fontSize: size * 0.38,
                          height: 1.1,
                        ),
                      ),
                      const SizedBox(height: 1),
                      Text(
                        languageCode!.toUpperCase(),
                        style: TextStyle(
                          fontFamily: 'Urbanist',
                          fontSize: size * 0.22,
                          fontWeight: FontWeight.w800,
                          color: isSelected
                              ? (isDark
                                  ? const Color(0xFF6EE7B7)
                                  : const Color(0xFF047857))
                              : (isDark
                                  ? Colors.white70
                                  : const Color(0xFF475569)),
                          letterSpacing: 0.5,
                          height: 1.0,
                        ),
                      ),
                    ],
                  )
                : Text(
                    flag,
                    style: TextStyle(
                      fontSize: size * 0.52,
                      height: 1.0,
                    ),
                  ),
          ),
        ),
      ),
    );
  }
}

