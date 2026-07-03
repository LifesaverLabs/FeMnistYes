// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:saferyes/features/morning_after/cubit/morning_after_copy.dart';
import 'package:saferyes/features/morning_after/cubit/morning_after_cubit.dart';
import 'package:saferyes/features/morning_after/cubit/morning_after_state.dart';

void main() {
  group('form and routing', () {
    blocTest<MorningAfterCubit, MorningAfterState>(
      'open shows the form',
      build: MorningAfterCubit.new,
      act: (final cubit) => cubit.open(),
      verify: (final cubit) {
        expect(cubit.state.isOpen, isTrue);
        expect(cubit.state.view, MorningAfterView.form);
      },
    );

    blocTest<MorningAfterCubit, MorningAfterState>(
      'submit is blocked with no answers',
      build: MorningAfterCubit.new,
      act: (final cubit) => cubit.submit(),
      expect: () => const <MorningAfterState>[],
    );

    blocTest<MorningAfterCubit, MorningAfterState>(
      'submit is blocked with only the rating answered',
      build: MorningAfterCubit.new,
      seed: () => const MorningAfterState(rate: MorningAfterRating.good),
      act: (final cubit) => cubit.submit(),
      expect: () => const <MorningAfterState>[],
    );

    blocTest<MorningAfterCubit, MorningAfterState>(
      'submit is blocked with only the pressure answered',
      build: MorningAfterCubit.new,
      seed: () => const MorningAfterState(pressure: MorningAfterPressure.none),
      act: (final cubit) => cubit.submit(),
      expect: () => const <MorningAfterState>[],
    );

    blocTest<MorningAfterCubit, MorningAfterState>(
      "pressure 'None' routes to done",
      build: MorningAfterCubit.new,
      act: (final cubit) => cubit
        ..rateTap(MorningAfterRating.wonderful)
        ..pressureTap(MorningAfterPressure.none)
        ..submit(),
      verify: (final cubit) => expect(cubit.state.view, MorningAfterView.done),
    );

    blocTest<MorningAfterCubit, MorningAfterState>(
      "pressure 'Some' routes to support",
      build: MorningAfterCubit.new,
      act: (final cubit) => cubit
        ..rateTap(MorningAfterRating.wonderful)
        ..pressureTap(MorningAfterPressure.some)
        ..submit(),
      verify: (final cubit) => expect(cubit.state.view, MorningAfterView.support),
    );

    blocTest<MorningAfterCubit, MorningAfterState>(
      'done resets the form but keeps the sealed record flag',
      build: MorningAfterCubit.new,
      seed: () => const MorningAfterState(
        isOpen: true,
        view: MorningAfterView.done,
        rate: MorningAfterRating.notRight,
        pressure: MorningAfterPressure.some,
        overrideGrade: 'B',
        overrideOpen: true,
        recordSaved: true,
      ),
      act: (final cubit) => cubit.done(),
      verify: (final cubit) {
        final s = cubit.state;
        expect(s.isOpen, isFalse);
        expect(s.view, MorningAfterView.form);
        expect(s.rate, MorningAfterRating.unanswered);
        expect(s.pressure, MorningAfterPressure.unanswered);
        expect(s.overrideGrade, '');
        expect(s.overrideOpen, isFalse);
        expect(s.recordSaved, isTrue);
      },
    );
  });

  group('grade and done copy', () {
    test('grade map and tones', () {
      expect(const MorningAfterState(rate: MorningAfterRating.wonderful).grade, 'A+');
      expect(
        const MorningAfterState(rate: MorningAfterRating.wonderful).gradeTone,
        MorningAfterGradeTone.best,
      );
      expect(const MorningAfterState(rate: MorningAfterRating.good).grade, 'A');
      expect(
        const MorningAfterState(rate: MorningAfterRating.good).gradeTone,
        MorningAfterGradeTone.good,
      );
      expect(const MorningAfterState(rate: MorningAfterRating.notRight).grade, 'B−');
      expect(
        const MorningAfterState(rate: MorningAfterRating.notRight).gradeTone,
        MorningAfterGradeTone.caution,
      );
      expect(const MorningAfterState().grade, 'A');
    });

    test('done title', () {
      expect(
        const MorningAfterState(rate: MorningAfterRating.notRight).doneTitle,
        'Logged — thanks for being honest',
      );
      expect(
        const MorningAfterState(rate: MorningAfterRating.good).doneTitle,
        'Logged — all clear',
      );
      expect(
        const MorningAfterState(rate: MorningAfterRating.wonderful).doneTitle,
        'Logged — all clear',
      );
    });

    test('done sub (verbatim branches)', () {
      expect(
        const MorningAfterState(rate: MorningAfterRating.notRight).doneSub,
        '“Not right” caps last night at B− before session cues — yellows or '
        'a red pull it lower. Honest scores keep the whole system honest.',
      );
      expect(
        const MorningAfterState(rate: MorningAfterRating.good).doneSub,
        "A solid A. Last night's score blends your check-in, the session "
        'cues, and both morning answers.',
      );
      expect(
        const MorningAfterState(rate: MorningAfterRating.wonderful).doneSub,
        "Last night's score blends your check-in, the session itself, and "
        "both morning answers. It's in your journal now.",
      );
    });
  });

  group('grade override', () {
    test('override options are the six picker grades', () {
      expect(overrideGradeOptions, ['A+', 'A', 'B+', 'B', 'B−', 'C']);
    });

    blocTest<MorningAfterCubit, MorningAfterState>(
      'override toggle expands and collapses the picker',
      build: MorningAfterCubit.new,
      act: (final cubit) => cubit
        ..toggleOverride()
        ..toggleOverride(),
      verify: (final cubit) => expect(cubit.state.overrideOpen, isFalse),
    );

    blocTest<MorningAfterCubit, MorningAfterState>(
      'a manual grade overrides the computed one',
      build: MorningAfterCubit.new,
      seed: () => const MorningAfterState(rate: MorningAfterRating.wonderful),
      act: (final cubit) => cubit.overrideSelect('C'),
      verify: (final cubit) {
        expect(cubit.state.grade, 'C');
        expect(cubit.state.gradeTone, MorningAfterGradeTone.caution);
        expect(cubit.state.overrideLogged, isTrue);
      },
    );

    blocTest<MorningAfterCubit, MorningAfterState>(
      "an 'A+' override reads as the best tone",
      build: MorningAfterCubit.new,
      seed: () => const MorningAfterState(rate: MorningAfterRating.notRight),
      act: (final cubit) => cubit.overrideSelect('A+'),
      verify: (final cubit) => expect(cubit.state.gradeTone, MorningAfterGradeTone.best),
    );
  });

  group('support screens', () {
    blocTest<MorningAfterCubit, MorningAfterState>(
      'support navigation and back',
      build: MorningAfterCubit.new,
      act: (final cubit) => cubit
        ..supportGo(MorningAfterSupport.counselor)
        ..supportBack()
        ..supportGo(MorningAfterSupport.survivor),
      verify: (final cubit) => expect(cubit.state.support, MorningAfterSupport.survivor),
    );

    blocTest<MorningAfterCubit, MorningAfterState>(
      'sealing the record saves AND returns to the support hub',
      build: MorningAfterCubit.new,
      act: (final cubit) => cubit
        ..supportGo(MorningAfterSupport.record)
        ..recordSave(),
      verify: (final cubit) {
        expect(cubit.state.recordSaved, isTrue);
        expect(cubit.state.support, MorningAfterSupport.none);
      },
    );

    blocTest<MorningAfterCubit, MorningAfterState>(
      'precomposing the 911 text sets the request flag',
      build: MorningAfterCubit.new,
      act: (final cubit) => cubit
        ..supportGo(MorningAfterSupport.police)
        ..policeRequest(),
      verify: (final cubit) {
        expect(cubit.state.policeRequested, isTrue);
        expect(cubit.state.support, MorningAfterSupport.police);
      },
    );

    blocTest<MorningAfterCubit, MorningAfterState>(
      'the survivor opt-in sets the request flag',
      build: MorningAfterCubit.new,
      act: (final cubit) => cubit
        ..supportGo(MorningAfterSupport.survivor)
        ..survivorOptIn(),
      verify: (final cubit) => expect(cubit.state.survivorRequested, isTrue),
    );

    test('the survivor path exposes the Project Callisto URL', () {
      expect(callistoUrl, 'https://www.projectcallisto.org');
    });

    test('record card copy (verbatim)', () {
      expect(recordSavedTitle, 'Recorded and sealed');
      expect(
        recordSavedSub,
        'Kept in your record · Jun 22 · yours to use later',
      );
      expect(recordUnsavedTitle, 'Just record it for now');
      expect(
        recordUnsavedSub,
        'Sealed, timestamped, yours to use later — or never',
      );
    });
  });
}
