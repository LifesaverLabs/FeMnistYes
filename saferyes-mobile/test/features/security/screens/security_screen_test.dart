// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_symbols_icons/symbols.dart';

import 'package:saferyes/features/security/cubit/security_cubit.dart';
import 'package:saferyes/features/security/screens/security_screen.dart';
import 'package:saferyes/l10n/app_localizations.dart';

class _Harness {
  final SecurityCubit cubit = SecurityCubit();

  Widget build() => BlocProvider<SecurityCubit>.value(
    value: cubit,
    child: MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Builder(
        builder: (final ctx) => Scaffold(
          body: Center(
            child: ElevatedButton(
              onPressed: () => showSecurity(ctx),
              child: const Text('open'),
            ),
          ),
        ),
      ),
    ),
  );

  Future<void> open(final WidgetTester tester) async {
    await tester.pumpWidget(build());
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
  }

  Future<void> enterFourDigits(final WidgetTester tester) async {
    for (int i = 0; i < 4; i++) {
      await tester.tap(find.text('5'));
      await tester.pump();
    }
  }
}

void main() {
  testWidgets('settings list renders the security rows', (final tester) async {
    final h = _Harness();
    await h.open(tester);

    expect(find.text('Security'), findsOneWidget);
    expect(find.text('Face ID / fingerprint'), findsOneWidget);
    expect(find.text('Backup PIN'), findsOneWidget);
    expect(find.text('Duress PIN'), findsOneWidget);
    // Duress off by default → off sub + "Set up" action.
    expect(
      find.text('Off · set a decoy code for forced unlocks'),
      findsOneWidget,
    );
    expect(find.text('Set up'), findsOneWidget);
    expect(find.text('Journal auto-lock'), findsOneWidget);
    expect(find.text('Signing keys'), findsOneWidget);
  });

  testWidgets('biometric switch drives setBiometricEnabled', (
    final tester,
  ) async {
    final h = _Harness();
    await h.open(tester);

    expect(h.cubit.state.biometricEnabled, isTrue);
    await tester.tap(find.byType(Switch));
    await tester.pump();
    expect(h.cubit.state.biometricEnabled, isFalse);
  });

  testWidgets('change PIN: enter four digits reaches done, then closes', (
    final tester,
  ) async {
    final h = _Harness();
    await h.open(tester);

    await tester.tap(find.text('Change'));
    await tester.pumpAndSettle();
    expect(find.text('Choose a new PIN'), findsOneWidget);
    expect(find.text('Four digits'), findsOneWidget);

    await h.enterFourDigits(tester);
    await tester.pumpAndSettle();
    expect(h.cubit.state.changePinDone, isTrue);
    expect(find.text('New PIN set'), findsOneWidget);
    expect(
      find.text("Use it whenever Face ID or fingerprint can't read."),
      findsOneWidget,
    );

    await tester.tap(find.text('Done'));
    await tester.pumpAndSettle();
    // Back on the settings list.
    expect(h.cubit.state.changePinOpen, isFalse);
    expect(find.text('Backup PIN'), findsOneWidget);
  });

  testWidgets('change PIN: backspace decrements digits', (final tester) async {
    final h = _Harness();
    await h.open(tester);

    await tester.tap(find.text('Change'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('5'));
    await tester.tap(find.text('5'));
    await tester.pump();
    expect(h.cubit.state.changePinDigits, 2);
    await tester.tap(find.byIcon(Symbols.backspace));
    await tester.pump();
    expect(h.cubit.state.changePinDigits, 1);
  });

  testWidgets('duress: intro → enter → done → sets the row to On', (
    final tester,
  ) async {
    final h = _Harness();
    await h.open(tester);

    await tester.tap(find.text('Set up'));
    await tester.pumpAndSettle();
    expect(find.text('A PIN that quietly gets help'), findsOneWidget);
    expect(
      find.text('Opens the real app so nothing looks off'),
      findsOneWidget,
    );

    // CTA "Choose a duress PIN" starts the keypad (stage 1).
    await tester.tap(find.widgetWithText(FilledButton, 'Choose a duress PIN'));
    await tester.pumpAndSettle();
    expect(h.cubit.state.duressStage, 1);
    expect(
      find.textContaining('Four digits, different from your normal PIN'),
      findsOneWidget,
    );

    await h.enterFourDigits(tester);
    await tester.pumpAndSettle();
    expect(h.cubit.state.duressSet, isTrue);
    expect(h.cubit.state.duressStage, 2);
    expect(find.text('Duress PIN set'), findsOneWidget);

    await tester.tap(find.text('Done'));
    await tester.pumpAndSettle();
    // Settings list now reflects the enabled duress PIN.
    expect(
      find.text('On · a decoy code that silently alerts Neighbor 911'),
      findsOneWidget,
    );
    expect(find.text('Change'), findsWidgets); // both backup-PIN and duress
  });

  testWidgets('duress: turn-off link appears once set and removes it', (
    final tester,
  ) async {
    final h = _Harness();
    await h.open(tester);
    // Seed a set duress PIN and reopen the flow at intro.
    h.cubit
      ..duressOpen()
      ..duressStart();
    await tester.pumpAndSettle();
    await h.enterFourDigits(tester);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Done'));
    await tester.pumpAndSettle();

    // Reopen → intro now shows the turn-off link.
    await tester.tap(find.text('Change').last);
    await tester.pumpAndSettle();
    expect(find.text('Turn off duress PIN'), findsOneWidget);
    await tester.tap(find.text('Turn off duress PIN'));
    await tester.pumpAndSettle();
    expect(h.cubit.state.duressSet, isFalse);
    expect(find.text('Set up'), findsOneWidget);
  });
}
