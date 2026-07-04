// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:saferyes/features/sti/cubit/sti_cubit.dart';
import 'package:saferyes/features/sti/cubit/sti_models.dart';
import 'package:saferyes/features/sti/screens/sti_disclosure_screen.dart';
import 'package:saferyes/l10n/app_localizations.dart';

class _Harness {
  _Harness() : cubit = StiCubit();

  final StiCubit cubit;

  Widget build() => BlocProvider.value(
    value: cubit,
    child: MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Builder(
        builder: (final ctx) => Scaffold(
          body: Center(
            child: ElevatedButton(
              onPressed: () => showStiDisclosure(ctx),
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
  testWidgets('full results shows the panel, provenance badge, and gap note', (
    final tester,
  ) async {
    final h = _Harness();
    h.cubit
      ..shareLevelTap(ShareLevel.full)
      ..healthImport(); // records import → 4 of 8 panels
    await tester.pumpWidget(h.build());
    await h.open(tester);

    expect(find.text('Shared health status'), findsOneWidget);
    expect(find.text('You shared · Full results'), findsOneWidget);
    expect(find.text('Verified from records'), findsOneWidget);
    // Verified rows + not-on-file rows both render.
    expect(find.text('HIV'), findsOneWidget);
    expect(find.text('Negative'), findsWidgets);
    expect(find.text('Not on file'), findsWidgets);
    // The gap note (partnerHasMissing) surrounds the missing-panel labels.
    expect(
      find.textContaining("nothing's hidden", findRichText: true),
      findsOneWidget,
    );
  });

  testWidgets('tested-date only shows the date-only line, no panel', (
    final tester,
  ) async {
    final h = _Harness();
    h.cubit.shareLevelTap(ShareLevel.date);
    await tester.pumpWidget(h.build());
    await h.open(tester);

    expect(find.text('You shared · Tested-date only'), findsOneWidget);
    expect(find.textContaining('Tested-date only'), findsWidgets);
    expect(find.text('HIV'), findsNothing);
  });

  testWidgets('verbal (default) shows the conversation-only line', (
    final tester,
  ) async {
    final h = _Harness();
    await tester.pumpWidget(h.build());
    await h.open(tester);

    // No level chosen falls back to verbal for display.
    expect(find.text('You shared · Conversation only'), findsOneWidget);
    expect(find.textContaining('nothing is stored in-app'), findsOneWidget);
  });

  testWidgets('celibacy answer drives the retest / no-new-partners line', (
    final tester,
  ) async {
    final h = _Harness();
    h.cubit.celibacyTap(Celibacy.no);
    await tester.pumpWidget(h.build());
    await h.open(tester);
    expect(find.textContaining('retest pending'), findsOneWidget);
  });

  testWidgets('a booked appointment surfaces the on-the-way note', (
    final tester,
  ) async {
    final h = _Harness();
    h.cubit
      ..shareLevelTap(ShareLevel.verbal)
      ..appointmentSave(
        place: 'City Health Clinic',
        date: DateTime(2026, 7, 8),
      );
    await tester.pumpWidget(h.build());
    await h.open(tester);
    expect(
      find.textContaining('on the way', findRichText: true),
      findsOneWidget,
    );
  });
}
