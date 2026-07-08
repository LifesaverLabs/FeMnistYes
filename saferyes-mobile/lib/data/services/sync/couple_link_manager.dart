// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'dart:async';
import 'package:flutter/foundation.dart' show debugPrint;
import 'package:saferyes/data/services/flic/flic_config.dart';
import 'package:saferyes/data/services/listening/voiceprint_store.dart';
import 'package:saferyes/data/services/pairing/couple_sync_service.dart';
import 'package:saferyes/data/services/pairing/ecdh_key_service.dart';
import 'package:saferyes/data/services/sync/live_couple_sync.dart';
import 'package:saferyes/features/bond/cubit/bond_cubit.dart';
import 'package:saferyes/features/closeness/cubit/closeness_cubit.dart';
import 'package:saferyes/features/ground_rules/cubit/ground_rules_cubit.dart';
import 'package:saferyes/features/journal/cubit/clip_cubit.dart';
import 'package:saferyes/features/session/cubit/session_cubit.dart';
import 'package:saferyes/features/sti/cubit/sti_cubit.dart';

/// Owns one live couple-sync link's lifecycle: open the transport, assemble
/// [LiveCoupleSync], and tear it all down when the link drops.
///
/// The BLE specifics are behind `openTransport` (a central connect or a
/// peripheral advertise, chosen by `pairingRoleFor`; a fake in tests) and
/// `sessionKey` (the derived pairing key), so the lifecycle logic here is
/// device-independent and testable. `onConnected` hands the live
/// [CoupleSyncService] to the app so it can attach the recording replicator;
/// `onDisconnected` fires once per drop/close.
class CoupleLinkManager {
  CoupleLinkManager({
    required final Future<DisposableSyncTransport> Function() openTransport,
    required final Future<List<int>> Function() sessionKey,
    required final GroundRulesCubit groundRules,
    required final BondCubit bond,
    required final SessionCubit session,
    final FlicConfigRepository? flicConfig,
    final StiCubit? sti,
    final VoiceprintStore? voiceprints,
    final ClipCubit? clips,
    final ClosenessCubit? closeness,
    final EcdhKeyService? keys,
    final String? partnerSigningKeyBase64,
    final void Function(CoupleSyncService service)? onConnected,
    final void Function()? onDisconnected,
    final void Function()? onPartnerFrame,
  }) : _openTransport = openTransport,
       _sessionKey = sessionKey,
       _groundRules = groundRules,
       _bond = bond,
       _session = session,
       _flicConfig = flicConfig,
       _sti = sti,
       _voiceprints = voiceprints,
       _clips = clips,
       _closeness = closeness,
       _keys = keys,
       _partnerSigningKeyBase64 = partnerSigningKeyBase64,
       _onConnected = onConnected,
       _onDisconnected = onDisconnected,
       _onPartnerFrame = onPartnerFrame;

  final Future<DisposableSyncTransport> Function() _openTransport;
  final Future<List<int>> Function() _sessionKey;
  final GroundRulesCubit _groundRules;
  final BondCubit _bond;
  final SessionCubit _session;
  final FlicConfigRepository? _flicConfig;
  final StiCubit? _sti;
  final VoiceprintStore? _voiceprints;
  final ClipCubit? _clips;
  final ClosenessCubit? _closeness;
  final EcdhKeyService? _keys;
  final String? _partnerSigningKeyBase64;
  final void Function(CoupleSyncService service)? _onConnected;
  final void Function()? _onDisconnected;
  final void Function()? _onPartnerFrame;

  bool _active = false;
  LiveCoupleSync? _live;
  DisposableSyncTransport? _transport;
  StreamSubscription<bool>? _connectionSub;

  bool get isConnected => _live != null;

  /// Opens the link and assembles the sync stack. No-op if already connected.
  ///
  /// The transport / session-key seams THROW by design when the link must
  /// stay closed (no durable partner, no persisted key — fail-closed, never
  /// a fabricated credential). That is an expected outcome, not a crash:
  /// it's caught here, logged, and leaves the manager ready to retry on the
  /// next paired-state edge.
  Future<void> connect() async {
    if (_live != null || _active) {
      return;
    }
    _active = true;
    final DisposableSyncTransport transport;
    final List<int> key;
    try {
      transport = await _openTransport();
      if (!_active) {
        // disconnect() was called while the transport was opening.
        await transport.dispose();
        return;
      }
      _transport = transport;
      key = await _sessionKey();
    } on Object catch (e) {
      debugPrint('[CoupleLink] link stays closed: $e');
      final DisposableSyncTransport? opened = _transport;
      _transport = null;
      _active = false;
      await opened?.dispose();
      return;
    }
    _live = LiveCoupleSync.connect(
      transport: transport,
      sessionKey: key,
      groundRules: _groundRules,
      bond: _bond,
      session: _session,
      sti: _sti,
      flicConfig: _flicConfig,
      voiceprints: _voiceprints,
      clips: _clips,
      closeness: _closeness,
      keys: _keys,
      partnerSigningKeyBase64: _partnerSigningKeyBase64,
      onPartnerFrame: _onPartnerFrame,
    );
    _connectionSub = transport.connectionStates.listen((final connected) {
      if (!connected) {
        unawaited(_handleDrop());
      }
    });
    _onConnected?.call(_live!.service);
  }

  Future<void> _handleDrop() async {
    if (_live == null) {
      return; // Already torn down.
    }
    _active = false;
    await _teardown();
    _onDisconnected?.call();
  }

  /// Tears the link down explicitly (unlink, app close). Idempotent.
  Future<void> disconnect() async {
    if (_live == null && !_active) {
      return;
    }
    final bool wasConnected = _live != null;
    _active = false;
    await _teardown();
    if (wasConnected) {
      _onDisconnected?.call();
    }
  }

  Future<void> _teardown() async {
    await _connectionSub?.cancel();
    _connectionSub = null;
    final live = _live;
    _live = null;
    await live?.dispose();
    final transport = _transport;
    _transport = null;
    await transport?.dispose();
  }
}
