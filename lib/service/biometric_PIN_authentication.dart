import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:local_auth/local_auth.dart';

// Global secure storage instance for the entire app
final secureStorage = FlutterSecureStorage();
final localAuth = LocalAuthentication();

Future<bool> registerPin(BuildContext context, String key) async {
  final pin = await showPinSetupDialog(context);
  // Check if PIN is empty
  if (pin == null || pin.isEmpty) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('PIN cannot be empty.'),
        backgroundColor: Colors.red,
      ),
    );
    return false;
  }


  // Check if PIN is a palindrome
  if (pin.length < 4) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('PIN must be at least four numbers long.'),
        backgroundColor: Colors.red,
      ),
    );
    return false;
  }

  // Check if PIN is a palindrome
  if (pin == pin.split('').reversed.join()) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('PIN cannot be a palindrome for security reasons.'),
        backgroundColor: Colors.red,
      ),
    );
    return false;
  }

  await secureStorage.write(key: key, value: pin);
  await secureStorage.write(key: "safer_yes_decoy_pin", value: pin.split('').reversed.join());

  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Text('PIN set successfully.'),
    ),
  );
  return true;
}

Future<bool> confirmPin(BuildContext context, String key, String keyLabel) async {
  final storedPin = await secureStorage.read(key: key);

  final pin = await showPinEntryDialog(context);

  if (pin != storedPin) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('PIN does not match.'),
        backgroundColor: Colors.red,
      ),
    );
    return false;
  }

  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Text('$keyLabel confirmed successfully.'),
    ),
  );
  return true;
}

Future<bool> registerBiometrics(BuildContext context) async {
  final canAuthenticateWithBiometrics = await localAuth.canCheckBiometrics;
  final isDeviceSupported = await localAuth.isDeviceSupported();

  if (canAuthenticateWithBiometrics && isDeviceSupported) {
    final availableBiometrics = await localAuth.getAvailableBiometrics();

    final hasStrongBiometric =
        availableBiometrics.contains(BiometricType.strong) ||
        availableBiometrics.contains(BiometricType.face) ||
        availableBiometrics.contains(BiometricType.fingerprint);

    final hasAnyBiometric = availableBiometrics.isNotEmpty;

    if (hasStrongBiometric) {
      final didAuthenticate = await localAuth.authenticate(
        localizedReason: 'Enable biometric authentication',
        options: const AuthenticationOptions(
          biometricOnly: true,
          stickyAuth: true,
          useErrorDialogs: true,
        ),
      );

      if (didAuthenticate) {
        await secureStorage.write(
          key: 'safer_yes_strong_biometrics_enabled',
          value: 'true',
        );
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Strong biometrics enabled.'),
          ),
        );
      }
    } else if (hasAnyBiometric) {
      // Only weak biometrics available
      await secureStorage.write(
        key: 'safer_yes_only_weak_biometrics_enabled',
        value: 'true',
      );
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('PIN only. Only weak biometrics available.'),
        ),
      );
    }
    return true;
  }

  // No biometrics available
  await secureStorage.write(key: 'safer_yes_pin_only_enabled', value: 'true');
  ScaffoldMessenger.of(context).showSnackBar(
    const SnackBar(
      content: Text('PIN only. No biometrics available on this device.'),
    ),
  );
  return false;
}

Future<bool> authenticateUser(BuildContext context) async {
  try {
    final hasOnboarded = await secureStorage.read(key: 'safer_yes_onboarding_complete') == 'true';
    final strongBiometricsEnabled = await secureStorage.read(key: 'safer_yes_strong_biometrics_enabled') == 'true';
    final weakBiometricsOnlyEnabled = await secureStorage.read(key: 'safer_yes_only_weak_biometrics_enabled') == 'true';
    final pinOnlyEnabled = await secureStorage.read(key: 'safer_yes_only_pin_enabled') == 'true';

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
    builder:
        (context) => AlertDialog(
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
    builder:
        (context) => AlertDialog(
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
