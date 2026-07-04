// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:saferyes/features/safety/cubit/training_cubit.dart';

void main() {
  group('cooling-down training (spec 07 §4.15)', () {
    test('initial: intro, step 1, no breaths', () {
      final s = TrainingCubit().state;
      expect(s.mode, TrainingMode.intro);
      expect(s.step, 1);
      expect(s.breaths, 0);
      expect(s.isIntro, isTrue);
    });

    blocTest<TrainingCubit, TrainingState>(
      'start begins the walk-through at step 1',
      build: TrainingCubit.new,
      act: (final c) => c.start(),
      verify: (final c) {
        expect(c.state.mode, TrainingMode.walk);
        expect(c.state.step, 1);
        expect(c.state.breaths, 0);
        expect(c.state.stepTitle, 'Stop');
        expect(c.state.stepLabel, 'Step 1 of 4');
        expect(c.state.modeLabel, 'Watch how it works');
        expect(c.state.buttonLabel, 'Next');
      },
    );

    test('walk texts are verbatim per step', () {
      final cubit = TrainingCubit()..start();
      expect(
        cubit.state.stepText,
        '“Yellow heard. Everything pauses. Hands to yourselves — nobody '
        'moves for three seconds.”',
      );
      cubit.next();
      expect(cubit.state.stepTitle, 'Separate');
      expect(
        cubit.state.stepText,
        '“Step back — just a few paces, enough to breathe your own air. '
        'Get dressed. No arguing on the way.”',
      );
      cubit.next();
      expect(cubit.state.stepTitle, 'Settle');
      expect(
        cubit.state.stepText,
        '“Sit down where you are — cross-legged works. Slow breaths. Let '
        'the heat drain away; the next talk needs cool heads, not hot '
        'ones.”',
      );
      cubit.next();
      expect(cubit.state.stepTitle, 'Talk');
      expect(
        cubit.state.stepText,
        '“When you’re both breathing slow, talk — one voice at a time, no '
        'touching yet. Take all the time you need.”',
      );
      expect(cubit.state.buttonLabel, 'Now drill it — for real');
    });

    test('walk has no breath gate — every step is ready', () {
      final cubit = TrainingCubit()..start();
      for (var i = 0; i < 3; i++) {
        expect(cubit.state.ready, isTrue);
        cubit.next();
      }
      expect(cubit.state.ready, isTrue);
    });

    blocTest<TrainingCubit, TrainingState>(
      'end of walk flips into the drill at step 1',
      build: TrainingCubit.new,
      act: (final c) {
        c.start();
        for (var i = 0; i < 4; i++) {
          c.next();
        }
      },
      verify: (final c) {
        expect(c.state.mode, TrainingMode.drill);
        expect(c.state.step, 1);
        expect(c.state.breaths, 0);
        expect(c.state.modeLabel, 'Drill — do it for real');
        expect(c.state.buttonLabel, 'Done — next');
        expect(
          c.state.stepText,
          'Freeze where you are. Count three seconds out loud, together.',
        );
      },
    );

    test('drill texts are verbatim per step', () {
      final cubit = TrainingCubit()..start();
      for (var i = 0; i < 4; i++) {
        cubit.next();
      }
      cubit.next();
      expect(
        cubit.state.stepText,
        'Actually move — a few paces back, close enough to stay kind, far '
        'enough to think. Get dressed.',
      );
      cubit.next();
      expect(
        cubit.state.stepText,
        'Sit — cross-legged or however’s comfortable. Tap the button on '
        'each slow breath. Five, together.',
      );
    });

    group('breath gate at drill step 3', () {
      TrainingCubit atDrillStep3() {
        final cubit = TrainingCubit()..start();
        for (var i = 0; i < 6; i++) {
          cubit.next(); // walk 1→4, into drill, drill 1→3
        }
        return cubit;
      }

      test('blocked until 5 taps', () {
        final cubit = atDrillStep3();
        expect(cubit.state.isBreathStep, isTrue);
        expect(cubit.state.ready, isFalse);
        expect(cubit.state.breathLabel, 'Breath 0 of 5');

        for (var i = 1; i <= 4; i++) {
          expect(cubit.next(), isFalse);
          expect(cubit.state.step, 3, reason: 'still gated at $i breaths');
          cubit.breathTap();
        }
        expect(cubit.state.breaths, 4);
        expect(cubit.state.breathLabel, 'Breath 4 of 5');
        expect(cubit.state.ready, isFalse);

        cubit.breathTap();
        expect(cubit.state.breaths, 5);
        expect(cubit.state.breathLabel, 'Five slow breaths — done');
        expect(cubit.state.ready, isTrue);
        cubit.next();
        expect(cubit.state.step, 4);
      });

      test('breath counter caps at 5', () {
        final cubit = atDrillStep3();
        for (var i = 0; i < 8; i++) {
          cubit.breathTap();
        }
        expect(cubit.state.breaths, 5);
      });
    });

    test('end of drill → done + drillCompleted outcome for BondCubit', () {
      var completions = 0;
      final cubit = TrainingCubit(onDrillComplete: () => completions++)
        ..start();
      for (var i = 0; i < 6; i++) {
        cubit.next();
      }
      for (var i = 0; i < 5; i++) {
        cubit.breathTap();
      }
      cubit.next(); // → drill step 4
      expect(cubit.state.buttonLabel, 'We talked — drill complete');
      expect(completions, 0);
      final completed = cubit.next();
      expect(completed, isTrue);
      expect(cubit.state.mode, TrainingMode.done);
      expect(cubit.state.isDone, isTrue);
      expect(completions, 1);
      // No further completions once done.
      expect(cubit.next(), isFalse);
      expect(completions, 1);
    });

    blocTest<TrainingCubit, TrainingState>(
      'reset returns to the intro',
      build: TrainingCubit.new,
      act: (final c) {
        c.start();
        c.next();
        c.reset();
      },
      verify: (final c) {
        expect(c.state.mode, TrainingMode.intro);
        expect(c.state.step, 1);
        expect(c.state.breaths, 0);
      },
    );

    test('next in intro/done modes is a no-op', () {
      final cubit = TrainingCubit();
      expect(cubit.next(), isFalse);
      expect(cubit.state.mode, TrainingMode.intro);
    });
  });
}
