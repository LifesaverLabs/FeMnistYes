// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:saferyes/core/util/clock.dart';
import 'package:saferyes/data/db/app_database.dart';
import 'package:saferyes/data/repositories/settings_store.dart';
import 'package:saferyes/domain/common.dart';
import 'package:saferyes/features/consent_pulse/cubit/consent_pulse_cubit.dart';
import 'package:saferyes/features/session/cubit/session_cubit.dart';

/// The in-session consent-pulse schedule (spec 07 §4.9): a nudge fires once
/// the configured interval elapses with no green, and a green restarts the
/// clock. Driven off the manual [SessionCubit.tick] with an advanceable
/// [FixedClock].
void main() {
  final t0 = DateTime(2026, 7, 8, 21);
  late AppDatabase db;
  late SettingsStore store;
  late FixedClock clock;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    store = SettingsStore(db);
    clock = FixedClock(t0);
  });

  tearDown(() => db.close());

  SessionCubit build() => SessionCubit(
    clock: clock,
    tickerEnabled: false,
    store: store,
  );

  Future<void> settle() => Future<void>.delayed(Duration.zero);

  test('a nudge fires after the interval elapses with no green', () async {
    await store.setBool(ConsentPulseCubit.keyOn, value: true);
    await store.setInt(ConsentPulseCubit.keyInterval, 5);
    final c = build()..startQuick();
    await settle(); // let the async settings load complete

    // Just before the interval: still calm.
    clock.advance(const Duration(minutes: 4, seconds: 59));
    c.tick();
    expect(c.state.consentPulseStage, 0);

    // At the interval: the gentle nudge fires.
    clock.advance(const Duration(seconds: 1));
    c.tick();
    expect(c.state.consentPulseStage, 1);
    await c.close();
  });

  test('a green restarts the clock and clears a pending nudge', () async {
    await store.setBool(ConsentPulseCubit.keyOn, value: true);
    await store.setInt(ConsentPulseCubit.keyInterval, 3);
    final c = build()..startQuick();
    await settle();

    clock.advance(const Duration(minutes: 3));
    c.tick();
    expect(c.state.consentPulseStage, 1, reason: 'nudge pending');

    // "Yes, yes" — back to calm, and the next nudge is timed from here.
    c.speakGo(Speaker.you);
    expect(c.state.consentPulseStage, 0);

    clock.advance(const Duration(minutes: 2, seconds: 59));
    c.tick();
    expect(c.state.consentPulseStage, 0, reason: 'clock restarted at the green');

    clock.advance(const Duration(seconds: 1));
    c.tick();
    expect(c.state.consentPulseStage, 1, reason: 'a full interval since green');
    await c.close();
  });

  test('when the pulse is OFF no nudge ever fires', () async {
    await store.setBool(ConsentPulseCubit.keyOn, value: false);
    await store.setInt(ConsentPulseCubit.keyInterval, 3);
    final c = build()..startQuick();
    await settle();

    clock.advance(const Duration(minutes: 30));
    c.tick();
    expect(c.state.consentPulseStage, 0);
    await c.close();
  });

  test('the pulse does not fire before a session starts', () async {
    await store.setBool(ConsentPulseCubit.keyOn, value: true);
    final c = build();
    await settle();
    clock.advance(const Duration(minutes: 30));
    c.tick(); // not active
    expect(c.state.consentPulseStage, 0);
    await c.close();
  });

  test('a blocked green (wrong partner) does NOT restart the clock', () async {
    await store.setBool(ConsentPulseCubit.keyOn, value: true);
    await store.setInt(ConsentPulseCubit.keyInterval, 5);
    final c = build()..startQuick();
    await settle();

    // You call a yellow (you own the caution).
    c.speakYellow(Speaker.you);
    clock.advance(const Duration(minutes: 4));

    // The PARTNER says green — blocked (only the caller can lift), so it is
    // not a real consent green and must not restart the pulse clock.
    c.speakGo(Speaker.partner);
    clock.advance(const Duration(minutes: 1));
    c.tick();
    expect(c.state.consentPulseStage, 1,
        reason: 'the blocked green did not reset the 5-min clock');
    await c.close();
  });
}
