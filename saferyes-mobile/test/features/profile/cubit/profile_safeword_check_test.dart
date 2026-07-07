// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:saferyes/data/db/app_database.dart';
import 'package:saferyes/data/repositories/safeword_words.dart';
import 'package:saferyes/data/repositories/settings_store.dart';
import 'package:saferyes/data/services/listening/safeword_trial_service.dart';
import 'package:saferyes/data/services/listening/voice_enrollment_service.dart';
import 'package:saferyes/data/services/listening_service.dart' show SafewordKind;
import 'package:saferyes/features/profile/cubit/profile_cubit.dart';
import 'package:saferyes/features/profile/cubit/profile_state.dart';

/// Scripted [SafewordTrialService] (same double as the onboarding check
/// tests): returns the queued outcomes and records every run.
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

/// Scripted enrolment: hands out sample paths and records the enrol call.
class _FakeEnrollment implements VoiceEnrollmentService {
  _FakeEnrollment({this.pathsToReturn = 3, this.enrollOk = true});

  int pathsToReturn;
  bool enrollOk;
  int captures = 0;
  List<String>? enrolled;

  @override
  Future<String?> captureSample({
    final Duration duration = const Duration(seconds: 4),
  }) async {
    captures++;
    return captures <= pathsToReturn ? 'sample_$captures.wav' : null;
  }

  @override
  Future<bool> enroll(final List<String> samplePaths) async {
    enrolled = samplePaths;
    return enrollOk;
  }
}

Future<void> _settle() => Future<void>.delayed(Duration.zero);

void main() {
  late AppDatabase db;
  late SettingsStore store;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    store = SettingsStore(db);
  });

  tearDown(() => db.close());

  group('change-words speak-check gate', () {
    test('hydrates the edit fields from the confirmed words', () async {
      await SafewordWordsStore(store).save(yellow: 'Amber', red: 'Full stop');
      final c = ProfileCubit(store: store);
      await _settle();
      expect(c.state.changeWordsYellowEffective, 'Amber');
      expect(c.state.changeWordsRedEffective, 'Full stop');
      await c.close();
    });

    test('save moves to the check step; nothing persists yet', () async {
      final trial = _ScriptedTrial([]);
      final c = ProfileCubit(store: store, safewordTrial: trial);
      await _settle();
      c
        ..changeWordsOpen()
        ..changeWordsYellowChanged('Pineapple')
        ..changeWordsRedChanged('Mayday');
      await c.changeWordsSave();
      expect(c.state.changeWordsStep, ChangeWordsStep.check);
      final words = await SafewordWordsStore(store).load();
      expect(words.yellow, kDefaultYellowSafeword, reason: 'unproven words '
          'must not take effect');
      await c.close();
    });

    test('both new words pass → words persist and the saved step shows',
        () async {
      final trial = _ScriptedTrial([
        SafewordTrialOutcome.passed,
        SafewordTrialOutcome.passed,
      ]);
      final c = ProfileCubit(store: store, safewordTrial: trial);
      await _settle();
      c
        ..changeWordsOpen()
        ..changeWordsYellowChanged('Pineapple')
        ..changeWordsRedChanged('Mayday');
      await c.changeWordsSave();
      await c.changeWordsCheckSpeak();
      expect(c.state.changeWordsYellowChecked, isTrue);
      await c.changeWordsCheckSpeak();
      expect(c.state.changeWordsStep, ChangeWordsStep.saved);
      expect(trial.runs[0].expect, SafewordKind.yellow);
      expect(trial.runs[1].expect, SafewordKind.red);
      expect(trial.runs[1].yellow, 'Pineapple');
      expect(trial.runs[1].red, 'Mayday');
      final words = await SafewordWordsStore(store).load();
      expect(words.yellow, 'Pineapple');
      expect(words.red, 'Mayday');
      await c.close();
    });

    test('a failed word blocks the change and back returns to edit', () async {
      final trial = _ScriptedTrial([SafewordTrialOutcome.notHeard]);
      final c = ProfileCubit(store: store, safewordTrial: trial);
      await _settle();
      c
        ..changeWordsOpen()
        ..changeWordsYellowChanged('Xyzzyq')
        ..changeWordsRedChanged('Mayday');
      await c.changeWordsSave();
      await c.changeWordsCheckSpeak();
      expect(c.state.changeWordsYellowChecked, isFalse);
      expect(
        c.state.changeWordsCheckOutcome,
        SafewordTrialOutcome.notHeard,
      );
      await c.changeWordsCheckBack();
      expect(c.state.changeWordsStep, ChangeWordsStep.edit);
      final words = await SafewordWordsStore(store).load();
      expect(words.yellow, kDefaultYellowSafeword);
      await c.close();
    });

    test('demo path (no trial service) saves directly', () async {
      final c = ProfileCubit(store: store);
      await _settle();
      c
        ..changeWordsOpen()
        ..changeWordsYellowChanged('Pineapple')
        ..changeWordsRedChanged('Mayday');
      await c.changeWordsSave();
      expect(c.state.changeWordsStep, ChangeWordsStep.saved);
      final words = await SafewordWordsStore(store).load();
      expect(words.yellow, 'Pineapple');
      await c.close();
    });
  });

  group('re-record through the real enrolment pipeline', () {
    test('three captures enrol and complete', () async {
      final enrollment = _FakeEnrollment();
      final c = ProfileCubit(voiceEnrollment: enrollment);
      c.openReRecord();
      await c.reRecordCapture();
      await c.reRecordCapture();
      expect(c.reRecordDone, isFalse);
      await c.reRecordCapture();
      expect(enrollment.enrolled, hasLength(3));
      expect(c.reRecordDone, isTrue);
      await c.close();
    });

    test('a failed capture keeps the count for a retry', () async {
      final enrollment = _FakeEnrollment(pathsToReturn: 0);
      final c = ProfileCubit(voiceEnrollment: enrollment);
      c.openReRecord();
      await c.reRecordCapture();
      expect(c.state.reRecordCount, 0);
      expect(c.state.reRecordFailed, isTrue);
      await c.close();
    });

    test('an enrol with no usable speech resets for a clean retry', () async {
      final enrollment = _FakeEnrollment(enrollOk: false);
      final c = ProfileCubit(voiceEnrollment: enrollment);
      c.openReRecord();
      await c.reRecordCapture();
      await c.reRecordCapture();
      await c.reRecordCapture();
      expect(c.state.reRecordCount, 0);
      expect(c.state.reRecordFailed, isTrue);
      expect(c.reRecordDone, isFalse);
      await c.close();
    });

    test('demo path still steps the counter', () async {
      final c = ProfileCubit();
      c.openReRecord();
      await c.reRecordCapture();
      await c.reRecordCapture();
      await c.reRecordCapture();
      expect(c.reRecordDone, isTrue);
      await c.close();
    });
  });

  group('voice check runs a real probe', () {
    test('a passed probe marks fresh', () async {
      final trial = _ScriptedTrial([SafewordTrialOutcome.passed]);
      final c = ProfileCubit(store: store, safewordTrial: trial);
      await _settle();
      c
        ..voiceCheckOpen()
        ..voiceCheckTest();
      await c.voiceCheckRun();
      expect(c.state.voiceCheckStep, VoiceCheckStep.result);
      expect(c.state.voiceCheckPassed, isTrue);
      expect(c.state.voiceCheckFresh, isTrue);
      expect(trial.runs.single.expect, SafewordKind.red);
      await c.close();
    });

    test('a failed probe reports honestly and does not mark fresh', () async {
      final trial = _ScriptedTrial([SafewordTrialOutcome.notYourVoice]);
      final c = ProfileCubit(store: store, safewordTrial: trial);
      await _settle();
      c
        ..voiceCheckOpen()
        ..voiceCheckTest();
      await c.voiceCheckRun();
      expect(c.state.voiceCheckPassed, isFalse);
      expect(c.state.voiceCheckFresh, isFalse);
      expect(c.voiceCheckFailText, isNotEmpty);
      await c.close();
    });

    test('the probe uses the confirmed words', () async {
      await SafewordWordsStore(store).save(yellow: 'Amber', red: 'Full stop');
      final trial = _ScriptedTrial([SafewordTrialOutcome.passed]);
      final c = ProfileCubit(store: store, safewordTrial: trial);
      await _settle();
      c
        ..voiceCheckOpen()
        ..voiceCheckTest();
      await c.voiceCheckRun();
      expect(trial.runs.single.yellow, 'Amber');
      expect(trial.runs.single.red, 'Full stop');
      await c.close();
    });
  });

}
