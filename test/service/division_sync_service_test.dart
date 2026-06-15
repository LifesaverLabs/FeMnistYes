// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

// Dart imports:
import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

// Package imports:
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

// Project imports:
import 'package:safeword/database/drift_database.dart';
import 'package:safeword/models/experience_preferences.dart';
import 'package:safeword/service/ble_pairing_transport.dart';
import 'package:safeword/service/division_sync_service.dart';
import 'package:safeword/service/experience_preferences_repository.dart';
import 'package:safeword/service/pairing_connection_manager.dart';
import 'package:safeword/service/pairing_protocol_service.dart';
import 'package:safeword/service/pairing_session_controller.dart';
import 'package:safeword/service/partner_message_codec.dart';

import '../helpers/pairing_test_fakes.dart';

/// Peripheral fake that delivers messages, unlike the shared Noop one.
class _FakePeripheral implements PeripheralPairingTransport {
  bool advertising = false;
  final StreamController<Uint8List> incoming =
      StreamController<Uint8List>.broadcast();
  final StreamController<PeripheralEvent> events_ =
      StreamController<PeripheralEvent>.broadcast();
  Future<Uint8List?> Function(Uint8List message)? onSend;

  @override
  Stream<Uint8List> get messages => incoming.stream;

  @override
  Stream<PeripheralEvent> get events => events_.stream;

  @override
  Future<void> startAdvertising() async => advertising = true;

  @override
  Future<void> stopAdvertising() async => advertising = false;

  @override
  Future<void> send(final Uint8List message) async {
    final reply = await onSend?.call(message);
    if (reply != null) {
      incoming.add(reply);
    }
  }

  @override
  Future<void> dispose() async {
    await incoming.close();
    await events_.close();
  }
}

void main() {
  late SafewordDatabase database;
  late ExperiencePreferencesRepository repository;
  late int partnerId;
  final now = DateTime(2026, 6, 10, 21);

  setUp(() async {
    database = SafewordDatabase(NativeDatabase.memory());
    repository = ExperiencePreferencesRepository(database, clock: () => now);
    await database.customStatement(
      'INSERT INTO users (user_id, user_state, first_name, last_name, '
      'display_name, age, date_of_birth, gender, email, created_at, '
      "updated_at) VALUES ('user-0001', 'ACTIVE', 'A', 'B', 'AB', 30, "
      "'2000-01-01', 'OTHER', 'a@b.com', '2026-06-10', '2026-06-10')",
    );
    await database.customStatement(
      'INSERT INTO partners (user_id, display_name, is_current_partner) '
      "VALUES ('user-0001', 'Alex', 1)",
    );
    final row = await database
        .customSelect('SELECT last_insert_rowid() AS id')
        .getSingle();
    partnerId = row.data['id'] as int;
  });

  tearDown(() async {
    await database.close();
  });

  ({
    PairingSessionController controller,
    _FakePeripheral peripheral,
    PairingProtocolService partner,
    List<String> received,
  })
  pairedRig() {
    final sessionKey = List<int>.generate(32, (final i) => i + 1);
    final peripheral = _FakePeripheral();
    final controller = PairingSessionController(
      centralTransport: NoopCentralTransport(),
      peripheralTransport: peripheral,
      store: InMemoryPairingStore({
        PairingSessionController.storageKeySessionKey: base64Encode(sessionKey),
      }),
    );
    final partner = PairingProtocolService.scanner()
      ..restoreSession(sessionKey);
    final received = <String>[];
    peripheral.onSend = (final message) async {
      final result = await partner.onMessageReceived(message);
      if (result.dataMessage != null) {
        received.add(result.dataMessage!);
      }
      return null;
    };
    return (
      controller: controller,
      peripheral: peripheral,
      partner: partner,
      received: received,
    );
  }

  test('shares my division over BLE and records the partner back', () async {
    final rig = pairedRig();
    await rig.controller.resumePairedSession();
    rig.peripheral.events_.add(PeripheralEvent.centralSubscribed);
    await Future<void>.delayed(Duration.zero);

    await repository.setUserDivision(ExperienceDivision.liberal);
    final service = DivisionSyncService(
      repository: repository,
      manager: PairingConnectionManager.forTest(rig.controller),
      partnerName: 'Alex',
      clock: () => now,
    );
    await service.start(partnerId: partnerId);

    // Outgoing: my division reaches the partner, sealed and typed.
    await service.shareMyDivision();
    final outgoing = rig.received
        .map(PartnerMessageCodec.decode)
        .whereType<PartnerMessage>()
        .where((final m) => m.type == PartnerMessageType.divisionSync)
        .toList();
    expect(outgoing, hasLength(1));
    expect(outgoing.single.payload['division'], 'liberal');

    // Incoming: the partner's sealed division records (verified) and
    // raises the disclosure moment.
    rig.peripheral.incoming.add(
      await rig.partner.sealData(
        PartnerMessageCodec.encode(
          type: PartnerMessageType.divisionSync,
          payload: {'division': 'centripetal'},
          timestamp: now,
          seq: 7,
        ),
      ),
    );
    await Future<void>.delayed(Duration.zero);

    final stated = await repository.partnerDivision(partnerId: partnerId);
    expect(stated.division, ExperienceDivision.centripetal);
    expect(stated.verified, isTrue);

    final disclosure = service.disclosure.value;
    expect(disclosure, isNotNull);
    expect(disclosure!.mine, ExperienceDivision.liberal);
    expect(disclosure.theirs, ExperienceDivision.centripetal);
    expect(disclosure.effective, ExperienceDivision.centripetal);

    await service.dispose();
  });

  test('does not send while unpaired', () async {
    final service = DivisionSyncService(
      repository: repository,
      manager: PairingConnectionManager.forTest(makeTestPairingController()),
      clock: () => now,
    );
    await service.start(partnerId: partnerId);
    await service.shareMyDivision(); // idle controller: no-op, no throw
    expect(service.disclosure.value, isNull);
    await service.dispose();
  });
}
