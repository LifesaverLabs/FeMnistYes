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
      seed: () =>
          const CheckInState(soberYou: true, soberPartner: true, standardStep: 3),
      act: (final cubit) => cubit.startStandard(),
      verify: (final cubit) {
        final s = cubit.state;
        expect(s.standardOpen, isTrue);
        expect(s.standardStep, 1);
        expect(s.soberYou, isFalse);
        expect(s.soberPartner, isFalse);
        expect(s.standardLabel, 'Step 1 of 4');
        expect(s.standardProgress, 0.25);
      },
    );

    blocTest<CheckInCubit, CheckInState>(
      'sobriety cards toggle',
      build: CheckInCubit.new,
      act: (final cubit) => cubit
        ..soberYouTap()
        ..soberPartnerTap()
        ..soberPartnerTap(),
      verify: (final cubit) {
        expect(cubit.state.soberYou, isTrue);
        expect(cubit.state.soberPartner, isFalse);
      },
    );

    blocTest<CheckInCubit, CheckInState>(
      "can't advance with neither sobriety tap",
      build: CheckInCubit.new,
      act: (final cubit) => cubit.standardStep1Continue(),
      expect: () => const <CheckInState>[],
    );

    blocTest<CheckInCubit, CheckInState>(
      "can't advance with only your own tap",
      build: CheckInCubit.new,
      seed: () => const CheckInState(soberYou: true),
      act: (final cubit) => cubit.standardStep1Continue(),
      expect: () => const <CheckInState>[],
    );

    blocTest<CheckInCubit, CheckInState>(
      "can't advance with only your partner's tap",
      build: CheckInCubit.new,
      seed: () => const CheckInState(soberPartner: true),
      act: (final cubit) => cubit.standardStep1Continue(),
      expect: () => const <CheckInState>[],
    );

    blocTest<CheckInCubit, CheckInState>(
      'advances through steps 2, 3, 4',
      build: CheckInCubit.new,
      seed: () => const CheckInState(
        standardOpen: true,
        soberYou: true,
        soberPartner: true,
      ),
      act: (final cubit) => cubit
        ..standardStep1Continue()
        ..standardStep2Next()
        ..standardStep3Next(),
      verify: (final cubit) {
        expect(cubit.state.standardStep, 4);
        expect(cubit.state.standardLabel, 'Step 4 of 4');
        expect(cubit.state.standardProgress, 1);
      },
    );

    blocTest<CheckInCubit, CheckInState>(
      'back floors at step 1',
      build: CheckInCubit.new,
      seed: () => const CheckInState(standardOpen: true, standardStep: 2),
      act: (final cubit) => cubit
        ..standardBack()
        ..standardBack(),
      verify: (final cubit) => expect(cubit.state.standardStep, 1),
    );

    blocTest<CheckInCubit, CheckInState>(
      'closeStandard resets the flow',
      build: CheckInCubit.new,
      seed: () => const CheckInState(
        standardOpen: true,
        standardStep: 3,
        soberYou: true,
        soberPartner: true,
      ),
      act: (final cubit) => cubit.closeStandard(),
      verify: (final cubit) {
        expect(cubit.state.standardOpen, isFalse);
        expect(cubit.state.standardStep, 1);
        expect(cubit.state.soberYou, isFalse);
        expect(cubit.state.soberPartner, isFalse);
      },
    );

    test('beginStandard resets the flow and returns the session kind', () {
      final cubit = CheckInCubit()
        ..startStandard()
        ..soberYouTap()
        ..soberPartnerTap()
        ..standardStep1Continue()
        ..standardStep2Next()
        ..standardStep3Next();
      final kind = cubit.beginStandard();
      expect(kind, 'Standard · check-in done in 1m 40s');
      expect(cubit.state.standardOpen, isFalse);
      expect(cubit.state.standardStep, 1);
      expect(cubit.state.soberYou, isFalse);
      expect(cubit.state.soberPartner, isFalse);
    });
  });

  group('full check-in (6 steps)', () {
    blocTest<CheckInCubit, CheckInState>(
      'startFull opens at step 1 with fresh attestations and no feeling',
      build: CheckInCubit.new,
      seed: () => const CheckInState(
        fullSoberYou: true,
        fullSoberPartner: true,
        feeling: Feeling.excited,
        fullStep: 4,
      ),
      act: (final cubit) => cubit.startFull(),
      verify: (final cubit) {
        final s = cubit.state;
        expect(s.fullOpen, isTrue);
        expect(s.fullStep, 1);
        expect(s.fullSoberYou, isFalse);
        expect(s.fullSoberPartner, isFalse);
        expect(s.feeling, Feeling.none);
        expect(s.fullLabel, 'Step 1 of 6');
        expect(s.fullProgress, closeTo(1 / 6, 1e-12));
      },
    );

    blocTest<CheckInCubit, CheckInState>(
      "step 1 can't advance without both sobriety taps",
      build: CheckInCubit.new,
      seed: () => const CheckInState(fullOpen: true, fullSoberYou: true),
      act: (final cubit) => cubit.fullStep1Continue(),
      expect: () => const <CheckInState>[],
    );

    blocTest<CheckInCubit, CheckInState>(
      'step 1 advances with both taps',
      build: CheckInCubit.new,
      seed: () => const CheckInState(
        fullOpen: true,
        fullSoberYou: true,
        fullSoberPartner: true,
      ),
      act: (final cubit) => cubit.fullStep1Continue(),
      verify: (final cubit) => expect(cubit.state.fullStep, 2),
    );

    blocTest<CheckInCubit, CheckInState>(
      "step 2 can't advance without a feeling",
      build: CheckInCubit.new,
      seed: () => const CheckInState(fullOpen: true, fullStep: 2),
      act: (final cubit) => cubit.fullStep2Continue(),
      expect: () => const <CheckInState>[],
    );

    blocTest<CheckInCubit, CheckInState>(
      'a feeling is single-select and unlocks step 3',
      build: CheckInCubit.new,
      seed: () => const CheckInState(fullOpen: true, fullStep: 2),
      act: (final cubit) => cubit
        ..feelingTap(Feeling.excited)
        ..feelingTap(Feeling.nervous)
        ..fullStep2Continue(),
      verify: (final cubit) {
        expect(cubit.state.feeling, Feeling.nervous);
        expect(cubit.state.fullStep, 3);
      },
    );

    blocTest<CheckInCubit, CheckInState>(
      'steps 3–6 advance and back floors at 1',
      build: CheckInCubit.new,
      seed: () => const CheckInState(fullOpen: true, fullStep: 3),
      act: (final cubit) => cubit
        ..fullStep3Next()
        ..fullStep4Next()
        ..fullStep5Next()
        ..fullBack(),
      verify: (final cubit) {
        expect(cubit.state.fullStep, 5);
        expect(cubit.state.fullLabel, 'Step 5 of 6');
      },
    );

    test('beginFull resets the flow and returns the session kind', () {
      final cubit = CheckInCubit()
        ..startFull()
        ..fullSoberYouTap()
        ..fullSoberPartnerTap()
        ..fullStep1Continue()
        ..feelingTap(Feeling.comfortable)
        ..fullStep2Continue()
        ..fullStep3Next()
        ..fullStep4Next()
        ..fullStep5Next();
      final kind = cubit.beginFull();
      expect(kind, 'Full check-in · everything green');
      expect(cubit.state.fullOpen, isFalse);
      expect(cubit.state.fullStep, 1);
      expect(cubit.state.fullSoberYou, isFalse);
      expect(cubit.state.fullSoberPartner, isFalse);
      expect(cubit.state.feeling, Feeling.none);
    });
  });

  group('prepped consent', () {
    blocTest<CheckInCubit, CheckInState>(
      'savePreppedConsent closes both flows, resets them, and keeps the prep',
      build: CheckInCubit.new,
      seed: () => const CheckInState(
        standardOpen: true,
        standardStep: 4,
        soberYou: true,
        soberPartner: true,
        feeling: Feeling.excited,
      ),
      act: (final cubit) => cubit.savePreppedConsent(),
      verify: (final cubit) {
        final s = cubit.state;
        expect(s.standardOpen, isFalse);
        expect(s.fullOpen, isFalse);
        expect(s.standardStep, 1);
        expect(s.fullStep, 1);
        expect(s.soberYou, isFalse);
        expect(s.soberPartner, isFalse);
        expect(s.fullSoberYou, isFalse);
        expect(s.fullSoberPartner, isFalse);
        expect(s.feeling, Feeling.none);
        expect(s.preppedConsentSaved, isTrue);
      },
    );

    blocTest<CheckInCubit, CheckInState>(
      'beginPreppedConsent opens the fresh re-sign confirmation',
      build: CheckInCubit.new,
      seed: () => const CheckInState(preppedConsentSaved: true),
      act: (final cubit) => cubit.beginPreppedConsent(),
      verify: (final cubit) {
        expect(cubit.state.freshSignOpen, isTrue);
        expect(cubit.state.preppedConsentSaved, isTrue);
      },
    );

    test('freshSign consumes the prep and returns the prepped kind', () {
      final cubit = CheckInCubit()
        ..savePreppedConsent()
        ..beginPreppedConsent();
      final kind = cubit.freshSign();
      expect(kind, 'Prepped earlier · re-signed just now');
      expect(cubit.state.freshSignOpen, isFalse);
      expect(cubit.state.preppedConsentSaved, isFalse);
    });

    blocTest<CheckInCubit, CheckInState>(
      'notTonight discards the prep without starting anything',
      build: CheckInCubit.new,
      seed: () =>
          const CheckInState(preppedConsentSaved: true, freshSignOpen: true),
      act: (final cubit) => cubit.notTonight(),
      verify: (final cubit) {
        expect(cubit.state.freshSignOpen, isFalse);
        expect(cubit.state.preppedConsentSaved, isFalse);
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
