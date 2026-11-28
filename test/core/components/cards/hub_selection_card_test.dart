import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:muslim_hub/core/components/cards/hub_selection_card.dart';
import 'package:muslim_hub/core/components/cards/language_flag_badge.dart';

void main() {
  group('HubSelectionCard Widget Tests', () {
    testWidgets('Renders title, subtitle, and badge in unselected state', (
      tester,
    ) async {
      bool tapped = false;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: HubSelectionCard(
              title: 'Mishary Rashid Alafasy',
              subtitle: 'مشاري العفاسي',
              badge: '128 kbps',
              isSelected: false,
              onTap: () => tapped = true,
            ),
          ),
        ),
      );

      expect(find.text('Mishary Rashid Alafasy'), findsOneWidget);
      expect(find.text('مشاري العفاسي'), findsOneWidget);
      expect(find.text('128 kbps'), findsOneWidget);
      // Empty circle indicator present in unselected state
      expect(find.byIcon(Icons.check_rounded), findsNothing);

      await tester.tap(find.text('Mishary Rashid Alafasy'));
      expect(tapped, isTrue);
    });

    testWidgets('Renders selected checkmark badge in selected state', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: HubSelectionCard(
              title: 'Muhammad Asad',
              subtitle: 'English • Translation',
              leading: const LanguageFlagBadge(
                flag: '🇬🇧',
                languageCode: 'EN',
                isSelected: true,
              ),
              isSelected: true,
              onTap: () {},
            ),
          ),
        ),
      );

      expect(find.text('Muhammad Asad'), findsOneWidget);
      expect(find.text('English • Translation'), findsOneWidget);
      expect(find.text('🇬🇧'), findsOneWidget);
      expect(find.text('EN'), findsOneWidget);
      expect(find.byIcon(Icons.check_rounded), findsOneWidget);
    });
  });
}

