import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:in_app_update/in_app_update.dart';
import 'package:muslim_hub/core/theme/app_colors.dart';
import 'package:muslim_hub/core/typography/localized_font.dart';

/// Enterprise-grade Google Play In-App Update Coordinator (WhatsApp/Instagram-style)
/// Supports:
/// - Silent background flexible updates while user uses the app
/// - Non-blocking Warm Obsidian & Antique Gold prompt with 'Restart' when downloaded
/// - High-priority immediate update fallback for urgent critical releases
class InAppUpdateService {
  InAppUpdateService._();
  static final InAppUpdateService instance = InAppUpdateService._();

  bool _isChecking = false;

  /// Checks and starts background update if running on Android in release mode.
  Future<void> checkForUpdate(BuildContext context) async {
    // In-App Updates are strictly supported on Play Store Android release builds.
    if (kIsWeb || !Platform.isAndroid || !kReleaseMode || !context.mounted) {
      return;
    }
    if (_isChecking) return;

    _isChecking = true;
    try {
      final updateInfo = await InAppUpdate.checkForUpdate();

      if (updateInfo.updateAvailability == UpdateAvailability.updateAvailable) {
        // High priority / Critical update (Level 4 or 5 set in Google Play Console)
        if (updateInfo.updatePriority >= 4 &&
            updateInfo.immediateUpdateAllowed) {
          await InAppUpdate.performImmediateUpdate();
          return;
        }

        // Silent Flexible Background Download
        if (updateInfo.flexibleUpdateAllowed) {
          final result = await InAppUpdate.startFlexibleUpdate();
          if (result == AppUpdateResult.success && context.mounted) {
            showUpdateDownloadedSnackBar(context);
          }
        }
      } else if (updateInfo.installStatus == InstallStatus.downloaded) {
        // A previously downloaded update is ready to be finalized
        if (context.mounted) {
          showUpdateDownloadedSnackBar(context);
        }
      }
    } catch (e) {
      // Fail silently and never disrupt the user's spiritual experience.
      debugPrint('InAppUpdate check skipped or failed gracefully: $e');
    } finally {
      _isChecking = false;
    }
  }

  /// Displays quiet-luxury Warm Obsidian & Antique Gold prompt to apply the update.
  void showUpdateDownloadedSnackBar(BuildContext context) {
    if (!context.mounted) return;

    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isUrdu = Localizations.localeOf(context).languageCode == 'ur';
    final fontFamily = localizedFontFamily(context);
    final gold = isDark ? HubColors.goldSoft : const Color(0xFF9A6B14);

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          duration: const Duration(days: 1), // Persistent until user acts
          backgroundColor: isDark
              ? const Color(0xFF181511)
              : const Color(0xFFFDFBF7),
          behavior: SnackBarBehavior.floating,
          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: BorderSide(
              color: HubColors.goldAccent.withValues(alpha: isDark ? 0.36 : 0.28),
              width: 1,
            ),
          ),
          content: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: HubColors.goldAccent.withValues(
                    alpha: isDark ? 0.16 : 0.12,
                  ),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.system_update_rounded,
                  color: gold,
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
                        fontFamily: fontFamily,
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        height: isUrdu ? 1.5 : 1.25,
                        color: HubColors.textPrimary(isDark),
                      ),
                    ),
                    Text(
                      isUrdu
                          ? 'تازہ ترین ورژن لاگو کرنے کے لیے ری اسٹارٹ کریں'
                          : 'Restart now to apply the latest version.',
                      style: TextStyle(
                        fontFamily: fontFamily,
                        fontSize: 12,
                        height: isUrdu ? 1.45 : 1.25,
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
            textColor: gold,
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
