import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:muslim_hub/core/components/cards/hub_selection_card.dart';
import 'package:muslim_hub/core/typography/localized_font.dart';
import 'package:muslim_hub/data/models/quran_edition.dart';
import 'package:muslim_hub/l10n/app_localizations.dart';
import 'package:muslim_hub/features/quran/application/quran_view_settings.dart';

class _TestSettingsNotifier extends QuranViewSettingsNotifier {
  @override
  QuranViewSettings build() => QuranViewSettings.defaultSettings;
}

final _englishEdition = QuranEdition(
  identifier: 'en.asad',
  name: 'محمّد اسد',
  englishName: 'Muhammad Asad',
  format: 'text',
  type: 'translation',
  language: 'en',
);

final _urduEdition = QuranEdition(
  identifier: 'ur.jalandhry',
  name: 'فتح محمد جالندھری',
  englishName: 'Fateh Muhammad Jalandhry',
  format: 'text',
  type: 'translation',
  language: 'ur',
);

final _frenchEdition = QuranEdition(
  identifier: 'fr.hamidullah',
  name: 'Muhammad Hamidullah',
  englishName: 'Muhammad Hamidullah',
  format: 'text',
  type: 'translation',
  language: 'fr',
);

void main() {
  Future<void> pumpPicker(WidgetTester tester, Locale locale) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          editionsProvider.overrideWith(
            (ref) async => [_frenchEdition, _urduEdition, _englishEdition],
          ),
          quranViewSettingsNotifierProvider.overrideWith(
            _TestSettingsNotifier.new,
          ),
        ],
        child: MaterialApp(
          locale: locale,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const TranslationSelectionScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('translation tiles show one locale-appropriate title', (
    tester,
  ) async {
    await pumpPicker(tester, const Locale('en'));

    expect(find.text(_englishEdition.englishName), findsOneWidget);
    expect(find.text(_englishEdition.name), findsNothing);
    expect(find.text('French'), findsOneWidget);
    expect(find.text(_frenchEdition.englishName), findsOneWidget);
    expect(
      tester
          .widget<HubSelectionCard>(
            find.widgetWithText(HubSelectionCard, _englishEdition.englishName),
          )
          .titleFontFamily,
      'Urbanist',
    );
    expect(
      tester
          .widget<HubSelectionCard>(
            find.widgetWithText(HubSelectionCard, _urduEdition.englishName),
          )
          .titleFontFamily,
      urduFontFamily,
    );
    expect(
      tester
          .widget<HubSelectionCard>(
            find.widgetWithText(HubSelectionCard, _frenchEdition.englishName),
          )
          .titleFontFamily,
      'Urbanist',
    );

    await pumpPicker(tester, const Locale('ur'));

    expect(find.text(_englishEdition.name), findsOneWidget);
    expect(find.text(_englishEdition.englishName), findsNothing);
    expect(
      tester
          .widget<HubSelectionCard>(
            find.widgetWithText(HubSelectionCard, _englishEdition.name),
          )
          .titleFontFamily,
      'Urbanist',
    );
    expect(
      tester
          .widget<HubSelectionCard>(
            find.widgetWithText(HubSelectionCard, _urduEdition.name),
          )
          .titleFontFamily,
      urduFontFamily,
    );
  });
}
