// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

// Flutter imports:
import 'package:flutter/material.dart';

// Project imports:
import 'package:safeword/database/drift_database.dart' hide PartnerDevice;
import 'package:safeword/models/consent_topic_config.dart';
import 'package:safeword/presentation/widgets/base_scaffold.dart';
import 'package:safeword/presentation/widgets/bluetooth_pairing.dart';
import 'package:safeword/service/pairing_session_controller.dart';
import 'package:safeword/service/partner_device_repository.dart';

/// Full-screen Bluetooth partner pairing, reachable from the Set-up Consent
/// topic card and the Partner & Account screen (route `/pairPartnerDevice`).
///
/// Pairing requires an existing partner profile; without [partnerId] the
/// screen explains why and directs the user to add a partner first.
///
/// On a successful handshake the paired device is registered in the
/// encrypted `partner_devices` table and the partner's verification is
/// raised to standard; forgetting the device deactivates the registration
/// and reverts pairing-derived verification.
class PartnerDevicePairingScreen extends StatelessWidget {
  const PartnerDevicePairingScreen({
    this.partnerId,
    this.currentConfig,
    this.controller,
    this.repository,
    this.bluetoothReadyOverride,
    super.key,
  });

  /// Builds the screen from `/pairPartnerDevice` route arguments
  /// (`partnerId`, optional `currentConfig`).
  static Widget fromRoute(final BuildContext context) {
    final args =
        ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
    return PartnerDevicePairingScreen(
      partnerId: args?['partnerId'] as int?,
      currentConfig: args?['currentConfig'] as ConsentTopicConfig?,
    );
  }

  /// The partner this device pairing belongs to. Pairing is blocked when
  /// null (no partner profile exists yet).
  final int? partnerId;

  /// Existing consent topic configuration when opened from Set-up Consent
  /// (used by the scoring integration phase).
  final ConsentTopicConfig? currentConfig;

  /// Injectable session controller for tests.
  final PairingSessionController? controller;

  /// Injectable repository for tests; defaults to one backed by the
  /// encrypted app database.
  final PartnerDeviceRepository? repository;

  /// Test seam passed through to [BluetoothPairingWidget].
  final Future<bool> Function()? bluetoothReadyOverride;

  Future<PartnerDeviceRepository> _resolveRepository() async =>
      repository ?? PartnerDeviceRepository(await SafewordDatabase.instance);

  Future<void> _handlePaired(final String? pairedDeviceId) async {
    final activePartnerId = partnerId;
    if (activePartnerId == null) {
      return;
    }
    try {
      final repo = await _resolveRepository();
      await repo.registerPairedDevice(
        partnerId: activePartnerId,
        deviceIdentifier: pairedDeviceId ?? '',
      );
      await repo.upgradeVerificationForPairing(partnerId: activePartnerId);
    } catch (e) {
      debugPrint('Failed to register paired device: $e');
    }
  }

  Future<void> _handleForgotten() async {
    final activePartnerId = partnerId;
    if (activePartnerId == null) {
      return;
    }
    try {
      final repo = await _resolveRepository();
      await repo.deactivatePairedDevice(partnerId: activePartnerId);
      await repo.revertPairingVerification(partnerId: activePartnerId);
    } catch (e) {
      debugPrint('Failed to deactivate paired device: $e');
    }
  }

  @override
  Widget build(final BuildContext context) => BaseScaffold(
    title: 'Pair Partner Device',
    canGoBack: true,
    body: partnerId == null
        ? _buildPartnerRequired(context)
        : SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: BluetoothPairingWidget(
              controller: controller,
              bluetoothReadyOverride: bluetoothReadyOverride,
              onPaired: _handlePaired,
              onForgotten: _handleForgotten,
            ),
          ),
  );

  Widget _buildPartnerRequired(final BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.person_add, size: 64, color: Colors.grey),
          const SizedBox(height: 16),
          Text(
            'Add a partner first',
            style: Theme.of(context).textTheme.titleLarge,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          const Text(
            'Device pairing links your partner’s phone to their profile. '
            'Add a partner before pairing.',
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 24),
          ElevatedButton.icon(
            onPressed: () => Navigator.pushNamed(context, '/partnerProfile'),
            icon: const Icon(Icons.person_add),
            label: const Text('Add Partner'),
          ),
        ],
      ),
    ),
  );
}
