// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:saferyes/features/safety/cubit/safety_cubit.dart';

void main() {
  group('SOS stage machine (spec 07 §4.23)', () {
    test('initial: closed, no VPN', () {
      final s = SafetyCubit().state;
      expect(s.sos, 0);
      expect(s.vpnOn, isFalse);
    });

    test('openSos → choice (1); closeSos → 0', () {
      final cubit = SafetyCubit()..openSos();
      expect(cubit.state.sos, 1);
      expect(cubit.state.sosChoice, isTrue);
      cubit.closeSos();
      expect(cubit.state.sos, 0);
    });

    blocTest<SafetyCubit, SafetyState>(
      'quiet alert → alerted (2) → tips (3) → back to alerted (2)',
      build: SafetyCubit.new,
      act: (final c) => c
        ..openSos()
        ..sosQuiet()
        ..sosSend()
        ..sosAlertedBack(),
      expect: () => [
        isA<SafetyState>().having((final s) => s.sos, 'sos', 1),
        isA<SafetyState>()
            .having((final s) => s.sos, 'sos', 2)
            .having((final s) => s.sosAlerted, 'sosAlerted', true),
        isA<SafetyState>()
            .having((final s) => s.sos, 'sos', 3)
            .having((final s) => s.sosTips, 'sosTips', true),
        isA<SafetyState>().having((final s) => s.sos, 'sos', 2),
      ],
    );

    blocTest<SafetyCubit, SafetyState>(
      'stand-down keep: ask (4) → keep the alarm (2)',
      build: SafetyCubit.new,
      act: (final c) => c
        ..openSos()
        ..sosQuiet()
        ..standAsk()
        ..standKeep(),
      verify: (final c) {
        expect(c.state.sos, 2);
        expect(c.state.sosAlerted, isTrue);
      },
    );

    blocTest<SafetyCubit, SafetyState>(
      'stand-down confirm: ask (4) → stood down (5) → done (0)',
      build: SafetyCubit.new,
      act: (final c) => c
        ..openSos()
        ..sosQuiet()
        ..standAsk()
        ..standConfirm()
        ..standDone(),
      expect: () => [
        isA<SafetyState>().having((final s) => s.sos, 'sos', 1),
        isA<SafetyState>().having((final s) => s.sos, 'sos', 2),
        isA<SafetyState>()
            .having((final s) => s.sos, 'sos', 4)
            .having((final s) => s.sosStand, 'sosStand', true),
        isA<SafetyState>()
            .having((final s) => s.sos, 'sos', 5)
            .having((final s) => s.sosStoodDown, 'sosStoodDown', true),
        isA<SafetyState>().having((final s) => s.sos, 'sos', 0),
      ],
    );

    blocTest<SafetyCubit, SafetyState>(
      'sosFromStop enters at the choice stage (1)',
      build: SafetyCubit.new,
      act: (final c) => c.sosFromStop(),
      verify: (final c) => expect(c.state.sosChoice, isTrue),
    );
  });

  group('VPN warning (spec 07 §4.23)', () {
    test('toggle flips, clear forces off, status lines verbatim', () {
      final cubit = SafetyCubit()..vpnToggle();
      expect(cubit.state.vpnOn, isTrue);
      expect(cubit.state.vpnStatus, 'VPN on — 911 location may be wrong');
      cubit.vpnClear();
      expect(cubit.state.vpnOn, isFalse);
      expect(cubit.state.vpnStatus, 'No VPN detected — location is accurate');
    });
  });

  group('emergency style & drill (spec 07 §4.15)', () {
    test('defaults: silent style, freeze stress, drill step 1', () {
      final s = SafetyCubit().state;
      expect(s.style, EmergencyStyle.silent);
      expect(s.stress, StressResponse.freeze);
      expect(s.drillStep, 1);
      expect(s.drillNotDone, isTrue);
    });

    blocTest<SafetyCubit, SafetyState>(
      'style and stress chips select',
      build: SafetyCubit.new,
      act: (final c) => c
        ..chooseStyle(EmergencyStyle.both)
        ..chooseStress(StressResponse.fawn),
      verify: (final c) {
        expect(c.state.style, EmergencyStyle.both);
        expect(c.state.stress, StressResponse.fawn);
      },
    );

    blocTest<SafetyCubit, SafetyState>(
      'drillNext advances 1→4 and caps at 4',
      build: SafetyCubit.new,
      act: (final c) => c
        ..drillNext()
        ..drillNext()
        ..drillNext()
        ..drillNext(),
      verify: (final c) {
        expect(c.state.drillStep, 4);
        expect(c.state.drillNotDone, isFalse);
      },
    );

    blocTest<SafetyCubit, SafetyState>(
      'drillReset returns to step 1',
      build: SafetyCubit.new,
      act: (final c) => c
        ..drillNext()
        ..drillNext()
        ..drillReset(),
      verify: (final c) => expect(c.state.drillStep, 1),
    );
  });

  group('trusted contact (spec 07 §4.22)', () {
    test('unset: row copy and action verbatim', () {
      final s = SafetyCubit().state;
      expect(s.tcSet, isFalse);
      expect(s.tcPending, isFalse);
      expect(s.tcRowSub, 'Off — add someone alerted if you raise an alarm');
      expect(s.tcRowAction, 'Add');
      expect(s.tcSosShow, isFalse);
    });

    blocTest<SafetyCubit, SafetyState>(
      'invite → invited/pending with verbatim row copy',
      build: SafetyCubit.new,
      act: (final c) => c.tcInvite(),
      verify: (final c) {
        expect(c.state.tcInvited, isTrue);
        expect(c.state.tcSet, isFalse);
        expect(c.state.tcResent, isFalse);
        expect(c.state.tcPending, isTrue);
        expect(c.state.tcRowSub, 'Maya Chen · waiting to link on Neighbor 911');
        expect(c.state.tcRowAction, 'Linking');
      },
    );

    blocTest<SafetyCubit, SafetyState>(
      'resend marks the invite re-sent',
      build: SafetyCubit.new,
      act: (final c) => c
        ..tcInvite()
        ..tcResend(),
      verify: (final c) => expect(c.state.tcResent, isTrue),
    );

    blocTest<SafetyCubit, SafetyState>(
      'link accepted → linked with all toggles on',
      build: SafetyCubit.new,
      act: (final c) => c
        ..tcInvite()
        ..tcLinkAccepted(),
      verify: (final c) {
        expect(c.state.tcSet, isTrue);
        expect(c.state.tcInvited, isFalse);
        expect(c.state.tcPending, isFalse);
        expect(c.state.tcOnAlarm, isTrue);
        expect(c.state.tcOnRed, isTrue);
        expect(c.state.tcOnWake, isTrue);
        expect(c.state.tcRowSub, 'Maya Chen · sister · linked on Neighbor 911');
        expect(c.state.tcRowAction, 'Edit');
        expect(c.state.tcSosShow, isTrue);
        expect(
          c.state.tcSosLine,
          'Maya (sister) also gets a critical alert with your location.',
        );
      },
    );

    blocTest<SafetyCubit, SafetyState>(
      'remove → back to unset',
      build: SafetyCubit.new,
      act: (final c) => c
        ..tcInvite()
        ..tcLinkAccepted()
        ..tcRemove(),
      verify: (final c) {
        expect(c.state.tcSet, isFalse);
        expect(c.state.tcInvited, isFalse);
        expect(c.state.tcResent, isFalse);
        expect(c.state.tcRowAction, 'Add');
        expect(c.state.tcSosShow, isFalse);
      },
    );

    test('toggles default true: null is treated as on', () {
      final s = SafetyCubit().state;
      expect(s.tcOnAlarm, isNull);
      expect(s.alarmOn, isTrue);
      expect(s.redOn, isTrue);
      expect(s.wakeOn, isTrue);
    });

    blocTest<SafetyCubit, SafetyState>(
      'first toggle from null turns the alert OFF (=== false pattern)',
      build: SafetyCubit.new,
      act: (final c) => c.tcToggleAlarm(),
      verify: (final c) {
        expect(c.state.tcOnAlarm, isFalse);
        expect(c.state.alarmOn, isFalse);
      },
    );

    blocTest<SafetyCubit, SafetyState>(
      'toggling from false turns it back ON',
      build: SafetyCubit.new,
      act: (final c) => c
        ..tcToggleAlarm()
        ..tcToggleAlarm(),
      verify: (final c) {
        expect(c.state.tcOnAlarm, isTrue);
        expect(c.state.alarmOn, isTrue);
      },
    );

    blocTest<SafetyCubit, SafetyState>(
      'alarm off hides the SOS trusted-contact card even when linked',
      build: SafetyCubit.new,
      act: (final c) => c
        ..tcInvite()
        ..tcLinkAccepted()
        ..tcToggleAlarm(),
      verify: (final c) {
        expect(c.state.tcSet, isTrue);
        expect(c.state.tcSosShow, isFalse);
      },
    );

    blocTest<SafetyCubit, SafetyState>(
      'red and wake toggles follow the same default-true semantics',
      build: SafetyCubit.new,
      act: (final c) => c
        ..tcToggleRed()
        ..tcToggleWake()
        ..tcToggleWake(),
      verify: (final c) {
        expect(c.state.redOn, isFalse);
        expect(c.state.wakeOn, isTrue);
      },
    );
  });
}
