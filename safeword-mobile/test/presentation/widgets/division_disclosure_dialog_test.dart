// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

// Flutter imports:
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

// Project imports:
import 'package:safeword/models/division_disclosure.dart';
import 'package:safeword/models/experience_preferences.dart';
import 'package:safeword/presentation/widgets/division_disclosure_dialog.dart';

void main() {
  Future<void> pump(
    final WidgetTester tester,
    final DivisionDisclosure disclosure,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Builder(
            builder: (final context) => ElevatedButton(
              onPressed: () =>
                  DivisionDisclosureDialog.show(context, disclosure),
              child: const Text('open'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
  }

  testWidgets('differing lanes name both and the cozier effective one', (
    final tester,
  ) async {
    await pump(
      tester,
      const DivisionDisclosure(
        mine: ExperienceDivision.liberal,
        theirs: ExperienceDivision.centripetal,
        partnerName: 'Alex',
      ),
    );

    expect(find.text('You picked different lanes'), findsOneWidget);
    expect(find.textContaining('Together: Safe Harbor'), findsOneWidget);
    expect(find.textContaining('Your rules: Safe Harbor'), findsOneWidget);
  });

  testWidgets('matching lanes celebrate without the rules box', (
    final tester,
  ) async {
    await pump(
      tester,
      const DivisionDisclosure(
        mine: ExperienceDivision.centripetal,
        theirs: ExperienceDivision.centripetal,
        partnerName: 'Alex',
      ),
    );

    expect(find.text('You two match!'), findsOneWidget);
    expect(find.textContaining('Your rules:'), findsNothing);
  });

  testWidgets('dismisses on Got it', (final tester) async {
    await pump(
      tester,
      const DivisionDisclosure(
        mine: ExperienceDivision.libertine,
        theirs: ExperienceDivision.conservative,
        partnerName: 'Alex',
      ),
    );
    expect(find.byType(AlertDialog), findsOneWidget);

    await tester.tap(find.text('Got it'));
    await tester.pumpAndSettle();
    expect(find.byType(AlertDialog), findsNothing);
  });
}
