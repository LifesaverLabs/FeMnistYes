// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

// Flutter imports:
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

// Project imports:
import 'package:safeword/presentation/screens/consent/consent_settings/widgets/first_kiss_date_dialog.dart';

void main() {
  Widget harness({
    final void Function(DateTime?)? onDateSelected,
    final VoidCallback? onSkip,
  }) => MaterialApp(
    home: Scaffold(
      body: FirstKissDateDialog(
        partnerName: 'Sam',
        onDateSelected: onDateSelected ?? (final _) {},
        onSkip: onSkip ?? () {},
      ),
    ),
  );

  group('FirstKissDateDialog (RadioGroup migration)', () {
    testWidgets('renders the three options under a single RadioGroup', (
      final tester,
    ) async {
      await tester.pumpWidget(harness());

      expect(find.byType(RadioGroup<int>), findsOneWidget);
      expect(find.byType(RadioListTile<int>), findsNWidgets(3));
      expect(find.text("We've already kissed"), findsOneWidget);
      expect(find.text("We haven't kissed yet"), findsOneWidget);
      expect(find.text('Skip for now'), findsOneWidget);
    });

    testWidgets('Continue is disabled until a valid choice is made', (
      final tester,
    ) async {
      await tester.pumpWidget(harness());

      // Default option (already kissed) has no date yet → cannot continue.
      final continueButton = tester.widget<ElevatedButton>(
        find.ancestor(
          of: find.text('Continue'),
          matching: find.byType(ElevatedButton),
        ),
      );
      expect(continueButton.onPressed, isNull);
    });

    testWidgets('choosing Skip enables Continue and fires onSkip', (
      final tester,
    ) async {
      var skipped = false;
      DateTime? capturedDate;
      var dateCallbackFired = false;

      await tester.pumpWidget(
        harness(
          onSkip: () => skipped = true,
          onDateSelected: (final date) {
            dateCallbackFired = true;
            capturedDate = date;
          },
        ),
      );

      // The group handler routes the selection — no per-tile callbacks.
      await tester.tap(find.text('Skip for now'));
      await tester.pump();

      final continueButton = tester.widget<ElevatedButton>(
        find.ancestor(
          of: find.text('Continue'),
          matching: find.byType(ElevatedButton),
        ),
      );
      expect(continueButton.onPressed, isNotNull);

      await tester.tap(find.text('Continue'));
      await tester.pump();

      expect(skipped, isTrue);
      expect(dateCallbackFired, isFalse);
      expect(capturedDate, isNull);
    });
  });
}
