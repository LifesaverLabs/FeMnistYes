// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:saferyes/features/consent_pulse/cubit/consent_pulse_copy.dart';
import 'package:saferyes/features/consent_pulse/cubit/consent_pulse_cubit.dart';

void main() {
  group('ConsentPulseCubit (spec 07 §1.1/§4.9)', () {
    test('initial state: on, every 5 minutes, calm', () {
      final ConsentPulseCubit cubit = ConsentPulseCubit();
      addTearDown(cubit.close);
      expect(
        cubit.state,
        const ConsentPulseState(on: true, intervalMin: 5, stage: 0),
      );
    });

    blocTest<ConsentPulseCubit, ConsentPulseState>(
      'toggle turns the default-on pulse off, then back on',
      build: ConsentPulseCubit.new,
      act: (final c) => c
        ..toggle()
        ..toggle(),
      expect: () => <ConsentPulseState>[
        const ConsentPulseState(on: false, intervalMin: 5, stage: 0),
        const ConsentPulseState(on: true, intervalMin: 5, stage: 0),
      ],
    );

    blocTest<ConsentPulseCubit, ConsentPulseState>(
      'cycleInterval walks 5 → 10 → 3 → 5',
      build: ConsentPulseCubit.new,
      act: (final c) => c
        ..cycleInterval()
        ..cycleInterval()
        ..cycleInterval(),
      expect: () => <ConsentPulseState>[
        const ConsentPulseState(on: true, intervalMin: 10, stage: 0),
        const ConsentPulseState(on: true, intervalMin: 3, stage: 0),
        const ConsentPulseState(on: true, intervalMin: 5, stage: 0),
      ],
    );

    blocTest<ConsentPulseCubit, ConsentPulseState>(
      'nudge marks a pending nudge; a green resets it',
      build: ConsentPulseCubit.new,
      act: (final c) => c
        ..nudge()
        ..resetOnGreen(),
      expect: () => <ConsentPulseState>[
        const ConsentPulseState(on: true, intervalMin: 5, stage: 1),
        const ConsentPulseState(on: true, intervalMin: 5, stage: 0),
      ],
    );

    blocTest<ConsentPulseCubit, ConsentPulseState>(
      'resetOnGreen while already calm still reports calm',
      build: ConsentPulseCubit.new,
      act: (final c) => c.resetOnGreen(),
      verify: (final c) => expect(c.state.stage, 0),
    );

    blocTest<ConsentPulseCubit, ConsentPulseState>(
      'toggling off does not disturb interval or stage',
      build: ConsentPulseCubit.new,
      act: (final c) => c
        ..cycleInterval() // → 10
        ..nudge()
        ..toggle(),
      verify: (final c) {
        expect(c.state.on, isFalse);
        expect(c.state.intervalMin, 10);
        expect(c.state.stage, 1);
      },
    );
  });

  group('copy is verbatim (spec 07 §4.9)', () {
    test('in-session card', () {
      expect(ConsentPulseCopy.nudgedTitle, 'A gentle nudge');
      expect(
        ConsentPulseCopy.nudgedSub,
        'One soft buzz on your phone. Say “Yes, yes” if you’re into it — '
        'nothing happens if you don’t.',
      );
      expect(ConsentPulseCopy.calmTitle, 'Consent pulse · on');
      expect(
        consentPulseCalmSub(5),
        'A soft nudge every 5 min. Say “Yes, yes” anytime to lift the score.',
      );
    });

    test('settings row and toggle subs', () {
      expect(
        consentPulseRowSubOn(3),
        'On · gentle “Yes, yes” nudge every 3 min',
      );
      expect(ConsentPulseCopy.rowSubOff, 'Off · optional enthusiasm nudge');
      expect(consentPulseToggleSubOn(10), 'On — a soft nudge every 10 min');
      expect(
        ConsentPulseCopy.toggleSubOff,
        'Off — turn on when you both want it',
      );
    });
  });
}
