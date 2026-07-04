// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'dart:async';

import 'package:flutter_test/flutter_test.dart';

import 'package:saferyes/core/util/clock.dart';
import 'package:saferyes/data/services/listening_service.dart';
import 'package:saferyes/data/services/session/session_foreground_service.dart';
import 'package:saferyes/domain/common.dart';
import 'package:saferyes/features/session/cubit/session_cubit.dart';

void main() {
  late _FakeForeground foreground;
  late _FakeListening listening;
  late SessionCubit cubit;

  setUp(() {
    foreground = _FakeForeground();
    listening = _FakeListening();
    cubit = SessionCubit(
      clock: FixedClock(DateTime(2026, 7, 4)),
      tickerEnabled: false,
      listening: listening,
      foreground: foreground,
    );
  });

  tearDown(() => cubit.close());

  test('starting a session brings up the foreground service', () async {
    cubit.startQuick();
    await _settle();
    expect(foreground.started, 1);
    expect(foreground.stopped, 0);
  });

  test('ending a session tears the foreground service down', () async {
    cubit.startQuick();
    await _settle();
    cubit.endSession();
    expect(foreground.stopped, 1);
  });

  test('sosFromStop also tears it down', () async {
    cubit.startQuick();
    await _settle();
    cubit.sosFromStop();
    expect(foreground.stopped, 1);
  });

  test('a backgrounded red safeword is alerted to the front', () async {
    cubit.startQuick();
    await _settle();
    listening.emit(SafewordKind.red);
    await _settle();
    expect(foreground.alerts, <SafewordKind>[SafewordKind.red]);
  });

  test('a yellow safeword is alerted', () async {
    cubit.startQuick();
    await _settle();
    listening.emit(SafewordKind.yellow);
    await _settle();
    expect(foreground.alerts, <SafewordKind>[SafewordKind.yellow]);
  });

  test('a green (lift) is NOT alerted', () async {
    cubit.startQuick();
    await _settle();
    listening.emit(SafewordKind.green);
    await _settle();
    expect(foreground.alerts, isEmpty);
  });
}

Future<void> _settle() => Future<void>.delayed(const Duration(milliseconds: 10));

class _FakeForeground implements SessionForegroundService {
  int started = 0;
  int stopped = 0;
  final List<SafewordKind> alerts = <SafewordKind>[];

  @override
  Future<void> start() async => started++;

  @override
  Future<void> stop() async => stopped++;

  @override
  Future<void> alert(final SafewordKind kind) async => alerts.add(kind);
}

class _FakeListening implements ListeningService {
  final StreamController<SafewordDetection> _controller =
      StreamController<SafewordDetection>.broadcast();
  bool _listening = false;

  void emit(final SafewordKind kind) => _controller.add(
        SafewordDetection(
          kind: kind,
          speaker: Speaker.you,
          phrase: kind.name,
          confidence: 1,
          at: DateTime(2026, 7, 4),
        ),
      );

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
  Future<void> stop() async => _listening = false;

  @override
  Future<void> enrollVoice(
    final Speaker speaker,
    final List<String> samples,
  ) async {}

  @override
  bool get isListening => _listening;
}
