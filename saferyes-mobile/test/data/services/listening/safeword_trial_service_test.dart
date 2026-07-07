// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'dart:async';

import 'package:flutter_test/flutter_test.dart';

import 'package:saferyes/data/services/listening/safeword_trial_service.dart';
import 'package:saferyes/data/services/listening_service.dart';
import 'package:saferyes/domain/common.dart';

/// A [ListeningService] double that records its configuration and lets the
/// test inject detections; `failStart` makes [start] emit an error.
class _FakeListening implements ListeningService {
  final StreamController<SafewordDetection> _controller =
      StreamController<SafewordDetection>.broadcast();

  String? yellowWord;
  String? redWord;
  int stopCalls = 0;
  bool failStart = false;
  bool _listening = false;

  @override
  bool get isListening => _listening;

  @override
  Future<void> configure({
    required final String yellowWord,
    required final String redWord,
    final String greenPhrase = 'Yes, yes',
  }) async {
    this.yellowWord = yellowWord;
    this.redWord = redWord;
  }

  @override
  Stream<SafewordDetection> start() {
    _listening = true;
    if (failStart) {
      scheduleMicrotask(
        () => _controller.addError(StateError('mic unavailable')),
      );
    }
    return _controller.stream;
  }

  @override
  Future<void> stop() async {
    _listening = false;
    stopCalls++;
  }

  @override
  Future<void> enrollVoice(
    final Speaker speaker,
    final List<String> samples,
  ) async {}

  void hear(final SafewordKind kind, {final Speaker? by}) => _controller.add(
    SafewordDetection(
      kind: kind,
      speaker: by,
      phrase: kind.name,
      confidence: 0.9,
      at: DateTime(2026, 7, 7),
    ),
  );
}

Future<void> _settle() => Future<void>.delayed(Duration.zero);

void main() {
  late _FakeListening listening;
  late ListeningSafewordTrialService trial;

  setUp(() {
    listening = _FakeListening();
    trial = ListeningSafewordTrialService(listening: listening);
  });

  tearDown(() => trial.cancel());

  Future<SafewordTrialOutcome> run({
    final SafewordKind expect = SafewordKind.yellow,
    final Duration listenFor = const Duration(seconds: 5),
  }) => trial.run(
    yellowWord: 'Pineapple',
    redWord: 'Red light',
    expectKind: expect,
    listenFor: listenFor,
  );

  test('configures the matcher with the candidate words', () async {
    final future = run();
    await _settle();
    expect(listening.yellowWord, 'Pineapple');
    expect(listening.redWord, 'Red light');
    await trial.cancel();
    await future;
  });

  test("passes when the expected word is heard in the user's voice", () async {
    final future = run();
    await _settle();
    listening.hear(SafewordKind.yellow, by: Speaker.you);
    expect(await future, SafewordTrialOutcome.passed);
    expect(listening.stopCalls, 1); // The mic is released after the trial.
  });

  test('fails notYourVoice when the word is heard but unattributed', () async {
    final future = run();
    await _settle();
    listening.hear(SafewordKind.yellow);
    expect(await future, SafewordTrialOutcome.notYourVoice);
  });

  test('fails notYourVoice when the word is attributed to the partner', () async {
    final future = run();
    await _settle();
    listening.hear(SafewordKind.yellow, by: Speaker.partner);
    expect(await future, SafewordTrialOutcome.notYourVoice);
  });

  test('ignores detections of a different kind and keeps listening', () async {
    final future = run(expect: SafewordKind.red);
    await _settle();
    listening.hear(SafewordKind.yellow, by: Speaker.you); // not the target
    await _settle();
    listening.hear(SafewordKind.red, by: Speaker.you);
    expect(await future, SafewordTrialOutcome.passed);
  });

  test('times out to notHeard when nothing is detected', () async {
    final outcome = await run(listenFor: const Duration(milliseconds: 20));
    expect(outcome, SafewordTrialOutcome.notHeard);
    expect(listening.stopCalls, 1);
  });

  test('cancel resolves the in-flight trial as cancelled', () async {
    final future = run();
    await _settle();
    await trial.cancel();
    expect(await future, SafewordTrialOutcome.cancelled);
  });

  test('a second run supersedes (cancels) the first', () async {
    final first = run();
    await _settle();
    final second = run(expect: SafewordKind.red);
    expect(await first, SafewordTrialOutcome.cancelled);
    await _settle();
    listening.hear(SafewordKind.red, by: Speaker.you);
    expect(await second, SafewordTrialOutcome.passed);
  });

  test('a stream error resolves unavailable (mic missing)', () async {
    listening.failStart = true;
    final outcome = await run();
    expect(outcome, SafewordTrialOutcome.unavailable);
  });
}
