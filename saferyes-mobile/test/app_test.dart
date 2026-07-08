// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'package:flutter_test/flutter_test.dart';
import 'package:saferyes/app.dart';
import 'package:saferyes/core/util/clock.dart';

void main() {
  Future<void> pumpApp(final WidgetTester tester) async {
    await tester.pumpWidget(
      SaferYesApp(
        clock: FixedClock(DateTime(2026, 7, 2, 19)),
        enableSessionTicker: false,
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('boots to the Home tab with the greeting and SOS pill', (
    final tester,
  ) async {
    await pumpApp(tester);
    // Home greeting header (spec 01 §3.1) — evening at 19:00.
    expect(find.textContaining('Good evening'), findsOneWidget);
    expect(find.textContaining('Jess'), findsOneWidget);
    // Floating SOS pill on every tab (spec 01 §8).
    expect(find.text('SOS'), findsOneWidget);
    // All five tab labels present (spec 01 §9).
    for (final String label in [
      'Home',
      'Partner',
      'Safety',
      'Journal',
      'Profile',
    ]) {
      expect(find.text(label), findsWidgets);
    }
  });

  testWidgets('switching tabs swaps the active surface', (final tester) async {
    await pumpApp(tester);

    await tester.tap(find.text('Partner'));
    await tester.pumpAndSettle();
    expect(find.text('You & Partner'), findsOneWidget);
    expect(find.textContaining('Good evening'), findsNothing);

    await tester.tap(find.text('Journal'));
    await tester.pumpAndSettle();
    // Journal is locked by default (spec 01 §6.1).
    expect(find.text('Your journal is private'), findsOneWidget);

    await tester.tap(find.text('Home'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Good evening'), findsOneWidget);
  });

  testWidgets('starting a quick session from Home opens the live screen', (
    final tester,
  ) async {
    await pumpApp(tester);
    await tester.ensureVisible(find.text('Start Safer Yes'));
    await tester.tap(find.text('Start Safer Yes'));
    await tester.pumpAndSettle();
    expect(find.text('How much check-in tonight?'), findsOneWidget);

    await tester.tap(find.text('Quick start'));
    // Pump discrete frames (not pumpAndSettle): the live screen's ambient
    // consent-glow breathes forever, so it never "settles".
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(find.text('Listening for your safewords'), findsOneWidget);
    expect(find.text('Quick start'), findsOneWidget); // session kind subtitle
  });

  testWidgets('unlocking the journal reveals the unlocked title', (
    final tester,
  ) async {
    await pumpApp(tester);
    await tester.tap(find.text('Journal'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Unlock — Face ID / fingerprint'));
    await tester.pumpAndSettle();
    expect(find.text('Journal'), findsWidgets);
    expect(find.text('Your journal is private'), findsNothing);
  });
}
