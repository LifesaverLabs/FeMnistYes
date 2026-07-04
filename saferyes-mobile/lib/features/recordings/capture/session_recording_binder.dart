// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'dart:async';

import 'package:saferyes/features/recordings/capture/session_recording_service.dart';
import 'package:saferyes/features/recordings/models/sealed_recording.dart';
import 'package:saferyes/features/session/cubit/session_cubit.dart';

/// Drives a [SessionRecordingSink] from a [SessionCubit]'s lifecycle: it starts
/// pre-roll buffering when a session goes active, seals a clip on each **yellow
/// or red** safeword, and discards on end.
///
/// It watches session *state* (`flashCount` + `flash`) rather than the
/// local-only safeword event stream, so a safeword raised by **either** partner
/// (a partner's synced safeword drives `flash`/`flashCount` too) seals a clip on
/// this phone — both devices record their own audio around the moment.
class SessionRecordingBinder {
  SessionRecordingBinder({
    required final SessionCubit session,
    required final SessionRecordingSink sink,
    required final String Function() newSessionId,
  }) : _sink = sink,
       _newSessionId = newSessionId {
    final SessionState initial = session.state;
    _wasActive = initial.active;
    _lastFlashCount = initial.flashCount;
    _subscription = session.stream.listen(_onState);
  }

  final SessionRecordingSink _sink;
  final String Function() _newSessionId;
  late final StreamSubscription<SessionState> _subscription;

  bool _wasActive = false;
  int _lastFlashCount = 0;
  String _sessionId = '';

  void _onState(final SessionState state) {
    if (state.active && !_wasActive) {
      _sessionId = _newSessionId();
      _lastFlashCount = state.flashCount; // baseline — don't seal on start
      _fire(_sink.onSessionStart());
    } else if (!state.active && _wasActive) {
      _fire(_sink.onSessionEnd());
    }
    _wasActive = state.active;

    if (state.active && state.flashCount > _lastFlashCount) {
      _lastFlashCount = state.flashCount;
      final RecordingTrigger? trigger = switch (state.flash) {
        SyFlash.yellow => RecordingTrigger.yellow,
        SyFlash.red => RecordingTrigger.red,
        SyFlash.green || null => null, // green never seals
      };
      if (trigger != null) {
        _fire(_sink.onSafeword(trigger, sessionId: _sessionId));
      }
    }
  }

  // Fire-and-forget: a capture failure must never crash the session.
  void _fire(final Future<Object?> future) =>
      unawaited(future.catchError((final Object _) => null));

  Future<void> dispose() => _subscription.cancel();
}
