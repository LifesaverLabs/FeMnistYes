// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:saferyes/core/util/clock.dart';
import 'package:saferyes/features/journal/cubit/clip_cubit.dart';
import 'package:saferyes/features/journal/cubit/journal_cubit.dart';
import 'package:saferyes/features/journal/screens/journal_screen.dart';
import 'package:saferyes/l10n/app_localizations.dart';

class _Harness {
  final JournalCubit cubit = JournalCubit(
    clock: FixedClock(DateTime(2026, 7, 2)),
  );
  final ClipCubit clip = ClipCubit();

  Widget build() => MultiBlocProvider(
    providers: [
      BlocProvider.value(value: cubit),
      BlocProvider.value(value: clip),
    ],
    child: const MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(body: JournalScreen()),
    ),
  );
}

void main() {
  testWidgets('locked by default, unlocking reveals the trend and entries', (
    final tester,
  ) async {
    final h = _Harness();
    await tester.pumpWidget(h.build());

    expect(find.text('Your journal is private'), findsOneWidget);
    await tester.tap(find.text('Unlock — Face ID / fingerprint'));
    await tester.pump();

    // Unlocked content (spec 01 §6.2).
    expect(find.text('Journal'), findsOneWidget);
    expect(find.text('In sync with your partner'), findsOneWidget);
    expect(find.text('Score trend · with your partner'), findsOneWidget);
    expect(find.text('A+'), findsOneWidget); // latest grade
    expect(find.text('Reflection'), findsOneWidget);
    // Seeded entries, de-identified to the generic partner.
    expect(find.textContaining('with Partner'), findsWidgets);
    expect(find.text('All clear'), findsWidgets);
  });

  testWidgets('tapping an entry opens its detail', (final tester) async {
    final h = _Harness();
    await tester.pumpWidget(h.build());
    await tester.tap(find.text('Unlock — Face ID / fingerprint'));
    await tester.pumpAndSettle();

    // Tap the first (clear) entry card.
    final card = find.textContaining('Sat, Jun 28').first;
    await tester.ensureVisible(card);
    await tester.pumpAndSettle();
    await tester.tap(card);
    await tester.pumpAndSettle();

    // The entry detail hosts the private-note affordance.
    expect(
      find.text('Add a private note — only you ever see it'),
      findsOneWidget,
    );
  });
}
