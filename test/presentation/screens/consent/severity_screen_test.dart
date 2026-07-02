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

      await tester.ensureVisible(find.text('Fine your partner'));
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

  group('SeverityScreen tone and structure (APP-309)', () {
    testWidgets('opens warm and on your side — no "Clue us in"', (
      final tester,
    ) async {
      await tester.pumpWidget(harness());

      expect(find.textContaining("we're on your side"), findsOneWidget);
      expect(find.textContaining('Clue us in'), findsNothing);
      // Support comes before punishment options, right up top.
      expect(
        find.textContaining('talk it through with someone'),
        findsOneWidget,
      );
    });

    testWidgets('formal escalations stay tucked away until deliberately '
        'opened', (final tester) async {
      await tester.pumpWidget(harness());

      // Collapsed by default: no Title IX or police options on screen.
      expect(find.text('Stronger options'), findsOneWidget);
      expect(find.textContaining('Title IX'), findsNothing);
      expect(find.textContaining('police'), findsNothing);

      await tester.ensureVisible(find.text('Stronger options'));
      await tester.tap(find.text('Stronger options'));
      await tester.pumpAndSettle();

      expect(find.textContaining('Title IX'), findsOneWidget);
      expect(find.textContaining('police'), findsOneWidget);
    });

    testWidgets('presets never pre-check legal escalation — reporting is '
        "always the user's own deliberate choice", (final tester) async {
      await tester.pumpWidget(harness());

      // Choose the strongest preset.
      await tester.tap(find.text('Forceful'));
      await tester.pumpAndSettle();

      // The stronger-options section opens so the choices are visible…
      await tester.ensureVisible(find.textContaining('Title IX'));
      final titleIx = tester.widget<CheckboxListTile>(
        find.ancestor(
          of: find.textContaining('Title IX'),
          matching: find.byType(CheckboxListTile),
        ),
      );
      final police = tester.widget<CheckboxListTile>(
        find.ancestor(
          of: find.textContaining('police'),
          matching: find.byType(CheckboxListTile),
        ),
      );
      // …but nothing is checked on the user's behalf.
      expect(titleIx.value, isFalse);
      expect(police.value, isFalse);
    });
  });
}
