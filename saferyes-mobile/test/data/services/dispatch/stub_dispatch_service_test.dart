// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'package:flutter_test/flutter_test.dart';

import 'package:saferyes/data/services/dispatch/dispatch_service.dart';
import 'package:saferyes/data/services/dispatch/stub_dispatch_service.dart';

void main() {
  group('StubDispatchService', () {
    test('records every call in order and reports success', () async {
      final calls = <DispatchCall>[];
      final stub = StubDispatchService(onCall: calls.add);
      const loc = DispatchLocation(label: 'Home');

      expect((await stub.raiseAlert(quiet: true, location: loc)).ok, isTrue);
      expect((await stub.sendText911(loc)).ok, isTrue);
      expect((await stub.notifyTrustedContact(event: 'alarm')).ok, isTrue);
      expect((await stub.standDown()).ok, isTrue);
      expect((await stub.allClearTrustedContact()).ok, isTrue);

      expect(stub.calls.map((final c) => c.method), [
        'raiseAlert',
        'sendText911',
        'notifyTrustedContact',
        'standDown',
        'allClearTrustedContact',
      ]);
      expect(stub.calls.first.quiet, isTrue);
      expect(stub.calls.first.location, loc);
      expect(stub.calls[2].event, 'alarm');

      // onCall side-channel mirrors the recorded log.
      expect(calls, equals(stub.calls));
    });
  });

  group('DispatchResult', () {
    test('success and failure factories set ok', () {
      expect(const DispatchResult.success().ok, isTrue);
      expect(const DispatchResult.failure('nope').ok, isFalse);
      expect(const DispatchResult.failure('nope').detail, 'nope');
    });
  });

  group('DispatchLocation', () {
    test('value equality over all fields', () {
      expect(
        const DispatchLocation(label: 'Home'),
        const DispatchLocation(label: 'Home'),
      );
      expect(
        const DispatchLocation(label: 'Home'),
        isNot(const DispatchLocation(label: 'Work')),
      );
    });
  });
}
