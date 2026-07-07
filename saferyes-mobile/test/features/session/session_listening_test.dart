// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'dart:async';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:saferyes/core/util/clock.dart';
import 'package:saferyes/data/db/app_database.dart';
import 'package:saferyes/data/repositories/safeword_words.dart';
import 'package:saferyes/data/repositories/settings_store.dart';
import 'package:saferyes/data/services/listening_service.dart';
import 'package:saferyes/domain/common.dart';
import 'package:saferyes/features/session/cubit/session_cubit.dart';

/// Records the words the session configures listening with.
class _ConfigCapturingListening implements ListeningService {
  // Test double lives for one test body; nothing to leak.
  // ignore: close_sinks
  final StreamController<SafewordDetection> _controller =
      StreamController<SafewordDetection>.broadcast();
  String? yellowWord;
  String? redWord;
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
}

SafewordDetection _heard(final SafewordKind kind, {final Speaker? by}) =>
    SafewordDetection(
      kind: kind,
      speaker: by,
      phrase: kind.name,
      confidence: 0.95,
      at: DateTime(2026, 7, 2, 21),
    );

Future<void> _settle() => Future<void>.delayed(Duration.zero);

void main() {
  test('detections from the listening service drive safeword events', () async {
    final listening = SimulatedListeningService();
    final cubit = SessionCubit(
      clock: FixedClock(DateTime(2026, 7, 2, 21)),
      tickerEnabled: false,
      listening: listening,
    );
    addTearDown(cubit.close);

    cubit.startQuick();
    await _settle(); // let the subscription attach

    expect(cubit.state.gradeIndex, 2);
    expect(cubit.state.cautionActive, isFalse);

    listening.simulate(_heard(SafewordKind.yellow, by: Speaker.you));
    await _settle();
    expect(cubit.state.cautionActive, isTrue);
    expect(cubit.state.gradeIndex, 0); // yellow costs two grade steps

    listening.simulate(_heard(SafewordKind.green, by: Speaker.you));
    await _settle();
    expect(cubit.state.cautionActive, isFalse); // the caller's green lifts it

    listening.simulate(_heard(SafewordKind.red));
    await _settle();
    expect(cubit.state.stopped, isTrue);
  });

  test(
    'ending the session stops listening (later detections are ignored)',
    () async {
      final listening = SimulatedListeningService();
      final cubit = SessionCubit(
        clock: FixedClock(DateTime(2026, 7, 2, 21)),
        tickerEnabled: false,
        listening: listening,
      );
      addTearDown(cubit.close);

      cubit.startQuick();
      await _settle();
      cubit.endSession();
      await _settle();
      expect(listening.isListening, isFalse);

      listening.simulate(_heard(SafewordKind.red));
      await _settle();
      expect(cubit.state.stopped, isFalse); // session already ended
    },
  );

  test('the session listens for the CONFIRMED safewords from the store',
      () async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    final store = SettingsStore(db);
    await SafewordWordsStore(store).save(yellow: 'Pineapple', red: 'Mayday');

    final listening = _ConfigCapturingListening();
    final cubit = SessionCubit(
      clock: FixedClock(DateTime(2026, 7, 7, 21)),
      tickerEnabled: false,
      listening: listening,
      store: store,
    );
    addTearDown(cubit.close);

    cubit.startQuick();
    await _settle();
    await _settle();

    expect(listening.yellowWord, 'Pineapple');
    expect(listening.redWord, 'Mayday');
  });

  test('with no store the session falls back to the default words', () async {
    final listening = _ConfigCapturingListening();
    final cubit = SessionCubit(
      clock: FixedClock(DateTime(2026, 7, 7, 21)),
      tickerEnabled: false,
      listening: listening,
    );
    addTearDown(cubit.close);

    cubit.startQuick();
    await _settle();

    expect(listening.yellowWord, kDefaultYellowSafeword);
    expect(listening.redWord, kDefaultRedSafeword);
  });
}
