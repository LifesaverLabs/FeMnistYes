// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'dart:async';
import 'dart:convert';

import 'package:saferyes/data/services/pairing/couple_sync_service.dart';
import 'package:saferyes/data/services/sync/feature_sync_handler.dart';

/// Base for handlers that mirror a slice of cubit state between the two
/// phones (last-writer-wins).
///
/// It watches the cubit's state [Stream]; whenever the synced [snapshot]
/// changes it enqueues that snapshot as an envelope, and inbound payloads are
/// handed to [apply]. A single-slot guard ([_lastSynced]) suppresses the echo
/// that would otherwise occur when applying a partner's change re-emits local
/// state — the resulting snapshot equals what just arrived, so it is not sent
/// back.
abstract class StateSyncHandler<S> implements FeatureSyncHandler {
  StateSyncHandler(final Stream<S> states, final S Function() readCurrentState)
    : _states = states,
      _readCurrentState = readCurrentState;

  final Stream<S> _states;
  final S Function() _readCurrentState;

  CoupleSyncService? _service;
  StreamSubscription<S>? _subscription;
  Map<String, Object?>? _lastSynced;

  /// The synced slice of [state], or null when there is nothing to sync
  /// (e.g. a mid-edit draft that should not leave this phone yet).
  Map<String, Object?>? snapshot(final S state);

  /// Applies a partner [payload] to the cubit. Implementations should set
  /// state without triggering their own re-broadcast beyond the state change.
  void apply(final Map<String, Object?> payload);

  @override
  void bind(final CoupleSyncService service) {
    _service = service;
    // Seed the guard with the current state so only genuine later changes
    // (not the initial state) are broadcast.
    _lastSynced = snapshot(_readCurrentState());
    _subscription = _states.listen(_onLocalState);
  }

  void _onLocalState(final S state) {
    final Map<String, Object?>? snap = snapshot(state);
    if (snap == null || _canonical(snap) == _canonical(_lastSynced)) {
      return;
    }
    _lastSynced = snap;
    unawaited(_service?.enqueue(type, snap));
  }

  /// Order-independent JSON of a (shallow) snapshot for change detection.
  static String? _canonical(final Map<String, Object?>? map) {
    if (map == null) {
      return null;
    }
    final sorted = Map<String, Object?>.fromEntries(
      map.entries.toList()
        ..sort((final a, final b) => a.key.compareTo(b.key)),
    );
    return jsonEncode(sorted);
  }

  @override
  void applyRemote(final Map<String, Object?> payload) {
    // Record before applying so the cubit emit this triggers is recognized as
    // already-synced and not echoed straight back to the partner.
    _lastSynced = payload;
    apply(payload);
  }

  @override
  Future<void> dispose() async {
    await _subscription?.cancel();
  }
}
