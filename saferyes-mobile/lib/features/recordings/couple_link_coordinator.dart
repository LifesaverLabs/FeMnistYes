// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'dart:async';

import 'package:saferyes/core/util/clock.dart';
import 'package:saferyes/data/ledger/audit_ledger.dart';
import 'package:saferyes/data/services/flic/flic_config.dart';
import 'package:saferyes/data/services/listening/voiceprint_store.dart';
import 'package:saferyes/data/services/pairing/couple_sync_service.dart';
import 'package:saferyes/data/services/pairing/ecdh_key_service.dart';
import 'package:saferyes/data/services/push/push_notification_service.dart';
import 'package:saferyes/data/services/sync/couple_link.dart';
import 'package:saferyes/features/bond/cubit/bond_cubit.dart';
import 'package:saferyes/features/closeness/cubit/closeness_cubit.dart';
import 'package:saferyes/features/ground_rules/cubit/ground_rules_cubit.dart';
import 'package:saferyes/features/journal/cubit/clip_cubit.dart';
import 'package:saferyes/features/partnership/cubit/partnership_cubit.dart';
import 'package:saferyes/features/partnership/cubit/partnership_state.dart';
import 'package:saferyes/features/recordings/capture/rolling_audio_buffer.dart';
import 'package:saferyes/features/recordings/consent/recording_authorization.dart';
import 'package:saferyes/features/recordings/sync/recording_store.dart';
import 'package:saferyes/features/session/cubit/session_cubit.dart';
import 'package:saferyes/features/sti/cubit/sti_cubit.dart';

/// The runtime glue that ties the pairing lifecycle to the conflict-recording +
/// couple-sync pipeline. It watches [PartnershipCubit] paired-state transitions
/// and, while the couple is paired, stands up exactly one live [CoupleLink]
/// (BLE couple sync + the recording pipeline over that same link); on unpair it
/// tears the link back down.
///
/// The device specifics — BLE transport and the microphone rolling buffer —
/// stay behind the injected `openTransport` / `buildBuffer` seams (real on
/// device; fakes in tests), so this coordinator is device-independent and
/// testable with the same doubles as `couple_link_test.dart`.
///
/// Recording remains fail-closed throughout: the [CoupleLink] it builds runs
/// every capture through [RecordingAuthorization]; this coordinator only decides
/// *when a link exists*, never whether a clip may be captured.
class CoupleLinkCoordinator {
  CoupleLinkCoordinator({
    required final PartnershipCubit partnership,
    required final Future<DisposableSyncTransport> Function() openTransport,
    required final Future<List<int>> Function() sessionKey,
    required final GroundRulesCubit groundRules,
    required final BondCubit bond,
    required final SessionCubit session,
    required final RollingAudioBuffer Function() buildBuffer,
    required final RecordingStore recordingStore,
    required final RecordingAuthorization authorization,
    required final List<int> clipKey,
    required final String Function() linkId,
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
    final PushNotificationService? push,
  }) : _partnership = partnership,
       _sti = sti,
       _push = push,
       _openTransport = openTransport,
       _sessionKey = sessionKey,
       _groundRules = groundRules,
       _bond = bond,
       _session = session,
       _flicConfig = flicConfig,
       _voiceprints = voiceprints,
       _clips = clips,
       _closeness = closeness,
       _buildBuffer = buildBuffer,
       _recordingStore = recordingStore,
       _authorization = authorization,
       _clipKey = clipKey,
       _linkId = linkId,
       _deviceId = deviceId,
       _newId = newId,
       _clock = clock,
       _ledger = ledger,
       _keys = keys,
       _partnerSigningKeyBase64 = partnerSigningKeyBase64;

  final PartnershipCubit _partnership;

  /// Real cross-distance push; `null` in demo/tests. Subscribed to the couple's
  /// wake topic while the link is up so relayed events reach this phone even
  /// when the partners are apart and BLE can't connect.
  final PushNotificationService? _push;
  String? _pushSubscribedLinkId;

  /// STI cubit for the "your partner booked a test" sync; `null` in demo/tests.
  final StiCubit? _sti;
  final Future<DisposableSyncTransport> Function() _openTransport;
  final Future<List<int>> Function() _sessionKey;
  final GroundRulesCubit _groundRules;
  final BondCubit _bond;
  final SessionCubit _session;
  final FlicConfigRepository? _flicConfig;
  final VoiceprintStore? _voiceprints;
  final ClipCubit? _clips;
  final ClosenessCubit? _closeness;
  final RollingAudioBuffer Function() _buildBuffer;
  final RecordingStore _recordingStore;
  final RecordingAuthorization _authorization;
  final List<int> _clipKey;
  final String Function() _linkId;
  final String _deviceId;
  final String Function() _newId;
  final Clock _clock;
  final AuditLedger? _ledger;
  final EcdhKeyService? _keys;
  final String? _partnerSigningKeyBase64;

  StreamSubscription<PartnershipState>? _sub;
  CoupleLink? _link;
  bool _paired = false;

  /// The live link while paired, or null. Exposed for tests/observability.
  CoupleLink? get link => _link;

  /// Begins watching paired-state transitions. If the couple is already paired
  /// (e.g. a returning subscriber on launch), the link is opened immediately.
  /// Call once from the composition root.
  void start() {
    _paired = _partnership.state.paired;
    _sub = _partnership.stream.listen(_onState);
    if (_paired) {
      unawaited(_openLink());
    }
  }

  void _onState(final PartnershipState state) {
    if (state.paired == _paired) {
      return;
    }
    _paired = state.paired;
    if (_paired) {
      unawaited(_openLink());
    } else {
      unawaited(_closeLink());
    }
  }

  Future<void> _openLink() async {
    if (_link != null) {
      return; // A link is already up; don't stack a second one.
    }
    final CoupleLink link = CoupleLink(
      openTransport: _openTransport,
      sessionKey: _sessionKey,
      groundRules: _groundRules,
      bond: _bond,
      session: _session,
      flicConfig: _flicConfig,
      voiceprints: _voiceprints,
      clips: _clips,
      closeness: _closeness,
      buildBuffer: _buildBuffer,
      recordingStore: _recordingStore,
      authorization: _authorization,
      clipKey: _clipKey,
      sti: _sti,
      linkId: _linkId(),
      deviceId: _deviceId,
      newId: _newId,
      clock: _clock,
      ledger: _ledger,
      keys: _keys,
      partnerSigningKeyBase64: _partnerSigningKeyBase64,
      // Foreground: wake this phone with a notification when a verified partner
      // frame arrives (the author's own frames never come back through inbound,
      // so this never fires for one's own action).
      onPartnerFrame: _push == null
          ? null
          : () => unawaited(_push.showPartnerUpdate()),
    );
    _link = link;
    // Subscribe to the couple's cloud wake topic for the lifetime of the link.
    final String id = _linkId();
    if (_push != null && id.isNotEmpty) {
      _pushSubscribedLinkId = id;
      unawaited(_push.subscribeToCouple(id));
    }
    await link.connect();
  }

  Future<void> _closeLink() async {
    final CoupleLink? link = _link;
    _link = null;
    final String? subscribed = _pushSubscribedLinkId;
    _pushSubscribedLinkId = null;
    if (_push != null && subscribed != null) {
      unawaited(_push.unsubscribeFromCouple(subscribed));
    }
    await link?.disconnect();
  }

  /// Stops watching and tears the live link down. Idempotent.
  Future<void> dispose() async {
    await _sub?.cancel();
    _sub = null;
    await _closeLink();
  }
}
