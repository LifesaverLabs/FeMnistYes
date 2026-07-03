// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

// Flutter imports:
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

// Project imports:
import 'package:safeword/models/couple_configuration.dart';
import 'package:safeword/presentation/screens/consent/home_screen/consent_home_screen.dart';

void main() {
  group('Start Safer without a partner (APP-309)', () {
    Future<List<String>> pumpWithoutPartner(final WidgetTester tester) async {
      final pushed = <String>[];
      await tester.pumpWidget(
        MaterialApp(
          onGenerateRoute: (final settings) {
            pushed.add(settings.name ?? '');
            return MaterialPageRoute<void>(
              builder: (final _) => const SizedBox(),
            );
          },
          home: ConsentHomeScreen(
            coupleLoader: () async =>
                CoupleConfiguration.of(userDisplayName: 'Sam'),
          ),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 900)); // fade-in
      return pushed;
    }

    testWidgets('the card invites instead of dead-ending', (
      final tester,
    ) async {
      await pumpWithoutPartner(tester);
      await tester.ensureVisible(find.text('Start Safer'));

      // No silent grey card: the badge says exactly what's needed.
      expect(find.text('ADD YOUR PARTNER'), findsOneWidget);
      expect(find.textContaining('link your partner first'), findsOneWidget);
    });

    testWidgets('tapping it takes you straight to partner setup', (
      final tester,
    ) async {
      final pushed = await pumpWithoutPartner(tester);
      await tester.ensureVisible(find.text('Start Safer'));

      await tester.tap(find.text('Start Safer'));
      await tester.pumpAndSettle();

      expect(pushed, contains('/partnerProfile'));
    });

    testWidgets('with a partner linked, the fast start is untouched', (
      final tester,
    ) async {
      final pushed = <String>[];
      await tester.pumpWidget(
        MaterialApp(
          onGenerateRoute: (final settings) {
            pushed.add(settings.name ?? '');
            return MaterialPageRoute<void>(
              builder: (final _) => const SizedBox(),
            );
          },
          home: ConsentHomeScreen(
            coupleLoader: () async => CoupleConfiguration.of(
              userDisplayName: 'Sam',
              partnerDisplayName: 'Alex',
            ),
          ),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 900));
      await tester.ensureVisible(find.text('Start Safer'));

      expect(find.text('FAST START'), findsOneWidget);
      await tester.tap(find.text('Start Safer'));
      await tester.pumpAndSettle();
      expect(pushed, contains('/fastBystander'));
    });
  });
}
