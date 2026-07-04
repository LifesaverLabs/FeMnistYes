// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'package:flutter_test/flutter_test.dart';

import 'package:saferyes/core/util/clock.dart';
import 'package:saferyes/data/services/listening_service.dart';
import 'package:saferyes/domain/common.dart';
import 'package:saferyes/features/session/cubit/session_cubit.dart';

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
}
