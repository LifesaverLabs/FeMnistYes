// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'dart:async';

import 'package:flutter_test/flutter_test.dart';

import 'package:saferyes/data/services/flic/flic_button_service.dart';
import 'package:saferyes/data/services/flic/flic_config.dart';
import 'package:saferyes/features/safety/flic_button_coordinator.dart';

class _FakeFlic implements FlicButtonService {
  final StreamController<FlicAction> _controller =
      StreamController<FlicAction>.broadcast();
  final StreamController<FlicButtonRef> _discovered =
      StreamController<FlicButtonRef>.broadcast();
  int starts = 0;

  void emit(final FlicAction a) => _controller.add(a);

  @override
  Stream<FlicAction> get actions => _controller.stream;
  @override
  Stream<FlicButtonRef> get discovered => _discovered.stream;
  @override
  Future<void> start() async => starts++;
  @override
  Future<void> scanAndPair() async {}
  @override
  Future<void> dispose() async {
    await _controller.close();
    await _discovered.close();
  }
}

Future<void> _flush() => Future<void>.delayed(Duration.zero);

void main() {
  group('flicActionForClick (single/double/hold → action)', () {
    test('maps each press per the product spec', () {
      expect(
        flicActionForClick(single: true, isDouble: false, hold: false),
        FlicAction.startSession,
      );
      expect(
        flicActionForClick(single: false, isDouble: true, hold: false),
        FlicAction.endSession,
      );
      expect(
        flicActionForClick(single: false, isDouble: false, hold: true),
        FlicAction.sos,
      );
      expect(
        flicActionForClick(single: false, isDouble: false, hold: false),
        isNull,
      );
    });

    test('a hold is always SOS even if other flags are set', () {
      expect(
        flicActionForClick(single: true, isDouble: true, hold: true),
        FlicAction.sos,
      );
    });
  });

  group('FlicButtonCoordinator', () {
    test('routes presses to start / end / SOS callbacks', () async {
      int start = 0;
      int end = 0;
      int sos = 0;
      final _FakeFlic fake = _FakeFlic();
      final FlicButtonCoordinator coordinator = FlicButtonCoordinator(
        service: fake,
        onStartSession: () => start++,
        onEndSession: () => end++,
        onSos: () => sos++,
      );
      await coordinator.start();
      expect(fake.starts, 1);

      fake
        ..emit(FlicAction.startSession)
        ..emit(FlicAction.endSession)
        ..emit(FlicAction.sos)
        ..emit(FlicAction.sos);
      await _flush();

      expect(start, 1);
      expect(end, 1);
      expect(sos, 2);
      await coordinator.dispose();
    });
  });
}
