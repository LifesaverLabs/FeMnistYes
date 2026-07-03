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
import 'package:safeword/service/ble_pairing_transport.dart';
import 'package:safeword/service/pairing_connection_manager.dart';
import 'package:safeword/service/pairing_protocol_service.dart';
import 'package:safeword/service/pairing_session_controller.dart';
import 'package:safeword/service/partner_message_codec.dart';
import 'package:safeword/service/unpair_notice_service.dart';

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

typedef _PairedRig = ({
  PairingSessionController controller,
  _FakePeripheral peripheral,
  PairingProtocolService partner,
  List<String> received,
});

void main() {
  late SafewordDatabase database;
  late int partnerId;
  final now = DateTime(2026, 7, 1, 22);

  setUp(() async {
    database = SafewordDatabase(NativeDatabase.memory());
    await database.customStatement(
      'INSERT INTO users (user_id, user_state, first_name, last_name, '
      'display_name, age, date_of_birth, gender, email, created_at, '
      "updated_at) VALUES ('user-0001', 'ACTIVE', 'A', 'B', 'AB', 30, "
      "'2000-01-01', 'OTHER', 'a@b.com', '2026-07-01', '2026-07-01')",
    );
    await database.customStatement(
      'INSERT INTO partners (user_id, display_name, is_current_partner) '
      "VALUES ('user-0001', 'Alex', 1)",
    );
    final row = await database
        .customSelect('SELECT last_insert_rowid() AS id')
        .getSingle();
    partnerId = row.data['id'] as int;
    await database.customStatement(
      'INSERT INTO partner_devices (partner_id, device_type, '
      'device_identifier, trust_level, is_active) VALUES ($partnerId, '
      "'bluetooth', 'AA:BB:CC', 4, 1)",
    );
  });

  tearDown(() async {
    await database.close();
  });

  Future<String?> userLastUnpair() async {
    final row = await database
        .customSelect('SELECT last_unpaired_at FROM users LIMIT 1')
        .getSingle();
    return row.data['last_unpaired_at'] as String?;
  }

  Future<String?> deviceUnpairedAt() async {
    final row = await database
        .customSelect(
          'SELECT unpaired_at FROM partner_devices '
          'WHERE partner_id = $partnerId',
        )
        .getSingle();
    return row.data['unpaired_at'] as String?;
  }

  Future<String?> disclosedLastUnpair() async {
    final row = await database
        .customSelect(
          'SELECT disclosed_last_unpair_at FROM partners '
          'WHERE partner_id = $partnerId',
        )
        .getSingle();
    return row.data['disclosed_last_unpair_at'] as String?;
  }

  _PairedRig pairedRig() {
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

  UnpairNoticeService serviceWith(
    final PairingSessionController controller, {
    final Future<void> Function({required String title, required String body})?
    notify,
    final bool enabled = true,
  }) => UnpairNoticeService(
    database: database,
    manager: PairingConnectionManager.forTest(controller),
    notify: notify,
    partnerName: 'Alex',
    clock: () => now,
    enabled: enabled,
  );

  Future<({UnpairNoticeService service, _PairedRig rig})> startedPairedRig({
    final Future<void> Function({required String title, required String body})?
    notify,
  }) async {
    final rig = pairedRig();
    await rig.controller.resumePairedSession();
    rig.peripheral.events_.add(PeripheralEvent.centralSubscribed);
    await Future<void>.delayed(Duration.zero);
    final service = serviceWith(rig.controller, notify: notify);
    await service.start(partnerId: partnerId);
    return (service: service, rig: rig);
  }

  group('announcing an unpair (I end the pairing)', () {
    test('tells the partner over the live channel and records it', () async {
      final setup = await startedPairedRig();

      await setup.service.announceUnpair(partnerId: partnerId);

      final notices = setup.rig.received
          .map(PartnerMessageCodec.decode)
          .whereType<PartnerMessage>()
          .where((final m) => m.type == PartnerMessageType.unpairNotice)
          .toList();
      expect(notices, hasLength(1));
      expect(notices.single.payload['at'], now.toIso8601String());

      // My own history records the goodbye — this is what a future
      // partner is told about.
      expect(await userLastUnpair(), now.toIso8601String());
      expect(await deviceUnpairedAt(), now.toIso8601String());

      await setup.service.dispose();
    });

    test('while unpaired: still records honestly, never throws', () async {
      final service = serviceWith(makeTestPairingController());

      await service.announceUnpair(partnerId: partnerId);

      expect(await userLastUnpair(), now.toIso8601String());
      await service.dispose();
    });
  });

  group('receiving an unpair notice (they ended the pairing)', () {
    test('notifies warmly and releases our side too', () async {
      final captured = <({String title, String body})>[];
      final setup = await startedPairedRig(
        notify: ({required final title, required final body}) async {
          captured.add((title: title, body: body));
        },
      );
      final rig = setup.rig;

      rig.peripheral.incoming.add(
        await rig.partner.sealData(
          PartnerMessageCodec.encode(
            type: PartnerMessageType.unpairNotice,
            payload: {'at': now.toIso8601String()},
            timestamp: now,
            seq: 3,
          ),
        ),
      );
      await Future<void>.delayed(Duration.zero);

      // The former partner hears it from us, by name, kindly.
      expect(captured, hasLength(1));
      expect(captured.single.body, contains('Alex'));

      // Our side releases: no phantom pairing lingers.
      expect(await rig.controller.loadPersistedSession(), isFalse);
      expect(await deviceUnpairedAt(), now.toIso8601String());
      // Their goodbye is a disconnection in my history too.
      expect(await userLastUnpair(), now.toIso8601String());

      await setup.service.dispose();
    });
  });

  group('the 7-day disclosure (FR-5)', () {
    Future<void> injectDisclosure(
      final _PairedRig rig,
      final String? lastUnpairAt,
    ) async {
      rig.peripheral.incoming.add(
        await rig.partner.sealData(
          PartnerMessageCodec.encode(
            type: PartnerMessageType.pairDisclosure,
            payload: {'lastUnpairAt': lastUnpairAt},
            timestamp: now,
            seq: 9,
          ),
        ),
      );
      await Future<void>.delayed(Duration.zero);
    }

    test('a disclosure within the window is stored and surfaced', () async {
      final setup = await startedPairedRig();
      final twoDaysAgo = now.subtract(const Duration(days: 2));

      await injectDisclosure(setup.rig, twoDaysAgo.toIso8601String());

      expect(await disclosedLastUnpair(), twoDaysAgo.toIso8601String());
      expect(setup.service.partnerRecentUnpair.value, twoDaysAgo);
      await setup.service.dispose();
    });

    test('an old disclosure is outside the window: nothing stored', () async {
      final setup = await startedPairedRig();
      final tenDaysAgo = now.subtract(const Duration(days: 10));

      await injectDisclosure(setup.rig, tenDaysAgo.toIso8601String());

      expect(await disclosedLastUnpair(), isNull);
      expect(setup.service.partnerRecentUnpair.value, isNull);
      await setup.service.dispose();
    });

    test('a null disclosure means nothing to tell', () async {
      final setup = await startedPairedRig();

      await injectDisclosure(setup.rig, null);

      expect(await disclosedLastUnpair(), isNull);
      expect(setup.service.partnerRecentUnpair.value, isNull);
      await setup.service.dispose();
    });

    test('shareDisclosure sends my raw timestamp — or an honest null', () async {
      final setup = await startedPairedRig();
      final received = setup.rig.received;

      // Nothing to disclose yet.
      await setup.service.shareDisclosure();
      // Something to disclose after an unpair happened last week.
      final threeDaysAgo = now.subtract(const Duration(days: 3));
      await database.customStatement(
        "UPDATE users SET last_unpaired_at = '${threeDaysAgo.toIso8601String()}'",
      );
      await setup.service.shareDisclosure();

      final disclosures = received
          .map(PartnerMessageCodec.decode)
          .whereType<PartnerMessage>()
          .where((final m) => m.type == PartnerMessageType.pairDisclosure)
          .toList();
      expect(disclosures, hasLength(2));
      expect(disclosures.first.payload['lastUnpairAt'], isNull);
      expect(
        disclosures.last.payload['lastUnpairAt'],
        threeDaysAgo.toIso8601String(),
      );
      await setup.service.dispose();
    });
  });

  group('build gating', () {
    test('a disabled service does nothing at all', () async {
      final rig = pairedRig();
      await rig.controller.resumePairedSession();
      rig.peripheral.events_.add(PeripheralEvent.centralSubscribed);
      await Future<void>.delayed(Duration.zero);

      final service = serviceWith(rig.controller, enabled: false);
      await service.start(partnerId: partnerId);
      await service.announceUnpair(partnerId: partnerId);
      await service.shareDisclosure();

      expect(rig.received, isEmpty);
      expect(await userLastUnpair(), isNull);
      await service.dispose();
    });
  });
}
