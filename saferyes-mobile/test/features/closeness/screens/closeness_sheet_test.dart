// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'package:flutter_test/flutter_test.dart';

import 'package:saferyes/app.dart';
import 'package:saferyes/core/util/clock.dart';

void main() {
  testWidgets('closeness card opens the dial, sending updates the card', (
    final tester,
  ) async {
    await tester.pumpWidget(
      SaferYesApp(
        clock: FixedClock(DateTime(2026, 7, 2, 19)),
        enableSessionTicker: false,
      ),
    );
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('How close, lately?'));
    await tester.tap(find.text('How close, lately?'));
    await tester.pumpAndSettle();
    expect(find.text("Lately, I'd like…"), findsOneWidget);

    await tester.tap(find.text('More'));
    await tester.pump();
    await tester.ensureVisible(find.text('Send to your partner'));
    await tester.tap(find.text('Send to your partner'));
    await tester.pumpAndSettle();

    // Sheet closed; the Home card now reflects the sent signal.
    expect(find.text("Lately, I'd like…"), findsNothing);
    expect(find.text('Signal sent — more closeness'), findsOneWidget);
  });
}
