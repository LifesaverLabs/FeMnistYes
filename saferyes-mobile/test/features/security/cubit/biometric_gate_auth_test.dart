// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'dart:async';

import 'package:flutter_test/flutter_test.dart';

import 'package:saferyes/data/services/security/biometric_authenticator.dart';
import 'package:saferyes/features/security/cubit/biometric_gate_cubit.dart';
import 'package:saferyes/features/security/cubit/biometric_gate_state.dart';

class _FakeAuth implements BiometricAuthenticator {
  _FakeAuth({required this.result});

  final bool result;
  int calls = 0;

  @override
  Future<bool> authenticate({required final String reason}) async {
    calls++;
    return result;
  }
}

BiometricGateCubit _gate(final BiometricAuthenticator auth) =>
    BiometricGateCubit(
      authenticator: auth,
      // Collapse the 560 ms success hold.
      timerFactory: (final _, final cb) {
        cb();
        return Timer(Duration.zero, () {})..cancel();
      },
    );

void main() {
  test('a real successful authentication runs the armed action', () async {
    final auth = _FakeAuth(result: true);
    final gate = _gate(auth);
    addTearDown(gate.close);
    var ran = false;
    gate.arm(BiometricAction.end, () => ran = true);

    gate.scan();
    await Future<void>.delayed(Duration.zero);

    expect(auth.calls, 1);
    expect(ran, isTrue);
    expect(gate.state.isOpen, isFalse);
  });

  test(
    'a failed authentication returns to the prompt without running',
    () async {
      final gate = _gate(_FakeAuth(result: false));
      addTearDown(gate.close);
      var ran = false;
      gate.arm(BiometricAction.end, () => ran = true);

      gate.scan();
      await Future<void>.delayed(Duration.zero);

      expect(ran, isFalse);
      expect(gate.state.phase, BiometricPhase.prompt);
      expect(gate.state.isOpen, isTrue);
    },
  );
}
