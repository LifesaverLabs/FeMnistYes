import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:local_auth/local_auth.dart';

final secureStorage = FlutterSecureStorage();
final localAuth = LocalAuthentication();

Future<void> registerPinAndBiometrics(BuildContext context) async {
  final pin = await showPinSetupDialog(context);
  if (pin == null || pin.isEmpty) return;

  await secureStorage.write(key: 'user_pin', value: pin);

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
          key: 'strong_biometrics_enabled',
          value: 'true',
        );
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('PIN set and strong biometrics enabled.'),
          ),
        );
      }
    } else if (hasAnyBiometric) {
      // Only weak biometrics available
      await secureStorage.write(
        key: 'only_weak_biometrics_only_enabled',
        value: 'true',
      );
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('PIN set. Weak biometrics available but not used.'),
        ),
      );
    }
    await secureStorage.write(key: 'has_onboarded', value: 'true');
    return;
  }

  // No biometrics available
  await secureStorage.write(key: 'pin_only_enabled', value: 'true');
  ScaffoldMessenger.of(context).showSnackBar(
    const SnackBar(
      content: Text('PIN set. No biometrics available on this device.'),
    ),
  );
}

Future<bool> authenticateUser(BuildContext context) async {
  final hasOnboarded = await secureStorage.read(key: 'has_onboarded') == 'true';
  final strongBiometricsEnabled =
      await secureStorage.read(key: 'strong_biometrics_enabled') == 'true';
  final weakBiometricsOnlyEnabled =
      await secureStorage.read(key: 'only_weak_biometrics_enabled') == 'true';
  final pinOnlyEnabled =
      await secureStorage.read(key: 'only_pin_enabled') == 'true';

  if (!hasOnboarded) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          "You need to onboard your biometrics in the Accounts tab first.",
        ),
      ),
    );
    Navigator.of(context).popUntil((route) => route.isFirst);
  }

  if (strongBiometricsEnabled) {
    final didAuthenticate = await localAuth.authenticate(
      localizedReason: 'Authenticate to proceed',
      options: const AuthenticationOptions(biometricOnly: true),
    );
    if (didAuthenticate) return true;
  }

  final enteredPin = await showPinEntryDialog(context);
  final storedPin = await secureStorage.read(key: 'user_pin');
  return enteredPin == storedPin;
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
