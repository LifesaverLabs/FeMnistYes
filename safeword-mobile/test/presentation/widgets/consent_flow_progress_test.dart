// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

// Flutter imports:
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

// Project imports:
import 'package:safeword/presentation/widgets/consent_flow_progress.dart';

void main() {
  Future<void> pump(
    final WidgetTester tester, {
    required final String consentMode,
    required final ConsentFlowStep step,
  }) => tester.pumpWidget(
    MaterialApp(
      home: Scaffold(
        body: ConsentFlowProgress(consentMode: consentMode, step: step),
      ),
    ),
  );

  group('ConsentFlowProgress (APP-309)', () {
    testWidgets('Healthy Consent knows all six steps', (final tester) async {
      await pump(
        tester,
        consentMode: 'Healthy Consent',
        step: ConsentFlowStep.birthControl,
      );
      expect(find.text('Step 2 of 6'), findsOneWidget);

      await pump(
        tester,
        consentMode: 'Healthy Consent',
        step: ConsentFlowStep.groundRules,
      );
      expect(find.text('Step 6 of 6'), findsOneWidget);
    });

    testWidgets('Complete Consent is a three-step journey', (
      final tester,
    ) async {
      await pump(
        tester,
        consentMode: 'Complete Consent',
        step: ConsentFlowStep.sobriety,
      );
      expect(find.text('Step 1 of 3'), findsOneWidget);

      await pump(
        tester,
        consentMode: 'Complete Consent',
        step: ConsentFlowStep.stdTalk,
      );
      expect(find.text('Step 2 of 3'), findsOneWidget);
    });

    testWidgets('the bar fills as the couple moves along', (
      final tester,
    ) async {
      await pump(
        tester,
        consentMode: 'Complete Consent',
        step: ConsentFlowStep.stdTalk,
      );
      final bar = tester.widget<LinearProgressIndicator>(
        find.byType(LinearProgressIndicator),
      );
      expect(bar.value, closeTo(2 / 3, 0.001));
    });

    testWidgets('a step outside the mode’s flow renders nothing', (
      final tester,
    ) async {
      // Fast Bystander never visits the birth-control step; showing
      // "Step ? of ?" would be worse than showing nothing.
      await pump(
        tester,
        consentMode: 'Fast Bystander',
        step: ConsentFlowStep.birthControl,
      );
      expect(find.byType(LinearProgressIndicator), findsNothing);
      expect(find.textContaining('Step'), findsNothing);

      // Unknown mode: same quiet absence.
      await pump(
        tester,
        consentMode: 'Ground Rules',
        step: ConsentFlowStep.groundRules,
      );
      expect(find.byType(LinearProgressIndicator), findsNothing);
    });
  });
}
