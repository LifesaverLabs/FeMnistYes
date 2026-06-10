// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:intl/intl.dart';

// Project imports:
import 'package:safeword/database/drift_database.dart' hide PartnerDevice;
import 'package:safeword/models/partner_device.dart';
import 'package:safeword/models/partner_profile.dart';
import 'package:safeword/service/pairing_session_controller.dart';
import 'package:safeword/service/partner_device_repository.dart';

/// Account-screen row showing the partner's Bluetooth pairing status.
///
/// Pairing is blocked until a partner profile exists: with no [partner] the
/// tile directs the user to add one first. Otherwise it shows paired /
/// not-paired state — enriched with the registered device's name and
/// last-seen time when available (FR-3.1) — and opens the pairing screen.
///
/// Stateful so the paired probe re-runs when the user returns from the
/// pairing screen: forgetting a device there must flip this row back to
/// "Pair partner device" immediately, not on the next app start.
class PartnerDevicePairingTile extends StatefulWidget {
  const PartnerDevicePairingTile({
    required this.partner,
    this.store = const SecureStoragePairingStore(),
    this.repository,
    this.onReturned,
    super.key,
  });

  /// The active partner, or null when none exists yet.
  final PartnerProfile? partner;

  /// Secret store probed for pairing status; injectable for tests.
  final PairingSecretStore store;

  /// Injectable repository for tests; defaults to one backed by the
  /// encrypted app database.
  final PartnerDeviceRepository? repository;

  /// Invoked after returning from a screen this tile pushed, so the host
  /// can refresh sibling state (e.g. reload the partner cubit).
  final Future<void> Function()? onReturned;

  @override
  State<PartnerDevicePairingTile> createState() =>
      _PartnerDevicePairingTileState();
}

class _PartnerDevicePairingTileState extends State<PartnerDevicePairingTile> {
  late Future<String?> _deviceIdProbe;

  @override
  void initState() {
    super.initState();
    _deviceIdProbe = _probe();
  }

  @override
  void didUpdateWidget(final PartnerDevicePairingTile oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!identical(oldWidget.partner, widget.partner)) {
      _deviceIdProbe = _probe();
    }
  }

  Future<String?> _probe() =>
      PairingSessionController.persistedDeviceId(store: widget.store);

  Future<void> _navigate(final String route, {final Object? arguments}) async {
    await Navigator.pushNamed(context, route, arguments: arguments);
    // Whatever happened over there (paired, forgot, added a partner),
    // re-probe and let the host refresh its own state.
    if (mounted) {
      final probe = _probe();
      setState(() {
        _deviceIdProbe = probe;
      });
    }
    await widget.onReturned?.call();
  }

  @override
  Widget build(final BuildContext context) {
    final activePartner = widget.partner;
    if (activePartner == null) {
      return ListTile(
        leading: const Icon(Icons.bluetooth_disabled, color: Colors.grey),
        title: const Text('Add a partner to pair devices'),
        trailing: const Icon(Icons.arrow_forward_ios, size: 16),
        onTap: () => _navigate('/partnerProfile'),
      );
    }

    return FutureBuilder<String?>(
      future: _deviceIdProbe,
      builder: (final context, final snapshot) {
        final deviceId = snapshot.data;
        final paired = deviceId != null;
        return ListTile(
          leading: Icon(
            paired ? Icons.bluetooth_connected : Icons.bluetooth,
            color: paired ? Colors.green : null,
          ),
          title: Text(paired ? 'Partner device paired' : 'Pair partner device'),
          subtitle: paired
              ? _buildPairedSubtitle(activePartner.partnerId, deviceId)
              : const Text('Not paired — tap to pair'),
          trailing: const Icon(Icons.arrow_forward_ios, size: 16),
          onTap: () => _navigate(
            '/pairPartnerDevice',
            arguments: {'partnerId': activePartner.partnerId},
          ),
        );
      },
    );
  }

  /// Renders the secure-storage state immediately and upgrades to the
  /// registered device's name and last-seen once the database answers —
  /// metadata is a nicety, never a gate on the paired state.
  Widget _buildPairedSubtitle(final int partnerId, final String deviceId) {
    final fallback = deviceId.isEmpty
        ? 'Encrypted channel ready'
        : 'Device: $deviceId';
    return FutureBuilder<PartnerDevice?>(
      future: _loadDeviceMetadata(partnerId),
      builder: (final context, final snapshot) {
        final device = snapshot.data;
        if (device == null) {
          // Pending, errored, or a legacy pairing persisted before
          // database registration existed.
          return Text(fallback);
        }
        final label =
            device.deviceName ??
            (device.deviceIdentifier.isEmpty
                ? 'Encrypted channel ready'
                : 'Device: ${device.deviceIdentifier}');
        final lastSeen = device.lastSeen;
        return Text(
          lastSeen == null ? label : '$label · ${_lastSeenText(lastSeen)}',
        );
      },
    );
  }

  Future<PartnerDevice?> _loadDeviceMetadata(final int partnerId) async {
    try {
      final repo =
          widget.repository ??
          PartnerDeviceRepository(await SafewordDatabase.instance);
      return await repo.activePairedDevice(partnerId: partnerId);
    } catch (e) {
      debugPrint('Could not load paired device metadata: $e');
      return null;
    }
  }

  static String _lastSeenText(final DateTime lastSeen) {
    final days = DateTime.now().difference(lastSeen).inDays;
    if (days == 0) {
      return 'Last seen today';
    } else if (days == 1) {
      return 'Last seen yesterday';
    } else if (days < 7) {
      return 'Last seen $days days ago';
    }
    return 'Last seen ${DateFormat('MMM d, yyyy').format(lastSeen)}';
  }
}
