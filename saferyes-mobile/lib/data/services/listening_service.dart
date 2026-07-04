// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'dart:async';

import 'package:saferyes/domain/common.dart';

/// What the listener heard.
enum SafewordKind { green, yellow, red }

/// A detected safeword utterance, attributed to a speaker when speaker
/// identification is confident enough.
class SafewordDetection {
  const SafewordDetection({
    required this.kind,
    required this.speaker,
    required this.phrase,
    required this.confidence,
    required this.at,
  });

  final SafewordKind kind;

  /// Null when the voiceprint match is inconclusive — the session treats an
  /// unattributed red as valid (safety first) but attributes yellows to
  /// [Speaker.you] by default.
  final Speaker? speaker;
  final String phrase;
  final double confidence;
  final DateTime at;
}

/// Hands-free wake-word + speaker-ID listening during a session.
///
/// Production implementation wraps sherpa-onnx keyword spotting and the
/// speaker-embedding voiceprint match borrowed from safeword-mobile; tests
/// and the demo drive [SimulatedListeningService].
abstract class ListeningService {
  /// Currently configured words (defaults: yellow "Yellow", red "Red light",
  /// green lift phrase "Yes, yes").
  Future<void> configure({
    required final String yellowWord,
    required final String redWord,
    final String greenPhrase = 'Yes, yes',
  });

  /// Begins listening. Emits every detection until [stop].
  Stream<SafewordDetection> start();

  Future<void> stop();

  /// Enroll [samples] voiceprint recordings for [speaker].
  Future<void> enrollVoice(final Speaker speaker, final List<String> samples);

  /// True when the mic is live.
  bool get isListening;
}

/// Deterministic implementation for tests, widget previews, and demo mode.
class SimulatedListeningService implements ListeningService {
  final StreamController<SafewordDetection> _controller =
      StreamController.broadcast();

  bool _listening = false;

  @override
  bool get isListening => _listening;

  @override
  Future<void> configure({
    required final String yellowWord,
    required final String redWord,
    final String greenPhrase = 'Yes, yes',
  }) async {}

  @override
  Stream<SafewordDetection> start() {
    _listening = true;
    return _controller.stream;
  }

  @override
  Future<void> stop() async {
    _listening = false;
  }

  @override
  Future<void> enrollVoice(
    final Speaker speaker,
    final List<String> samples,
  ) async {}

  /// Test/demo hook: inject a detection as if it were heard.
  void simulate(final SafewordDetection detection) {
    if (_listening) {
      _controller.add(detection);
    }
  }
}
