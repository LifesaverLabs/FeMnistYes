// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:saferyes/core/util/clock.dart';
import 'package:saferyes/features/journal/cubit/journal_cubit.dart';
import 'package:saferyes/features/journal/screens/journal_note_screen.dart';
import 'package:saferyes/l10n/app_localizations.dart';

class _Harness {
  final JournalCubit cubit = JournalCubit(
    clock: FixedClock(DateTime(2026, 7, 2, 9)),
  );

  Widget build({required final String kind, final bool history = false}) =>
      BlocProvider.value(
        value: cubit,
        child: MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Builder(
            builder: (final context) => Scaffold(
              body: Center(
                child: TextButton(
                  onPressed: () => history
                      ? showJournalNoteHistory(context, kind: kind)
                      : showJournalNote(context, kind: kind),
                  child: const Text('open'),
                ),
              ),
            ),
          ),
        ),
      );
}

void main() {
  testWidgets('composer seeds the existing note; editing saves a new version', (
    final tester,
  ) async {
    final h = _Harness();
    await tester.pumpWidget(h.build(kind: 'yellow'));
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    // Seeded note text is loaded into the draft (spec 03 §5.1).
    expect(h.cubit.state.noteKind, 'yellow');
    expect(find.text('A private note'), findsOneWidget);
    expect(
      find.textContaining('Talked it all the way through'),
      findsOneWidget,
    );
    // Delete link shows because a saved note exists.
    expect(find.text('Delete this note'), findsOneWidget);

    // Edit the text and save.
    await tester.enterText(find.byType(TextField), 'Revised reflection');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    final note = h.cubit.state.notes['yellow']!;
    expect(note.text, 'Revised reflection');
    // Previous text preserved as tamper-evident history.
    expect(note.revisions.length, 3);
    expect(h.cubit.state.noteEditorOpen, isFalse);
  });

  testWidgets('empty entry: Save disabled until text is entered', (
    final tester,
  ) async {
    final h = _Harness();
    await tester.pumpWidget(h.build(kind: 'clear'));
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    // No seeded note for the clear entry → no delete link, save disabled.
    expect(find.text('Delete this note'), findsNothing);
    expect(h.cubit.state.canSaveNote, isFalse);

    await tester.enterText(
      find.byType(TextField),
      'First note about this night',
    );
    await tester.pumpAndSettle();
    expect(h.cubit.state.canSaveNote, isTrue);

    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(h.cubit.state.notes['clear']?.text, 'First note about this night');
  });

  testWidgets('Cancel closes the composer without saving', (
    final tester,
  ) async {
    final h = _Harness();
    await tester.pumpWidget(h.build(kind: 'yellow'));
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), 'discarded edit');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();

    expect(h.cubit.state.noteEditorOpen, isFalse);
    expect(
      h.cubit.state.notes['yellow']!.text,
      contains('Talked it all the way through'),
    );
  });

  testWidgets('delete keeps the record: clears text but retains revisions', (
    final tester,
  ) async {
    final h = _Harness();
    await tester.pumpWidget(h.build(kind: 'yellow'));
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Delete this note'));
    await tester.pumpAndSettle();

    final note = h.cubit.state.notes['yellow']!;
    expect(note.text, isEmpty);
    expect(note.deleted, isTrue);
    // Prior text pushed onto the sealed revision history (evidence).
    expect(note.revisions.length, 3);
    expect(h.cubit.state.noteEditorOpen, isFalse);
  });

  testWidgets('note history lists current + earlier versions newest-first', (
    final tester,
  ) async {
    final h = _Harness();
    await tester.pumpWidget(h.build(kind: 'yellow', history: true));
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    expect(find.text('Note history'), findsOneWidget);
    expect(find.text('CURRENT'), findsOneWidget);
    expect(find.text('EARLIER'), findsNWidgets(2));
    expect(
      find.textContaining('Talked it all the way through'),
      findsOneWidget,
    );
  });
}
