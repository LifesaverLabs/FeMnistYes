// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'dart:io' show Platform;

import 'package:permission_handler/permission_handler.dart';

/// Platform-free seam for the OS runtime-permission prompts the onboarding
/// "permissions" step asks for. Injected into `OnboardingCubit` so the flow is
/// fully testable with a fake, and the app supplies [PlatformPermissionService]
/// on device (spec 06 §3.4). Each method resolves `true` only when the user
/// actually grants the permission.
abstract interface class PermissionService {
  /// RECORD_AUDIO — needed for safeword listening and conflict recording.
  Future<bool> requestMicrophone();

  /// BLE scan/connect — needed for phone-to-phone pairing and the bystander
  /// button. On Android 12+ these are the split runtime permissions; on older
  /// Android they are install-time, and iOS maps them to its single prompt.
  Future<bool> requestBluetooth();

  /// POST_NOTIFICATIONS — needed for the safeword / SOS alerts.
  Future<bool> requestNotifications();
}

/// Real implementation over `package:permission_handler`. Device-only — see
/// MANUAL_TESTING_REQUIRED.md for on-device verification.
class PlatformPermissionService implements PermissionService {
  const PlatformPermissionService();

  @override
  Future<bool> requestMicrophone() async =>
      (await Permission.microphone.request()).isGranted;

  @override
  Future<bool> requestBluetooth() async {
    // iOS exposes a single Bluetooth permission; Android 12+ splits it into
    // scan/connect/advertise (older Android grants them at install time, which
    // permission_handler reports as granted).
    if (Platform.isIOS) {
      return (await Permission.bluetooth.request()).isGranted;
    }
    final Map<Permission, PermissionStatus> result = await <Permission>[
      Permission.bluetoothScan,
      Permission.bluetoothConnect,
      Permission.bluetoothAdvertise,
    ].request();
    // Scan + connect are the two the pairing / listening flows actually use;
    // advertise is only for the peripheral role and shouldn't gate the grant.
    return (result[Permission.bluetoothScan]?.isGranted ?? false) &&
        (result[Permission.bluetoothConnect]?.isGranted ?? false);
  }

  @override
  Future<bool> requestNotifications() async =>
      (await Permission.notification.request()).isGranted;
}
