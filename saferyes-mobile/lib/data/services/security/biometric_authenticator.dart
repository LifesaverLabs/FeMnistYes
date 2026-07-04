// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'package:local_auth/local_auth.dart';

/// Platform-free seam for OS biometric confirmation. Injected into
/// `BiometricGateCubit` so the gate is fully testable with a fake, and the app
/// supplies [LocalAuthAuthenticator] on device (spec 07 §4.24).
abstract interface class BiometricAuthenticator {
  /// Shows the OS Face ID / fingerprint (PIN-fallback) prompt. Resolves true
  /// only on a successful confirmation; false on cancel, failure, or when the
  /// device has no biometrics/passcode configured.
  Future<bool> authenticate({required final String reason});
}

/// Real implementation over `package:local_auth`. Device-only — see
/// MANUAL_TESTING_REQUIRED.md for on-device verification.
class LocalAuthAuthenticator implements BiometricAuthenticator {
  LocalAuthAuthenticator([final LocalAuthentication? auth])
    : _auth = auth ?? LocalAuthentication();

  final LocalAuthentication _auth;

  @override
  Future<bool> authenticate({required final String reason}) async {
    try {
      if (!await _auth.isDeviceSupported()) {
        return false;
      }
      return await _auth.authenticate(
        localizedReason: reason,
        persistAcrossBackgrounding: true,
      );
    } on Exception {
      return false;
    }
  }
}
