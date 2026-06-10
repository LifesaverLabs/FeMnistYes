// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

// Package imports:
import 'package:drift/native.dart';
// Flutter imports:
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';

// Project imports:
import 'package:safeword/database/drift_database.dart'
    hide ProceptivitySchedule, ProceptivityState;
import 'package:safeword/models/proceptivity.dart';
import 'package:safeword/service/pairing_connection_manager.dart';
import 'package:safeword/service/proceptivity_repository.dart';
import 'package:safeword/service/proceptivity_service.dart';
import 'package:safeword/service/proximity_estimator.dart';
import 'package:safeword/service/proximity_service.dart';
import 'package:safeword/service/session_suggestion_service.dart';

import '../helpers/pairing_test_fakes.dart';

void main() {
  late SafewordDatabase database;
  late ProceptivityRepository repository;
  late ProceptivityService proceptivity;
  late ValueNotifier<ProximitySnapshot> proximity;
  late List<SessionSuggestion> notified;
  late int partnerId;
  var sessionActive = false;
  var storedMuted = false;
  var clockNow = DateTime(2026, 6, 10, 21);

  setUp(() async {
    database = SafewordDatabase(NativeDatabase.memory());
    repository = ProceptivityRepository(database, clock: () => clockNow);
    await database.customStatement(
      'INSERT INTO partners (user_id, display_name, is_current_partner) '
      "VALUES ('user-1', 'Alex', 1)",
    );
    final row = await database
        .customSelect('SELECT last_insert_rowid() AS id')
        .getSingle();
    partnerId = row.data['id'] as int;
    proceptivity = ProceptivityService(
      repository: repository,
      manager: PairingConnectionManager.forTest(makeTestPairingController()),
      clock: () => clockNow,
    );
    await proceptivity.start(partnerId: partnerId);
    proximity = ValueNotifier<ProximitySnapshot>(ProximitySnapshot.offline);
    notified = [];
    sessionActive = false;
    storedMuted = false;
  });

  tearDown(() async {
    await proceptivity.dispose();
    proximity.dispose();
    await database.close();
  });

  SessionSuggestionService makeService() => SessionSuggestionService(
    proceptivity: proceptivity,
    repository: repository,
    proximitySnapshot: proximity,
    isSessionActive: () async => sessionActive,
    notify: (final s) async => notified.add(s),
    loadMuted: () async => storedMuted,
    saveMuted: ({required final muted}) async => storedMuted = muted,
    clock: () => clockNow,
  );

  Future<void> bothGreen({
    final ProceptivityStatus mine = ProceptivityStatus.darkGreen,
    final ProceptivityStatus theirs = ProceptivityStatus.darkGreen,
  }) async {
    await proceptivity.setManual(partnerId: partnerId, status: mine);
    await proceptivity.recordRelayedPartnerStatus(theirs, clockNow);
  }

  group('SessionSuggestionService trigger matrix', () {
    test('fires when both partners are in a Green band', () async {
      final service = makeService();
      await service.start(partnerId: partnerId);

      await bothGreen();
      await Future<void>.delayed(Duration.zero);

      expect(service.current.value, isNotNull);
      expect(notified, hasLength(1));
      expect(notified.single.bothDarkGreen, isTrue);
      expect(notified.single.together, isFalse);
      await service.dispose();
    });

    test('does not fire when only one side is green', () async {
      final service = makeService();
      await service.start(partnerId: partnerId);

      await bothGreen(theirs: ProceptivityStatus.yellow);
      await Future<void>.delayed(Duration.zero);

      expect(service.current.value, isNull);
      expect(notified, isEmpty);
      await service.dispose();
    });

    test('does not fire when the partner status is unknown', () async {
      final service = makeService();
      await service.start(partnerId: partnerId);

      await proceptivity.setManual(
        partnerId: partnerId,
        status: ProceptivityStatus.darkGreen,
      );
      await Future<void>.delayed(Duration.zero);

      expect(notified, isEmpty);
      await service.dispose();
    });

    test('never fires during an active session', () async {
      sessionActive = true;
      final service = makeService();
      await service.start(partnerId: partnerId);

      await bothGreen();
      await Future<void>.delayed(Duration.zero);

      expect(notified, isEmpty);
      await service.dispose();
    });

    test('rate-limits to one suggestion per window', () async {
      final service = makeService();
      await service.start(partnerId: partnerId);

      await bothGreen();
      await Future<void>.delayed(Duration.zero);
      expect(notified, hasLength(1));

      // Statuses keep changing within the window: no second suggestion.
      await proceptivity.recordRelayedPartnerStatus(
        ProceptivityStatus.lightGreen,
        clockNow,
      );
      await Future<void>.delayed(Duration.zero);
      expect(notified, hasLength(1));

      // After the window, a fresh both-green fires again.
      clockNow = clockNow.add(const Duration(hours: 7));
      await proceptivity.recordRelayedPartnerStatus(
        ProceptivityStatus.darkGreen,
        clockNow,
      );
      await Future<void>.delayed(Duration.zero);
      expect(notified, hasLength(2));
      await service.dispose();
    });

    test('upgrades to the together tier when the phones are close', () async {
      proximity.value = const ProximitySnapshot(
        zone: ProximityZone.sameRoom,
        bars: 3,
        connected: true,
      );
      final service = makeService();
      await service.start(partnerId: partnerId);

      await bothGreen();
      await Future<void>.delayed(Duration.zero);

      expect(notified.single.together, isTrue);
      expect(notified.single.title, "You're together right now");
      await service.dispose();
    });

    test('mixed green intensities get the gentler copy', () async {
      final service = makeService();
      await service.start(partnerId: partnerId);

      await bothGreen(theirs: ProceptivityStatus.lightGreen);
      await Future<void>.delayed(Duration.zero);

      expect(notified.single.bothDarkGreen, isFalse);
      expect(notified.single.title, "You're both feeling Green");
      await service.dispose();
    });

    test(
      'the card clears when a partner drops out of the Green band',
      () async {
        final service = makeService();
        await service.start(partnerId: partnerId);
        await bothGreen();
        await Future<void>.delayed(Duration.zero);
        expect(service.current.value, isNotNull);

        await proceptivity.recordRelayedPartnerStatus(
          ProceptivityStatus.red,
          clockNow,
        );
        await Future<void>.delayed(Duration.zero);

        expect(service.current.value, isNull);
        expect(notified, hasLength(1)); // no extra notification either
        await service.dispose();
      },
    );

    test('far-away proximity stays in the non-together tier', () async {
      proximity.value = const ProximitySnapshot(
        zone: ProximityZone.far,
        bars: 1,
        connected: true,
      );
      final service = makeService();
      await service.start(partnerId: partnerId);

      await bothGreen();
      await Future<void>.delayed(Duration.zero);

      expect(notified.single.together, isFalse);
      await service.dispose();
    });

    test(
      'muted suggestions never fire, even with both partners Green',
      () async {
        storedMuted = true;
        final service = makeService();
        await service.start(partnerId: partnerId);
        expect(service.muted.value, isTrue);

        await bothGreen();
        await Future<void>.delayed(Duration.zero);

        expect(service.current.value, isNull);
        expect(notified, isEmpty);
        await service.dispose();
      },
    );

    test(
      'muting clears the showing card and persists the preference',
      () async {
        final service = makeService();
        await service.start(partnerId: partnerId);
        await bothGreen();
        await Future<void>.delayed(Duration.zero);
        expect(service.current.value, isNotNull);

        await service.setMuted(muted: true);

        expect(service.current.value, isNull);
        expect(storedMuted, isTrue);
        await service.dispose();
      },
    );

    test('unmuting re-evaluates and can fire immediately', () async {
      storedMuted = true;
      final service = makeService();
      await service.start(partnerId: partnerId);
      await bothGreen();
      await Future<void>.delayed(Duration.zero);
      expect(notified, isEmpty);

      await service.setMuted(muted: false);

      expect(storedMuted, isFalse);
      expect(service.current.value, isNotNull);
      expect(notified, hasLength(1));
      await service.dispose();
    });

    test('dismiss hides the card without resetting the rate limiter', () async {
      final service = makeService();
      await service.start(partnerId: partnerId);
      await bothGreen();
      await Future<void>.delayed(Duration.zero);
      expect(service.current.value, isNotNull);

      service.dismiss();
      expect(service.current.value, isNull);
      // Re-evaluation inside the window stays quiet.
      await service.evaluate();
      expect(notified, hasLength(1));
      await service.dispose();
    });
  });
}
