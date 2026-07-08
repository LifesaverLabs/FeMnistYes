// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:saferyes/features/ground_rules/cubit/ground_rules_cubit.dart';
import 'package:saferyes/features/ground_rules/screens/ground_rules_screen.dart';
import 'package:saferyes/l10n/app_localizations.dart';

class _Harness {
  final GroundRulesCubit cubit = GroundRulesCubit();

  Widget build() => BlocProvider.value(
    value: cubit,
    child: MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Builder(
        builder: (final ctx) => Scaffold(
          body: Center(
            child: ElevatedButton(
              onPressed: () => showGroundRules(ctx),
              child: const Text('open'),
            ),
          ),
        ),
      ),
    ),
  );

  Future<void> open(final WidgetTester tester) async {
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
  }
}

void main() {
  testWidgets('editing gates send until a change, then shows the sent view', (
    final tester,
  ) async {
    final h = _Harness();
    await tester.pumpWidget(h.build());
    await h.open(tester);

    expect(find.text('Ground rules'), findsOneWidget);
    expect(find.text('Condoms, every time'), findsOneWidget);

    FilledButton send() => tester.widget<FilledButton>(
      find.widgetWithText(FilledButton, 'Send changes to your partner'),
    );
    expect(send().onPressed, isNull);

    await tester.ensureVisible(find.text('+ Phones stay out of reach'));
    await tester.tap(find.text('+ Phones stay out of reach'));
    await tester.pump();
    expect(h.cubit.state.rules, contains('Phones stay out of reach'));
    expect(send().onPressed, isNotNull);

    await tester.ensureVisible(find.text('Send changes to your partner'));
    await tester.tap(find.text('Send changes to your partner'));
    await tester.pumpAndSettle();
    expect(find.text('Sent to your partner'), findsOneWidget);

    // The partner confirms on their own phone over the couple-sync channel —
    // there is no self-serve confirm affordance here, only a close.
    expect(find.text('Simulate your partner confirming'), findsNothing);
    await tester.tap(find.text('Close — your partner can confirm later'));
    await tester.pumpAndSettle();
    expect(find.text('open'), findsOneWidget); // popped back
  });

  testWidgets(
    'a partner proposal surfaces a confirm card; confirming adopts it',
    (final tester) async {
      final h = _Harness();
      await tester.pumpWidget(h.build());
      h.cubit.applyRemoteProposal([
        ...h.cubit.state.rules,
        'No phones in the room',
      ]);
      await h.open(tester);

      expect(
        find.text('Your partner proposed updated ground rules'),
        findsOneWidget,
      );
      expect(find.text('No phones in the room'), findsOneWidget);
      // Only surfaced — not adopted until this user confirms.
      expect(h.cubit.state.rules, isNot(contains('No phones in the room')));

      await tester.ensureVisible(find.text('Confirm'));
      await tester.tap(find.text('Confirm'));
      await tester.pumpAndSettle();
      expect(h.cubit.state.rules, contains('No phones in the room'));
      expect(h.cubit.state.incomingProposal, isNull);
      expect(
        find.text('Your partner proposed updated ground rules'),
        findsNothing,
      );
    },
  );

  testWidgets('"Not now" dismisses the proposal card without adopting it', (
    final tester,
  ) async {
    final h = _Harness();
    await tester.pumpWidget(h.build());
    h.cubit.applyRemoteProposal([
      ...h.cubit.state.rules,
      'No phones in the room',
    ]);
    await h.open(tester);

    await tester.ensureVisible(find.text('Not now'));
    await tester.tap(find.text('Not now'));
    await tester.pumpAndSettle();
    expect(h.cubit.state.incomingProposal, isNull);
    expect(h.cubit.state.rules, isNot(contains('No phones in the room')));
    expect(
      find.text('Your partner proposed updated ground rules'),
      findsNothing,
    );
  });

  testWidgets('the choking suggestion opens the info view and adds the rule', (
    final tester,
  ) async {
    final h = _Harness();
    await tester.pumpWidget(h.build());
    await h.open(tester);

    await tester.ensureVisible(find.text('+ No choking'));
    await tester.tap(find.text('+ No choking'));
    await tester.pumpAndSettle();
    expect(find.text('Why choking is always a no'), findsOneWidget);

    await tester.ensureVisible(find.text('Add “No choking” to our rules'));
    await tester.tap(find.text('Add “No choking” to our rules'));
    await tester.pumpAndSettle();
    // Back on the edit view with the rule added.
    expect(find.text('Ground rules'), findsOneWidget);
    expect(h.cubit.state.rules, contains('No choking'));
  });
}
