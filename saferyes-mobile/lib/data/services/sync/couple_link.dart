// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'dart:async';

import 'package:saferyes/core/util/clock.dart';
import 'package:saferyes/data/ledger/audit_ledger.dart';
import 'package:saferyes/data/services/flic/flic_config.dart';
import 'package:saferyes/data/services/listening/voiceprint_store.dart';
import 'package:saferyes/data/services/pairing/couple_sync_service.dart';
import 'package:saferyes/data/services/pairing/ecdh_key_service.dart';
import 'package:saferyes/data/services/sync/couple_link_manager.dart';
import 'package:saferyes/features/bond/cubit/bond_cubit.dart';
import 'package:saferyes/features/closeness/cubit/closeness_cubit.dart';
import 'package:saferyes/features/ground_rules/cubit/ground_rules_cubit.dart';
import 'package:saferyes/features/journal/cubit/clip_cubit.dart';
import 'package:saferyes/features/recordings/capture/clip_cipher.dart';
import 'package:saferyes/features/recordings/capture/rolling_audio_buffer.dart';
import 'package:saferyes/features/recordings/capture/session_recording_binder.dart';
import 'package:saferyes/features/recordings/capture/session_recording_service.dart';
import 'package:saferyes/features/recordings/consent/recording_authorization.dart';
import 'package:saferyes/features/recordings/models/sealed_recording.dart';
import 'package:saferyes/features/recordings/sync/couple_sync_recording_replicator.dart';
import 'package:saferyes/features/recordings/sync/recording_replicator.dart';
import 'package:saferyes/features/recordings/sync/recording_store.dart';
import 'package:saferyes/features/session/cubit/session_cubit.dart';
import 'package:saferyes/features/sti/cubit/sti_cubit.dart';

/// The whole runtime composition for one live pairing: it manages the BLE
/// couple-sync link (via [CoupleLinkManager]) and, while connected, stands up
/// the conflict-recording pipeline over that same link — a
/// [CoupleSyncRecordingReplicator] on the live service, a
/// [SessionRecordingService], and a [SessionRecordingBinder] driving it from
/// the session. Everything is torn down when the link drops.
///
/// The BLE + microphone specifics stay behind seams (`openTransport`,
/// `buildBuffer`), so the composition is device-independent and testable; the
/// device entry point supplies `openBleTransport` and `buildMicRollingBuffer`.
class CoupleLink {
  CoupleLink({
    required final Future<DisposableSyncTransport> Function() openTransport,
    required final Future<List<int>> Function() sessionKey,
    required final GroundRulesCubit groundRules,
    required final BondCubit bond,
    required final SessionCubit session,
    required final RollingAudioBuffer Function() buildBuffer,
    required final RecordingStore recordingStore,
    required final RecordingAuthorization authorization,
    required final List<int> clipKey,
    required final String linkId,
    required final String deviceId,
    required final String Function() newId,
    required final Clock clock,
    final FlicConfigRepository? flicConfig,
    final StiCubit? sti,
    final VoiceprintStore? voiceprints,
    final ClipCubit? clips,
    final ClosenessCubit? closeness,
    final AuditLedger? ledger,
    final EcdhKeyService? keys,
    final String? partnerSigningKeyBase64,
    final void Function()? onPartnerFrame,
  }) : _session = session,
       _buildBuffer = buildBuffer,
       _recordingStore = recordingStore,
       _authorization = authorization,
       _clipKey = clipKey,
       _linkId = linkId,
       _deviceId = deviceId,
       _newId = newId,
       _clock = clock,
       _ledger = ledger {
    _manager = CoupleLinkManager(
      openTransport: openTransport,
      sessionKey: sessionKey,
      groundRules: groundRules,
      bond: bond,
      session: session,
      flicConfig: flicConfig,
      sti: sti,
      voiceprints: voiceprints,
      clips: clips,
      closeness: closeness,
      keys: keys,
      partnerSigningKeyBase64: partnerSigningKeyBase64,
      onConnected: _attachRecording,
      onDisconnected: _detachRecording,
      onPartnerFrame: onPartnerFrame,
    );
  }

  final SessionCubit _session;
  final RollingAudioBuffer Function() _buildBuffer;
  final RecordingStore _recordingStore;
  final RecordingAuthorization _authorization;
  final List<int> _clipKey;
  final String _linkId;
  final String _deviceId;
  final String Function() _newId;
  final Clock _clock;
  final AuditLedger? _ledger;

  late final CoupleLinkManager _manager;
  CoupleSyncRecordingReplicator? _replicator;
  SessionRecordingBinder? _recordingBinder;
  StreamSubscription<ReceivedRecording>? _incomingSub;

  bool get isConnected => _manager.isConnected;

  Future<void> connect() => _manager.connect();

  Future<void> disconnect() => _manager.disconnect();

  void _attachRecording(final CoupleSyncService service) {
    final replicator = CoupleSyncRecordingReplicator(service);
    final recordingService = SessionRecordingService(
      buffer: _buildBuffer(),
      cipher: ClipCipher(_clipKey),
      store: _recordingStore,
      authorization: _authorization,
      linkId: () => _linkId,
      deviceId: _deviceId,
      newId: _newId,
      clock: _clock,
      replicator: replicator,
      ledger: _ledger,
    );
    _replicator = replicator;
    // Inbound partner clips are EQUALLY OWNED: the receiving phone must persist
    // the verified blob + metadata and ledger its own `clipSealed` so both
    // phones independently hold and account for the clip (a dropped
    // subscription here would silently discard the partner's copy).
    _incomingSub = replicator.incoming.listen(_onIncomingClip);
    _recordingBinder = SessionRecordingBinder(
      session: _session,
      sink: recordingService,
      newSessionId: _newId,
    );
  }

  /// Persists a clip received from the partner and records this phone's own
  /// ledger entry for it. The clip arrived already encrypted and hash-verified
  /// by the replicator, so we store the ciphertext as-is and mark it
  /// [ReplicationState.mirrored] — both phones now hold a verified copy.
  Future<void> _onIncomingClip(final ReceivedRecording received) async {
    final SealedRecording metadata = received.metadata.copyWith(
      replication: ReplicationState.mirrored,
    );
    await _recordingStore.putBlob(metadata.cipherRef, received.encryptedBytes);
    await _recordingStore.putMetadata(metadata);
    await _ledger?.record(AuditEventType.clipSealed, {
      'id': metadata.id,
      'linkId': metadata.linkId,
      'sessionId': metadata.sessionId,
      'trigger': metadata.trigger.name,
      'sha256': metadata.sha256,
      'received': true,
    });
  }

  void _detachRecording() {
    _incomingSub?.cancel();
    _incomingSub = null;
    _recordingBinder?.dispose();
    _recordingBinder = null;
    _replicator?.dispose();
    _replicator = null;
  }
}
