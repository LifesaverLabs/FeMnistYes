// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'dart:async';

import 'package:saferyes/data/services/listening_service.dart';
import 'package:saferyes/domain/common.dart';

/// How a live safeword speak-check ended.
enum SafewordTrialOutcome {
  /// The ASR heard the word AND the voiceprint matched this user — the word
  /// is proven to work end-to-end in their voice.
  passed,

  /// The listening window elapsed without the ASR recognizing the word.
  /// The word itself is the likely problem (too short, too unusual, drowned
  /// out) — suggest trying again louder or picking a different word.
  notHeard,

  /// The ASR heard the word but the voiceprint match was inconclusive or
  /// pointed at someone else. The word is fine; the voiceprint is the
  /// problem — suggest re-recording it.
  notYourVoice,

  /// The trial was cancelled (navigated away / cubit closed).
  cancelled,

  /// Listening could not start (no mic permission, recorder failure).
  unavailable,
}

/// One live "prove it lands" check: listen on the real pipeline while the
/// user speaks a candidate safeword, and report whether the ASR caught it
/// and the speaker-ID attributed it to them.
///
/// This is the gate that makes safewords TESTED-before-confirmed: onboarding
/// and the change-words flow refuse to persist a word until a trial for it
/// returns [SafewordTrialOutcome.passed].
abstract interface class SafewordTrialService {
  /// Listens for up to [listenFor] with the matcher configured to
  /// [yellowWord]/[redWord], and resolves on the first detection of
  /// [expectKind]. Never throws.
  Future<SafewordTrialOutcome> run({
    required final String yellowWord,
    required final String redWord,
    required final SafewordKind expectKind,
    final Duration listenFor,
  });

  /// Cancels an in-flight trial (its future resolves
  /// [SafewordTrialOutcome.cancelled]) and stops listening. Safe to call
  /// when idle.
  Future<void> cancel();
}

/// Production [SafewordTrialService] over the SAME [ListeningService] the
/// live session uses — so a passed check is evidence about the exact
/// pipeline (ASR model, phrase matcher, voiceprint, thresholds) that will
/// run during a session, not a lookalike.
class ListeningSafewordTrialService implements SafewordTrialService {
  ListeningSafewordTrialService({required final ListeningService listening})
    : _listening = listening;

  final ListeningService _listening;

  Completer<SafewordTrialOutcome>? _active;
  // Cancelled in [_finish]; the lint can't see across methods.
  // ignore: cancel_subscriptions
  StreamSubscription<SafewordDetection>? _sub;
  Timer? _timeout;

  @override
  Future<SafewordTrialOutcome> run({
    required final String yellowWord,
    required final String redWord,
    required final SafewordKind expectKind,
    final Duration listenFor = const Duration(seconds: 10),
  }) async {
    // One trial at a time — a stray second tap supersedes the first.
    await cancel();

    final completer = Completer<SafewordTrialOutcome>();
    _active = completer;
    try {
      await _listening.configure(yellowWord: yellowWord, redWord: redWord);
      _sub = _listening.start().listen(
        (final detection) => _onDetection(detection, expectKind),
        onError: (final Object _) => _finish(SafewordTrialOutcome.unavailable),
      );
    } on Object {
      _finish(SafewordTrialOutcome.unavailable);
      return completer.future;
    }
    _timeout = Timer(
      listenFor,
      () => _finish(SafewordTrialOutcome.notHeard),
    );
    return completer.future;
  }

  void _onDetection(
    final SafewordDetection detection,
    final SafewordKind expectKind,
  ) {
    if (detection.kind != expectKind) {
      return; // Some other configured phrase — keep listening.
    }
    _finish(
      detection.speaker == Speaker.you
          ? SafewordTrialOutcome.passed
          : SafewordTrialOutcome.notYourVoice,
    );
  }

  @override
  Future<void> cancel() async {
    _finish(SafewordTrialOutcome.cancelled);
  }

  void _finish(final SafewordTrialOutcome outcome) {
    _timeout?.cancel();
    _timeout = null;
    final sub = _sub;
    _sub = null;
    if (sub != null) {
      unawaited(sub.cancel());
      unawaited(_listening.stop());
    }
    final completer = _active;
    _active = null;
    if (completer != null && !completer.isCompleted) {
      completer.complete(outcome);
    }
  }
}
