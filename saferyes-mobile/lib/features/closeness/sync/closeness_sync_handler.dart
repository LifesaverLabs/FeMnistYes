// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'package:saferyes/data/services/sync/state_sync_handler.dart';
import 'package:saferyes/features/closeness/cubit/closeness_cubit.dart';
import 'package:saferyes/features/closeness/cubit/closeness_state.dart';

/// Delivers the closeness-dial signal (spec 07 §4.16) to the partner.
///
/// Each phone shares its OWN sent signal — the chosen want, the cue indices,
/// the green days, and when it was sent — and records the inbound one as the
/// [ClosenessState] partner fields. A mid-edit draft never leaves the phone:
/// [snapshot] returns null until the signal has actually been sent
/// ([ClosenessState.done]). Because the snapshot reads own fields only while
/// [apply] writes the partner fields (the sender's "you" is the receiver's
/// "partner"), applying an inbound signal can never echo it back.
///
/// A closeness signal is a warmth nudge, not a safeword or biometric payload,
/// so it deliberately rides the default transport set — BLE when the couple is
/// near, the sealed cloud relay when apart (NOT `directOnlyTypes`).
class ClosenessSyncHandler extends StateSyncHandler<ClosenessState> {
  ClosenessSyncHandler(this._cubit) : super(_cubit.stream, () => _cubit.state);

  static const String kType = 'closeness_signal';

  final ClosenessCubit _cubit;

  @override
  String get type => kType;

  @override
  Map<String, Object?>? snapshot(final ClosenessState state) {
    if (!state.done || state.want == ClosenessWant.none) {
      return null; // Drafting (or nothing sent yet) — stays on this phone.
    }
    return <String, Object?>{
      'want': state.want.name,
      'cues': state.cues,
      'days': state.zones,
      'sharedAt': state.sentAt?.toIso8601String(),
    };
  }

  @override
  void apply(final Map<String, Object?> payload) {
    final Object? wantName = payload['want'];
    final Object? cues = payload['cues'];
    final Object? days = payload['days'];
    final Object? sharedAt = payload['sharedAt'];
    if (wantName is! String || cues is! List || days is! List) {
      return; // Malformed — ignore, never throw.
    }
    final ClosenessWant want = ClosenessWant.values.firstWhere(
      (final w) => w.name == wantName,
      orElse: () => ClosenessWant.none,
    );
    if (want == ClosenessWant.none ||
        cues.any((final c) => c is! int) ||
        days.any((final d) => d is! String)) {
      return;
    }
    _cubit.applyRemoteSignal(
      want: want,
      cues: cues.cast<int>(),
      days: days.cast<String>(),
      sharedAt: sharedAt is String ? DateTime.tryParse(sharedAt) : null,
    );
  }
}
