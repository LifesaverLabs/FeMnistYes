// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:saferyes/core/util/clock.dart';
import 'package:saferyes/data/db/app_database.dart';
import 'package:saferyes/data/repositories/safeword_words.dart';
import 'package:saferyes/data/repositories/settings_store.dart';
import 'package:saferyes/data/services/listening/safeword_trial_service.dart';
import 'package:saferyes/data/services/listening_service.dart' show SafewordKind;
import 'package:saferyes/features/identity/cubit/identity_cubit.dart';
import 'package:saferyes/features/onboarding/cubit/onboarding_cubit.dart';
import 'package:saferyes/features/onboarding/cubit/onboarding_state.dart';

/// Scripted [SafewordTrialService]: returns the queued outcomes in order and
/// records every run's words/target so the tests can assert the exact check
/// the user's safewords were put through.
class _ScriptedTrial implements SafewordTrialService {
  _ScriptedTrial(this.outcomes);

  final List<SafewordTrialOutcome> outcomes;
  final List<({String yellow, String red, SafewordKind expect})> runs = [];
  int cancels = 0;

  @override
  Future<SafewordTrialOutcome> run({
    required final String yellowWord,
    required final String redWord,
    required final SafewordKind expectKind,
    final Duration listenFor = const Duration(seconds: 10),
  }) async {
    runs.add((yellow: yellowWord, red: redWord, expect: expectKind));
    return outcomes.removeAt(0);
  }

  @override
  Future<void> cancel() async {
    cancels++;
  }
}

void main() {
  OnboardingCubit build({
    final SafewordTrialService? trial,
    final SettingsStore? store,
  }) => OnboardingCubit(
    identity: IdentityCubit(clock: FixedClock(DateTime(2026, 7, 7))),
    safewordTrial: trial,
    store: store,
  );

  group('check step gate', () {
    test('voice-done continues into the check step, not straight to pair',
        () {
      final c = build();
      c.toCheck();
      expect(c.state.step, OnboardingStep.check);
      expect(c.checkDone, isFalse);
      expect(c.checkTargetKind, SafewordKind.yellow);
    });

    test('demo path (no trial service): each speak passes instantly', () async {
      final c = build();
      c.toCheck();
      await c.checkSpeak();
      expect(c.state.checkYellowPassed, isTrue);
      expect(c.checkTargetKind, SafewordKind.red);
      await c.checkSpeak();
      expect(c.checkDone, isTrue);
    });

    test('both words are trialed with the CHOSEN words, yellow then red',
        () async {
      final trial = _ScriptedTrial([
        SafewordTrialOutcome.passed,
        SafewordTrialOutcome.passed,
      ]);
      final c = build(trial: trial);
      c.setYellowWord('Pineapple');
      c.setRedWord('Mayday');
      c.toCheck();
      await c.checkSpeak();
      await c.checkSpeak();
      expect(trial.runs, hasLength(2));
      expect(trial.runs[0].yellow, 'Pineapple');
      expect(trial.runs[0].red, 'Mayday');
      expect(trial.runs[0].expect, SafewordKind.yellow);
      expect(trial.runs[1].expect, SafewordKind.red);
      expect(c.checkDone, isTrue);
    });

    test('confirm persists the words only after both pass', () async {
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      final store = SettingsStore(db);
      final trial = _ScriptedTrial([
        SafewordTrialOutcome.passed,
        SafewordTrialOutcome.passed,
      ]);
      final c = build(trial: trial, store: store);
      c.setYellowWord('Pineapple');
      c.setRedWord('Mayday');
      c.toCheck();

      // Confirm is a no-op before the checks pass — nothing persists.
      await c.checkConfirm();
      expect(c.state.step, OnboardingStep.check);
      var words = await SafewordWordsStore(store).load();
      expect(words.yellow, kDefaultYellowSafeword);

      await c.checkSpeak();
      await c.checkSpeak();
      await c.checkConfirm();
      expect(c.state.step, OnboardingStep.pair);
      words = await SafewordWordsStore(store).load();
      expect(words.yellow, 'Pineapple');
      expect(words.red, 'Mayday');
    });

    test('a word the ASR cannot hear fails with notHeard and does not pass',
        () async {
      final trial = _ScriptedTrial([
        SafewordTrialOutcome.notHeard,
        SafewordTrialOutcome.passed,
      ]);
      final c = build(trial: trial);
      c.toCheck();
      await c.checkSpeak();
      expect(c.state.checkYellowPassed, isFalse);
      expect(c.state.checkOutcome, SafewordTrialOutcome.notHeard);
      expect(c.checkFailText, isNotNull);

      // Retry succeeds and clears the failure.
      await c.checkSpeak();
      expect(c.state.checkYellowPassed, isTrue);
      expect(c.state.checkOutcome, isNull);
    });

    test('an unattributed word fails with notYourVoice', () async {
      final trial = _ScriptedTrial([SafewordTrialOutcome.notYourVoice]);
      final c = build(trial: trial);
      c.toCheck();
      await c.checkSpeak();
      expect(c.state.checkYellowPassed, isFalse);
      expect(c.state.checkOutcome, SafewordTrialOutcome.notYourVoice);
    });

    test('picking different words returns to the words step and resets the '
        'voice enrolment (its prompts speak the words)', () async {
      final trial = _ScriptedTrial([SafewordTrialOutcome.notHeard]);
      final c = build(trial: trial);
      c.toCheck();
      await c.checkSpeak();
      c.checkPickNewWords();
      expect(c.state.step, OnboardingStep.words);
      expect(c.state.voiceRecordings, 0);
      expect(c.state.checkYellowPassed, isFalse);
      expect(c.state.checkOutcome, isNull);
    });

    test('re-record voice returns to the voice step keeping the words',
        () async {
      final trial = _ScriptedTrial([SafewordTrialOutcome.notYourVoice]);
      final c = build(trial: trial);
      c.setYellowWord('Pineapple');
      c.toCheck();
      await c.checkSpeak();
      c.checkReRecordVoice();
      expect(c.state.step, OnboardingStep.voice);
      expect(c.state.yellowWord, 'Pineapple');
      expect(c.state.voiceRecordings, 0);
    });

    test('check progress persists in the resume snapshot', () {
      final c = build();
      c.toCheck();
      final snapshot = c.state
          .copyWith(checkYellowPassed: true)
          .toProgressJson();
      expect(snapshot['checkYellowPassed'], isTrue);
      expect(snapshot['checkRedPassed'], isFalse);
    });

    test('closing the cubit cancels an in-flight trial', () async {
      final trial = _ScriptedTrial([]);
      final c = build(trial: trial);
      await c.close();
      expect(trial.cancels, 1);
    });
  });
}
