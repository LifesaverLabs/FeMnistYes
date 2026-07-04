// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:saferyes/core/util/clock.dart';
import 'package:saferyes/data/db/app_database.dart';
import 'package:saferyes/data/repositories/settings_store.dart';
import 'package:saferyes/data/services/listening_service.dart';
import 'package:saferyes/domain/common.dart';
import 'package:saferyes/features/session/cubit/session_cubit.dart';

Future<void> _settle() =>
    Future<void>.delayed(const Duration(milliseconds: 30));

void main() {
  final DateTime t0 = DateTime(2026, 7, 3, 22);

  late AppDatabase db;
  late SettingsStore store;

  SessionCubit newCubit({final SettingsStore? store}) {
    final SessionCubit cubit = SessionCubit(
      clock: FixedClock(t0),
      tickerEnabled: false,
      listening: SimulatedListeningService(),
      store: store,
    );
    addTearDown(cubit.close);
    return cubit;
  }

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    store = SettingsStore(db);
  });

  tearDown(() => db.close());

  test(
    'durable settings persist across cubit instances via the store',
    () async {
      final SessionCubit first = newCubit(store: store);
      await _settle();
      first
        ..togglePractice() // false → true
        ..toggleSafetyTimer() // false → true
        ..pickDuration(180); // 120 → 180
      await _settle();

      // Persisted to the store.
      expect(await store.getBool('session.practice'), isTrue);
      expect(await store.getBool('session.safetyTimerEnabled'), isTrue);
      expect(await store.getInt('session.safetyTimerDurationMinutes'), 180);

      // A fresh cubit hydrates from the store.
      final SessionCubit second = newCubit(store: store);
      await _settle();
      expect(second.state.practice, isTrue);
      expect(second.state.safetyTimerEnabled, isTrue);
      expect(second.state.safetyTimerDurationMinutes, 180);
    },
  );

  test('transient/in-session state is never persisted', () async {
    final SessionCubit first = newCubit(store: store);
    await _settle();
    // Drive some in-session state.
    first
      ..startQuick()
      ..speakYellow(Speaker.you)
      ..setSpeaker(Speaker.partner);
    await _settle();

    // A fresh cubit comes up on the initial (transient) defaults — nothing
    // from the live session leaked into the store.
    final SessionCubit second = newCubit(store: store);
    await _settle();
    expect(second.state.active, isFalse);
    expect(second.state.cautionActive, isFalse);
    expect(second.state.gradeIndex, 2);
    expect(second.state.speaker, Speaker.you);
    expect(second.state.flash, isNull);
  });

  test('without a store the cubit stays on its in-memory defaults', () async {
    final SessionCubit cubit = newCubit();
    await _settle();
    expect(cubit.state.practice, isFalse);
    expect(cubit.state.safetyTimerEnabled, isFalse);
    expect(cubit.state.safetyTimerDurationMinutes, 120);

    cubit.togglePractice();
    expect(cubit.state.practice, isTrue);

    // Nothing was written to the store.
    expect(await store.getBool('session.practice'), isFalse);
  });
}
