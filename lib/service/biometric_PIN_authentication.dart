// Copyright © 2025 Healthy Consent, Public Benefit Corp. All rights reserved.

// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:local_auth/local_auth.dart';

// Global secure storage instance for the entire app
const secureStorage = FlutterSecureStorage();
final localAuth = LocalAuthentication();

enum PinRegistrationStatus {
  success,
  emptyPin,
  pinTooShort,
  pinIsPalindrome,
  pinTooEasy,
  storageError,
}

enum PinConfirmationStatus { success, mismatch, noStoredPin, storageError }

enum BiometricRegistrationStatus {
  strongBiometricsEnabled,
  weakBiometricsPinOnly,
  noBiometricsPinOnly,
  deviceNotSupportedOrNoBiometrics,
  authenticationFailed, // If localAuth.authenticate specifically fails
  storageError,
}

// Common easily-guessable PINs to reject
final Set<String> _commonPins = {
  // Repeated digits
  '0000',
  '1111',
  '2222',
  '3333',
  '4444',
  '5555',
  '6666',
  '7777',
  '8888',
  '9999',
  // Common sequences
  '1234', '4321', '1212', '2121', '1122', '2211', '0123', '3210',
  '1010', '0101', '0202', '1001', '2002', '3003', '4004',
  // Round numbers
  '1000', '2000', '3000', '4000', '5000', '6000', '7000', '8000', '9000',
  '0001', '0002', '0003', '0004', '0005', '0006', '0007', '0008', '0009',
  // Common patterns
  '6969', '4200', '0420', '1337', '8008', '5150', '1313', '0666',
  // Years from 1900 to 2035
  ...List.generate(136, (final i) => (1900 + i).toString()),
};

// Check if PIN is easily guessable
bool _isEasyPin(final String pin) {
  // Check common PINsI
  if (_commonPins.contains(pin)) {
    return true;
  }

  // Check if all digits are the same
  if (pin.split('').toSet().length == 1) {
    return true;
  }

  // Check for sequential patterns (ascending or descending)
  bool isSequential = true;
  for (int i = 1; i < pin.length; i++) {
    final int prev = int.parse(pin[i - 1]);
    final int curr = int.parse(pin[i]);
    if (curr != prev + 1 && curr != prev - 1) {
      isSequential = false;
      break;
    }
  }
  if (isSequential) {
    return true;
  }

  // Check for repeated pairs (e.g., 1212, 3434)
  if (pin.length >= 4 && pin.length.isEven) {
    final String firstHalf = pin.substring(0, pin.length ~/ 2);
    final String secondHalf = pin.substring(pin.length ~/ 2);
    if (firstHalf == secondHalf) {
      return true;
    }
  }

  // Check for keyboard patterns (common on numeric keypads)
  final keyboardPatterns = [
    '1478',
    '8741',
    '2580',
    '0852',
    '1357',
    '7531',
    '3690',
    '0963',
  ];
  if (keyboardPatterns.contains(pin)) {
    return true;
  }

  // Check for additional year patterns not in the set (1900-1929)
  if (pin.length == 4) {
    final int? year = int.tryParse(pin);
    if (year != null && year >= 1900 && year < 1930) {
      return true;
    }
  }

  return false;
}

Future<PinRegistrationStatus> registerPin(
  final BuildContext context,
  final String key,
) async {
  final pin = await showPinSetupDialog(context);

  if (pin == null || pin.isEmpty) {
    return PinRegistrationStatus.emptyPin;
  }
  if (pin.length < 4) {
    return PinRegistrationStatus.pinTooShort;
  }
  if (pin == pin.split('').reversed.join()) {
    return PinRegistrationStatus.pinIsPalindrome;
  }
  if (_isEasyPin(pin)) {
    return PinRegistrationStatus.pinTooEasy;
  }

  try {
    await secureStorage.write(key: key, value: pin);
    await secureStorage.write(
      key: 'steady_yes_decoy_pin',
      value: pin.split('').reversed.join(),
    );
    return PinRegistrationStatus.success;
  } catch (e) {
    debugPrint('Error writing PIN to secure storage: $e');
    return PinRegistrationStatus.storageError;
  }
}

Future<PinConfirmationStatus> confirmPin(
  final BuildContext context,
  final String key,
  final String keyLabel,
) async {
  try {
    final storedPin = await secureStorage.read(key: key);
    if (storedPin == null) {
      return PinConfirmationStatus.noStoredPin;
    }

    if (!context.mounted) {
      return PinConfirmationStatus.mismatch;
    }
    final pin = await showPinEntryDialog(context);
    if (pin == null) {
      // User cancelled dialog
      return PinConfirmationStatus.mismatch; // Or a specific cancelled status
    }

    if (pin != storedPin) {
      return PinConfirmationStatus.mismatch;
    }
    return PinConfirmationStatus.success;
  } catch (e) {
    debugPrint('Error during PIN confirmation: $e');
    return PinConfirmationStatus.storageError;
  }
}

Future<BiometricRegistrationStatus> registerBiometrics(
  final BuildContext context,
) async {
  try {
    final canAuthenticateWithBiometrics = await localAuth.canCheckBiometrics;
    final isDeviceSupported = await localAuth.isDeviceSupported();

    if (!canAuthenticateWithBiometrics || !isDeviceSupported) {
      await secureStorage.write(
        key: 'steady_yes_pin_only_enabled',
        value: 'true',
      );
      return BiometricRegistrationStatus.deviceNotSupportedOrNoBiometrics;
    }

    final availableBiometrics = await localAuth.getAvailableBiometrics();
    final hasStrongBiometric =
        availableBiometrics.contains(BiometricType.strong) ||
        availableBiometrics.contains(BiometricType.face) ||
        availableBiometrics.contains(BiometricType.fingerprint);

    if (hasStrongBiometric) {
      bool didAuthenticate = false;
      try {
        didAuthenticate = await localAuth.authenticate(
          localizedReason: 'Enable biometric authentication',
          options: const AuthenticationOptions(
            biometricOnly: true,
            stickyAuth: true,
          ),
        );
      } catch (e) {
        // This catch block might be for platform exceptions before auth dialog,
        // or if useErrorDialogs is false. With useErrorDialogs: true, typically
        // local_auth handles showing errors to the user.
        debugPrint('Exception during localAuth.authenticate: $e');
        return BiometricRegistrationStatus.authenticationFailed;
      }

      if (didAuthenticate) {
        await secureStorage.write(
          key: 'steady_yes_strong_biometrics_enabled',
          value: 'true',
        );
        return BiometricRegistrationStatus.strongBiometricsEnabled;
      } else {
        // User might have cancelled biometric authentication
        return BiometricRegistrationStatus.authenticationFailed;
      }
    } else if (availableBiometrics.isNotEmpty) {
      // Only weak biometrics available
      await secureStorage.write(
        key: 'steady_yes_only_weak_biometrics_enabled',
        value: 'true',
      );
      return BiometricRegistrationStatus.weakBiometricsPinOnly;
    } else {
      // No biometrics of any kind
      await secureStorage.write(
        key: 'steady_yes_pin_only_enabled',
        value: 'true',
      );
      return BiometricRegistrationStatus.noBiometricsPinOnly;
    }
  } catch (e) {
    debugPrint('Error registering biometrics: $e');
    return BiometricRegistrationStatus.storageError;
  }
}

Future<bool> authenticateUser(final BuildContext context) async {
  try {
    final hasOnboarded =
        await secureStorage.read(key: 'steady_yes_onboarding_complete') ==
        'true';
    final strongBiometricsEnabled =
        await secureStorage.read(key: 'steady_yes_strong_biometrics_enabled') ==
        'true';
    final weakBiometricsOnlyEnabled =
        await secureStorage.read(
          key: 'steady_yes_only_weak_biometrics_enabled',
        ) ==
        'true';
    final pinOnlyEnabled =
        await secureStorage.read(key: 'steady_yes_only_pin_enabled') == 'true';

    if (!hasOnboarded) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'You need to onboard your biometrics and PIN in the Accounts tab first.',
            ),
          ),
        );
        Navigator.of(context).popUntil((final route) => route.isFirst);
      }
      return false;
    }

    // Try biometrics if enabled
    if (strongBiometricsEnabled || weakBiometricsOnlyEnabled) {
      try {
        final didAuthenticate = await localAuth.authenticate(
          localizedReason: 'Authenticate to proceed',
          options: const AuthenticationOptions(
            biometricOnly: true,
            stickyAuth: true,
          ),
        );
        if (didAuthenticate) {
          return true;
        }
      } catch (e) {
        // If biometrics fail, fall through to PIN if allowed
        if (!pinOnlyEnabled) {
          return false;
        }
      }
    }

    // Fall back to PIN if biometrics not enabled, failed, or PIN is the only method
    if (!context.mounted) {
      return false;
    }
    final enteredPin = await showPinEntryDialog(context);
    if (enteredPin == null) {
      return false; // User cancelled PIN entry
    }

    final storedPin = await secureStorage.read(key: 'steady_yes_primary_pin');
    return enteredPin == storedPin;
  } catch (e) {
    debugPrint('Authentication error: $e');
    return false;
  }
}

Future<String?> showPinSetupDialog(final BuildContext context) async {
  String? pin;
  return showDialog<String>(
    context: context,
    builder: (final context) => AlertDialog(
      title: const Text('Set your PIN'),
      content: TextField(
        obscureText: true,
        keyboardType: TextInputType.number,
        onChanged: (final value) => pin = value,
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(pin),
          child: const Text('Save'),
        ),
      ],
    ),
  );
}

Future<String?> showPinEntryDialog(final BuildContext context) async {
  String? pin;
  return showDialog<String>(
    context: context,
    builder: (final context) => AlertDialog(
      title: const Text('Enter your PIN'),
      content: TextField(
        obscureText: true,
        keyboardType: TextInputType.number,
        onChanged: (final value) => pin = value,
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(pin),
          child: const Text('Submit'),
        ),
      ],
    ),
  );
}
