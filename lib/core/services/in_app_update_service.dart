import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:muslim_hub/core/typography/localized_font.dart';
import 'package:flutter/material.dart';
import 'package:in_app_update/in_app_update.dart';
import 'package:muslim_hub/core/theme/app_colors.dart';

/// Enterprise-grade Google Play In-App Update Coordinator (WhatsApp/Instagram-style)
/// Supports:
/// - Silent background flexible updates while user uses the app
/// - Non-blocking SnackBar with 'Restart to Update' when download completes
/// - High-priority immediate update fallback for urgent critical releases
class InAppUpdateService {
  InAppUpdateService._();
  static final InAppUpdateService instance = InAppUpdateService._();

  bool _isChecking = false;

  /// Checks and starts background update if running on Android in release mode
  Future<void> checkForUpdate(BuildContext context) async {
    // In-App Updates are strictly supported on Android devices via Google Play
    if (kIsWeb || !Platform.isAndroid || !context.mounted) return;
    if (_isChecking) return;

    _isChecking = true;
    try {
      final updateInfo = await InAppUpdate.checkForUpdate();

      if (updateInfo.updateAvailability == UpdateAvailability.updateAvailable) {
        // High priority / Critical update (Level 4 or 5 set in Google Play Console)
        if (updateInfo.updatePriority >= 4) {
          await InAppUpdate.performImmediateUpdate();
          return;
        }

        // Silent Flexible Background Download
        await InAppUpdate.startFlexibleUpdate();

        // Check if download completed while user was on this screen
        if (context.mounted) {
          showUpdateDownloadedSnackBar(context);
        }
      } else if (updateInfo.installStatus == InstallStatus.downloaded) {
        // A previously downloaded update is ready to be finalized
        if (context.mounted) {
          showUpdateDownloadedSnackBar(context);
        }
      }
    } catch (e) {
      // In-App Update failure (e.g., debug build, no Play Store installed, offline)
      // Must fail silently and never disrupt the user's spiritual experience.
      debugPrint('InAppUpdate check skipped or failed gracefully: $e');
    } finally {
      _isChecking = false;
    }
  }

  /// Displays quiet-luxury prompt to restart and apply new version
  void showUpdateDownloadedSnackBar(BuildContext context) {
    if (!context.mounted) return;

    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isUrdu = Localizations.localeOf(context).languageCode == 'ur';

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        duration: const Duration(days: 1), // Persistent until user acts
        backgroundColor: isDark ? const Color(0xFF1E2824) : Colors.white,
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(
            color: HubColors.sagePrimary.withValues(alpha: 0.4),
            width: 1,
          ),
        ),
        content: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: HubColors.sagePrimary.withValues(alpha: 0.15),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.system_update_rounded,
                color: HubColors.accentText(isDark),
                size: 20,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    isUrdu ? 'نئی اپ ڈیٹ تیار ہے' : 'Update Downloaded',
                    style: TextStyle(
                      fontFamily: isUrdu ? urduFontFamily : 'Urbanist',
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      height: isUrdu ? 1.55 : 1.25,
                      color: HubColors.textPrimary(isDark),
                    ),
                  ),
                  Text(
                    isUrdu
                        ? 'تازہ ترین ورژن لاگو کرنے کے لیے ری اسٹارٹ کریں'
                        : 'Restart now to apply the latest version.',
                    style: TextStyle(
                      fontFamily: isUrdu ? urduFontFamily : 'Urbanist',
                      fontSize: 12,
                      height: isUrdu ? 1.55 : 1.25,
                      color: HubColors.textSecondary(isDark),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        action: SnackBarAction(
          label: isUrdu ? 'ری اسٹارٹ' : 'Restart',
          textColor: HubColors.accentText(isDark),
          onPressed: () async {
            try {
              await InAppUpdate.completeFlexibleUpdate();
            } catch (e) {
              debugPrint('Error completing flexible update: $e');
            }
          },
        ),
      ),
    );
  }
}
