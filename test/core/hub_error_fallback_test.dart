import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:muslim_hub/core/components/hub_error_fallback.dart';

void main() {
  testWidgets('HubErrorFallback renders cleanly in Light & Dark modes without MaterialApp', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MediaQuery(
        data: MediaQueryData(platformBrightness: Brightness.dark),
        child: HubErrorFallback(),
      ),
    );

    expect(find.text('Something went wrong'), findsOneWidget);
    expect(find.text('Please reopen this section to try again.'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.pumpWidget(
      const MediaQuery(
        data: MediaQueryData(platformBrightness: Brightness.light),
        child: HubErrorFallback(),
      ),
    );

    expect(find.text('Something went wrong'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}

