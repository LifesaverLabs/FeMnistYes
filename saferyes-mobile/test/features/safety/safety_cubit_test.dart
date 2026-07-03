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
      expect(s.trustedContactSet, isFalse);
      expect(s.trustedContactPending, isFalse);
      expect(
        s.trustedContactRowSub,
        'Off — add someone alerted if you raise an alarm',
      );
      expect(s.trustedContactRowAction, 'Add');
      expect(s.trustedContactSosShow, isFalse);
    });

    blocTest<SafetyCubit, SafetyState>(
      'invite → invited/pending with verbatim row copy',
      build: SafetyCubit.new,
      act: (final c) => c.trustedContactInvite(),
      verify: (final c) {
        expect(c.state.trustedContactInvited, isTrue);
        expect(c.state.trustedContactSet, isFalse);
        expect(c.state.trustedContactResent, isFalse);
        expect(c.state.trustedContactPending, isTrue);
        expect(
          c.state.trustedContactRowSub,
          'Maya Chen · waiting to link on Neighbor 911',
        );
        expect(c.state.trustedContactRowAction, 'Linking');
      },
    );

    blocTest<SafetyCubit, SafetyState>(
      'resend marks the invite re-sent',
      build: SafetyCubit.new,
      act: (final c) => c
        ..trustedContactInvite()
        ..trustedContactResend(),
      verify: (final c) => expect(c.state.trustedContactResent, isTrue),
    );

    blocTest<SafetyCubit, SafetyState>(
      'link accepted → linked with all toggles on',
      build: SafetyCubit.new,
      act: (final c) => c
        ..trustedContactInvite()
        ..trustedContactLinkAccepted(),
      verify: (final c) {
        expect(c.state.trustedContactSet, isTrue);
        expect(c.state.trustedContactInvited, isFalse);
        expect(c.state.trustedContactPending, isFalse);
        expect(c.state.trustedContactOnAlarm, isTrue);
        expect(c.state.trustedContactOnRed, isTrue);
        expect(c.state.trustedContactOnWake, isTrue);
        expect(
          c.state.trustedContactRowSub,
          'Maya Chen · sister · linked on Neighbor 911',
        );
        expect(c.state.trustedContactRowAction, 'Edit');
        expect(c.state.trustedContactSosShow, isTrue);
        expect(
          c.state.trustedContactSosLine,
          'Maya (sister) also gets a critical alert with your location.',
        );
      },
    );

    blocTest<SafetyCubit, SafetyState>(
      'remove → back to unset',
      build: SafetyCubit.new,
      act: (final c) => c
        ..trustedContactInvite()
        ..trustedContactLinkAccepted()
        ..trustedContactRemove(),
      verify: (final c) {
        expect(c.state.trustedContactSet, isFalse);
        expect(c.state.trustedContactInvited, isFalse);
        expect(c.state.trustedContactResent, isFalse);
        expect(c.state.trustedContactRowAction, 'Add');
        expect(c.state.trustedContactSosShow, isFalse);
      },
    );

    test('toggles default true: null is treated as on', () {
      final s = SafetyCubit().state;
      expect(s.trustedContactOnAlarm, isNull);
      expect(s.alarmOn, isTrue);
      expect(s.redOn, isTrue);
      expect(s.wakeOn, isTrue);
    });

    blocTest<SafetyCubit, SafetyState>(
      'first toggle from null turns the alert OFF (=== false pattern)',
      build: SafetyCubit.new,
      act: (final c) => c.trustedContactToggleAlarm(),
      verify: (final c) {
        expect(c.state.trustedContactOnAlarm, isFalse);
        expect(c.state.alarmOn, isFalse);
      },
    );

    blocTest<SafetyCubit, SafetyState>(
      'toggling from false turns it back ON',
      build: SafetyCubit.new,
      act: (final c) => c
        ..trustedContactToggleAlarm()
        ..trustedContactToggleAlarm(),
      verify: (final c) {
        expect(c.state.trustedContactOnAlarm, isTrue);
        expect(c.state.alarmOn, isTrue);
      },
    );

    blocTest<SafetyCubit, SafetyState>(
      'alarm off hides the SOS trusted-contact card even when linked',
      build: SafetyCubit.new,
      act: (final c) => c
        ..trustedContactInvite()
        ..trustedContactLinkAccepted()
        ..trustedContactToggleAlarm(),
      verify: (final c) {
        expect(c.state.trustedContactSet, isTrue);
        expect(c.state.trustedContactSosShow, isFalse);
      },
    );

    blocTest<SafetyCubit, SafetyState>(
      'red and wake toggles follow the same default-true semantics',
      build: SafetyCubit.new,
      act: (final c) => c
        ..trustedContactToggleRed()
        ..trustedContactToggleWake()
        ..trustedContactToggleWake(),
      verify: (final c) {
        expect(c.state.redOn, isFalse);
        expect(c.state.wakeOn, isTrue);
      },
    );
  });
}
