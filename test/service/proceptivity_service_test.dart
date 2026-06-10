// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

// Package imports:
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

// Project imports:
import 'package:safeword/database/drift_database.dart'
    hide ProceptivitySchedule, ProceptivityState;
import 'package:safeword/models/proceptivity.dart';
import 'package:safeword/service/pairing_connection_manager.dart';
import 'package:safeword/service/proceptivity_repository.dart';
import 'package:safeword/service/proceptivity_service.dart';

import '../helpers/pairing_test_fakes.dart';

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
