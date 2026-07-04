// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'dart:async';

import 'package:saferyes/data/services/listening_service.dart';
import 'package:saferyes/data/services/pairing/couple_sync_service.dart';
import 'package:saferyes/data/services/sync/feature_sync_handler.dart';
import 'package:saferyes/features/session/cubit/session_cubit.dart';

/// Relays live session safewords across the two phones so a safeword spoken on
/// one device alerts both.
///
/// Unlike the state-mirror handlers, session safewords are momentary EVENTS,
/// not a snapshot: this handler implements [FeatureSyncHandler] directly,
/// broadcasting each locally-spoken safeword as an envelope and applying each
/// inbound one as a partner-originated safeword. Attributing the inbound
/// safeword to the partner (never re-broadcasting it) is what keeps the two
/// phones from echoing an event back and forth.
class SessionSyncHandler implements FeatureSyncHandler {
  SessionSyncHandler(this._cubit);

  static const String kType = 'session_safeword';

  final SessionCubit _cubit;
  StreamSubscription<SafewordKind>? _subscription;

  @override
  String get type => kType;

  @override
  void bind(final CoupleSyncService service) {
    _subscription = _cubit.safewordEvents.listen((final kind) {
      service.enqueue(kType, {'kind': kind.name});
    });
  }

  @override
  void applyRemote(final Map<String, Object?> payload) {
    final String? name = payload['kind'] as String?;
    if (name == null) {
      return;
    }
    for (final kind in SafewordKind.values) {
      if (kind.name == name) {
        _cubit.applyRemoteSafeword(kind);
        return;
      }
    }
  }

  @override
  Future<void> dispose() async {
    await _subscription?.cancel();
  }
}
