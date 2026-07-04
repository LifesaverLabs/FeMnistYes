// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:flutter_test/flutter_test.dart';

// Project imports:
import 'package:safeword/presentation/screens/session_summary/widgets/pairing_suggestion_card.dart';

void main() {
  const promptText = "Make next time safer — pair with your partner's phone";

  Widget wrap(
    final Widget child, {
    final Map<String, dynamic>? capturedPairingArgs,
  }) => MaterialApp(
    home: Scaffold(body: child),
    routes: {
      '/pairPartnerDevice': (final context) {
        final args = ModalRoute.of(context)!.settings.arguments;
        if (args is Map<String, dynamic>) {
          capturedPairingArgs?.addAll(args);
        }
        return const Scaffold(body: Text('pairing-screen'));
      },
    },
  );

  group('PairingSuggestionCard', () {
    testWidgets(
      'shows the prompt after a Blitz Start session with no pairing (FR-2.6)',
      (final tester) async {
        await tester.pumpWidget(
          wrap(
            PairingSuggestionCard(
              consentMode: 'Blitz Start',
              statusProbe: () async => const PairingSuggestionStatus(
                hasActivePairing: false,
                partnerId: 1,
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text(promptText), findsOneWidget);
        expect(find.text('Pair Now'), findsOneWidget);
      },
    );

    testWidgets('never shows when a pairing already exists', (
      final tester,
    ) async {
      await tester.pumpWidget(
        wrap(
          PairingSuggestionCard(
            consentMode: 'Blitz Start',
            statusProbe: () async => const PairingSuggestionStatus(
              hasActivePairing: true,
              partnerId: 1,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text(promptText), findsNothing);
    });

    testWidgets('does not show for non-Blitz Start sessions', (
      final tester,
    ) async {
      await tester.pumpWidget(
        wrap(
          PairingSuggestionCard(
            consentMode: 'Complete Consent',
            statusProbe: () async => const PairingSuggestionStatus(
              hasActivePairing: false,
              partnerId: 1,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text(promptText), findsNothing);
    });

    testWidgets('is dismissible', (final tester) async {
      await tester.pumpWidget(
        wrap(
          PairingSuggestionCard(
            consentMode: 'Blitz Start',
            statusProbe: () async => const PairingSuggestionStatus(
              hasActivePairing: false,
              partnerId: 1,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byIcon(Icons.close));
      await tester.pumpAndSettle();

      expect(find.text(promptText), findsNothing);
    });

    testWidgets('Pair Now opens the pairing screen with the partner id', (
      final tester,
    ) async {
      final capturedArgs = <String, dynamic>{};
      await tester.pumpWidget(
        wrap(
          PairingSuggestionCard(
            consentMode: 'Blitz Start',
            statusProbe: () async => const PairingSuggestionStatus(
              hasActivePairing: false,
              partnerId: 7,
            ),
          ),
          capturedPairingArgs: capturedArgs,
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Pair Now'));
      await tester.pumpAndSettle();

      expect(find.text('pairing-screen'), findsOneWidget);
      expect(capturedArgs['partnerId'], 7);
    });
  });
}
