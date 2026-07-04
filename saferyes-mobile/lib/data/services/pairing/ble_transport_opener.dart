// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'package:saferyes/data/services/pairing/ble_pairing_transport.dart';
import 'package:saferyes/data/services/pairing/ble_sync_transport.dart';
import 'package:saferyes/data/services/pairing/couple_sync_service.dart';
import 'package:saferyes/data/services/pairing/pairing_role.dart';

/// Establishes the live BLE [DisposableSyncTransport] for a paired link,
/// per [PairingRole] — the device-only end of the couple-sync stack (real
/// radios, so it is exercised through `MANUAL_TESTING_REQUIRED.md`, not
/// `flutter test`; the `CoupleLinkManager` logic above it is tested with fakes).
///
/// * **peripheral** — start advertising the pairing service and wrap the
///   advertiser transport;
/// * **central** — scan for the pairing service, connect to the first
///   candidate, and wrap the resulting channel.
///
/// A wrong connection is *safe but useless*: everything is AES-GCM-sealed with
/// the pairing session key, so a stranger's frames simply fail to decrypt and
/// are dropped. Verifying the partner's signing key over the channel (and
/// trying the next candidate on mismatch) is the hardening step.
Future<DisposableSyncTransport> openBleTransport({
  required final PairingRole role,
  final Duration scanTimeout = const Duration(seconds: 30),
  final CentralPairingTransport? central,
  final PeripheralPairingTransport? peripheral,
}) async {
  if (role == PairingRole.peripheral) {
    final transport = peripheral ?? BlePeripheralPairingTransport();
    await transport.startAdvertising();
    return PeripheralSyncTransport(transport);
  }

  final scanner = central ?? BleCentralPairingTransport();
  DiscoveredPairingDevice? candidate;
  await for (final device in scanner.scanForCandidates(timeout: scanTimeout)) {
    candidate = device;
    break; // First device advertising the pairing service.
  }
  if (candidate == null) {
    throw StateError('No paired partner found in range within $scanTimeout');
  }
  await scanner.stopScan();
  final channel = await scanner.connect(candidate);
  return PairingChannelSyncTransport(channel);
}
