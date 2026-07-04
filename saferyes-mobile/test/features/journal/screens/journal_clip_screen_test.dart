// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_symbols_icons/symbols.dart';

import 'package:saferyes/features/journal/cubit/clip_cubit.dart';
import 'package:saferyes/features/journal/screens/journal_clip_screen.dart';
import 'package:saferyes/l10n/app_localizations.dart';

class _Harness {
  final ClipCubit cubit = ClipCubit();

  Widget build() => BlocProvider.value(
    value: cubit,
    child: MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Builder(
        builder: (final context) => Scaffold(
          body: Center(
            child: TextButton(
              onPressed: () => showJournalClip(context),
              child: const Text('open'),
            ),
          ),
        ),
      ),
    ),
  );
}

Future<void> _open(final WidgetTester tester, final _Harness h) async {
  await tester.pumpWidget(h.build());
  await tester.tap(find.text('open'));
  await tester.pumpAndSettle();
}

/// Scrolls a control into the (small) test viewport before tapping — the
/// covenant sheet is taller than 600px on the default test surface.
Future<void> _tapVisible(final WidgetTester tester, final Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('idle clip shows keep/delete affordances and the replay row', (
    final tester,
  ) async {
    final h = _Harness();
    await _open(tester, h);

    expect(find.text('30-sec clip from the yellow'), findsOneWidget);
    expect(find.text('Play the sealed clip'), findsOneWidget);
    expect(
      find.text('For your eyes — or a trusted professional’s'),
      findsOneWidget,
    );
    expect(find.text('Keep past Jul 22'), findsOneWidget);
    expect(find.text('Delete now'), findsOneWidget);
  });

  testWidgets('keep is unilateral — one tap marks the clip kept', (
    final tester,
  ) async {
    final h = _Harness();
    await _open(tester, h);

    await tester.tap(find.text('Keep past Jul 22'));
    await tester.pumpAndSettle();

    expect(h.cubit.state.stage, ClipStage.kept);
    expect(find.text('Kept — no auto-delete'), findsOneWidget);
    expect(find.text('Delete'), findsOneWidget);
  });

  testWidgets('delete needs both signatures: request → partner confirm → gone', (
    final tester,
  ) async {
    final h = _Harness();
    await _open(tester, h);

    // Open the both-partner confirm sheet.
    await tester.tap(find.text('Delete now'));
    await tester.pumpAndSettle();
    expect(find.text('Delete the sealed clip?'), findsOneWidget);

    // Request deletion → waiting for the partner.
    await tester.tap(find.text('Request deletion'));
    await tester.pumpAndSettle();
    expect(h.cubit.state.stage, ClipStage.delSent);
    expect(find.textContaining('waiting for your partner'), findsOneWidget);
    // No self-serve confirm on this device — the partner confirms on their own
    // phone and it arrives over couple-sync.
    expect(find.text('Demo · simulate your partner confirming'), findsNothing);

    // Partner confirms on their phone (couple-sync event) → gone on both.
    h.cubit.partnerConfirm();
    await tester.pumpAndSettle();
    expect(h.cubit.state.stage, ClipStage.gone);
    expect(
      find.text('Deleted on both phones — nothing remains.'),
      findsOneWidget,
    );
    // Replay row is hidden once the clip is gone.
    expect(find.text('Play the sealed clip'), findsNothing);
  });

  testWidgets('delete sheet Keep it cancels back to idle', (
    final tester,
  ) async {
    final h = _Harness();
    await _open(tester, h);

    await tester.tap(find.text('Delete now'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Keep it'));
    await tester.pumpAndSettle();

    expect(h.cubit.state.delConfirmOpen, isFalse);
    expect(h.cubit.state.stage, ClipStage.idle);
  });

  testWidgets('covenant gates playback: unlock disabled until agreed', (
    final tester,
  ) async {
    final h = _Harness();
    await _open(tester, h);

    await tester.tap(find.text('Play the sealed clip'));
    await tester.pumpAndSettle();
    expect(find.text('Before you play it'), findsOneWidget);

    // Tapping unlock without agreeing does nothing.
    await _tapVisible(tester, find.text('Unlock & play'));
    expect(h.cubit.state.playerOn, isFalse);
    expect(h.cubit.state.plays, 0);

    // Agree, then unlock → player opens and the open is logged.
    await _tapVisible(tester, find.text('I understand and agree'));
    await _tapVisible(tester, find.text('Unlock & play'));

    expect(h.cubit.state.playerOn, isTrue);
    expect(h.cubit.state.plays, 1);
    expect(h.cubit.state.playing, isTrue);
    // Player chrome + logged/notified line.
    expect(find.text('Sealed clip · the yellow'), findsOneWidget);
    expect(
      find.text('Opened 1× · logged Jul 3 · your partner has been notified.'),
      findsOneWidget,
    );
  });

  testWidgets('player play/pause toggles and Done closes the player', (
    final tester,
  ) async {
    final h = _Harness();
    await _open(tester, h);

    await tester.tap(find.text('Play the sealed clip'));
    await tester.pumpAndSettle();
    await _tapVisible(tester, find.text('I understand and agree'));
    await _tapVisible(tester, find.text('Unlock & play'));

    expect(h.cubit.state.playing, isTrue);
    await tester.tap(find.byIcon(Symbols.pause).first);
    await tester.pumpAndSettle();
    expect(h.cubit.state.playing, isFalse);

    await tester.tap(find.text('Done'));
    await tester.pumpAndSettle();
    expect(h.cubit.state.playerOn, isFalse);
    // After a play the replay sub-line reflects the logged count.
    expect(
      find.text('Opened 1× · your partner notified each time'),
      findsOneWidget,
    );
  });

  testWidgets('covenant agree checkbox resets each time the sheet reopens', (
    final tester,
  ) async {
    final h = _Harness();
    await _open(tester, h);

    await tester.tap(find.text('Play the sealed clip'));
    await tester.pumpAndSettle();
    await _tapVisible(tester, find.text('I understand and agree'));
    expect(h.cubit.state.covenantAgree, isTrue);

    await tester.tap(find.text('Not now'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Play the sealed clip'));
    await tester.pumpAndSettle();
    expect(h.cubit.state.covenantAgree, isFalse);
  });
}
