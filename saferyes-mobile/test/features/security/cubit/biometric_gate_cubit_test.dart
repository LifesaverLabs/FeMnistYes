// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'dart:async';

import 'package:flutter_test/flutter_test.dart';

import 'package:saferyes/data/services/security/pin_store.dart';
import 'package:saferyes/features/security/cubit/biometric_gate_cubit.dart';
import 'package:saferyes/features/security/cubit/biometric_gate_state.dart';

class _FakeTimer implements Timer {
  _FakeTimer(this.duration, this._callback);

  final Duration duration;
  final void Function() _callback;
  bool _active = true;

  @override
  void cancel() {
    _active = false;
  }

  @override
  bool get isActive => _active;

  @override
  int get tick => 0;

  void fire() {
    if (_active) {
      _active = false;
      _callback();
    }
  }
}

class _FakeTimerFactory {
  final List<_FakeTimer> timers = <_FakeTimer>[];

  Timer call(final Duration duration, final void Function() callback) {
    final _FakeTimer timer = _FakeTimer(duration, callback);
    timers.add(timer);
    return timer;
  }

  /// Fires the most recently scheduled timer.
  void fireLast() => timers.last.fire();
}

void main() {
  late _FakeTimerFactory timers;

  BiometricGateCubit build() {
    timers = _FakeTimerFactory();
    return BiometricGateCubit(timerFactory: timers.call);
  }

  group('arming + copy table', () {
    test('label and sub copy verbatim for all 7 gated actions', () {
      final BiometricGateCubit c = build();
      const Map<BiometricAction, (String, String)>
      expected = <BiometricAction, (String, String)>{
        BiometricAction.imSafe: (
          'Clear the safety check-in',
          'Clearing a safety check-in stops the alert to your trusted contact '
              '— so only you can silence it, not someone holding your phone.',
        ),
        BiometricAction.end: (
          'End this session',
          'Ending a session turns off your protection. Only the phone owner '
              'can do that.',
        ),
        BiometricAction.standDown: (
          'Call off the alarm',
          "Calling off an alarm needs to be you — so it can't be cancelled "
              'under pressure by someone else.',
        ),
        BiometricAction.unlink: (
          'Unlink this partner',
          'Unlinking is permanent and clears your shared coverage. Confirm '
              "it's you.",
        ),
        BiometricAction.signout: (
          'Sign out of Safer Yes',
          "Confirm it's you before signing out.",
        ),
        BiometricAction.deleteAccount: (
          'Delete your account',
          'This erases everything on this phone. Confirm it really is you.',
        ),
        BiometricAction.journalDeleteAll: (
          'Delete all shared records',
          "Confirm it's you before permanently deleting these records.",
        ),
      };
      for (final MapEntry<BiometricAction, (String, String)> e
          in expected.entries) {
        c.arm(e.key, () {});
        expect(c.state.action, e.key);
        expect(c.state.phase, BiometricPhase.prompt);
        expect(c.state.pinDigits, 0);
        expect(c.biometricLabel, e.value.$1, reason: '${e.key} label');
        expect(c.biometricSub, e.value.$2, reason: '${e.key} sub');
      }
    });

    test('fallback sub when nothing is armed', () {
      final BiometricGateCubit c = build();
      expect(c.biometricLabel, '');
      expect(c.biometricSub, "Confirm it's you before this happens.");
    });

    test('scan/usePin/pinDigit are inert when not armed', () {
      final BiometricGateCubit c = build()
        ..scan()
        ..usePin()
        ..pinDigit('1');
      expect(c.state, const BiometricGateState());
      expect(timers.timers, isEmpty);
    });
  });

  group('scan success path (1000 ms → success → 560 ms → action)', () {
    test('runs the action exactly once, after the state is cleared', () {
      final BiometricGateCubit c = build();
      var runs = 0;
      late BiometricGateState stateAtRun;
      c.arm(BiometricAction.end, () {
        runs++;
        stateAtRun = c.state;
      });

      c.scan();
      expect(c.state.phase, BiometricPhase.scanning);
      expect(timers.timers.single.duration, const Duration(milliseconds: 1000));

      timers.fireLast();
      expect(c.state.phase, BiometricPhase.success);
      expect(runs, 0);
      expect(timers.timers.last.duration, const Duration(milliseconds: 560));

      timers.fireLast();
      expect(runs, 1);
      expect(
        stateAtRun,
        const BiometricGateState(),
        reason: 'state cleared BEFORE the callback runs',
      );
      expect(c.state.action, isNull);

      // No stray timers re-run the action.
      for (final _FakeTimer t in timers.timers) {
        t.fire();
      }
      expect(runs, 1);
    });

    test('cancel during scanning: action never runs', () {
      final BiometricGateCubit c = build();
      var runs = 0;
      c
        ..arm(BiometricAction.unlink, () => runs++)
        ..scan()
        ..cancel();
      expect(c.state, const BiometricGateState());
      for (final _FakeTimer t in timers.timers) {
        t.fire();
      }
      expect(runs, 0);
      expect(c.state, const BiometricGateState());
    });

    test('stale scan timer is inert after switching to PIN', () {
      final BiometricGateCubit c = build();
      var runs = 0;
      c
        ..arm(BiometricAction.signout, () => runs++)
        ..scan()
        ..usePin();
      expect(c.state.phase, BiometricPhase.pin);
      timers.timers.first.fire(); // the 1000 ms scan timer
      expect(c.state.phase, BiometricPhase.pin, reason: 'no longer scanning');
      expect(runs, 0);
    });
  });

  group('PIN path (4 digits → 140 ms → success → 560 ms → action)', () {
    test('full flow runs the action once', () {
      final BiometricGateCubit c = build();
      var runs = 0;
      c
        ..arm(BiometricAction.deleteAccount, () => runs++)
        ..usePin();
      expect(c.state.phase, BiometricPhase.pin);

      c
        ..pinDigit('1')
        ..pinDigit('1')
        ..pinDigit('1');
      expect(c.state.pinDigits, 3);
      expect(timers.timers, isEmpty, reason: 'no timer until the 4th digit');

      c.pinDigit('1');
      expect(c.state.pinDigits, 4, reason: 'holds at 4 during the beat');
      expect(c.state.phase, BiometricPhase.pin);
      expect(timers.timers.single.duration, const Duration(milliseconds: 140));

      timers.fireLast();
      expect(c.state.phase, BiometricPhase.success);
      expect(runs, 0);

      timers.fireLast();
      expect(runs, 1);
      expect(c.state, const BiometricGateState());
    });

    test('backspace decrements; digits ignored past 4', () {
      final BiometricGateCubit c = build()
        ..arm(BiometricAction.journalDeleteAll, () {})
        ..usePin()
        ..pinDigit('1')
        ..pinDigit('1')
        ..pinBackspace();
      expect(c.state.pinDigits, 1);
      c.pinBackspace();
      c.pinBackspace();
      expect(c.state.pinDigits, 0);
    });

    test('cancel from the PIN pad: action never runs', () {
      final BiometricGateCubit c = build();
      var runs = 0;
      c
        ..arm(BiometricAction.standDown, () => runs++)
        ..usePin()
        ..pinDigit('1')
        ..pinDigit('1')
        ..pinDigit('1')
        ..pinDigit('1')
        ..cancel();
      for (final _FakeTimer t in timers.timers) {
        t.fire();
      }
      expect(runs, 0);
      expect(c.state, const BiometricGateState());
    });
  });

  group('re-arming', () {
    test('a new arm replaces the previous callback (old never runs)', () {
      final BiometricGateCubit c = build();
      var firstRuns = 0;
      var secondRuns = 0;
      c
        ..arm(BiometricAction.imSafe, () => firstRuns++)
        ..arm(BiometricAction.end, () => secondRuns++)
        ..scan();
      timers.fireLast(); // scan → success
      timers.fireLast(); // success hold → run
      expect(firstRuns, 0);
      expect(secondRuns, 1);
    });
  });

  group('real PIN verification (PinVerifier injected)', () {
    BiometricGateCubit buildVerified({
      required final PinVerdict verdict,
      final void Function()? onDuress,
      final List<String>? entered,
    }) {
      timers = _FakeTimerFactory();
      return BiometricGateCubit(
        timerFactory: timers.call,
        pinVerifier: (final digits) async {
          entered?.add(digits);
          return verdict;
        },
        onDuress: onDuress,
      );
    }

    Future<void> settle() => Future<void>.delayed(Duration.zero);

    test('the RIGHT pin opens the gate and runs the action', () async {
      final entered = <String>[];
      var ran = 0;
      final c = buildVerified(verdict: PinVerdict.match, entered: entered)
        ..arm(BiometricAction.end, () => ran++)
        ..usePin()
        ..pinDigit('4')
        ..pinDigit('8')
        ..pinDigit('2')
        ..pinDigit('1');
      timers.fireLast(); // 140 ms hold
      await settle();
      expect(entered, ['4821'], reason: 'the actual digits reach the store');
      expect(c.state.phase, BiometricPhase.success);
      timers.fireLast(); // 560 ms hold
      expect(ran, 1);
    });

    test('a WRONG pin never opens the gate — error, reset, retryable',
        () async {
      var ran = 0;
      final c = buildVerified(verdict: PinVerdict.noMatch)
        ..arm(BiometricAction.deleteAccount, () => ran++)
        ..usePin()
        ..pinDigit('0')
        ..pinDigit('0')
        ..pinDigit('0')
        ..pinDigit('0');
      timers.fireLast();
      await settle();
      expect(ran, 0);
      expect(c.state.phase, BiometricPhase.pin, reason: 'still gated');
      expect(c.state.pinDigits, 0);
      expect(c.state.pinError, isTrue);
      // The next digit clears the error banner.
      c.pinDigit('1');
      expect(c.state.pinError, isFalse);
    });

    test('no stored PIN fails CLOSED (an attacker cannot pick the fallback '
        'to bypass biometrics)', () async {
      var ran = 0;
      final c = buildVerified(verdict: PinVerdict.notSet)
        ..arm(BiometricAction.standDown, () => ran++)
        ..usePin()
        ..pinDigit('1')
        ..pinDigit('2')
        ..pinDigit('3')
        ..pinDigit('4');
      timers.fireLast();
      await settle();
      expect(ran, 0);
      expect(c.state.pinError, isTrue);
    });

    test('the DURESS pin opens the gate normally AND silently raises the '
        'alarm', () async {
      var ran = 0;
      var alarms = 0;
      final c = buildVerified(
        verdict: PinVerdict.duress,
        onDuress: () => alarms++,
      )
        ..arm(BiometricAction.imSafe, () => ran++)
        ..usePin()
        ..pinDigit('7')
        ..pinDigit('3')
        ..pinDigit('6')
        ..pinDigit('5');
      timers.fireLast();
      await settle();
      expect(alarms, 1);
      expect(c.state.phase, BiometricPhase.success,
          reason: 'indistinguishable from a normal unlock on screen');
      timers.fireLast();
      expect(ran, 1, reason: 'the on-screen action still runs');
    });
  });
}
