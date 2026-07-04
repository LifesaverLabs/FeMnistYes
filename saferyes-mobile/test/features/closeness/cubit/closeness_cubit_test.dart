// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:saferyes/features/closeness/cubit/closeness_cubit.dart';
import 'package:saferyes/features/closeness/cubit/closeness_state.dart';
import 'package:saferyes/features/closeness/screens/closeness_card.dart';
import 'package:saferyes/l10n/app_localizations.dart';

void main() {
  group('sheet behavior', () {
    blocTest<ClosenessCubit, ClosenessState>(
      'open and close the dial sheet',
      build: ClosenessCubit.new,
      act: (final cubit) => cubit
        ..open()
        ..dismiss(),
      verify: (final cubit) => expect(cubit.state.isOpen, isFalse),
    );

    blocTest<ClosenessCubit, ClosenessState>(
      'send is guarded until a want is chosen',
      build: ClosenessCubit.new,
      act: (final cubit) => cubit.send(),
      expect: () => const <ClosenessState>[],
    );

    blocTest<ClosenessCubit, ClosenessState>(
      'send closes the sheet and marks the signal sent',
      build: ClosenessCubit.new,
      act: (final cubit) => cubit
        ..open()
        ..wantTap(ClosenessWant.same)
        ..send(),
      verify: (final cubit) {
        expect(cubit.state.isOpen, isFalse);
        expect(cubit.state.done, isTrue);
      },
    );

    blocTest<ClosenessCubit, ClosenessState>(
      'cue and day chips toggle on and off',
      build: ClosenessCubit.new,
      act: (final cubit) => cubit
        ..toggleCue(1)
        ..toggleCue(2)
        ..toggleCue(1)
        ..toggleDay('Fri')
        ..toggleDay('Mon')
        ..toggleDay('Fri'),
      verify: (final cubit) {
        expect(cubit.state.cues, [2]);
        expect(cubit.state.zones, ['Mon']);
      },
    );

    blocTest<ClosenessCubit, ClosenessState>(
      'note and talk toggle update',
      build: ClosenessCubit.new,
      act: (final cubit) => cubit
        ..noteChanged('Just tired lately')
        ..talkToggle(),
      verify: (final cubit) {
        expect(cubit.state.note, 'Just tired lately');
        expect(cubit.state.talk, isTrue);
      },
    );
  });

  group('card strings (spec 07 §4.16, verbatim)', () {
    late AppLocalizations l10n;
    setUpAll(() async {
      l10n = await AppLocalizations.delegate.load(const Locale('en'));
    });
    String title(final ClosenessState s) => closenessCardTitle(s, l10n);
    String sub(final ClosenessState s) => closenessCardSub(s, l10n);

    test('not sent', () {
      const s = ClosenessState();
      expect(title(s), 'How close, lately?');
      expect(
        sub(s),
        'Tell your partner you’d welcome more — or need less — without making '
        'it a whole conversation',
      );
    });

    test('sent More, no cues, no zones', () {
      const s = ClosenessState(want: ClosenessWant.more, done: true);
      expect(title(s), 'Signal sent — more closeness');
      expect(sub(s), 'No cues yet');
    });

    test('sent More with one cue', () {
      const s = ClosenessState(want: ClosenessWant.more, cues: [2], done: true);
      expect(sub(s), '1 cue shared');
    });

    test('sent More with cues and green days (week-ordered)', () {
      const s = ClosenessState(
        want: ClosenessWant.more,
        cues: [3, 1],
        zones: ['Fri', 'Mon'],
        done: true,
      );
      expect(sub(s), '2 cues shared · green: Mon, Fri');
    });

    test('sent More with zones but no cues', () {
      const s = ClosenessState(
        want: ClosenessWant.more,
        zones: ['Sat', 'Sun'],
        done: true,
      );
      expect(sub(s), 'No cues yet · green: Sat, Sun');
    });

    test('sent Less, open to talking', () {
      const s = ClosenessState(
        want: ClosenessWant.less,
        talk: true,
        done: true,
      );
      expect(title(s), 'Signal sent — less for now');
      expect(sub(s), 'Your partner knows — and that you’re open to talking');
    });

    test('sent Less, no reasons', () {
      const s = ClosenessState(want: ClosenessWant.less, done: true);
      expect(sub(s), 'Your partner simply knows — no reasons needed');
    });

    test('sent Same', () {
      const s = ClosenessState(want: ClosenessWant.same, done: true);
      expect(title(s), 'Signal sent — happily in sync');
      expect(sub(s), 'Your partner knows you’re content as-is');
    });
  });
}
