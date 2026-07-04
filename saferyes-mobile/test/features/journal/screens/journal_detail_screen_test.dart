// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:saferyes/core/util/clock.dart';
import 'package:saferyes/features/journal/cubit/clip_cubit.dart';
import 'package:saferyes/features/journal/cubit/journal_cubit.dart';
import 'package:saferyes/features/journal/models/journal_entry.dart';
import 'package:saferyes/features/journal/screens/journal_detail_screen.dart';
import 'package:saferyes/l10n/app_localizations.dart';

/// The seeded clear entry (note-only) and yellow entry (note + clip card).
final JournalEntry _clear = defaultJournalEntries.firstWhere(
  (final e) => e.detailKind == 'clear',
);
final JournalEntry _yellow = defaultJournalEntries.firstWhere(
  (final e) => e.detailKind == 'yellow',
);

class _Harness {
  final JournalCubit journal = JournalCubit(
    clock: FixedClock(DateTime(2026, 7, 2)),
  );
  final ClipCubit clip = ClipCubit();

  Widget build(final JournalEntry entry) => MultiBlocProvider(
    providers: [
      BlocProvider.value(value: journal),
      BlocProvider.value(value: clip),
    ],
    child: MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Builder(
        builder: (final context) => Scaffold(
          body: Center(
            child: TextButton(
              onPressed: () => showJournalDetail(context, entry),
              child: const Text('open'),
            ),
          ),
        ),
      ),
    ),
  );
}

Future<void> _open(
  final WidgetTester tester,
  final _Harness h,
  final JournalEntry entry,
) async {
  await tester.pumpWidget(h.build(entry));
  await tester.tap(find.text('open'));
  await tester.pumpAndSettle();
}

Future<void> _tapVisible(final WidgetTester tester, final Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('clear entry shows the add-note row and no clip card', (
    final tester,
  ) async {
    final h = _Harness();
    await _open(tester, h, _clear);

    // Header + status.
    expect(find.text(_clear.title), findsOneWidget);
    expect(find.text('All clear'), findsOneWidget);
    // The clear entry has no sealed clip.
    expect(find.text('30-sec clip from the yellow'), findsNothing);
    // No note yet → only the add row (no note card / history row).
    expect(
      find.text('Add a private note — only you ever see it'),
      findsOneWidget,
    );
    expect(find.text('Your private note'), findsNothing);
  });

  testWidgets('clear entry add-note row opens the composer', (
    final tester,
  ) async {
    final h = _Harness();
    await _open(tester, h, _clear);

    await _tapVisible(
      tester,
      find.text('Add a private note — only you ever see it'),
    );
    expect(find.text('A private note'), findsOneWidget);
  });

  testWidgets('yellow entry shows note card, history row and clip card', (
    final tester,
  ) async {
    final h = _Harness();
    await _open(tester, h, _yellow);

    expect(find.text(_yellow.title), findsOneWidget);
    expect(find.text('One yellow'), findsOneWidget);
    // Private note (seeded) with its edit row + version history.
    expect(find.text('Your private note'), findsOneWidget);
    expect(find.text('Edit your private note'), findsOneWidget);
    expect(find.text('Version history · 2 earlier versions'), findsOneWidget);
    // Sealed-clip card affordance.
    expect(find.text('30-sec clip from the yellow'), findsOneWidget);
  });

  testWidgets('yellow entry note card opens the composer', (
    final tester,
  ) async {
    final h = _Harness();
    await _open(tester, h, _yellow);

    await _tapVisible(tester, find.text('Your private note'));
    expect(find.text('A private note'), findsOneWidget);
  });

  testWidgets('yellow entry history row opens the note history', (
    final tester,
  ) async {
    final h = _Harness();
    await _open(tester, h, _yellow);

    await _tapVisible(
      tester,
      find.text('Version history · 2 earlier versions'),
    );
    expect(find.text('Note history'), findsOneWidget);
  });

  testWidgets('yellow entry clip card opens the sealed-clip surface', (
    final tester,
  ) async {
    final h = _Harness();
    await _open(tester, h, _yellow);

    await _tapVisible(tester, find.text('30-sec clip from the yellow'));
    // The clip surface adds its replay + keep/delete affordances.
    expect(find.text('Play the sealed clip'), findsOneWidget);
    expect(find.text('Keep past Jul 22'), findsOneWidget);
  });
}
