// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

// Flutter imports:
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

// Project imports:
import 'package:safeword/presentation/widgets/proximity_intro_card.dart';

void main() {
  Widget wrap(final Widget child) => MaterialApp(home: Scaffold(body: child));

  testWidgets('shows once with the partner name and both features', (
    final tester,
  ) async {
    await tester.pumpWidget(
      wrap(
        ProximityIntroCard(
          partnerName: 'Alex',
          onSetStatus: () {},
          loadSeen: () async => false,
          saveSeen: () async {},
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Your pairing unlocked two things'), findsOneWidget);
    expect(find.textContaining('Green mode'), findsOneWidget);
    expect(find.textContaining('only Alex ever sees them'), findsOneWidget);
    expect(find.text('Got it'), findsOneWidget);
    expect(find.text('Set my status'), findsOneWidget);
  });

  testWidgets('stays hidden once it was dismissed anywhere', (
    final tester,
  ) async {
    await tester.pumpWidget(
      wrap(
        ProximityIntroCard(loadSeen: () async => true, saveSeen: () async {}),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(Card), findsNothing);
  });

  testWidgets('Got it persists the dismissal and hides the card', (
    final tester,
  ) async {
    var saved = false;
    await tester.pumpWidget(
      wrap(
        ProximityIntroCard(
          loadSeen: () async => false,
          saveSeen: () async => saved = true,
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Got it'));
    await tester.pumpAndSettle();

    expect(saved, isTrue);
    expect(find.byType(Card), findsNothing);
  });

  testWidgets('Set my status dismisses and opens the selector', (
    final tester,
  ) async {
    var saved = false;
    var opened = false;
    await tester.pumpWidget(
      wrap(
        ProximityIntroCard(
          onSetStatus: () => opened = true,
          loadSeen: () async => false,
          saveSeen: () async => saved = true,
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Set my status'));
    await tester.pumpAndSettle();

    expect(saved, isTrue);
    expect(opened, isTrue);
    expect(find.byType(Card), findsNothing);
  });

  testWidgets('hides the status button without a callback', (
    final tester,
  ) async {
    await tester.pumpWidget(
      wrap(
        ProximityIntroCard(loadSeen: () async => false, saveSeen: () async {}),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Got it'), findsOneWidget);
    expect(find.text('Set my status'), findsNothing);
  });
}
