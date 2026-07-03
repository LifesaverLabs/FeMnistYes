// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

// Flutter imports:
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

// Project imports:
import 'package:safeword/presentation/widgets/emergency_help_button.dart';

void main() {
  group('EmergencyHelpButton (APP-309)', () {
    Future<List<String>> pumpWithButton(final WidgetTester tester) async {
      final pushed = <String>[];
      await tester.pumpWidget(
        MaterialApp(
          onGenerateRoute: (final settings) {
            pushed.add(settings.name ?? '');
            return MaterialPageRoute<void>(
              builder: (final _) =>
                  const Scaffold(floatingActionButton: EmergencyHelpButton()),
            );
          },
        ),
      );
      return pushed;
    }

    testWidgets('is visible and clearly labeled for screen readers', (
      final tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await pumpWithButton(tester);

      expect(find.byIcon(Icons.sos), findsOneWidget);
      expect(find.bySemanticsLabel('Emergency help'), findsOneWidget);
      semantics.dispose();
    });

    testWidgets('one tap goes straight to the emergency screen', (
      final tester,
    ) async {
      final pushed = await pumpWithButton(tester);

      await tester.tap(find.byType(EmergencyHelpButton));
      await tester.pumpAndSettle();

      // Pushed (not replaced): backing out of emergency returns the user
      // to wherever they were.
      expect(pushed.last, '/emergency');
    });
  });
}
