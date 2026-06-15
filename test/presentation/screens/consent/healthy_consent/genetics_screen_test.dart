// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

// Flutter imports:
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

// Project imports:
import 'package:safeword/presentation/screens/consent/healthy_consent/genetics_screen_screen.dart';

void main() {
  Widget harness() => const MaterialApp(
    home: GeneticsScreen(consentMode: 'Healthy Consent', practiceMode: false),
  );

  group('GeneticsScreen (RadioGroup migration)', () {
    testWidgets('renders the three choices under one RadioGroup', (
      final tester,
    ) async {
      await tester.pumpWidget(harness());

      expect(find.byType(RadioGroup<String>), findsOneWidget);
      expect(find.byType(RadioListTile<String>), findsNWidgets(3));
      expect(find.text("Yes, we've shared our results"), findsOneWidget);
      expect(
        find.text('We will get tested and share our results'),
        findsOneWidget,
      );
      expect(find.text("No, we won't get tested or share"), findsOneWidget);
    });

    testWidgets('no conditional follow-up shows before a choice is made', (
      final tester,
    ) async {
      await tester.pumpWidget(harness());

      expect(find.text('Awesome!'), findsNothing);
      expect(find.byType(CheckboxListTile), findsNothing);
    });

    testWidgets('selecting "shared" reveals the positive follow-up', (
      final tester,
    ) async {
      await tester.pumpWidget(harness());

      await tester.tap(find.text("Yes, we've shared our results"));
      await tester.pump();

      expect(find.text('Awesome!'), findsOneWidget);
      expect(find.text('+3 calm'), findsOneWidget);
    });

    testWidgets('selecting "will_share" reveals the check-in opt-in', (
      final tester,
    ) async {
      await tester.pumpWidget(harness());

      await tester.tap(find.text('We will get tested and share our results'));
      await tester.pump();

      expect(find.byType(CheckboxListTile), findsOneWidget);
    });

    testWidgets('switching choices swaps the follow-up content', (
      final tester,
    ) async {
      await tester.pumpWidget(harness());

      await tester.tap(find.text("Yes, we've shared our results"));
      await tester.pump();
      expect(find.text('Awesome!'), findsOneWidget);

      await tester.ensureVisible(find.text("No, we won't get tested or share"));
      await tester.tap(find.text("No, we won't get tested or share"));
      await tester.pump();
      // The previous follow-up is gone; the cautionary one appears.
      expect(find.text('Awesome!'), findsNothing);
      expect(find.text('-2 calm'), findsOneWidget);
    });
  });
}
