import 'package:flutter/foundation.dart';
import 'package:in_app_review/in_app_review.dart';
import 'package:muslim_hub/features/settings/presentation/widgets/settings_sheets.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';

/// Intelligent Google Play In-App Review Coordinator
/// Ensures respectful, non-spammy review prompts at peak positive moments:
/// - Only triggers after user has performed meaningful spiritual actions
/// - Enforces a minimum 30-day cooldown between review requests
/// - Automatically handles quota limits and falls back cleanly
class InAppReviewService {
  InAppReviewService._();
  static final InAppReviewService instance = InAppReviewService._();

  static const _keyLastReviewTimestamp = 'in_app_review_last_requested_ms';
  static const _keyMilestoneCount = 'in_app_review_milestones_completed';

  // 30 days cooldown between review requests
  static const _cooldownDurationMs = 30 * 24 * 60 * 60 * 1000;

  /// Increments milestone (e.g. prayer set, surah listened, dua read)
  /// and requests review if cooldown and milestone thresholds are met
  Future<void> logMilestoneAndRequestReviewIfEligible({
    int targetMilestoneThreshold = 5,
  }) async {
    if (kIsWeb) return;

    try {
      final prefs = await SharedPreferences.getInstance();
      final currentMilestones = (prefs.getInt(_keyMilestoneCount) ?? 0) + 1;
      await prefs.setInt(_keyMilestoneCount, currentMilestones);

      final lastRequestedMs = prefs.getInt(_keyLastReviewTimestamp) ?? 0;
      final nowMs = DateTime.now().millisecondsSinceEpoch;

      final isCooldownElapsed = (nowMs - lastRequestedMs) > _cooldownDurationMs;
      final isThresholdReached = currentMilestones >= targetMilestoneThreshold;

      if (isCooldownElapsed && isThresholdReached) {
        final InAppReview inAppReview = InAppReview.instance;

        if (await inAppReview.isAvailable()) {
          await inAppReview.requestReview();
          await prefs.setInt(_keyLastReviewTimestamp, nowMs);
          await prefs.setInt(_keyMilestoneCount, 0); // reset milestone counter
        }
      }
    } catch (e) {
      debugPrint('InAppReview request skipped or failed gracefully: $e');
    }
  }

  /// Explicit direct review trigger (e.g. from Settings > "Rate This App").
  /// Opens the Google Play Store listing directly, falling back to the Play
  /// Store web URL if the native store sheet is unavailable.
  Future<bool> openStoreReview() async {
    try {
      final InAppReview inAppReview = InAppReview.instance;
      if (await inAppReview.isAvailable()) {
        await inAppReview.openStoreListing();
        return true;
      }
    } catch (e) {
      debugPrint('openStoreReview native listing failed: $e');
    }
    try {
      return await launchUrl(
        playStoreUri,
        mode: LaunchMode.externalApplication,
      );
    } catch (e) {
      debugPrint('openStoreReview web fallback failed: $e');
      return false;
    }
  }
}
