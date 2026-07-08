// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:saferyes/core/util/clock.dart';
import 'package:saferyes/domain/common.dart';
import 'package:saferyes/features/session/cubit/session_copy.dart';
import 'package:saferyes/features/session/cubit/session_cubit.dart';

void main() {
  final DateTime t0 = DateTime(2026, 7, 3, 22);
  final SessionState idle = SessionState.initial(t0);

  late FixedClock clock;

  setUp(() {
    clock = FixedClock(t0);
  });

  SessionCubit build() => SessionCubit(clock: clock, tickerEnabled: false);

  group('session start (spec 07 §4.2/§4.8)', () {
    blocTest<SessionCubit, SessionState>(
      'startQuick activates a session with the verbatim kind',
      build: build,
      act: (final c) => c.startQuick(),
      expect: () => <SessionState>[
        idle.copyWith(active: true, sessionKind: 'Quick start'),
      ],
    );

    blocTest<SessionCubit, SessionState>(
      'startStandard uses the verbatim middot kind string',
      build: build,
      act: (final c) => c.startStandard(),
      expect: () => <SessionState>[
        idle.copyWith(
          active: true,
          sessionKind: 'Standard · check-in done in 1m 40s',
        ),
      ],
    );

    blocTest<SessionCubit, SessionState>(
      'startFull uses the verbatim kind string',
      build: build,
      act: (final c) => c.startFull(),
      expect: () => <SessionState>[
        idle.copyWith(
          active: true,
          sessionKind: 'Full check-in · everything green',
        ),
      ],
    );

    blocTest<SessionCubit, SessionState>(
      'startPrepped uses the verbatim kind string',
      build: build,
      act: (final c) => c.startPrepped(),
      expect: () => <SessionState>[
        idle.copyWith(
          active: true,
          sessionKind: 'Prepped earlier · re-signed just now',
        ),
      ],
    );

    test('kind constants match the spec verbatim', () {
      expect(SessionCopy.kindQuick, 'Quick start');
      expect(SessionCopy.kindStandard, 'Standard · check-in done in 1m 40s');
      expect(SessionCopy.kindFull, 'Full check-in · everything green');
      expect(SessionCopy.kindPrepped, 'Prepped earlier · re-signed just now');
    });

    blocTest<SessionCubit, SessionState>(
      'starting with the safety timer disabled does not arm it',
      build: build,
      act: (final c) => c.startQuick(),
      verify: (final c) {
        expect(c.state.safetyTimerPhase, isNull);
        expect(c.state.safetyTimerEndAt, isNull);
      },
    );

    blocTest<SessionCubit, SessionState>(
      'starting with the safety timer enabled arms run for stDurationMin',
      build: build,
      seed: () => idle.copyWith(safetyTimerEnabled: true),
      act: (final c) => c.startQuick(),
      expect: () => <SessionState>[
        idle.copyWith(
          safetyTimerEnabled: true,
          active: true,
          sessionKind: 'Quick start',
          safetyTimerPhase: SafetyTimerPhase.run,
          safetyTimerEndAt: t0.add(const Duration(minutes: 120)),
          safetyTimerGraceAt: null,
          now: t0,
        ),
      ],
    );

    blocTest<SessionCubit, SessionState>(
      'pickDuration(60) arms a 1-hour run on start',
      build: build,
      seed: () => idle.copyWith(safetyTimerEnabled: true),
      act: (final c) => c
        ..pickDuration(60)
        ..startStandard(),
      verify: (final c) {
        expect(c.state.safetyTimerPhase, SafetyTimerPhase.run);
        expect(c.state.safetyTimerEndAt, t0.add(const Duration(minutes: 60)));
      },
    );

    blocTest<SessionCubit, SessionState>(
      'togglePractice flips practice mode',
      build: build,
      act: (final c) => c
        ..togglePractice()
        ..togglePractice(),
      expect: () => <SessionState>[
        idle.copyWith(practice: true),
        idle.copyWith(practice: false),
      ],
    );
  });

  group('live grade & safeword events (spec 07 §4.9)', () {
    blocTest<SessionCubit, SessionState>(
      'speakGo raises the grade one step and flashes green',
      build: build,
      act: (final c) => c.speakGo(Speaker.you),
      expect: () => <SessionState>[
        idle.copyWith(gradeIndex: 3, flash: SyFlash.green, flashCount: 1),
      ],
    );

    blocTest<SessionCubit, SessionState>(
      'speakGo caps the grade at 4 (A++)',
      build: build,
      seed: () => idle.copyWith(gradeIndex: 4),
      act: (final c) => c.speakGo(Speaker.you),
      verify: (final c) {
        expect(c.state.gradeIndex, 4);
        expect(c.state.gradeLabel, 'A++');
      },
    );

    blocTest<SessionCubit, SessionState>(
      'speakYellow costs 2 grade steps and opens an owned caution',
      build: build,
      act: (final c) => c.speakYellow(Speaker.partner),
      expect: () => <SessionState>[
        idle.copyWith(
          gradeIndex: 0,
          cautionActive: true,
          cautionBy: Speaker.partner,
          flash: SyFlash.yellow,
          flashCount: 1,
        ),
      ],
    );

    blocTest<SessionCubit, SessionState>(
      'speakYellow clamps at 0 from grade index 1',
      build: build,
      seed: () => idle.copyWith(gradeIndex: 1),
      act: (final c) => c.speakYellow(Speaker.you),
      verify: (final c) => expect(c.state.gradeIndex, 0),
    );

    blocTest<SessionCubit, SessionState>(
      'speakYellow from A++ (4) lands on A (2)',
      build: build,
      seed: () => idle.copyWith(gradeIndex: 4),
      act: (final c) => c.speakYellow(Speaker.you),
      verify: (final c) => expect(c.state.gradeIndex, 2),
    );

    blocTest<SessionCubit, SessionState>(
      'the yellow owner lifts their own caution with a green',
      build: build,
      act: (final c) => c
        ..speakYellow(Speaker.you)
        ..speakGo(Speaker.you),
      verify: (final c) {
        expect(c.state.cautionActive, isFalse);
        expect(c.state.cautionBy, isNull);
        expect(c.state.gradeIndex, 1); // 2 → 0 (yellow) → 1 (green).
        expect(c.state.flash, SyFlash.green);
        expect(c.state.flashCount, 2);
        expect(c.state.blockedBy, isNull);
      },
    );

    blocTest<SessionCubit, SessionState>(
      "someone else's green cannot lift the yellow — blocked, attributed to "
      'the attempter, caution intact',
      build: build,
      act: (final c) => c
        ..speakYellow(Speaker.partner)
        ..speakGo(Speaker.you),
      verify: (final c) {
        expect(c.state.cautionActive, isTrue, reason: 'caution is NOT lifted');
        expect(c.state.cautionBy, Speaker.partner, reason: 'owner unchanged');
        expect(c.state.blockedBy, Speaker.you, reason: 'attempter recorded');
        expect(c.state.blockedCount, 1);
        expect(c.state.gradeIndex, 0, reason: 'no grade lift on a block');
        expect(c.state.flash, SyFlash.green, reason: 'flash still fires');
        expect(c.state.flashCount, 2);
      },
    );

    blocTest<SessionCubit, SessionState>(
      'after a blocked attempt the owner can still lift the yellow',
      build: build,
      act: (final c) => c
        ..speakYellow(Speaker.partner)
        ..speakGo(Speaker.you) // blocked
        ..speakGo(Speaker.partner), // owner lifts
      verify: (final c) {
        expect(c.state.cautionActive, isFalse);
        expect(c.state.cautionBy, isNull);
        expect(c.state.blockedBy, isNull, reason: 'success clears blockedBy');
        expect(c.state.blockedCount, 1, reason: 'counter is not reset');
        expect(c.state.gradeIndex, 1);
      },
    );

    blocTest<SessionCubit, SessionState>(
      'a successful green resets the consent-pulse stage to 0',
      build: build,
      seed: () => idle.copyWith(consentPulseStage: 1),
      act: (final c) => c.speakGo(Speaker.you),
      verify: (final c) => expect(c.state.consentPulseStage, 0),
    );

    blocTest<SessionCubit, SessionState>(
      'a blocked green does NOT reset the consent-pulse stage',
      build: build,
      seed: () => idle.copyWith(
        consentPulseStage: 1,
        cautionActive: true,
        cautionBy: Speaker.partner,
      ),
      act: (final c) => c.speakGo(Speaker.you),
      verify: (final c) => expect(c.state.consentPulseStage, 1),
    );

    blocTest<SessionCubit, SessionState>(
      'speakRed halts the session, attributes the stop and flashes red',
      build: build,
      act: (final c) => c.speakRed(Speaker.partner),
      expect: () => <SessionState>[
        idle.copyWith(
          stopped: true,
          stopBy: Speaker.partner,
          flash: SyFlash.red,
          flashCount: 1,
        ),
      ],
      verify: (final c) {
        expect(c.state.live, isFalse);
        expect(c.state.gradeIndex, 2, reason: 'red leaves the grade alone');
      },
    );

    blocTest<SessionCubit, SessionState>(
      'stopByDisplay falls back to partner when unattributed',
      build: build,
      verify: (final c) => expect(c.state.stopByDisplay, Speaker.partner),
    );

    blocTest<SessionCubit, SessionState>(
      'every safeword event increments flashCount',
      build: build,
      act: (final c) => c
        ..speakGo(Speaker.you)
        ..speakYellow(Speaker.you)
        ..speakGo(Speaker.you)
        ..speakRed(Speaker.you),
      verify: (final c) => expect(c.state.flashCount, 4),
    );
  });

  group('silent (tap) steering — actor fixed to you (spec 07 §4.9)', () {
    blocTest<SessionCubit, SessionState>(
      'toggleSilent flips silent mode',
      build: build,
      act: (final c) => c.toggleSilent(),
      expect: () => <SessionState>[idle.copyWith(silent: true)],
    );

    blocTest<SessionCubit, SessionState>(
      'silentYellow opens a caution owned by you',
      build: build,
      act: (final c) => c.silentYellow(),
      verify: (final c) {
        expect(c.state.cautionActive, isTrue);
        expect(c.state.cautionBy, Speaker.you);
        expect(c.state.gradeIndex, 0);
      },
    );

    blocTest<SessionCubit, SessionState>(
      "silentYes against partner's yellow is blocked and attributed to you",
      build: build,
      seed: () => idle.copyWith(
        gradeIndex: 0,
        cautionActive: true,
        cautionBy: Speaker.partner,
      ),
      act: (final c) => c.silentYes(),
      verify: (final c) {
        expect(c.state.blockedBy, Speaker.you);
        expect(c.state.cautionActive, isTrue);
        expect(c.state.flash, SyFlash.green);
      },
    );

    blocTest<SessionCubit, SessionState>(
      'silentYes lifts your own yellow',
      build: build,
      act: (final c) => c
        ..silentYellow()
        ..silentYes(),
      verify: (final c) {
        expect(c.state.cautionActive, isFalse);
        expect(c.state.gradeIndex, 1);
      },
    );

    blocTest<SessionCubit, SessionState>(
      'silentRed stops the session attributed to you',
      build: build,
      act: (final c) => c.silentRed(),
      verify: (final c) {
        expect(c.state.stopped, isTrue);
        expect(c.state.stopBy, Speaker.you);
      },
    );

    blocTest<SessionCubit, SessionState>(
      'setSpeaker changes the demo speaker but silent taps still act as you',
      build: build,
      act: (final c) => c
        ..setSpeaker(Speaker.partner)
        ..silentYellow(),
      verify: (final c) {
        expect(c.state.speaker, Speaker.partner);
        expect(c.state.cautionBy, Speaker.you);
      },
    );
  });

  group('endSession / sosFromStop (spec 07 §4.2)', () {
    blocTest<SessionCubit, SessionState>(
      'clean end returns a clean outcome and applies the base reset',
      build: build,
      act: (final c) {
        c
          ..startQuick()
          ..speakGo(Speaker.partner)
          ..setSpeaker(Speaker.partner);
        final SessionEndOutcome outcome = c.endSession();
        expect(
          outcome,
          const SessionEndOutcome(
            wasRed: false,
            yellowOpen: false,
            practice: false,
            gradeIndex: 3, // the green raised 2 → 3, carried pre-reset
          ),
        );
      },
      verify: (final c) {
        expect(c.state.active, isFalse);
        expect(c.state.gradeIndex, 2);
        expect(c.state.speaker, Speaker.you, reason: 'spk resets to you');
        expect(
          c.state.sessionKind,
          'Quick start',
          reason: 'the base patch does not clear sessionKind',
        );
      },
    );

    blocTest<SessionCubit, SessionState>(
      'an unresolved yellow yields yellowOpen: true',
      build: build,
      act: (final c) {
        c
          ..startQuick()
          ..speakYellow(Speaker.you);
        expect(
          c.endSession(),
          const SessionEndOutcome(
            wasRed: false,
            yellowOpen: true,
            practice: false,
            gradeIndex: 0, // the yellow cost 2 steps from the default 2
          ),
        );
      },
      verify: (final c) {
        expect(c.state.cautionActive, isFalse);
        expect(c.state.cautionBy, isNull);
      },
    );

    blocTest<SessionCubit, SessionState>(
      'a red wins over an open yellow: wasRed true, yellowOpen false',
      build: build,
      act: (final c) {
        c
          ..startQuick()
          ..speakYellow(Speaker.you)
          ..speakRed(Speaker.partner);
        expect(
          c.endSession(),
          const SessionEndOutcome(
            wasRed: true,
            yellowOpen: false,
            practice: false,
            gradeIndex: 0, // red leaves the yellow-lowered grade untouched
          ),
        );
      },
      verify: (final c) {
        expect(c.state.stopped, isFalse);
        expect(c.state.stopBy, isNull);
      },
    );

    blocTest<SessionCubit, SessionState>(
      'practice mode is carried in the outcome and survives the reset',
      build: build,
      act: (final c) {
        c
          ..togglePractice()
          ..startQuick()
          ..speakRed(Speaker.you);
        expect(
          c.endSession(),
          const SessionEndOutcome(
            wasRed: true,
            yellowOpen: false,
            practice: true,
          ),
        );
      },
      verify: (final c) => expect(c.state.practice, isTrue),
    );

    blocTest<SessionCubit, SessionState>(
      'ending a session clears the safety-timer phase and stamps',
      build: build,
      seed: () => idle.copyWith(safetyTimerEnabled: true),
      act: (final c) => c
        ..startQuick()
        ..endSession(),
      verify: (final c) {
        expect(c.state.safetyTimerPhase, isNull);
        expect(c.state.safetyTimerEndAt, isNull);
        expect(c.state.safetyTimerGraceAt, isNull);
        expect(
          c.state.safetyTimerEnabled,
          isTrue,
          reason: 'the arming toggle stays',
        );
      },
    );

    blocTest<SessionCubit, SessionState>(
      'sosFromStop returns the same pre-reset outcome as endSession would',
      build: build,
      act: (final c) {
        c
          ..startQuick()
          ..speakRed(Speaker.partner);
        expect(
          c.sosFromStop(),
          const SessionEndOutcome(
            wasRed: true,
            yellowOpen: false,
            practice: false,
          ),
        );
      },
    );

    test('the outcome grade label reads off the live-scoring ladder', () {
      expect(
        const SessionEndOutcome(
          wasRed: false,
          yellowOpen: false,
          practice: false,
          gradeIndex: 3,
        ).gradeLabel,
        'A+',
      );
    });

    blocTest<SessionCubit, SessionState>(
      'sosFromStop applies the same session reset as endSession',
      build: build,
      seed: () => idle.copyWith(safetyTimerEnabled: true),
      act: (final c) => c
        ..startQuick()
        ..speakRed(Speaker.partner)
        ..sosFromStop(),
      verify: (final c) {
        expect(c.state.active, isFalse);
        expect(c.state.stopped, isFalse);
        expect(c.state.stopBy, isNull);
        expect(c.state.gradeIndex, 2);
        expect(c.state.speaker, Speaker.you);
        expect(c.state.safetyTimerPhase, isNull);
        expect(c.state.safetyTimerEndAt, isNull);
      },
    );
  });

  group('safety timer phases (spec 07 §2.1–2.3, §4.22)', () {
    SessionState running() => idle.copyWith(
      active: true,
      safetyTimerEnabled: true,
      safetyTimerPhase: SafetyTimerPhase.run,
      safetyTimerEndAt: t0.add(const Duration(minutes: 120)),
    );

    blocTest<SessionCubit, SessionState>(
      'tick is a no-op when no session is active',
      build: build,
      seed: () => idle.copyWith(
        safetyTimerPhase: SafetyTimerPhase.run,
        safetyTimerEndAt: t0.add(const Duration(minutes: 120)),
      ),
      act: (final c) => c.tick(),
      expect: () => <SessionState>[],
    );

    blocTest<SessionCubit, SessionState>(
      'tick is a no-op when the timer is not armed',
      build: build,
      seed: () => idle.copyWith(active: true),
      act: (final c) => c.tick(),
      expect: () => <SessionState>[],
    );

    blocTest<SessionCubit, SessionState>(
      'tick before stEndAt just refreshes now',
      build: build,
      seed: running,
      act: (final c) {
        clock.advance(const Duration(minutes: 30));
        c.tick();
      },
      verify: (final c) {
        expect(c.state.safetyTimerPhase, SafetyTimerPhase.run);
        expect(c.state.now, t0.add(const Duration(minutes: 30)));
      },
    );

    blocTest<SessionCubit, SessionState>(
      'run → grace at stEndAt, with a 2-minute grace window',
      build: build,
      seed: running,
      act: (final c) {
        clock.advance(const Duration(minutes: 120));
        c.tick();
      },
      verify: (final c) {
        expect(c.state.safetyTimerPhase, SafetyTimerPhase.grace);
        expect(
          c.state.safetyTimerGraceAt,
          t0.add(const Duration(minutes: 122)),
          reason: 'grace ends 120 000 ms after expiry',
        );
      },
    );

    blocTest<SessionCubit, SessionState>(
      'grace → alerted when the grace window runs out',
      build: build,
      seed: running,
      act: (final c) {
        clock.advance(const Duration(minutes: 120));
        c.tick(); // → grace
        clock.advance(const Duration(minutes: 2));
        c.tick(); // → alerted
      },
      verify: (final c) =>
          expect(c.state.safetyTimerPhase, SafetyTimerPhase.alerted),
    );

    blocTest<SessionCubit, SessionState>(
      'tick is a no-op once alerted',
      build: build,
      seed: () =>
          running().copyWith(safetyTimerPhase: SafetyTimerPhase.alerted),
      act: (final c) {
        clock.advance(const Duration(minutes: 1));
        c.tick();
      },
      expect: () => <SessionState>[],
    );

    blocTest<SessionCubit, SessionState>(
      'tick is a no-op once safe',
      build: build,
      seed: () => running().copyWith(safetyTimerPhase: SafetyTimerPhase.safe),
      act: (final c) {
        clock.advance(const Duration(minutes: 1));
        c.tick();
      },
      expect: () => <SessionState>[],
    );

    blocTest<SessionCubit, SessionState>(
      "imSafe marks the check-in safe (biometric-gated I'm-safe)",
      build: build,
      seed: () => running().copyWith(safetyTimerPhase: SafetyTimerPhase.grace),
      act: (final c) => c.imSafe(),
      verify: (final c) =>
          expect(c.state.safetyTimerPhase, SafetyTimerPhase.safe),
    );

    blocTest<SessionCubit, SessionState>(
      'extend30 from run pushes the existing end time out 30 minutes',
      build: build,
      seed: running,
      act: (final c) {
        clock.advance(const Duration(minutes: 90));
        c.extend30();
      },
      verify: (final c) {
        expect(c.state.safetyTimerPhase, SafetyTimerPhase.run);
        expect(
          c.state.safetyTimerEndAt,
          t0.add(const Duration(minutes: 150)),
          reason: 'run extension is endAt + 30, not now + 30',
        );
      },
    );

    blocTest<SessionCubit, SessionState>(
      'extend30 from grace restarts the run 30 minutes from now',
      build: build,
      seed: () => running().copyWith(
        safetyTimerPhase: SafetyTimerPhase.grace,
        safetyTimerGraceAt: t0.add(const Duration(minutes: 122)),
      ),
      act: (final c) {
        clock.advance(const Duration(minutes: 121));
        c.extend30();
      },
      verify: (final c) {
        expect(c.state.safetyTimerPhase, SafetyTimerPhase.run);
        expect(
          c.state.safetyTimerEndAt,
          t0.add(const Duration(minutes: 151)),
          reason: 'grace extension restarts from now',
        );
        expect(c.state.safetyTimerGraceAt, isNull);
      },
    );

    blocTest<SessionCubit, SessionState>(
      'extend30 is a no-op when nothing was ever armed',
      build: build,
      act: (final c) => c.extend30(),
      expect: () => <SessionState>[],
    );

    blocTest<SessionCubit, SessionState>(
      'dismiss clears the phase',
      build: build,
      seed: running,
      act: (final c) => c.dismiss(),
      verify: (final c) => expect(c.state.safetyTimerPhase, isNull),
    );

    blocTest<SessionCubit, SessionState>(
      'toggleSafetyTimer flips arming',
      build: build,
      act: (final c) => c.toggleSafetyTimer(),
      verify: (final c) => expect(c.state.safetyTimerEnabled, isTrue),
    );

    testWidgets('the periodic 1 s ticker drives run → grace → alerted', (
      final WidgetTester tester,
    ) async {
      final FixedClock tickClock = FixedClock(t0);
      final SessionCubit cubit = SessionCubit(clock: tickClock);

      cubit
        ..toggleSafetyTimer()
        ..pickDuration(60)
        ..startQuick();
      expect(cubit.state.safetyTimerPhase, SafetyTimerPhase.run);

      tickClock.advance(const Duration(minutes: 30));
      await tester.pump(const Duration(seconds: 1));
      expect(cubit.state.safetyTimerPhase, SafetyTimerPhase.run);
      expect(cubit.state.now, t0.add(const Duration(minutes: 30)));

      tickClock.advance(const Duration(minutes: 30));
      await tester.pump(const Duration(seconds: 1));
      expect(cubit.state.safetyTimerPhase, SafetyTimerPhase.grace);

      tickClock.advance(const Duration(minutes: 2));
      await tester.pump(const Duration(seconds: 1));
      expect(cubit.state.safetyTimerPhase, SafetyTimerPhase.alerted);

      // Close inside the test body so the periodic ticker is cancelled
      // before the binding verifies there are no pending timers.
      await cubit.close();
    });
  });

  group('connectivity & battery demo cyclers (spec 07 §4.10)', () {
    blocTest<SessionCubit, SessionState>(
      'cycleConn walks ok → recon → offline → ok',
      build: build,
      act: (final c) => c
        ..cycleConnectivity()
        ..cycleConnectivity()
        ..cycleConnectivity(),
      expect: () => <SessionState>[
        idle.copyWith(connectivityState: ConnectivityState.reconnecting),
        idle.copyWith(connectivityState: ConnectivityState.offline),
        idle.copyWith(connectivityState: ConnectivityState.ok),
      ],
    );

    blocTest<SessionCubit, SessionState>(
      'cycleBatt walks ok → low → critical → ok',
      build: build,
      act: (final c) => c
        ..cycleBattery()
        ..cycleBattery()
        ..cycleBattery(),
      expect: () => <SessionState>[
        idle.copyWith(batteryState: BatteryState.low),
        idle.copyWith(batteryState: BatteryState.critical),
        idle.copyWith(batteryState: BatteryState.ok),
      ],
    );
  });

  group('consent pulse in-session (spec 07 §4.9)', () {
    blocTest<SessionCubit, SessionState>(
      'cpNudge marks a pending nudge',
      build: build,
      act: (final c) => c.consentPulseNudge(),
      expect: () => <SessionState>[idle.copyWith(consentPulseStage: 1)],
    );
  });
}
