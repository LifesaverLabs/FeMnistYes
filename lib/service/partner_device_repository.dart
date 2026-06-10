// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

// Package imports:
import 'package:drift/drift.dart';

// Project imports:
import 'package:safeword/database/drift_database.dart' hide PartnerDevice;
import 'package:safeword/models/partner_device.dart';
import 'package:safeword/models/partner_profile.dart';

// Project imports:
// The Drift codegen emits its own PartnerDevice row class; we use the
// richer app model from lib/models instead.

/// Persists Bluetooth pairing results into the encrypted database:
/// `partner_devices` rows linked to the partner (migration 012 schema) and
/// the pairing-derived verification fields on the partner record.
///
/// Key material never reaches the database — session keys stay in secure
/// storage; only device identifiers and metadata are stored here.
class PartnerDeviceRepository {
  PartnerDeviceRepository(this._database, {final DateTime Function()? clock})
    : _clock = clock ?? DateTime.now;

  /// `verification_method` value marking a verification as pairing-derived.
  /// Only verifications carrying this marker are reverted when the device
  /// is forgotten.
  static const String bluetoothQrVerificationMethod = 'bluetooth_qr';

  /// Trust level recorded for a QR-authenticated pairing (1–5 scale).
  static const int pairedDeviceTrustLevel = 4;

  final SafewordDatabase _database;
  final DateTime Function() _clock;

  /// Registers a successful pairing for [partnerId] (FR-4.1/4.2).
  ///
  /// Idempotent upsert on (partner, bluetooth): re-pairing updates the
  /// existing row — refreshing the identifier and `last_seen`, and
  /// reactivating it if previously forgotten — rather than duplicating.
  Future<PartnerDevice> registerPairedDevice({
    required final int partnerId,
    required final String deviceIdentifier,
    final String? deviceName,
  }) async {
    final now = _clock().toIso8601String();
    final existing = await _bluetoothDeviceRow(partnerId);

    // Typed Variables, not a raw args list: the on-device
    // sqflite_sqlcipher executor rejects null binds in raw statements
    // ('bind value at index N is null'), and deviceName is legitimately
    // null — the advertiser side never learns one.
    if (existing == null) {
      await _database.customInsert(
        'INSERT INTO partner_devices (partner_id, device_type, '
        'device_identifier, device_name, trust_level, last_seen, is_active, '
        'created_at) VALUES (?, ?, ?, ?, ?, ?, 1, ?)',
        variables: [
          Variable.withInt(partnerId),
          Variable.withString(DeviceType.bluetooth.name),
          Variable.withString(deviceIdentifier),
          Variable<String>(deviceName),
          Variable.withInt(pairedDeviceTrustLevel),
          Variable.withString(now),
          Variable.withString(now),
        ],
      );
    } else {
      await _database.customUpdate(
        'UPDATE partner_devices SET device_identifier = ?, '
        'device_name = COALESCE(?, device_name), trust_level = ?, '
        'last_seen = ?, is_active = 1 WHERE device_id = ?',
        variables: [
          Variable.withString(deviceIdentifier),
          Variable<String>(deviceName),
          Variable.withInt(pairedDeviceTrustLevel),
          Variable.withString(now),
          Variable.withInt(existing['device_id'] as int),
        ],
      );
    }

    return (await activePairedDevice(partnerId: partnerId))!;
  }

  /// The partner's active paired Bluetooth device, or null.
  Future<PartnerDevice?> activePairedDevice({
    required final int partnerId,
  }) async {
    final row = await _bluetoothDeviceRow(partnerId, activeOnly: true);
    return row == null ? null : PartnerDevice.fromDatabase(row);
  }

  /// The active partner's id, or null when no partner profile exists yet.
  ///
  /// Pairing entry points use this to resolve the partner when launched
  /// without one (e.g. returning from the add-partner flow). Prefers the
  /// partner flagged current, but falls back to the most recent partner:
  /// rows created before migration 012 (or through paths that never set
  /// the flag) default to is_current_partner = 0, and a partner the user
  /// can see in their Account must never read as "add a partner first".
  Future<int?> currentPartnerId() async {
    final row = await _database
        .customSelect(
          'SELECT partner_id FROM partners '
          'ORDER BY is_current_partner DESC, updated_at DESC LIMIT 1',
        )
        .getSingleOrNull();
    return row?.data['partner_id'] as int?;
  }

  /// Whether any partner has an active paired Bluetooth device.
  ///
  /// Used by the Blitz Start post-session suggestion (FR-2.6), which is
  /// suppressed as soon as any pairing exists (v1 assumes one partner).
  Future<bool> hasAnyActivePairedDevice() async {
    final row = await _database
        .customSelect(
          'SELECT 1 FROM partner_devices '
          'WHERE device_type = ? AND is_active = 1 LIMIT 1',
          variables: [Variable.withString(DeviceType.bluetooth.name)],
        )
        .getSingleOrNull();
    return row != null;
  }

  /// Stores the pairing-time RSSI calibration sample (phones inches apart
  /// during the QR ceremony) for the partner's active Bluetooth device.
  Future<void> setReferenceRssi({
    required final int partnerId,
    required final int rssi,
  }) async {
    await _updateActiveDevice(partnerId, 'reference_rssi = ?', [rssi]);
  }

  /// The pairing-time RSSI calibration sample, or null for legacy pairings.
  Future<int?> referenceRssi({required final int partnerId}) async {
    final row = await _bluetoothDeviceRow(partnerId, activeOnly: true);
    return row?['reference_rssi'] as int?;
  }

  /// Sets this side's ambient proximity sensing opt-in (off by default).
  Future<void> setProximityOptIn({
    required final int partnerId,
    required final bool enabled,
  }) async {
    final flag = enabled ? 1 : 0;
    await _updateActiveDevice(partnerId, 'proximity_opt_in = ?', [flag]);
  }

  /// Whether this side has opted into ambient proximity sensing.
  Future<bool> proximityOptIn({required final int partnerId}) async {
    final row = await _bluetoothDeviceRow(partnerId, activeOnly: true);
    return row?['proximity_opt_in'] == 1;
  }

  /// Records what the partner reported about themselves in `status_sync`:
  /// their proximity opt-in and platform (for ambient role assignment).
  Future<void> recordPartnerProximityState({
    required final int partnerId,
    final bool? optIn,
    final String? platform,
  }) async {
    if (optIn != null) {
      final flag = optIn ? 1 : 0;
      await _updateActiveDevice(
        partnerId,
        'partner_opt_in_seen = ?, partner_opt_in_seen_at = ?',
        [flag, _clock().toIso8601String()],
      );
    }
    if (platform != null) {
      await _updateActiveDevice(partnerId, 'partner_platform = ?', [platform]);
    }
  }

  /// The partner's last reported proximity opt-in; null when never heard.
  Future<bool?> partnerProximityOptIn({required final int partnerId}) async {
    final row = await _bluetoothDeviceRow(partnerId, activeOnly: true);
    final seen = row?['partner_opt_in_seen'];
    return seen == null ? null : seen == 1;
  }

  /// The partner's last reported platform ('android'/'ios'), if known.
  Future<String?> partnerPlatform({required final int partnerId}) async {
    final row = await _bluetoothDeviceRow(partnerId, activeOnly: true);
    return row?['partner_platform'] as String?;
  }

  Future<void> _updateActiveDevice(
    final int partnerId,
    final String setClause,
    final List<Object?> args,
  ) async {
    await _database.customStatement(
      'UPDATE partner_devices SET $setClause '
      'WHERE partner_id = ? AND device_type = ? AND is_active = 1',
      [...args, partnerId, DeviceType.bluetooth.name],
    );
  }

  /// Records that the paired device was seen now (FR-4.4, reconnects).
  Future<void> touchLastSeen({required final int partnerId}) async {
    await _database.customStatement(
      'UPDATE partner_devices SET last_seen = ? '
      'WHERE partner_id = ? AND device_type = ? AND is_active = 1',
      [_clock().toIso8601String(), partnerId, DeviceType.bluetooth.name],
    );
  }

  /// Marks the paired device inactive, preserving the row for audit
  /// (FR-4.3, "Forget Paired Device").
  Future<void> deactivatePairedDevice({required final int partnerId}) async {
    await _database.customStatement(
      'UPDATE partner_devices SET is_active = 0 '
      'WHERE partner_id = ? AND device_type = ?',
      [partnerId, DeviceType.bluetooth.name],
    );
  }

  /// Raises the partner to [VerificationLevel.standard] for a completed
  /// QR-authenticated pairing (FR-3.3).
  ///
  /// Partners already at standard or above are left entirely untouched —
  /// including `verification_method` — so a stronger verification's
  /// provenance is preserved and never reverted by a later device forget.
  Future<void> upgradeVerificationForPairing({
    required final int partnerId,
  }) async {
    final partner = await _partnerRow(partnerId);
    if (partner == null) {
      return;
    }
    final currentLevel = partner['verification_level'] as int? ?? 0;
    if (currentLevel >= VerificationLevel.standard.index) {
      return;
    }
    await _database.customStatement(
      'UPDATE partners SET verification_level = ?, verification_method = ?, '
      'verification_timestamp = ?, updated_at = ? WHERE partner_id = ?',
      [
        VerificationLevel.standard.index,
        bluetoothQrVerificationMethod,
        _clock().toIso8601String(),
        _clock().toIso8601String(),
        partnerId,
      ],
    );
  }

  /// Reverts a pairing-derived verification when the device is forgotten.
  ///
  /// No-op unless the partner's current verification came from pairing
  /// (`verification_method == 'bluetooth_qr'`).
  Future<void> revertPairingVerification({required final int partnerId}) async {
    final partner = await _partnerRow(partnerId);
    if (partner == null ||
        partner['verification_method'] != bluetoothQrVerificationMethod) {
      return;
    }
    await _database.customStatement(
      'UPDATE partners SET verification_level = ?, verification_method = NULL, '
      'verification_timestamp = NULL, updated_at = ? WHERE partner_id = ?',
      [
        VerificationLevel.unverified.index,
        _clock().toIso8601String(),
        partnerId,
      ],
    );
  }

  Future<Map<String, dynamic>?> _bluetoothDeviceRow(
    final int partnerId, {
    final bool activeOnly = false,
  }) async {
    final row = await _database
        .customSelect(
          'SELECT * FROM partner_devices '
          'WHERE partner_id = ? AND device_type = ? '
          '${activeOnly ? 'AND is_active = 1 ' : ''}'
          'LIMIT 1',
          variables: [
            Variable.withInt(partnerId),
            Variable.withString(DeviceType.bluetooth.name),
          ],
        )
        .getSingleOrNull();
    return row?.data;
  }

  Future<Map<String, dynamic>?> _partnerRow(final int partnerId) async {
    final row = await _database
        .customSelect(
          'SELECT partner_id, verification_level, verification_method '
          'FROM partners WHERE partner_id = ?',
          variables: [Variable.withInt(partnerId)],
        )
        .getSingleOrNull();
    return row?.data;
  }
}
