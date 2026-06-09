// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

// Flutter imports:
import 'package:flutter/material.dart';

// Project imports:
import 'package:safeword/models/partner_profile.dart';
import 'package:safeword/service/pairing_session_controller.dart';

/// Account-screen row showing the partner's Bluetooth pairing status.
///
/// Pairing is blocked until a partner profile exists: with no [partner] the
/// tile directs the user to add one first. Otherwise it shows paired /
/// not-paired state and opens the pairing screen.
class PartnerDevicePairingTile extends StatelessWidget {
  const PartnerDevicePairingTile({
    required this.partner,
    this.store = const SecureStoragePairingStore(),
    super.key,
  });

  /// The active partner, or null when none exists yet.
  final PartnerProfile? partner;

  /// Secret store probed for pairing status; injectable for tests.
  final PairingSecretStore store;

  @override
  Widget build(final BuildContext context) {
    final activePartner = partner;
    if (activePartner == null) {
      return ListTile(
        leading: const Icon(Icons.bluetooth_disabled, color: Colors.grey),
        title: const Text('Add a partner to pair devices'),
        trailing: const Icon(Icons.arrow_forward_ios, size: 16),
        onTap: () => Navigator.pushNamed(context, '/partnerProfile'),
      );
    }

    return FutureBuilder<String?>(
      future: PairingSessionController.persistedDeviceId(store: store),
      builder: (final context, final snapshot) {
        final deviceId = snapshot.data;
        final paired = deviceId != null;
        return ListTile(
          leading: Icon(
            paired ? Icons.bluetooth_connected : Icons.bluetooth,
            color: paired ? Colors.green : null,
          ),
          title: Text(paired ? 'Partner device paired' : 'Pair partner device'),
          subtitle: Text(
            paired
                ? (deviceId.isEmpty
                      ? 'Encrypted channel ready'
                      : 'Device: $deviceId')
                : 'Not paired — tap to pair',
          ),
          trailing: const Icon(Icons.arrow_forward_ios, size: 16),
          onTap: () => Navigator.pushNamed(
            context,
            '/pairPartnerDevice',
            arguments: {'partnerId': activePartner.partnerId},
          ),
        );
      },
    );
  }
}
