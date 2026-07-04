// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'package:saferyes/data/services/listening_service.dart';
import 'package:saferyes/data/services/session/platform_session_foreground_service.dart'
    show PlatformSessionForegroundService;
import 'package:saferyes/features/session/cubit/session_cubit.dart'
    show SessionCubit;

/// Keeps safeword listening alive while a session runs and the app is
/// backgrounded, and surfaces a detected safeword to the front.
///
/// [SessionCubit] drives it with the session lifecycle: [start] when a session
/// begins (Android foreground microphone service + wakelock; iOS background
/// audio session), [stop] when it ends, and [alert] when a yellow/red safeword
/// is detected — which fires a full-screen-intent notification on Android (the
/// app comes to the front, even over the lock screen) and a time-sensitive
/// notification on iOS (which cannot foreground an app itself).
///
/// The default [NoopSessionForegroundService] does nothing, so demo builds and
/// widget/unit tests run without platform channels; `main` injects the real
/// [PlatformSessionForegroundService] on device.
abstract class SessionForegroundService {
  /// Begin keeping the session alive in the background.
  Future<void> start();

  /// Stop background execution.
  Future<void> stop();

  /// Bring a detected safeword to the user's attention when the app isn't in
  /// front. A no-op for [SafewordKind.green].
  Future<void> alert(final SafewordKind kind);
}

/// The demo / test default: no platform I/O.
class NoopSessionForegroundService implements SessionForegroundService {
  const NoopSessionForegroundService();

  @override
  Future<void> start() async {}

  @override
  Future<void> stop() async {}

  @override
  Future<void> alert(final SafewordKind kind) async {}
}
