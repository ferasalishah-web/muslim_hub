import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:muslim_hub/core/design_system/hub_design_system.dart';
import 'package:muslim_hub/core/typography/localized_font.dart';
import 'package:muslim_hub/core/utils/test_environment.dart';
import 'package:muslim_hub/features/settings/presentation/widgets/settings_palette.dart';

class OnboardingBottomBar extends StatelessWidget {
  const OnboardingBottomBar({
    super.key,
    required this.palette,
    required this.isUrdu,
    required this.isLast,
    required this.isLoading,
    required this.onContinue,
    required this.onSkip,
  });

  final SettingsPalette palette;
  final bool isUrdu;
  final bool isLast;
  final bool isLoading;
  final VoidCallback onContinue;
  final VoidCallback onSkip;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bg = HubDesignTokens.primaryButtonBg(isDark);
    final fg = HubDesignTokens.primaryButtonFg(isDark);
    final label = isLast
        ? (isUrdu ? 'اذان فعال کریں اور شروع کریں' : 'Enable Adhan & Begin')
        : (isUrdu ? 'آگے بڑھیں' : 'Continue');

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: double.infinity,
            height: 52,
            child: HubTouchFeedback(
              key: const ValueKey('onboarding_continue_btn'),
              onTap: isLoading
                  ? null
                  : () {
                      if (!isTestBinding) HapticFeedback.lightImpact();
                      onContinue();
                    },
              borderRadius: BorderRadius.circular(16),
              scaleFactor: 0.985,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                decoration: BoxDecoration(
                  color: bg,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(
                        alpha: isDark ? 0.30 : 0.12,
                      ),
                      blurRadius: 14,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Center(
                  child: isLoading
                      ? SizedBox(
                          width: 22,
                          height: 22,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.2,
                            color: fg,
                          ),
                        )
                      : Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Flexible(
                              child: Text(
                                label,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontFamily: localizedFontFamily(context),
                                  fontSize: 15.5,
                                  fontWeight: FontWeight.w700,
                                  color: fg,
                                  letterSpacing: isUrdu ? 0 : 0.1,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Icon(
                              isUrdu
                                  ? Icons.arrow_back_rounded
                                  : Icons.arrow_forward_rounded,
                              size: 18.5,
                              color: fg,
                            ),
                          ],
                        ),
                ),
              ),
            ),
          ),
          if (isLast) ...[
            const SizedBox(height: 6),
            TextButton(
              key: const ValueKey('onboarding_skip_btn'),
              onPressed: isLoading ? null : onSkip,
              child: Text(
                isUrdu ? 'بعد میں یاد دہانی سیٹ کریں' : 'Skip for now',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontFamily: localizedFontFamily(context),
                  color: HubColors.textSecondary(isDark),
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
