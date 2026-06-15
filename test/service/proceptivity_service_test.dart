// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

// Dart imports:
import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

// Package imports:
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

// Project imports:
import 'package:safeword/database/drift_database.dart'
    hide ProceptivitySchedule, ProceptivityState;
import 'package:safeword/models/proceptivity.dart';
import 'package:safeword/service/ble_pairing_transport.dart';
import 'package:safeword/service/pairing_connection_manager.dart';
import 'package:safeword/service/pairing_protocol_service.dart';
import 'package:safeword/service/pairing_session_controller.dart';
import 'package:safeword/service/partner_message_codec.dart';
import 'package:safeword/service/proceptivity_repository.dart';
import 'package:safeword/service/proceptivity_service.dart';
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
  late ProceptivityRepository repository;
  late int partnerId;
  // Wednesday 2026-06-10 20:00.
  final now = DateTime(2026, 6, 10, 20);

  setUp(() async {
    database = SafewordDatabase(NativeDatabase.memory());
    repository = ProceptivityRepository(database, clock: () => now);
    await database.customStatement(
      'INSERT INTO partners (user_id, display_name, is_current_partner) '
      "VALUES ('user-1', 'Alex', 1)",
    );
    final row = await database
        .customSelect('SELECT last_insert_rowid() AS id')
        .getSingle();
    partnerId = row.data['id'] as int;
  });

  tearDown(() async {
    await database.close();
  });

  group('ProceptivityRepository', () {
    test('state defaults to red/manual when never written', () async {
      final state = await repository.state(partnerId: partnerId);
      expect(state.myStatus, ProceptivityStatus.red);
      expect(state.mode, ProceptivityMode.manual);
      expect(state.partnerStatus, isNull);
    });

    test('manual status round-trips with expiry', () async {
      await repository.setManualStatus(
        partnerId: partnerId,
        status: ProceptivityStatus.darkGreen,
        expiresAt: now.add(const Duration(hours: 4)),
      );
      final state = await repository.state(partnerId: partnerId);
      expect(state.myStatus, ProceptivityStatus.darkGreen);
      expect(state.manualExpiresAt, now.add(const Duration(hours: 4)));
    });

    test('partner status records with its report time', () async {
      await repository.recordPartnerStatus(
        partnerId: partnerId,
        status: ProceptivityStatus.lightGreen,
        reportedAt: now,
      );
      final state = await repository.state(partnerId: partnerId);
      expect(state.partnerStatus, ProceptivityStatus.lightGreen);
      expect(state.partnerStatusUpdatedAt, now);
    });

    test('windows add, list ordered, and remove', () async {
      final id = await repository.addWindow(
        partnerId: partnerId,
        dayOfWeek: 4, // Friday
        startMinute: 20 * 60,
        endMinute: 23 * 60,
        status: ProceptivityStatus.darkGreen,
      );
      await repository.addWindow(
        partnerId: partnerId,
        dayOfWeek: 2, // Wednesday
        startMinute: 19 * 60,
        endMinute: 22 * 60,
        status: ProceptivityStatus.lightGreen,
      );

      var windows = await repository.windows(partnerId: partnerId);
      expect(windows, hasLength(2));
      expect(windows.first.dayOfWeek, 2); // ordered by day

      await repository.removeWindow(scheduleId: id);
      windows = await repository.windows(partnerId: partnerId);
      expect(windows, hasLength(1));
    });
  });

  group('computeEffective', () {
    ProceptivityState manual({
      required final ProceptivityStatus status,
      final DateTime? expiresAt,
      final ProceptivityMode mode = ProceptivityMode.manual,
    }) => ProceptivityState(
      partnerId: 1,
      myStatus: status,
      mode: mode,
      manualExpiresAt: expiresAt,
    );

    const wednesdayEvening = ProceptivityWindow(
      scheduleId: 1,
      dayOfWeek: 2, // Wednesday
      startMinute: 19 * 60,
      endMinute: 22 * 60,
      status: ProceptivityStatus.lightGreen,
      isActive: true,
    );

    test('an unexpired manual selection wins over the schedule', () {
      expect(
        ProceptivityService.computeEffective(
          state: manual(
            status: ProceptivityStatus.red,
            expiresAt: now.add(const Duration(hours: 1)),
          ),
          windows: [wednesdayEvening],
          now: now,
        ),
        ProceptivityStatus.red,
      );
    });

    test('manual without expiry holds until changed', () {
      expect(
        ProceptivityService.computeEffective(
          state: manual(status: ProceptivityStatus.darkGreen),
          windows: const [],
          now: now,
        ),
        ProceptivityStatus.darkGreen,
      );
    });

    test('an expired manual selection falls back to the schedule', () {
      expect(
        ProceptivityService.computeEffective(
          state: manual(
            status: ProceptivityStatus.darkGreen,
            expiresAt: now.subtract(const Duration(minutes: 1)),
          ),
          windows: [wednesdayEvening], // 19:00-22:00 Wed; now is Wed 20:00
          now: now,
        ),
        ProceptivityStatus.lightGreen,
      );
    });

    test('schedule mode yields the window intensity inside a window', () {
      expect(
        ProceptivityService.computeEffective(
          state: manual(
            status: ProceptivityStatus.red,
            mode: ProceptivityMode.schedule,
          ),
          windows: [wednesdayEvening],
          now: now,
        ),
        ProceptivityStatus.lightGreen,
      );
    });

    test('outside every window the default is red', () {
      expect(
        ProceptivityService.computeEffective(
          state: manual(
            status: ProceptivityStatus.red,
            mode: ProceptivityMode.schedule,
          ),
          windows: [wednesdayEvening],
          now: DateTime(2026, 6, 11, 20), // Thursday
        ),
        ProceptivityStatus.red,
      );
    });

    test('window boundaries are inclusive start, exclusive end', () {
      final state = manual(
        status: ProceptivityStatus.red,
        mode: ProceptivityMode.schedule,
      );
      expect(
        ProceptivityService.computeEffective(
          state: state,
          windows: [wednesdayEvening],
          now: DateTime(2026, 6, 10, 19), // 19:00 sharp
        ),
        ProceptivityStatus.lightGreen,
      );
      expect(
        ProceptivityService.computeEffective(
          state: state,
          windows: [wednesdayEvening],
          now: DateTime(2026, 6, 10, 22), // 22:00 sharp
        ),
        ProceptivityStatus.red,
      );
    });

    test('inactive windows never apply', () {
      expect(
        ProceptivityService.computeEffective(
          state: manual(
            status: ProceptivityStatus.red,
            mode: ProceptivityMode.schedule,
          ),
          windows: [
            const ProceptivityWindow(
              scheduleId: 1,
              dayOfWeek: 2,
              startMinute: 0,
              endMinute: 1440,
              status: ProceptivityStatus.darkGreen,
              isActive: false,
            ),
          ],
          now: now,
        ),
        ProceptivityStatus.red,
      );
    });
  });

  group('ProceptivityService', () {
    test('setManual updates myStatus and notifies change listeners', () async {
      final service = ProceptivityService(
        repository: repository,
        manager: PairingConnectionManager.forTest(makeTestPairingController()),
        clock: () => now,
      );
      await service.start(partnerId: partnerId);
      expect(service.myStatus.value, ProceptivityStatus.red);

      final pushed = <ProceptivityStatus>[];
      service.onStatusChanged.add((final s) async => pushed.add(s));

      await service.setManual(
        partnerId: partnerId,
        status: ProceptivityStatus.darkGreen,
        duration: const Duration(hours: 4),
      );

      expect(service.myStatus.value, ProceptivityStatus.darkGreen);
      expect(pushed, [ProceptivityStatus.darkGreen]);
      await service.dispose();
    });

    test('useSchedule hands control to the windows', () async {
      final service = ProceptivityService(
        repository: repository,
        manager: PairingConnectionManager.forTest(makeTestPairingController()),
        clock: () => now, // Wednesday 20:00
      );
      await service.start(partnerId: partnerId);
      await repository.addWindow(
        partnerId: partnerId,
        dayOfWeek: 2, // Wednesday
        startMinute: 19 * 60,
        endMinute: 22 * 60,
        status: ProceptivityStatus.darkGreen,
      );

      await service.useSchedule(partnerId: partnerId);

      expect(service.myStatus.value, ProceptivityStatus.darkGreen);
      expect(
        (await repository.state(partnerId: partnerId)).mode,
        ProceptivityMode.schedule,
      );
      await service.dispose();
    });

    test(
      'myStatusContext reports the manual expiry while it governs',
      () async {
        final service = ProceptivityService(
          repository: repository,
          manager: PairingConnectionManager.forTest(
            makeTestPairingController(),
          ),
          clock: () => now,
        );
        await service.start(partnerId: partnerId);
        expect(service.myStatusContext.value.mode, ProceptivityMode.manual);
        expect(service.myStatusContext.value.manualUntil, isNull);

        await service.setManual(
          partnerId: partnerId,
          status: ProceptivityStatus.darkGreen,
          duration: const Duration(hours: 4),
        );

        expect(service.myStatusContext.value.mode, ProceptivityMode.manual);
        expect(
          service.myStatusContext.value.manualUntil,
          now.add(const Duration(hours: 4)),
        );
        await service.dispose();
      },
    );

    test('myStatusContext hands over to the schedule when the manual '
        'expiry passes', () async {
      var clockNow = now;
      final service = ProceptivityService(
        repository: repository,
        manager: PairingConnectionManager.forTest(makeTestPairingController()),
        clock: () => clockNow,
      );
      await service.start(partnerId: partnerId);
      await service.setManual(
        partnerId: partnerId,
        status: ProceptivityStatus.darkGreen,
        duration: const Duration(hours: 1),
      );
      expect(service.myStatusContext.value.mode, ProceptivityMode.manual);

      clockNow = now.add(const Duration(hours: 2));
      await service.refresh();

      // The windows (none) govern now: red, schedule, no expiry shown.
      expect(service.myStatus.value, ProceptivityStatus.red);
      expect(service.myStatusContext.value.mode, ProceptivityMode.schedule);
      expect(service.myStatusContext.value.manualUntil, isNull);
      await service.dispose();
    });

    test(
      'partnerStatusAt tracks reports and reloads after a restart',
      () async {
        final reportedAt = now.subtract(const Duration(hours: 3));
        final service = ProceptivityService(
          repository: repository,
          manager: PairingConnectionManager.forTest(
            makeTestPairingController(),
          ),
          clock: () => now,
        );
        await service.start(partnerId: partnerId);
        expect(service.partnerStatusAt.value, isNull);

        await service.recordRelayedPartnerStatus(
          ProceptivityStatus.lightGreen,
          reportedAt,
        );
        expect(service.partnerStatusAt.value, reportedAt);
        await service.dispose();

        // A fresh service (app restart) restores the timestamp from the DB.
        final restarted = ProceptivityService(
          repository: repository,
          manager: PairingConnectionManager.forTest(
            makeTestPairingController(),
          ),
          clock: () => now,
        );
        await restarted.start(partnerId: partnerId);
        expect(restarted.partnerStatus.value, ProceptivityStatus.lightGreen);
        expect(restarted.partnerStatusAt.value, reportedAt);
        await restarted.dispose();
      },
    );

    test('pushes green_status over BLE when paired and receives the partner '
        'status back', () async {
      final sessionKey = List<int>.generate(32, (final i) => i + 1);
      final peripheral = _FakePeripheral();
      final controller = PairingSessionController(
        centralTransport: NoopCentralTransport(),
        peripheralTransport: peripheral,
        store: InMemoryPairingStore({
          PairingSessionController.storageKeySessionKey: base64Encode(
            sessionKey,
          ),
        }),
      );
      await controller.resumePairedSession();
      final partnerProtocol = PairingProtocolService.scanner()
        ..restoreSession(sessionKey);
      final received = <String>[];
      peripheral.onSend = (final message) async {
        final result = await partnerProtocol.onMessageReceived(message);
        if (result.dataMessage != null) {
          received.add(result.dataMessage!);
        }
        return null;
      };
      // The partner reconnecting flips the restored session to paired.
      peripheral.events_.add(PeripheralEvent.centralSubscribed);
      await Future<void>.delayed(Duration.zero);

      final service = ProceptivityService(
        repository: repository,
        manager: PairingConnectionManager.forTest(controller),
        clock: () => now,
      );
      await service.start(partnerId: partnerId);

      // Outgoing: my change reaches the partner sealed and typed.
      await service.setManual(
        partnerId: partnerId,
        status: ProceptivityStatus.darkGreen,
      );
      final outgoing = received
          .map(PartnerMessageCodec.decode)
          .whereType<PartnerMessage>()
          .where((final m) => m.type == PartnerMessageType.greenStatus)
          .toList();
      expect(outgoing, hasLength(1));
      expect(outgoing.single.payload['status'], 'dark_green');

      // Incoming: the partner's sealed green_status lands in my state.
      peripheral.incoming.add(
        await partnerProtocol.sealData(
          PartnerMessageCodec.encode(
            type: PartnerMessageType.greenStatus,
            payload: {'status': 'light_green'},
            timestamp: now,
            seq: 9,
          ),
        ),
      );
      await Future<void>.delayed(const Duration(milliseconds: 50));

      expect(service.partnerStatus.value, ProceptivityStatus.lightGreen);
      expect(
        (await repository.state(partnerId: partnerId)).partnerStatus,
        ProceptivityStatus.lightGreen,
      );
      await service.dispose();
    });

    test('re-evaluation expires a manual selection', () async {
      var clockNow = now;
      final service = ProceptivityService(
        repository: ProceptivityRepository(database, clock: () => clockNow),
        manager: PairingConnectionManager.forTest(makeTestPairingController()),
        clock: () => clockNow,
        reevalInterval: const Duration(milliseconds: 40),
      );
      await service.start(partnerId: partnerId);
      await service.setManual(
        partnerId: partnerId,
        status: ProceptivityStatus.lightGreen,
        duration: const Duration(hours: 1),
      );
      expect(service.myStatus.value, ProceptivityStatus.lightGreen);

      // Time passes beyond the expiry; the timer notices.
      clockNow = now.add(const Duration(hours: 2));
      await Future<void>.delayed(const Duration(milliseconds: 100));

      expect(service.myStatus.value, ProceptivityStatus.red);
      await service.dispose();
    });
  });
}
