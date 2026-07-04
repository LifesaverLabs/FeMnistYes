// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:saferyes/features/safety/cubit/safety_cubit.dart';
import 'package:saferyes/features/safety/screens/trusted_contact_screen.dart';
import 'package:saferyes/l10n/app_localizations.dart';

class _Harness {
  final SafetyCubit safety = SafetyCubit();

  Widget build() => BlocProvider.value(
    value: safety,
    child: MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Builder(
        builder: (final ctx) => Scaffold(
          body: Center(
            child: ElevatedButton(
              onPressed: () => showTrustedContact(ctx),
              child: const Text('open'),
            ),
          ),
        ),
      ),
    ),
  );

  Future<void> tap(final WidgetTester tester, final String label) async {
    await tester.ensureVisible(find.text(label).first);
    await tester.tap(find.text(label).first);
    await tester.pumpAndSettle();
  }
}

void main() {
  testWidgets('trusted contact: unset → invite → resend → link → toggle', (
    final tester,
  ) async {
    final h = _Harness();
    await tester.pumpWidget(h.build());
    await h.tap(tester, 'open');

    // Unset (default).
    expect(find.text('Someone in your corner'), findsOneWidget);
    expect(find.text('Choose a trusted contact'), findsOneWidget);

    // Invite → pending.
    await h.tap(tester, 'Choose a trusted contact');
    expect(h.safety.state.trustedContactPending, isTrue);
    expect(find.text('Waiting to link'), findsOneWidget);
    expect(find.text('Check link status'), findsOneWidget);

    // Resend surfaces the confirmation (first name derived from the contact).
    await h.tap(tester, 'Resend invite');
    expect(h.safety.state.trustedContactResent, isTrue);
    expect(find.text('Invite re-sent to Maya'), findsOneWidget);

    // Link accepted → linked with every alert toggle on.
    await h.tap(tester, 'Check link status');
    expect(h.safety.state.trustedContactSet, isTrue);
    expect(find.text('Linked on Neighbor 911'), findsOneWidget);
    expect(find.text('Maya Chen'), findsOneWidget);
    expect(h.safety.state.alarmOn, isTrue);

    // Toggle an alert off, then back on.
    await h.tap(tester, 'Alert them when I raise an alarm');
    expect(h.safety.state.alarmOn, isFalse);
    await h.tap(tester, 'Alert them when I raise an alarm');
    expect(h.safety.state.alarmOn, isTrue);

    // Unlink → back to the unset state.
    await h.tap(tester, 'Unlink trusted contact');
    expect(h.safety.state.trustedContactSet, isFalse);
    expect(h.safety.state.trustedContactInvited, isFalse);
    expect(find.text('Choose a trusted contact'), findsOneWidget);
  });
}
