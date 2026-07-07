// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:saferyes/features/bond/cubit/bond_copy.dart';
import 'package:saferyes/features/bond/cubit/bond_cubit.dart';
import 'package:saferyes/features/session/cubit/session_state.dart';

const SessionEndOutcome _clean = SessionEndOutcome(
  wasRed: false,
  yellowOpen: false,
  practice: false,
);
const SessionEndOutcome _red = SessionEndOutcome(
  wasRed: true,
  yellowOpen: false,
  practice: false,
);
const SessionEndOutcome _yellowOpen = SessionEndOutcome(
  wasRed: false,
  yellowOpen: true,
  practice: false,
);

/// A certified, journaled bond mid-streak — the richest pre-state.
BondState _certifiedState() => BondState.initial(
  greens: 6,
).copyWith(certified: true, journaled: true, drill: true);

void main() {
  group('the bond counting rule (spec 07 §4.2 end3)', () {
    blocTest<BondCubit, BondState>(
      'a practice session never counts — even a red on a certified bond',
      build: BondCubit.new,
      seed: _certifiedState,
      act: (final c) => c.applySessionEnd(
        const SessionEndOutcome(
          wasRed: true,
          yellowOpen: false,
          practice: true,
        ),
      ),
      expect: () => <BondState>[],
    );

    blocTest<BondCubit, BondState>(
      'a practice green does not grow the streak',
      build: BondCubit.new,
      act: (final c) => c.applySessionEnd(
        const SessionEndOutcome(
          wasRed: false,
          yellowOpen: false,
          practice: true,
        ),
      ),
      expect: () => <BondState>[],
    );

    blocTest<BondCubit, BondState>(
      'a red on an uncertified bond just resets the streak (and records the '
      'red as came-back evidence for later)',
      build: BondCubit.new,
      act: (final c) => c.applySessionEnd(_red),
      expect: () => <BondState>[
        BondState.initial(greens: 0).copyWith(hadRed: true),
      ],
    );

    blocTest<BondCubit, BondState>(
      'verification evidence accrues from real sessions: a lifted yellow '
      'proves the pause, a session after a red proves the comeback',
      build: BondCubit.new,
      act: (final c) => c
        ..applySessionEnd(
          const SessionEndOutcome(
            wasRed: false,
            yellowOpen: false,
            practice: false,
            pauseHonored: true,
          ),
        )
        ..applySessionEnd(_red)
        ..applySessionEnd(_clean),
      verify: (final c) {
        expect(c.state.pauseHonored, isTrue);
        expect(c.state.hadRed, isTrue);
        expect(c.state.cameBack, isTrue,
            reason: 'a real session followed the red');
      },
    );

    blocTest<BondCubit, BondState>(
      'a red severs a certified bond: streak, certificate and journal reset, '
      'severed banner with cause red',
      build: BondCubit.new,
      seed: _certifiedState,
      act: (final c) => c.applySessionEnd(_red),
      verify: (final c) {
        expect(c.state.greens, 0);
        expect(c.state.certified, isFalse);
        expect(c.state.journaled, isFalse);
        expect(c.state.severed, isTrue);
        expect(c.state.severCause, BondSeverCause.red);
        expect(c.state.severedMessage, BondCopy.severedRed);
        expect(c.state.drill, isTrue, reason: 'a red does not reset the drill');
      },
    );

    blocTest<BondCubit, BondState>(
      'an unresolved yellow breaks the streak on an uncertified bond',
      build: BondCubit.new,
      act: (final c) => c.applySessionEnd(_yellowOpen),
      expect: () => <BondState>[BondState.initial(greens: 0)],
    );

    blocTest<BondCubit, BondState>(
      'an unresolved yellow breaks the streak but does NOT sever a certified '
      'bond',
      build: BondCubit.new,
      seed: _certifiedState,
      act: (final c) => c.applySessionEnd(_yellowOpen),
      verify: (final c) {
        expect(c.state.greens, 0);
        expect(c.state.certified, isTrue);
        expect(c.state.journaled, isTrue);
        expect(c.state.severed, isFalse);
      },
    );

    blocTest<BondCubit, BondState>(
      'a clean green end grows the streak (demo 4 → 5)',
      build: BondCubit.new,
      act: (final c) => c.applySessionEnd(_clean),
      expect: () => <BondState>[BondState.initial(greens: 5)],
    );

    blocTest<BondCubit, BondState>(
      'a clean green end on a certified bond leaves everything else alone',
      build: BondCubit.new,
      seed: _certifiedState,
      act: (final c) => c.applySessionEnd(_clean),
      verify: (final c) {
        expect(c.state.greens, 7);
        expect(c.state.certified, isTrue);
        expect(c.state.journaled, isTrue);
      },
    );

    blocTest<BondCubit, BondState>(
      'the green streak caps at 9',
      build: () => BondCubit(initialGreens: 9),
      act: (final c) => c.applySessionEnd(_clean),
      verify: (final c) => expect(c.state.greens, 9),
    );

    blocTest<BondCubit, BondState>(
      'a green from zero restarts the streak at 1',
      build: () => BondCubit(initialGreens: 0),
      act: (final c) => c.applySessionEnd(_clean),
      verify: (final c) => expect(c.state.greens, 1),
    );
  });

  group('applySosFromStop (spec 07 §4.2 sosFromStop)', () {
    blocTest<BondCubit, BondState>(
      'resets the streak on an uncertified bond, nothing else',
      build: BondCubit.new,
      act: (final c) => c.applySosFromStop(),
      expect: () => <BondState>[BondState.initial(greens: 0)],
    );

    blocTest<BondCubit, BondState>(
      'severs a certified bond WITHOUT a cause — the generic message shows — '
      'and (unlike a red end) leaves journaled untouched',
      build: BondCubit.new,
      seed: _certifiedState,
      act: (final c) => c.applySosFromStop(),
      verify: (final c) {
        expect(c.state.greens, 0);
        expect(c.state.certified, isFalse);
        expect(c.state.severed, isTrue);
        expect(c.state.severCause, BondSeverCause.none);
        expect(c.state.severedMessage, BondCopy.severedGeneric);
        expect(c.state.journaled, isTrue);
      },
    );
  });

  group('certify / journal (spec 07 §4.11)', () {
    blocTest<BondCubit, BondState>(
      'certify is guarded — nothing happens when allMet is false',
      build: BondCubit.new,
      act: (final c) => c.certify(allMet: false),
      expect: () => <BondState>[],
    );

    blocTest<BondCubit, BondState>(
      'certify with allMet certifies and clears any severed banner',
      build: BondCubit.new,
      seed: () => BondState.initial(
        greens: 5,
      ).copyWith(drill: true, severed: true, severCause: BondSeverCause.revoke),
      act: (final c) => c.certify(allMet: true),
      verify: (final c) {
        expect(c.state.certified, isTrue);
        expect(c.state.severed, isFalse);
      },
    );

    blocTest<BondCubit, BondState>(
      'saveToJournal marks the milestone journaled',
      build: BondCubit.new,
      act: (final c) => c.saveToJournal(),
      verify: (final c) => expect(c.state.journaled, isTrue),
    );

    blocTest<BondCubit, BondState>(
      'acknowledgeSevered clears the banner (openBond)',
      build: BondCubit.new,
      seed: () => BondState.initial().copyWith(
        severed: true,
        severCause: BondSeverCause.red,
      ),
      act: (final c) => c.acknowledgeSevered(),
      verify: (final c) {
        expect(c.state.severed, isFalse);
        expect(
          c.state.severCause,
          BondSeverCause.red,
          reason: 'only the banner clears',
        );
      },
    );
  });

  group('sever / unlink side-effect matrix (spec 07 §4.11, §4.20)', () {
    blocTest<BondCubit, BondState>(
      'sever (revoke) resets streak AND drill, shows the banner with the '
      'generic message',
      build: BondCubit.new,
      seed: _certifiedState,
      act: (final c) => c.sever(),
      expect: () => <BondState>[
        BondState.initial(
          greens: 0,
        ).copyWith(severed: true, severCause: BondSeverCause.revoke),
      ],
      verify: (final c) =>
          expect(c.state.severedMessage, BondCopy.severedGeneric),
    );

    blocTest<BondCubit, BondState>(
      'applyUnlink severs silently — everything resets, NO severed banner',
      build: BondCubit.new,
      seed: _certifiedState,
      act: (final c) => c.applyUnlink(),
      expect: () => <BondState>[BondState.initial(greens: 0)],
      verify: (final c) => expect(c.state.severed, isFalse),
    );

    blocTest<BondCubit, BondState>(
      'markDrillComplete records bond verification #4 (training w8Next)',
      build: BondCubit.new,
      act: (final c) => c.markDrillComplete(),
      verify: (final c) => expect(c.state.drill, isTrue),
    );
  });

  group('computeRequirements (spec 07 §4.7/§4.11)', () {
    const BondInputs topicsDone = BondInputs(
      birthControlAutoOrDone: true,
      stiDone: true,
      doneCount: 6,
    );

    test('demo defaults: greens 4, no drill — only verifs group is short', () {
      final BondCubit cubit = BondCubit();
      addTearDown(cubit.close);
      final BondRequirements r = cubit.computeRequirements(topicsDone);
      expect(r.topicsMet, isTrue);
      expect(r.topicsCount, '6 of 6');
      expect(r.greensMet, isFalse);
      expect(r.greensCount, '4 of 5');
      expect(r.verifications, <bool>[true, true, true, false, true]);
      expect(r.verificationsMet, isFalse);
      expect(r.verificationsCount, '4 of 5');
      expect(r.allMet, isFalse);
      expect(r.groupsCount, '1 of 3 met');
    });

    test('greens 5 + drill done + topics done → all met', () {
      final BondCubit cubit = BondCubit(initialGreens: 5)..markDrillComplete();
      addTearDown(cubit.close);
      final BondRequirements r = cubit.computeRequirements(topicsDone);
      expect(r.greensMet, isTrue);
      expect(r.greensCount, '5 of 5');
      expect(r.verificationsMet, isTrue);
      expect(r.verificationsCount, '5 of 5');
      expect(r.allMet, isTrue);
      expect(r.groupsCount, '3 of 3 met');
    });

    test('greens count string clamps at 5 even mid-cap streak', () {
      final BondCubit cubit = BondCubit(initialGreens: 9);
      addTearDown(cubit.close);
      expect(cubit.computeRequirements(topicsDone).greensCount, '5 of 5');
    });

    test('zero greens also fails verification #5 (found your rhythm)', () {
      final BondCubit cubit = BondCubit(initialGreens: 0);
      addTearDown(cubit.close);
      final BondRequirements r = cubit.computeRequirements(topicsDone);
      expect(r.greensCount, '0 of 5');
      expect(r.verifications, <bool>[true, true, true, false, false]);
      expect(r.verificationsCount, '3 of 5');
    });

    test('missing birth control blocks the topics group', () {
      final BondCubit cubit = BondCubit(initialGreens: 5)..markDrillComplete();
      addTearDown(cubit.close);
      final BondRequirements r = cubit.computeRequirements(
        const BondInputs(
          birthControlAutoOrDone: false,
          stiDone: true,
          doneCount: 5,
        ),
      );
      expect(r.topicsMet, isFalse);
      expect(r.topicsCount, '5 of 6');
      expect(r.allMet, isFalse);
      expect(r.groupsCount, '2 of 3 met');
    });

    test('missing STI talk blocks the topics group', () {
      final BondCubit cubit = BondCubit();
      addTearDown(cubit.close);
      final BondRequirements r = cubit.computeRequirements(
        const BondInputs(
          birthControlAutoOrDone: true,
          stiDone: false,
          doneCount: 5,
        ),
      );
      expect(r.topicsMet, isFalse);
    });
  });

  group('severed messages are verbatim (spec 07 §4.11)', () {
    test('red cause', () {
      expect(
        BondCopy.severedRed,
        'Your bond is set aside. There’s nothing to prove right now — take '
        'care of yourself and each other first.',
      );
    });

    test('generic (revoke / SOS)', () {
      expect(
        BondCopy.severedGeneric,
        'Your bond was severed. When you’re both ready, you can earn it '
        'again from scratch.',
      );
    });
  });
}
