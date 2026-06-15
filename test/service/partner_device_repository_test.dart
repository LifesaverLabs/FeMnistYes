// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

// Package imports:
import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

// Project imports:
import 'package:safeword/database/drift_database.dart';
import 'package:safeword/models/partner_device.dart';
import 'package:safeword/models/partner_profile.dart';
import 'package:safeword/service/partner_device_repository.dart';

void main() {
  late SafewordDatabase database;

  setUp(() {
    database = SafewordDatabase(NativeDatabase.memory());
  });

  tearDown(() async {
    await database.close();
  });

  /// Inserts a minimal partner row and returns its id.
  Future<int> insertPartner({
    final VerificationLevel level = VerificationLevel.unverified,
    final String? verificationMethod,
  }) async {
    await database.customStatement(
      'INSERT INTO partners (user_id, display_name, verification_level, '
      'verification_method, is_current_partner) VALUES (?, ?, ?, ?, 1)',
      ['user-1', 'Alex', level.index, verificationMethod],
    );
    final row = await database
        .customSelect('SELECT last_insert_rowid() AS id')
        .getSingle();
    return row.data['id'] as int;
  }

  Future<Map<String, dynamic>> readPartner(final int partnerId) async {
    final row = await database
        .customSelect(
          'SELECT * FROM partners WHERE partner_id = ?',
          variables: [Variable.withInt(partnerId)],
        )
        .getSingle();
    return row.data;
  }

  Future<List<Map<String, dynamic>>> readDevices(final int partnerId) async {
    final rows = await database
        .customSelect(
          'SELECT * FROM partner_devices WHERE partner_id = ?',
          variables: [Variable.withInt(partnerId)],
        )
        .get();
    return rows.map((final r) => r.data).toList();
  }

  group('registerPairedDevice', () {
    test(
      'inserts an active bluetooth device with authenticated trust',
      () async {
        final now = DateTime(2026, 6, 9, 12);
        final repository = PartnerDeviceRepository(database, clock: () => now);
        final partnerId = await insertPartner();

        final device = await repository.registerPairedDevice(
          partnerId: partnerId,
          deviceIdentifier: 'remote-abc',
          deviceName: "Alex's phone",
        );

        expect(device.partnerId, partnerId);
        expect(device.deviceType, DeviceType.bluetooth);
        expect(device.deviceIdentifier, 'remote-abc');
        expect(device.deviceName, "Alex's phone");
        expect(
          device.trustLevel,
          PartnerDeviceRepository.pairedDeviceTrustLevel,
        );
        expect(device.isActive, isTrue);
        expect(device.lastSeen, now);

        final rows = await readDevices(partnerId);
        expect(rows, hasLength(1));
        expect(rows.single['device_type'], 'bluetooth');
        expect(rows.single['is_active'], 1);
      },
    );

    test(
      're-pairing upserts the existing row instead of duplicating',
      () async {
        final repository = PartnerDeviceRepository(database);
        final partnerId = await insertPartner();

        final first = await repository.registerPairedDevice(
          partnerId: partnerId,
          deviceIdentifier: 'remote-old',
        );
        final second = await repository.registerPairedDevice(
          partnerId: partnerId,
          deviceIdentifier: 'remote-new',
        );

        expect(second.deviceId, first.deviceId);
        expect(second.deviceIdentifier, 'remote-new');
        expect(await readDevices(partnerId), hasLength(1));
      },
    );

    test('re-pairing reactivates a previously forgotten device', () async {
      final repository = PartnerDeviceRepository(database);
      final partnerId = await insertPartner();

      await repository.registerPairedDevice(
        partnerId: partnerId,
        deviceIdentifier: 'remote-abc',
      );
      await repository.deactivatePairedDevice(partnerId: partnerId);
      expect(await repository.activePairedDevice(partnerId: partnerId), isNull);

      final reRegistered = await repository.registerPairedDevice(
        partnerId: partnerId,
        deviceIdentifier: 'remote-abc',
      );
      expect(reRegistered.isActive, isTrue);
      expect(await readDevices(partnerId), hasLength(1));
    });
  });

  group('deactivatePairedDevice', () {
    test('marks the device inactive but keeps the row for audit', () async {
      final repository = PartnerDeviceRepository(database);
      final partnerId = await insertPartner();
      await repository.registerPairedDevice(
        partnerId: partnerId,
        deviceIdentifier: 'remote-abc',
      );

      await repository.deactivatePairedDevice(partnerId: partnerId);

      final rows = await readDevices(partnerId);
      expect(rows, hasLength(1));
      expect(rows.single['is_active'], 0);
      expect(await repository.activePairedDevice(partnerId: partnerId), isNull);
    });
  });

  group('currentPartnerId', () {
    test('returns null when no partner exists', () async {
      final repository = PartnerDeviceRepository(database);
      expect(await repository.currentPartnerId(), isNull);
    });

    test('returns the current partner id once one exists', () async {
      final repository = PartnerDeviceRepository(database);
      final partnerId = await insertPartner();
      expect(await repository.currentPartnerId(), partnerId);
    });

    test(
      'falls back to a partner never flagged current (pre-012 rows)',
      () async {
        final repository = PartnerDeviceRepository(database);
        await database.customStatement(
          'INSERT INTO partners (user_id, display_name, is_current_partner, '
          "created_at, updated_at) VALUES ('user-1', 'Alex', 0, "
          "'2025-01-01', '2025-01-01')",
        );
        final row = await database
            .customSelect('SELECT last_insert_rowid() AS id')
            .getSingle();

        expect(await repository.currentPartnerId(), row.data['id'] as int);
      },
    );

    test('prefers the flagged partner over an unflagged newer one', () async {
      final repository = PartnerDeviceRepository(database);
      final flaggedId = await insertPartner();
      await database.customStatement(
        'INSERT INTO partners (user_id, display_name, is_current_partner, '
        "created_at, updated_at) VALUES ('user-1', 'Sam', 0, "
        "'2030-01-01', '2030-01-01')",
      );

      expect(await repository.currentPartnerId(), flaggedId);
    });
  });

  group('hasAnyActivePairedDevice', () {
    test(
      'is false with no devices and true once a pairing is registered',
      () async {
        final repository = PartnerDeviceRepository(database);
        expect(await repository.hasAnyActivePairedDevice(), isFalse);

        final partnerId = await insertPartner();
        await repository.registerPairedDevice(
          partnerId: partnerId,
          deviceIdentifier: 'remote-abc',
        );
        expect(await repository.hasAnyActivePairedDevice(), isTrue);
      },
    );

    test('is false again after the device is forgotten', () async {
      final repository = PartnerDeviceRepository(database);
      final partnerId = await insertPartner();
      await repository.registerPairedDevice(
        partnerId: partnerId,
        deviceIdentifier: 'remote-abc',
      );

      await repository.deactivatePairedDevice(partnerId: partnerId);

      expect(await repository.hasAnyActivePairedDevice(), isFalse);
    });
  });

  group('proximity columns (migration 019)', () {
    test('stores and reads the pairing-time reference RSSI', () async {
      final repository = PartnerDeviceRepository(database);
      final partnerId = await insertPartner();
      await repository.registerPairedDevice(
        partnerId: partnerId,
        deviceIdentifier: 'remote-abc',
      );

      expect(await repository.referenceRssi(partnerId: partnerId), isNull);
      await repository.setReferenceRssi(partnerId: partnerId, rssi: -47);
      expect(await repository.referenceRssi(partnerId: partnerId), -47);
    });

    test('proximity opt-in defaults off and toggles', () async {
      final repository = PartnerDeviceRepository(database);
      final partnerId = await insertPartner();
      await repository.registerPairedDevice(
        partnerId: partnerId,
        deviceIdentifier: 'remote-abc',
      );

      expect(await repository.proximityOptIn(partnerId: partnerId), isFalse);
      await repository.setProximityOptIn(partnerId: partnerId, enabled: true);
      expect(await repository.proximityOptIn(partnerId: partnerId), isTrue);
      await repository.setProximityOptIn(partnerId: partnerId, enabled: false);
      expect(await repository.proximityOptIn(partnerId: partnerId), isFalse);
    });

    test('opt-in is false when no device is registered', () async {
      final repository = PartnerDeviceRepository(database);
      final partnerId = await insertPartner();
      expect(await repository.proximityOptIn(partnerId: partnerId), isFalse);
    });

    test('records the partner-reported opt-in and platform', () async {
      final now = DateTime(2026, 6, 10, 9);
      final repository = PartnerDeviceRepository(database, clock: () => now);
      final partnerId = await insertPartner();
      await repository.registerPairedDevice(
        partnerId: partnerId,
        deviceIdentifier: 'remote-abc',
      );

      await repository.recordPartnerProximityState(
        partnerId: partnerId,
        optIn: true,
        platform: 'android',
      );

      expect(
        await repository.partnerProximityOptIn(partnerId: partnerId),
        isTrue,
      );
      expect(await repository.partnerPlatform(partnerId: partnerId), 'android');
    });
  });

  group('touchLastSeen', () {
    test('updates last_seen on the active device', () async {
      var now = DateTime(2026, 6, 9, 12);
      final repository = PartnerDeviceRepository(database, clock: () => now);
      final partnerId = await insertPartner();
      await repository.registerPairedDevice(
        partnerId: partnerId,
        deviceIdentifier: 'remote-abc',
      );

      now = DateTime(2026, 6, 10, 8, 30);
      await repository.touchLastSeen(partnerId: partnerId);

      final device = await repository.activePairedDevice(partnerId: partnerId);
      expect(device!.lastSeen, DateTime(2026, 6, 10, 8, 30));
    });
  });

  group('upgradeVerificationForPairing', () {
    test(
      'raises an unverified partner to standard with method and time',
      () async {
        final now = DateTime(2026, 6, 9, 12);
        final repository = PartnerDeviceRepository(database, clock: () => now);
        final partnerId = await insertPartner();

        await repository.upgradeVerificationForPairing(partnerId: partnerId);

        final partner = await readPartner(partnerId);
        expect(partner['verification_level'], VerificationLevel.standard.index);
        expect(
          partner['verification_method'],
          PartnerDeviceRepository.bluetoothQrVerificationMethod,
        );
        expect(partner['verification_timestamp'], now.toIso8601String());
      },
    );

    test('raises a basic partner to standard', () async {
      final repository = PartnerDeviceRepository(database);
      final partnerId = await insertPartner(level: VerificationLevel.basic);

      await repository.upgradeVerificationForPairing(partnerId: partnerId);

      final partner = await readPartner(partnerId);
      expect(partner['verification_level'], VerificationLevel.standard.index);
    });

    test('never lowers a partner already above standard', () async {
      final repository = PartnerDeviceRepository(database);
      final partnerId = await insertPartner(
        level: VerificationLevel.enhanced,
        verificationMethod: 'id',
      );

      await repository.upgradeVerificationForPairing(partnerId: partnerId);

      final partner = await readPartner(partnerId);
      expect(partner['verification_level'], VerificationLevel.enhanced.index);
      // The stronger verification's provenance is preserved.
      expect(partner['verification_method'], 'id');
    });
  });

  group('revertPairingVerification', () {
    test('reverts a pairing-derived verification to unverified', () async {
      final repository = PartnerDeviceRepository(database);
      final partnerId = await insertPartner();
      await repository.upgradeVerificationForPairing(partnerId: partnerId);

      await repository.revertPairingVerification(partnerId: partnerId);

      final partner = await readPartner(partnerId);
      expect(partner['verification_level'], VerificationLevel.unverified.index);
      expect(partner['verification_method'], isNull);
      expect(partner['verification_timestamp'], isNull);
    });

    test('leaves verification from other methods untouched', () async {
      final repository = PartnerDeviceRepository(database);
      final partnerId = await insertPartner(
        level: VerificationLevel.enhanced,
        verificationMethod: 'id',
      );

      await repository.revertPairingVerification(partnerId: partnerId);

      final partner = await readPartner(partnerId);
      expect(partner['verification_level'], VerificationLevel.enhanced.index);
      expect(partner['verification_method'], 'id');
    });
  });
}
