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
        expect(cubit.state.view, MaView.form);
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
      seed: () => const MorningAfterState(rate: MaRate.good),
      act: (final cubit) => cubit.submit(),
      expect: () => const <MorningAfterState>[],
    );

    blocTest<MorningAfterCubit, MorningAfterState>(
      'submit is blocked with only the pressure answered',
      build: MorningAfterCubit.new,
      seed: () => const MorningAfterState(pressure: MaPressure.none),
      act: (final cubit) => cubit.submit(),
      expect: () => const <MorningAfterState>[],
    );

    blocTest<MorningAfterCubit, MorningAfterState>(
      "pressure 'None' routes to done",
      build: MorningAfterCubit.new,
      act: (final cubit) => cubit
        ..rateTap(MaRate.wonderful)
        ..pressureTap(MaPressure.none)
        ..submit(),
      verify: (final cubit) => expect(cubit.state.view, MaView.done),
    );

    blocTest<MorningAfterCubit, MorningAfterState>(
      "pressure 'Some' routes to support",
      build: MorningAfterCubit.new,
      act: (final cubit) => cubit
        ..rateTap(MaRate.wonderful)
        ..pressureTap(MaPressure.some)
        ..submit(),
      verify: (final cubit) => expect(cubit.state.view, MaView.support),
    );

    blocTest<MorningAfterCubit, MorningAfterState>(
      'done resets the form but keeps the sealed record flag',
      build: MorningAfterCubit.new,
      seed: () => const MorningAfterState(
        isOpen: true,
        view: MaView.done,
        rate: MaRate.notRight,
        pressure: MaPressure.some,
        overrideGrade: 'B',
        overrideOpen: true,
        recordSaved: true,
      ),
      act: (final cubit) => cubit.done(),
      verify: (final cubit) {
        final s = cubit.state;
        expect(s.isOpen, isFalse);
        expect(s.view, MaView.form);
        expect(s.rate, MaRate.unanswered);
        expect(s.pressure, MaPressure.unanswered);
        expect(s.overrideGrade, '');
        expect(s.overrideOpen, isFalse);
        expect(s.recordSaved, isTrue);
      },
    );
  });

  group('grade and done copy', () {
    test('grade map and tones', () {
      expect(const MorningAfterState(rate: MaRate.wonderful).grade, 'A+');
      expect(
        const MorningAfterState(rate: MaRate.wonderful).gradeTone,
        MaGradeTone.best,
      );
      expect(const MorningAfterState(rate: MaRate.good).grade, 'A');
      expect(
        const MorningAfterState(rate: MaRate.good).gradeTone,
        MaGradeTone.good,
      );
      expect(const MorningAfterState(rate: MaRate.notRight).grade, 'B−');
      expect(
        const MorningAfterState(rate: MaRate.notRight).gradeTone,
        MaGradeTone.caution,
      );
      expect(const MorningAfterState().grade, 'A');
    });

    test('done title', () {
      expect(
        const MorningAfterState(rate: MaRate.notRight).doneTitle,
        'Logged — thanks for being honest',
      );
      expect(
        const MorningAfterState(rate: MaRate.good).doneTitle,
        'Logged — all clear',
      );
      expect(
        const MorningAfterState(rate: MaRate.wonderful).doneTitle,
        'Logged — all clear',
      );
    });

    test('done sub (verbatim branches)', () {
      expect(
        const MorningAfterState(rate: MaRate.notRight).doneSub,
        '“Not right” caps last night at B− before session cues — yellows or '
        'a red pull it lower. Honest scores keep the whole system honest.',
      );
      expect(
        const MorningAfterState(rate: MaRate.good).doneSub,
        "A solid A. Last night's score blends your check-in, the session "
        'cues, and both morning answers.',
      );
      expect(
        const MorningAfterState(rate: MaRate.wonderful).doneSub,
        "Last night's score blends your check-in, the session itself, and "
        "both morning answers. It's in your journal now.",
      );
    });
  });

  group('grade override', () {
    test('override options are the six picker grades', () {
      expect(maOverrideGrades, ['A+', 'A', 'B+', 'B', 'B−', 'C']);
    });

    blocTest<MorningAfterCubit, MorningAfterState>(
      'override toggle expands and collapses the picker',
      build: MorningAfterCubit.new,
      act: (final cubit) => cubit
        ..overrideToggle()
        ..overrideToggle(),
      verify: (final cubit) => expect(cubit.state.overrideOpen, isFalse),
    );

    blocTest<MorningAfterCubit, MorningAfterState>(
      'a manual grade overrides the computed one',
      build: MorningAfterCubit.new,
      seed: () => const MorningAfterState(rate: MaRate.wonderful),
      act: (final cubit) => cubit.overrideSelect('C'),
      verify: (final cubit) {
        expect(cubit.state.grade, 'C');
        expect(cubit.state.gradeTone, MaGradeTone.caution);
        expect(cubit.state.overrideLogged, isTrue);
      },
    );

    blocTest<MorningAfterCubit, MorningAfterState>(
      "an 'A+' override reads as the best tone",
      build: MorningAfterCubit.new,
      seed: () => const MorningAfterState(rate: MaRate.notRight),
      act: (final cubit) => cubit.overrideSelect('A+'),
      verify: (final cubit) => expect(cubit.state.gradeTone, MaGradeTone.best),
    );
  });

  group('support screens', () {
    blocTest<MorningAfterCubit, MorningAfterState>(
      'support navigation and back',
      build: MorningAfterCubit.new,
      act: (final cubit) => cubit
        ..supportGo(MaSupport.counselor)
        ..supportBack()
        ..supportGo(MaSupport.survivor),
      verify: (final cubit) => expect(cubit.state.support, MaSupport.survivor),
    );

    blocTest<MorningAfterCubit, MorningAfterState>(
      'sealing the record saves AND returns to the support hub',
      build: MorningAfterCubit.new,
      act: (final cubit) => cubit
        ..supportGo(MaSupport.record)
        ..recordSave(),
      verify: (final cubit) {
        expect(cubit.state.recordSaved, isTrue);
        expect(cubit.state.support, MaSupport.none);
      },
    );

    blocTest<MorningAfterCubit, MorningAfterState>(
      'precomposing the 911 text sets the request flag',
      build: MorningAfterCubit.new,
      act: (final cubit) => cubit
        ..supportGo(MaSupport.police)
        ..policeRequest(),
      verify: (final cubit) {
        expect(cubit.state.policeRequested, isTrue);
        expect(cubit.state.support, MaSupport.police);
      },
    );

    blocTest<MorningAfterCubit, MorningAfterState>(
      'the survivor opt-in sets the request flag',
      build: MorningAfterCubit.new,
      act: (final cubit) => cubit
        ..supportGo(MaSupport.survivor)
        ..survivorOptIn(),
      verify: (final cubit) => expect(cubit.state.survivorRequested, isTrue),
    );

    test('the survivor path exposes the Project Callisto URL', () {
      expect(callistoUrl, 'https://www.projectcallisto.org');
    });

    test('record card copy (verbatim)', () {
      expect(maRecordSavedTitle, 'Recorded and sealed');
      expect(
        maRecordSavedSub,
        'Kept in your record · Jun 22 · yours to use later',
      );
      expect(maRecordUnsavedTitle, 'Just record it for now');
      expect(
        maRecordUnsavedSub,
        'Sealed, timestamped, yours to use later — or never',
      );
    });
  });
}
