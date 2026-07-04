// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'package:saferyes/core/util/clock.dart';
import 'package:saferyes/data/ledger/audit_ledger.dart';
import 'package:saferyes/data/services/pairing/couple_sync_service.dart';
import 'package:saferyes/data/services/pairing/ecdh_key_service.dart';
import 'package:saferyes/data/services/sync/couple_link_manager.dart';
import 'package:saferyes/features/bond/cubit/bond_cubit.dart';
import 'package:saferyes/features/ground_rules/cubit/ground_rules_cubit.dart';
import 'package:saferyes/features/recordings/capture/clip_cipher.dart';
import 'package:saferyes/features/recordings/capture/rolling_audio_buffer.dart';
import 'package:saferyes/features/recordings/capture/session_recording_binder.dart';
import 'package:saferyes/features/recordings/capture/session_recording_service.dart';
import 'package:saferyes/features/recordings/consent/recording_authorization.dart';
import 'package:saferyes/features/recordings/sync/couple_sync_recording_replicator.dart';
import 'package:saferyes/features/recordings/sync/recording_store.dart';
import 'package:saferyes/features/session/cubit/session_cubit.dart';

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
    final AuditLedger? ledger,
    final EcdhKeyService? keys,
    final String? partnerSigningKeyBase64,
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
      keys: keys,
      partnerSigningKeyBase64: partnerSigningKeyBase64,
      onConnected: _attachRecording,
      onDisconnected: _detachRecording,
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
    _recordingBinder = SessionRecordingBinder(
      session: _session,
      sink: recordingService,
      newSessionId: _newId,
    );
  }

  void _detachRecording() {
    _recordingBinder?.dispose();
    _recordingBinder = null;
    _replicator?.dispose();
    _replicator = null;
  }
}
