import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:local_auth/local_auth.dart';

// Global secure storage instance for the entire app
final secureStorage = FlutterSecureStorage();
final localAuth = LocalAuthentication();

enum PinRegistrationStatus {
  success,
  emptyPin,
  pinTooShort,
  pinIsPalindrome,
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

Future<PinRegistrationStatus> registerPin(
  BuildContext context,
  String key,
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

  try {
    await secureStorage.write(key: key, value: pin);
    await secureStorage.write(
      key: "safer_yes_decoy_pin",
      value: pin.split('').reversed.join(),
    );
    return PinRegistrationStatus.success;
  } catch (e) {
    debugPrint("Error writing PIN to secure storage: $e");
    return PinRegistrationStatus.storageError;
  }
}

Future<PinConfirmationStatus> confirmPin(
  BuildContext context,
  String key,
  String keyLabel,
) async {
  try {
    final storedPin = await secureStorage.read(key: key);
    if (storedPin == null) {
      return PinConfirmationStatus.noStoredPin;
    }

    if (!context.mounted) return PinConfirmationStatus.storageError; // Check before using context in showPinEntryDialog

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
    debugPrint("Error during PIN confirmation: $e");
    return PinConfirmationStatus.storageError;
  }
}

Future<BiometricRegistrationStatus> registerBiometrics(
  BuildContext context,
) async {
  try {
    final canAuthenticateWithBiometrics = await localAuth.canCheckBiometrics;
    final isDeviceSupported = await localAuth.isDeviceSupported();

    if (!canAuthenticateWithBiometrics || !isDeviceSupported) {
      await secureStorage.write(
        key: 'safer_yes_pin_only_enabled',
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
            useErrorDialogs:
                true, // Let local_auth handle system dialogs for auth errors
          ),
        );
      } catch (e) {
        // This catch block might be for platform exceptions before auth dialog,
        // or if useErrorDialogs is false. With useErrorDialogs: true, typically
        // local_auth handles showing errors to the user.
        debugPrint("Exception during localAuth.authenticate: $e");
        return BiometricRegistrationStatus.authenticationFailed;
      }

      if (didAuthenticate) {
        await secureStorage.write(
          key: 'safer_yes_strong_biometrics_enabled',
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
        key: 'safer_yes_only_weak_biometrics_enabled',
        value: 'true',
      );
      return BiometricRegistrationStatus.weakBiometricsPinOnly;
    } else {
      // No biometrics of any kind
      await secureStorage.write(
        key: 'safer_yes_pin_only_enabled',
        value: 'true',
      );
      return BiometricRegistrationStatus.noBiometricsPinOnly;
    }
  } catch (e) {
    debugPrint("Error registering biometrics: $e");
    return BiometricRegistrationStatus.storageError;
  }
}

Future<bool> authenticateUser(BuildContext context) async {
  try {
    final hasOnboarded =
        await secureStorage.read(key: 'safer_yes_onboarding_complete') ==
        'true';
    final strongBiometricsEnabled =
        await secureStorage.read(key: 'safer_yes_strong_biometrics_enabled') ==
        'true';
    final weakBiometricsOnlyEnabled =
        await secureStorage.read(
          key: 'safer_yes_only_weak_biometrics_enabled',
        ) ==
        'true';
    final pinOnlyEnabled =
        await secureStorage.read(key: 'safer_yes_only_pin_enabled') == 'true';

    if (!hasOnboarded) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              "You need to onboard your biometrics and PIN in the Accounts tab first.",
            ),
          ),
        );
        Navigator.of(context).popUntil((route) => route.isFirst);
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
            useErrorDialogs: true,
          ),
        );
        if (didAuthenticate) return true;
      } catch (e) {
        // If biometrics fail, fall through to PIN if allowed
        if (!pinOnlyEnabled) return false;
      }
    }

    // Fall back to PIN if biometrics not enabled, failed, or PIN is the only method
    if (!context.mounted) return false; // Check before using context in showPinEntryDialog
    final enteredPin = await showPinEntryDialog(context);
    if (enteredPin == null) return false; // User cancelled PIN entry

    final storedPin = await secureStorage.read(key: 'safer_yes_primary_pin');
    return enteredPin == storedPin;
  } catch (e) {
    debugPrint('Authentication error: $e');
    return false;
  }
}

Future<String?> showPinSetupDialog(BuildContext context) async {
  String? pin;
  return await showDialog<String>(
    context: context,
    builder: (context) => AlertDialog(
      title: const Text('Set your PIN'),
      content: TextField(
        obscureText: true,
        keyboardType: TextInputType.number,
        onChanged: (value) => pin = value,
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

Future<String?> showPinEntryDialog(BuildContext context) async {
  String? pin;
  return await showDialog<String>(
    context: context,
    builder: (context) => AlertDialog(
      title: const Text('Enter your PIN'),
      content: TextField(
        obscureText: true,
        keyboardType: TextInputType.number,
        onChanged: (value) => pin = value,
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
