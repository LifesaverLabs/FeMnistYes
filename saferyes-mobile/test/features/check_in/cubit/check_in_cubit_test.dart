// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:saferyes/features/check_in/cubit/check_in_copy.dart';
import 'package:saferyes/features/check_in/cubit/check_in_cubit.dart';
import 'package:saferyes/features/check_in/cubit/check_in_state.dart';

void main() {
  group('standard check-in (4 steps)', () {
    blocTest<CheckInCubit, CheckInState>(
      'startStandard opens at step 1 with fresh sobriety cards',
      build: CheckInCubit.new,
      seed: () => const CheckInState(sobYou: true, sobSam: true, stdStep: 3),
      act: (final cubit) => cubit.startStandard(),
      verify: (final cubit) {
        final s = cubit.state;
        expect(s.stdOpen, isTrue);
        expect(s.stdStep, 1);
        expect(s.sobYou, isFalse);
        expect(s.sobSam, isFalse);
        expect(s.stdLabel, 'Step 1 of 4');
        expect(s.stdProgress, 0.25);
      },
    );

    blocTest<CheckInCubit, CheckInState>(
      'sobriety cards toggle',
      build: CheckInCubit.new,
      act: (final cubit) => cubit
        ..sobYouTap()
        ..sobSamTap()
        ..sobSamTap(),
      verify: (final cubit) {
        expect(cubit.state.sobYou, isTrue);
        expect(cubit.state.sobSam, isFalse);
      },
    );

    blocTest<CheckInCubit, CheckInState>(
      "can't advance with neither sobriety tap",
      build: CheckInCubit.new,
      act: (final cubit) => cubit.std1Continue(),
      expect: () => const <CheckInState>[],
    );

    blocTest<CheckInCubit, CheckInState>(
      "can't advance with only your own tap",
      build: CheckInCubit.new,
      seed: () => const CheckInState(sobYou: true),
      act: (final cubit) => cubit.std1Continue(),
      expect: () => const <CheckInState>[],
    );

    blocTest<CheckInCubit, CheckInState>(
      "can't advance with only Sam's tap",
      build: CheckInCubit.new,
      seed: () => const CheckInState(sobSam: true),
      act: (final cubit) => cubit.std1Continue(),
      expect: () => const <CheckInState>[],
    );

    blocTest<CheckInCubit, CheckInState>(
      'advances through steps 2, 3, 4',
      build: CheckInCubit.new,
      seed: () => const CheckInState(stdOpen: true, sobYou: true, sobSam: true),
      act: (final cubit) => cubit
        ..std1Continue()
        ..stdNext2()
        ..stdNext3(),
      verify: (final cubit) {
        expect(cubit.state.stdStep, 4);
        expect(cubit.state.stdLabel, 'Step 4 of 4');
        expect(cubit.state.stdProgress, 1);
      },
    );

    blocTest<CheckInCubit, CheckInState>(
      'back floors at step 1',
      build: CheckInCubit.new,
      seed: () => const CheckInState(stdOpen: true, stdStep: 2),
      act: (final cubit) => cubit
        ..stdBack()
        ..stdBack(),
      verify: (final cubit) => expect(cubit.state.stdStep, 1),
    );

    blocTest<CheckInCubit, CheckInState>(
      'closeStandard resets the flow',
      build: CheckInCubit.new,
      seed: () => const CheckInState(
        stdOpen: true,
        stdStep: 3,
        sobYou: true,
        sobSam: true,
      ),
      act: (final cubit) => cubit.closeStandard(),
      verify: (final cubit) {
        expect(cubit.state.stdOpen, isFalse);
        expect(cubit.state.stdStep, 1);
        expect(cubit.state.sobYou, isFalse);
        expect(cubit.state.sobSam, isFalse);
      },
    );

    test('beginStandard resets the flow and returns the session kind', () {
      final cubit = CheckInCubit()
        ..startStandard()
        ..sobYouTap()
        ..sobSamTap()
        ..std1Continue()
        ..stdNext2()
        ..stdNext3();
      final kind = cubit.beginStandard();
      expect(kind, 'Standard · check-in done in 1m 40s');
      expect(cubit.state.stdOpen, isFalse);
      expect(cubit.state.stdStep, 1);
      expect(cubit.state.sobYou, isFalse);
      expect(cubit.state.sobSam, isFalse);
    });
  });

  group('full check-in (6 steps)', () {
    blocTest<CheckInCubit, CheckInState>(
      'startFull opens at step 1 with fresh attestations and no feeling',
      build: CheckInCubit.new,
      seed: () => const CheckInState(
        fsobYou: true,
        fsobSam: true,
        feel: Feeling.excited,
        fulStep: 4,
      ),
      act: (final cubit) => cubit.startFull(),
      verify: (final cubit) {
        final s = cubit.state;
        expect(s.fulOpen, isTrue);
        expect(s.fulStep, 1);
        expect(s.fsobYou, isFalse);
        expect(s.fsobSam, isFalse);
        expect(s.feel, Feeling.none);
        expect(s.fulLabel, 'Step 1 of 6');
        expect(s.fulProgress, closeTo(1 / 6, 1e-12));
      },
    );

    blocTest<CheckInCubit, CheckInState>(
      "step 1 can't advance without both sobriety taps",
      build: CheckInCubit.new,
      seed: () => const CheckInState(fulOpen: true, fsobYou: true),
      act: (final cubit) => cubit.ful1Continue(),
      expect: () => const <CheckInState>[],
    );

    blocTest<CheckInCubit, CheckInState>(
      'step 1 advances with both taps',
      build: CheckInCubit.new,
      seed: () =>
          const CheckInState(fulOpen: true, fsobYou: true, fsobSam: true),
      act: (final cubit) => cubit.ful1Continue(),
      verify: (final cubit) => expect(cubit.state.fulStep, 2),
    );

    blocTest<CheckInCubit, CheckInState>(
      "step 2 can't advance without a feeling",
      build: CheckInCubit.new,
      seed: () => const CheckInState(fulOpen: true, fulStep: 2),
      act: (final cubit) => cubit.ful2Continue(),
      expect: () => const <CheckInState>[],
    );

    blocTest<CheckInCubit, CheckInState>(
      'a feeling is single-select and unlocks step 3',
      build: CheckInCubit.new,
      seed: () => const CheckInState(fulOpen: true, fulStep: 2),
      act: (final cubit) => cubit
        ..feelTap(Feeling.excited)
        ..feelTap(Feeling.nervous)
        ..ful2Continue(),
      verify: (final cubit) {
        expect(cubit.state.feel, Feeling.nervous);
        expect(cubit.state.fulStep, 3);
      },
    );

    blocTest<CheckInCubit, CheckInState>(
      'steps 3–6 advance and back floors at 1',
      build: CheckInCubit.new,
      seed: () => const CheckInState(fulOpen: true, fulStep: 3),
      act: (final cubit) => cubit
        ..ful3Next()
        ..ful4Next()
        ..ful5Next()
        ..fulBack(),
      verify: (final cubit) {
        expect(cubit.state.fulStep, 5);
        expect(cubit.state.fulLabel, 'Step 5 of 6');
      },
    );

    test('beginFull resets the flow and returns the session kind', () {
      final cubit = CheckInCubit()
        ..startFull()
        ..fsobYouTap()
        ..fsobSamTap()
        ..ful1Continue()
        ..feelTap(Feeling.comfortable)
        ..ful2Continue()
        ..ful3Next()
        ..ful4Next()
        ..ful5Next();
      final kind = cubit.beginFull();
      expect(kind, 'Full check-in · everything green');
      expect(cubit.state.fulOpen, isFalse);
      expect(cubit.state.fulStep, 1);
      expect(cubit.state.fsobYou, isFalse);
      expect(cubit.state.fsobSam, isFalse);
      expect(cubit.state.feel, Feeling.none);
    });
  });

  group('prepped consent', () {
    blocTest<CheckInCubit, CheckInState>(
      'prepSave closes both flows, resets them, and keeps the prep',
      build: CheckInCubit.new,
      seed: () => const CheckInState(
        stdOpen: true,
        stdStep: 4,
        sobYou: true,
        sobSam: true,
        feel: Feeling.excited,
      ),
      act: (final cubit) => cubit.prepSave(),
      verify: (final cubit) {
        final s = cubit.state;
        expect(s.stdOpen, isFalse);
        expect(s.fulOpen, isFalse);
        expect(s.stdStep, 1);
        expect(s.fulStep, 1);
        expect(s.sobYou, isFalse);
        expect(s.sobSam, isFalse);
        expect(s.fsobYou, isFalse);
        expect(s.fsobSam, isFalse);
        expect(s.feel, Feeling.none);
        expect(s.prepSaved, isTrue);
      },
    );

    blocTest<CheckInCubit, CheckInState>(
      'prepBegin opens the fresh re-sign confirmation',
      build: CheckInCubit.new,
      seed: () => const CheckInState(prepSaved: true),
      act: (final cubit) => cubit.prepBegin(),
      verify: (final cubit) {
        expect(cubit.state.freshSignOpen, isTrue);
        expect(cubit.state.prepSaved, isTrue);
      },
    );

    test('freshSign consumes the prep and returns the prepped kind', () {
      final cubit = CheckInCubit()
        ..prepSave()
        ..prepBegin();
      final kind = cubit.freshSign();
      expect(kind, 'Prepped earlier · re-signed just now');
      expect(cubit.state.freshSignOpen, isFalse);
      expect(cubit.state.prepSaved, isFalse);
    });

    blocTest<CheckInCubit, CheckInState>(
      'notTonight discards the prep without starting anything',
      build: CheckInCubit.new,
      seed: () => const CheckInState(prepSaved: true, freshSignOpen: true),
      act: (final cubit) => cubit.notTonight(),
      verify: (final cubit) {
        expect(cubit.state.freshSignOpen, isFalse);
        expect(cubit.state.prepSaved, isFalse);
      },
    );
  });

  group('session kinds (verbatim)', () {
    test('the three begin outcomes match spec 07 §4.8', () {
      expect(sessionKindStandard, 'Standard · check-in done in 1m 40s');
      expect(sessionKindFull, 'Full check-in · everything green');
      expect(sessionKindPrepped, 'Prepped earlier · re-signed just now');
    });
  });
}
