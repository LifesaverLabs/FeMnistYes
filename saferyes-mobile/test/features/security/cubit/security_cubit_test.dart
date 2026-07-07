// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'package:flutter_test/flutter_test.dart';

import 'package:saferyes/features/security/cubit/security_cubit.dart';

void main() {
  group('change PIN (changePin* — no cp* collision)', () {
    test('open resets; 4th digit completes; close resets', () {
      final SecurityCubit c = SecurityCubit()..changePinOpen();
      expect(c.state.changePinOpen, isTrue);
      expect(c.state.changePinDigits, 0);
      expect(c.state.changePinDone, isFalse);

      c
        ..changePinDigit('1')
        ..changePinDigit('1')
        ..changePinDigit('1');
      expect(c.state.changePinDigits, 3);
      expect(c.state.changePinDone, isFalse);
      c.changePinDigit('1');
      expect(c.state.changePinDigits, 4);
      expect(c.state.changePinDone, isTrue);
      c.changePinDigit('1'); // capped
      expect(c.state.changePinDigits, 4);

      c.changePinClose();
      expect(c.state.changePinOpen, isFalse);
      expect(c.state.changePinDigits, 0);
      expect(c.state.changePinDone, isFalse);
    });

    test('backspace floors at 0', () {
      final SecurityCubit c = SecurityCubit()
        ..changePinOpen()
        ..changePinDigit('1')
        ..changePinBackspace()
        ..changePinBackspace();
      expect(c.state.changePinDigits, 0);
    });
  });

  group('duress PIN', () {
    test('stages 0 → 1 → 2; 4th digit sets the PIN', () {
      final SecurityCubit c = SecurityCubit()..duressOpen();
      expect(c.state.duressOpen, isTrue);
      expect(c.state.duressStage, 0);
      c.duressStart();
      expect(c.state.duressStage, 1);
      c
        ..duressDigit('1')
        ..duressDigit('1')
        ..duressDigit('1');
      expect(c.state.duressStage, 1);
      expect(c.state.duressSet, isFalse);
      c.duressDigit('1');
      expect(c.state.duressDigits, 4);
      expect(c.state.duressStage, 2);
      expect(c.state.duressSet, isTrue);
    });

    test('backspace floors; remove clears everything', () {
      final SecurityCubit c = SecurityCubit()
        ..duressOpen()
        ..duressStart()
        ..duressDigit('1')
        ..duressBackspace()
        ..duressBackspace();
      expect(c.state.duressDigits, 0);

      c
        ..duressDigit('1')
        ..duressDigit('1')
        ..duressDigit('1')
        ..duressDigit('1')
        ..duressRemove();
      expect(c.state.duressSet, isFalse);
      expect(c.state.duressOpen, isFalse);
      expect(c.state.duressStage, 0);
      expect(c.state.duressDigits, 0);
    });

    test('row strings verbatim (off/on) and action label', () {
      final SecurityCubit c = SecurityCubit();
      expect(c.duressSub, 'Off · set a decoy code for forced unlocks');
      expect(c.duressAction, 'Set up');

      c
        ..duressOpen()
        ..duressStart()
        ..duressDigit('1')
        ..duressDigit('1')
        ..duressDigit('1')
        ..duressDigit('1');
      expect(
        c.duressSub,
        'On · a decoy code that silently alerts Neighbor 911',
      );
      expect(c.duressAction, 'Change');
    });
  });

  group('biometrics flag (onboarding-independent)', () {
    test('defaults on; settable', () {
      final SecurityCubit c = SecurityCubit();
      expect(c.state.biometricEnabled, isTrue);
      c.setBiometricEnabled(enabled: false);
      expect(c.state.biometricEnabled, isFalse);
      c.setBiometricEnabled(enabled: true);
      expect(c.state.biometricEnabled, isTrue);
    });
  });
}
