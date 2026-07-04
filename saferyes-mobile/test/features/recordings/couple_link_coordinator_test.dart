// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'dart:async';
import 'dart:typed_data';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:saferyes/core/util/clock.dart';
import 'package:saferyes/data/db/app_database.dart';
import 'package:saferyes/data/repositories/settings_store.dart';
import 'package:saferyes/data/services/listening_service.dart';
import 'package:saferyes/data/services/pairing/couple_sync_service.dart';
import 'package:saferyes/data/services/pairing/message_framing.dart';
import 'package:saferyes/data/services/push/push_notification_service.dart';
import 'package:saferyes/domain/common.dart';
import 'package:saferyes/features/bond/cubit/bond_cubit.dart';
import 'package:saferyes/features/ground_rules/cubit/ground_rules_cubit.dart';
import 'package:saferyes/features/partnership/cubit/partnership_cubit.dart';
import 'package:saferyes/features/partnership/cubit/partnership_state.dart';
import 'package:saferyes/features/recordings/capture/rolling_audio_buffer.dart';
import 'package:saferyes/features/recordings/consent/recording_authorization.dart';
import 'package:saferyes/features/recordings/consent/recording_consent_repository.dart';
import 'package:saferyes/features/recordings/couple_link_coordinator.dart';
import 'package:saferyes/features/recordings/models/sealed_recording.dart';
import 'package:saferyes/features/recordings/sync/recording_store.dart';
import 'package:saferyes/features/session/cubit/session_cubit.dart';

class _FakePush implements PushNotificationService {
  String? subscribed;
  String? unsubscribed;
  int partnerUpdates = 0;

  @override
  Future<String?> initialize() async => 'fake-token';
  @override
  Future<void> subscribeToCouple(final String linkId) async =>
      subscribed = linkId;
  @override
  Future<void> unsubscribeFromCouple(final String linkId) async =>
      unsubscribed = linkId;
  @override
  Future<void> showPartnerUpdate() async => partnerUpdates++;
  @override
  Future<void> dispose() async {}
}

class _FakeTransport implements DisposableSyncTransport {
  _FakeTransport() {
    scheduleMicrotask(() => _conn.add(true));
  }
  final StreamController<Uint8List> _inbound =
      StreamController<Uint8List>.broadcast();
  final StreamController<bool> _conn = StreamController<bool>.broadcast();
  @override
  Stream<Uint8List> get inbound => _inbound.stream;
  @override
  Stream<bool> get connectionStates => _conn.stream;
  @override
  bool get isConnected => true;
  @override
  Future<void> send(final SealedMessage message) async {}
  @override
  Future<void> dispose() async {
    await _inbound.close();
    await _conn.close();
  }
}

class _FakeBuffer implements RollingAudioBuffer {
  bool started = false;
  @override
  bool get isRunning => started;
  @override
  Duration get window => const Duration(seconds: 10);
  @override
  void start() => started = true;
  @override
  Future<void> discard() async => started = false;
  @override
  Future<PreRolledCapture> sealFrom({required final Duration tail}) async =>
      PreRolledCapture(
        pcm: Uint8List.fromList(List<int>.generate(32, (final i) => i)),
        lead: const Duration(milliseconds: 10),
        total: const Duration(milliseconds: 40),
      );
}

Future<void> pump([final int turns = 12]) async {
  for (var i = 0; i < turns; i++) {
    await Future<void>.delayed(Duration.zero);
  }
}

void main() {
  test(
    'paired transition connects a link that seals clips; unpair disconnects',
    () async {
      final now = DateTime.utc(2026, 7, 4);
      final db = AppDatabase(NativeDatabase.memory());
      final store = SettingsStore(db);
      final auth = RecordingAuthorization(RecordingConsentRepository(store));
      // Local user's consent (accepting the T&C). Partner consent is captured by
      // the pairing flow below, against the stable linkId it establishes.
      await auth.acceptTerms(termsVersion: kRecordingTermsVersion, now: now);

      final recordingStore = InMemoryRecordingStore();
      final groundRules = GroundRulesCubit();
      final bond = BondCubit();
      final session = SessionCubit(
        clock: FixedClock(now),
        tickerEnabled: false,
        listening: SimulatedListeningService(),
      );
      // Starts UNPAIRED; the pairing flow flips it, which the coordinator watches.
      final partnership = PartnershipCubit(
        scenario: Scenario.newUser,
        clock: FixedClock(now),
        store: store,
        recordingAuthorization: auth,
      );
      var counter = 0;
      final push = _FakePush();

      final coordinator = CoupleLinkCoordinator(
        partnership: partnership,
        push: push,
        openTransport: () async => _FakeTransport(),
        sessionKey: () async => List<int>.generate(32, (final i) => i),
        groundRules: groundRules,
        bond: bond,
        session: session,
        buildBuffer: _FakeBuffer.new,
        recordingStore: recordingStore,
        authorization: auth,
        clipKey: List<int>.generate(32, (final i) => i + 1),
        linkId: () => partnership.state.linkId ?? 'unpaired',
        deviceId: 'device-A',
        newId: () => 'clip${counter++}',
        clock: FixedClock(now),
      );

      addTearDown(() async {
        await coordinator.dispose();
        await partnership.close();
        await groundRules.close();
        await bond.close();
        await session.close();
        await db.close();
      });

      coordinator.start();
      await pump();
      expect(coordinator.link, isNull, reason: 'no link while unpaired');

      // Pair: establishes the stable linkId + records partner consent, and flips
      // paired → the coordinator stands up the live link.
      partnership
        ..receiveScannedPairing(
          name: 'Robin',
          dateOfBirthIso: '1995-05-20',
          partnerId: 'p1',
        )
        ..confirmMatch(obResume: true);
      expect(partnership.state.paired, isTrue);
      expect(partnership.state.linkId, 'link_p1');
      await pump();

      final linkSnapshot = coordinator.link;
      expect(linkSnapshot, isNotNull);
      expect(linkSnapshot!.isConnected, isTrue);
      // Linking subscribes this phone to the couple's cloud wake topic.
      expect(push.subscribed, 'link_p1');
      expect(push.unsubscribed, isNull);

      // A session + a red safeword seals a clip through the whole live pipeline,
      // filed under the linkId the pairing established.
      session.startQuick();
      await pump();
      session.speakRed(Speaker.you);
      await pump();

      final clips = await recordingStore.list();
      expect(clips, hasLength(1));
      expect(clips.single.linkId, 'link_p1');
      expect(clips.single.trigger, RecordingTrigger.red);

      // Unpair tears the link back down.
      partnership.unlink();
      expect(partnership.state.paired, isFalse);
      await pump();
      expect(coordinator.link, isNull);
      expect(linkSnapshot.isConnected, isFalse);
      // Unlinking unsubscribes from the couple's wake topic.
      expect(push.unsubscribed, 'link_p1');
    },
  );
}
