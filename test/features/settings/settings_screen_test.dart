import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:muslim_hub/core/providers/core_providers.dart';
import 'package:muslim_hub/data/providers/shared_prefs_provider.dart';
import 'package:muslim_hub/l10n/app_localizations.dart';
import 'package:muslim_hub/features/settings/presentation/screens/settings_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('groups settings into titled sections in order', (tester) async {
    await tester.binding.setSurfaceSize(const Size(390, 6000));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    SharedPreferences.setMockInitialValues({});
    final preferences = await SharedPreferences.getInstance();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(preferences),
          packageInfoProvider.overrideWithValue(
            PackageInfo(
              appName: 'Muslim Hub',
              packageName: 'com.smartailabs.muslim.hub',
              version: '1.0.0',
              buildNumber: '1',
            ),
          ),
        ],
        child: MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: SettingsScreen(onBack: () {}),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.text('Our other apps and games'), findsNothing);
    expect(find.text('99 Names'), findsNothing);
    expect(find.text('Report an issue'), findsNothing);
    expect(find.text('Contribute'), findsNothing);
    expect(find.text('Licenses'), findsNothing);
    expect(find.text('About'), findsNothing);
    expect(find.byIcon(Icons.arrow_back_rounded), findsNothing);

    // Hadith & Sadaqah Jariyah in the animated hero card
    expect(find.text('«مَنْ دَلَّ عَلَى خَيْرٍ فَلَهُ مِثْلُ أَجْرِ فَاعِلِهِ»'), findsOneWidget);
    expect(find.text('SADAQAH JARIYAH'), findsOneWidget);

    double top(String text) => tester.getTopLeft(find.text(text).first).dy;

    // Top hero card sits at the very top, followed by sections in order
    final order = [
      'Share Muslim Hub',
      'General',
      'Language',
      'Prayer & Calendar',
      'Calculation Method',
      "Qur'an",
      'Storage & System',
      'Support & Feedback',
      'Feedback',
      'Privacy Policy',
      'Version',
    ];
    for (var i = 1; i < order.length; i++) {
      expect(
        top(order[i - 1]),
        lessThan(top(order[i])),
        reason: '${order[i - 1]} should come before ${order[i]}',
      );
    }
  });

  test('buildFeedbackEmailUri uses percent spaces and contains no + or dashes', () {
    for (final isUrdu in [false, true]) {
      final uri = buildFeedbackEmailUri(isUrdu: isUrdu, appVersion: '1.0.0');
      expect(uri.scheme, 'mailto');
      expect(uri.path, 'ferasalishah@gmail.com');
      expect(uri.query, isNot(contains('+')));
      final decodedSubject = uri.queryParameters['subject'] ?? '';
      final decodedBody = uri.queryParameters['body'] ?? '';
      expect(decodedSubject, isNotEmpty);
      expect(decodedBody, isNotEmpty);
      for (final banned in ['+', '-', '–', '—']) {
        expect(decodedSubject, isNot(contains(banned)));
        expect(decodedBody, isNot(contains(banned)));
      }
    }
  });
}
