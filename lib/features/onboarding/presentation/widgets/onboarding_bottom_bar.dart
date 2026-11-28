import 'package:flutter/material.dart';
import 'package:muslim_hub/core/components/hub_touch_feedback.dart';
import 'package:muslim_hub/core/typography/localized_font.dart';
import 'package:muslim_hub/features/settings/presentation/widgets/settings_palette.dart';

class OnboardingBottomBar extends StatelessWidget {
  final SettingsPalette palette;
  final bool isUrdu;
  final bool isLast;
  final bool isLoading;
  final VoidCallback onContinue;
  final VoidCallback onSkip;

  const OnboardingBottomBar({
    super.key,
    required this.palette,
    required this.isUrdu,
    required this.isLast,
    required this.isLoading,
    required this.onContinue,
    required this.onSkip,
  });

  @override
  Widget build(BuildContext context) {
    final label = isLast
        ? (isUrdu ? 'شروع کریں' : 'Get Started')
        : (isUrdu ? 'آگے بڑھیں' : 'Continue');

    return Container(
      padding: const EdgeInsets.fromLTRB(20, 10, 20, 18),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: double.infinity,
            height: 52,
            child: HubTouchFeedback(
              onTap: isLoading ? null : onContinue,
              borderRadius: BorderRadius.circular(16),
              scaleFactor: 0.985,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                decoration: BoxDecoration(
                  color: const Color(0xFF047857),
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF047857).withValues(alpha: 0.28),
                      blurRadius: 14,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Center(
                  child: isLoading
                      ? const SizedBox(
                          width: 22,
                          height: 22,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.2,
                            color: Colors.white,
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
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                  color: Colors.white,
                                  letterSpacing: 0.3,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Icon(
                              isUrdu
                                  ? Icons.arrow_back_rounded
                                  : Icons.arrow_forward_rounded,
                              size: 19,
                              color: Colors.white,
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
              onPressed: isLoading ? null : onSkip,
              child: Text(
                isUrdu ? 'بعد میں یاد دہانی سیٹ کریں' : 'Skip for now',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontFamily: localizedFontFamily(context),
                  color: palette.subtitle,
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

