// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:saferyes/core/util/clock.dart';
import 'package:saferyes/features/identity/cubit/identity_cubit.dart';
import 'package:saferyes/features/identity/cubit/identity_state.dart';
import 'package:saferyes/features/identity/cubit/legality.dart';

void main() {
  // The prototype's pinned "now" (spec 07 §4.5).
  final DateTime now = DateTime(2026, 7, 3);

  IdentityCubit build() => IdentityCubit(clock: FixedClock(now));

  group('IdentityState defaults', () {
    test(
      'mySex female, partnerSex male, orientation straight, solo gate clean',
      () {
        final IdentityCubit cubit = build();
        expect(cubit.state.mySex, 'female');
        expect(cubit.state.partnerSex, 'male');
        expect(cubit.state.orientation, 'straight');
        expect(cubit.state.dob, isNull);
        expect(cubit.state.myState, '');
        expect(cubit.state.soloAttested, isFalse);
        expect(cubit.state.soloGatePassed, isFalse);
      },
    );
  });

  group('field setters', () {
    blocTest<IdentityCubit, IdentityState>(
      'setDob / setMyState / setMySex / setPartnerSex / setOrientation emit',
      build: build,
      act: (final IdentityCubit c) {
        c.setDob('2000-01-01');
        c.setMyState('CA');
        c.setMySex('male');
        c.setPartnerSex('female');
        c.setOrientation('bi');
      },
      verify: (final IdentityCubit c) {
        expect(c.state.dob, '2000-01-01');
        expect(c.state.myState, 'CA');
        expect(c.state.mySex, 'male');
        expect(c.state.partnerSex, 'female');
        expect(c.state.orientation, 'bi');
      },
    );
  });

  group('age derivations', () {
    test('myAge null when dob unset or unparseable', () {
      final IdentityCubit cubit = build();
      expect(cubit.myAge, isNull);
      expect(cubit.myAgeKnown, isFalse);
      expect(cubit.myAgeText, '');
      cubit.setDob('not-a-date');
      expect(cubit.myAge, isNull);
      expect(cubit.myTooYoung, isFalse);
      expect(cubit.myIsMinor, isFalse);
    });

    test('adult age is fractional, shown to one decimal', () {
      final IdentityCubit cubit = build()..setDob('2000-01-01');
      expect(cubit.myAge, closeTo(26.5, 0.01));
      expect(cubit.myAgeText, '26.5');
      expect(cubit.myTooYoung, isFalse);
      expect(cubit.myIsMinor, isFalse);
    });

    test('under 14 is the hard too-young block', () {
      final IdentityCubit cubit = build()..setDob('2012-07-04');
      expect(cubit.myAge, lessThan(14));
      expect(cubit.myTooYoung, isTrue);
      expect(cubit.myIsMinor, isFalse);
      expect(cubit.identityContinueLabel, 'Too young for Safer Yes');
    });

    test('exactly 14 is a minor, not blocked', () {
      final IdentityCubit cubit = build()..setDob('2012-07-03');
      expect(cubit.myAge, 14.0);
      expect(cubit.myTooYoung, isFalse);
      expect(cubit.myIsMinor, isTrue);
      expect(cubit.identityContinueLabel, 'Continue');
    });

    test('16-year-old is a minor', () {
      final IdentityCubit cubit = build()..setDob('2010-07-03');
      expect(cubit.myAge, 16.0);
      expect(cubit.myIsMinor, isTrue);
    });
  });

  group('jurisdiction derivations', () {
    test('state name and law fall back when unset', () {
      final IdentityCubit cubit = build();
      expect(cubit.myStateName, 'your state');
      expect(cubit.law.aoc, kDefaultLaw.aoc);
      expect(cubit.accountLegalShown, isFalse);
    });

    test('accountLegalShown needs both dob and state', () {
      final IdentityCubit cubit = build()..setDob('2000-01-01');
      expect(cubit.accountLegalShown, isFalse);
      cubit.setMyState('CA');
      expect(cubit.accountLegalShown, isTrue);
      expect(cubit.myStateName, 'California');
    });

    test('adult in CA gets an open-ended legal range', () {
      final IdentityCubit cubit = build()
        ..setDob('2000-01-01')
        ..setMyState('CA');
      expect(cubit.myLegalRangeText, '18 and older');
    });

    test('16-year-old in CA gets the close-in-age range 14–19', () {
      final IdentityCubit cubit = build()
        ..setDob('2010-07-03')
        ..setMyState('CA');
      expect(cubit.myLegalRangeText, '14–19');
    });

    test('minor note interpolates state and range verbatim', () {
      final IdentityCubit cubit = build()
        ..setDob('2010-07-03')
        ..setMyState('CA');
      expect(
        cubit.identityMinorNote,
        'You’re under 18. Safer Yes will keep you protected but limit linking '
        'to a legal peer range for California — 14–19.',
      );
    });
  });

  group('identityReady gate (onboarding identity sub-step)', () {
    test('false until dob and state are set', () {
      final IdentityCubit cubit = build();
      expect(cubit.identityReady, isFalse);
      cubit.setDob('2000-01-01');
      expect(cubit.identityReady, isFalse);
      cubit.setMyState('CA');
      expect(cubit.identityReady, isTrue);
    });

    test('false on unparseable dob', () {
      final IdentityCubit cubit = build()
        ..setDob('garbage')
        ..setMyState('CA');
      expect(cubit.identityReady, isFalse);
    });

    test('false when under 14 (hard block)', () {
      final IdentityCubit cubit = build()
        ..setDob('2015-01-01')
        ..setMyState('CA');
      expect(cubit.identityReady, isFalse);
    });
  });

  group('solo gate', () {
    IdentityCubit minorInCa() => build()
      ..setDob('2010-07-03')
      ..setMyState('CA');

    test('soloLegal null until both ages known; verdict empty', () {
      final IdentityCubit cubit = minorInCa();
      expect(cubit.soloLegal, isNull);
      expect(cubit.soloVerdict, '');
    });

    test('legal peer produces the legal verdict verbatim', () {
      final IdentityCubit cubit = minorInCa()..setSoloDob('2009-07-03');
      expect(cubit.soloLegal, isTrue);
      expect(
        cubit.soloVerdict,
        'Attested age 17.0 — within your legal peer range for California.',
      );
    });

    test('illegal peer produces the blocking verdict verbatim', () {
      final IdentityCubit cubit = minorInCa()..setSoloDob('1998-09-14');
      expect(cubit.soloLegal, isFalse);
      expect(
        cubit.soloVerdict,
        'Attested age 27.8 is outside your legal peer range (14–19). '
        'Safer Yes won’t start a solo session with them.',
      );
    });

    test('proceed requires legality AND attestation', () {
      final IdentityCubit cubit = minorInCa()..setSoloDob('2009-07-03');
      expect(cubit.soloCanProceed, isFalse);
      expect(cubit.soloProceed(), isFalse);
      expect(cubit.state.soloGatePassed, isFalse);

      cubit.toggleSoloAttested();
      expect(cubit.soloCanProceed, isTrue);
      expect(cubit.soloProceed(), isTrue);
      expect(cubit.state.soloGatePassed, isTrue);
    });

    test('attestation alone never passes an illegal pairing', () {
      final IdentityCubit cubit = minorInCa()
        ..setSoloDob('1998-09-14')
        ..toggleSoloAttested();
      expect(cubit.soloCanProceed, isFalse);
      expect(cubit.soloProceed(), isFalse);
      expect(cubit.state.soloGatePassed, isFalse);
    });
  });

  group('legality engine (local module)', () {
    test('pairLegal null when either age unknown', () {
      expect(pairLegal(null, 20, kDefaultLaw), isNull);
      expect(pairLegal(20, null, kDefaultLaw), isNull);
    });

    test('both at/above aoc is always legal', () {
      expect(pairLegal(18, 90, kLegalByState['CA']!), isTrue);
    });

    test('close-in-age applies below aoc', () {
      final Law ca = kLegalByState['CA']!;
      expect(pairLegal(16, 19, ca), isTrue);
      expect(pairLegal(16, 20, ca), isFalse); // gap 4 > 3
      expect(pairLegal(13, 15, ca), isFalse); // under floor 14
    });

    test('ageFromDob handles bad input', () {
      expect(ageFromDob(null, DateTime(2026, 7, 3)), isNull);
      expect(ageFromDob('', DateTime(2026, 7, 3)), isNull);
      expect(ageFromDob('nope', DateTime(2026, 7, 3)), isNull);
    });

    test('fmtAge formats to one decimal, empty for null', () {
      expect(fmtAge(null), '');
      expect(fmtAge(17), '17.0');
    });
  });
}
