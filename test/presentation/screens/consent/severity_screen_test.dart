// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

// Flutter imports:
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

// Project imports:
import 'package:safeword/presentation/screens/consent/severity_screen.dart';

void main() {
  Widget harness() =>
      const MaterialApp(home: SeverityScreen(consentSessionId: 'session-1'));

  RadioListTile<String> tileFor(final WidgetTester tester, final String text) =>
      tester.widget<RadioListTile<String>>(
        find.ancestor(
          of: find.text(text),
          matching: find.byType(RadioListTile<String>),
        ),
      );

  group('SeverityScreen fine-destination RadioGroup', () {
    testWidgets('fine-destination choices sit under one RadioGroup', (
      final tester,
    ) async {
      await tester.pumpWidget(harness());
      await tester.ensureVisible(find.text('Direct payment to me'));

      expect(find.byType(RadioGroup<String>), findsOneWidget);
      expect(find.text('Direct payment to me'), findsOneWidget);
    });

    testWidgets('destination radios are disabled until "Fine" is checked', (
      final tester,
    ) async {
      await tester.pumpWidget(harness());
      await tester.ensureVisible(find.text('Direct payment to me'));

      // Unchecked: the group handler exists but each tile is disabled.
      expect(tileFor(tester, 'Direct payment to me').enabled, isFalse);

      // Scroll the checkbox back into view before toggling it.
      await tester.ensureVisible(find.text('Fine your partner'));
      await tester.tap(find.text('Fine your partner'));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Direct payment to me'));

      expect(tileFor(tester, 'Direct payment to me').enabled, isTrue);
    });

    testWidgets('once enabled, the partner can switch the destination', (
      final tester,
    ) async {
      await tester.pumpWidget(harness());

      await tester.tap(find.text('Fine your partner'));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Direct payment to me'));

      // Default is 'charity'; switching to 'direct' must route through the
      // shared group handler and stick.
      await tester.tap(find.text('Direct payment to me'));
      await tester.pump();

      final group = tester.widget<RadioGroup<String>>(
        find.byType(RadioGroup<String>),
      );
      expect(group.groupValue, 'direct');
    });
  });
}
