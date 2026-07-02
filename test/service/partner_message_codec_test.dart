// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

// Dart imports:
import 'dart:async';
import 'dart:convert';

// Package imports:
import 'package:flutter_test/flutter_test.dart';

// Project imports:
import 'package:safeword/service/partner_message_codec.dart';
import 'package:safeword/service/partner_message_router.dart';

void main() {
  final now = DateTime(2026, 6, 10, 12);

  group('PartnerMessageCodec', () {
    test('round-trips every message type', () {
      for (final type in [
        PartnerMessageType.statusSync,
        PartnerMessageType.proximityZone,
        PartnerMessageType.greenStatus,
        PartnerMessageType.optInState,
        PartnerMessageType.roleSelect,
        PartnerMessageType.bumpHello,
        PartnerMessageType.unpairNotice,
        PartnerMessageType.pairDisclosure,
      ]) {
        final encoded = PartnerMessageCodec.encode(
          type: type,
          payload: {'k': 'v', 'n': 7},
          timestamp: now,
          seq: 42,
        );
        final decoded = PartnerMessageCodec.decode(encoded);
        expect(decoded, isNotNull, reason: '$type failed to decode');
        expect(decoded!.type, type);
        expect(decoded.timestamp, now);
        expect(decoded.seq, 42);
        expect(decoded.payload, {'k': 'v', 'n': 7});
      }
    });

    test('plain text is not an envelope', () {
      expect(PartnerMessageCodec.decode('hello love'), isNull);
      expect(PartnerMessageCodec.decode('{not json'), isNull);
      // Valid JSON but no envelope marker.
      expect(PartnerMessageCodec.decode('{"hello": 1}'), isNull);
      // JSON array is not an envelope either.
      expect(PartnerMessageCodec.decode('[1,2]'), isNull);
    });

    test('an unknown type decodes for forward compatibility', () {
      final futureMessage = jsonEncode({
        'env': 1,
        'type': 'hologram_handshake',
        'ts': now.millisecondsSinceEpoch,
        'seq': 1,
        'payload': {'x': true},
      });
      final decoded = PartnerMessageCodec.decode(futureMessage);
      expect(decoded, isNotNull);
      expect(decoded!.type, PartnerMessageType.unknown);
      expect(decoded.rawType, 'hologram_handshake');
    });

    test('a newer envelope version decodes as unknown', () {
      final v2 = jsonEncode({
        'env': 2,
        'type': 'proximity_zone',
        'ts': now.millisecondsSinceEpoch,
        'seq': 1,
        'payload': <String, dynamic>{},
      });
      final decoded = PartnerMessageCodec.decode(v2);
      expect(decoded, isNotNull);
      expect(decoded!.type, PartnerMessageType.unknown);
    });
  });

  group('PartnerMessageRouter', () {
    late StreamController<String> source;
    late PartnerMessageRouter router;
    late DateTime clockNow;

    setUp(() {
      source = StreamController<String>.broadcast();
      clockNow = now;
      router = PartnerMessageRouter(
        source: source.stream,
        clock: () => clockNow,
      );
    });

    tearDown(() async {
      await router.dispose();
      await source.close();
    });

    String zoneMessage({
      required final DateTime ts,
      final int seq = 1,
      final String zone = 'same_room',
    }) => PartnerMessageCodec.encode(
      type: PartnerMessageType.proximityZone,
      payload: {'zone': zone},
      timestamp: ts,
      seq: seq,
    );

    test('legacy free text passes through untouched', () async {
      final legacy = <String>[];
      router.legacyText.listen(legacy.add);

      source.add('miss you');
      await Future<void>.delayed(Duration.zero);

      expect(legacy, ['miss you']);
    });

    test('typed messages route by type', () async {
      final zones = <PartnerMessage>[];
      router.ofType(PartnerMessageType.proximityZone).listen(zones.add);
      final legacy = <String>[];
      router.legacyText.listen(legacy.add);

      source.add(zoneMessage(ts: now));
      await Future<void>.delayed(Duration.zero);

      expect(zones, hasLength(1));
      expect(zones.single.payload['zone'], 'same_room');
      expect(legacy, isEmpty);
    });

    test('drops a message older than the newest seen for its type', () async {
      final zones = <PartnerMessage>[];
      router.ofType(PartnerMessageType.proximityZone).listen(zones.add);

      source.add(zoneMessage(ts: now, seq: 2));
      source.add(
        zoneMessage(
          ts: now.subtract(const Duration(seconds: 30)),
          zone: 'touching',
        ),
      );
      await Future<void>.delayed(Duration.zero);

      expect(zones, hasLength(1));
      expect(zones.single.payload['zone'], 'same_room');
    });

    test('drops messages outside the clock-skew window', () async {
      final zones = <PartnerMessage>[];
      router.ofType(PartnerMessageType.proximityZone).listen(zones.add);

      source.add(zoneMessage(ts: now.subtract(const Duration(minutes: 10))));
      await Future<void>.delayed(Duration.zero);

      expect(zones, isEmpty);
    });

    test('staleness is tracked per type, not globally', () async {
      final received = <PartnerMessage>[];
      router.messages.listen(received.add);

      source.add(zoneMessage(ts: now, seq: 5));
      // An older green_status must still pass: different type.
      source.add(
        PartnerMessageCodec.encode(
          type: PartnerMessageType.greenStatus,
          payload: {'status': 'dark_green'},
          timestamp: now.subtract(const Duration(seconds: 10)),
          seq: 1,
        ),
      );
      await Future<void>.delayed(Duration.zero);

      expect(received, hasLength(2));
    });

    test('routes role_select and ignores it nowhere', () async {
      final selects = <PartnerMessage>[];
      router.ofType(PartnerMessageType.roleSelect).listen(selects.add);

      source.add(
        PartnerMessageCodec.encode(
          type: PartnerMessageType.roleSelect,
          payload: {'platform': 'android'},
          timestamp: now,
          seq: 1,
        ),
      );
      await Future<void>.delayed(Duration.zero);

      expect(selects, hasLength(1));
      expect(selects.single.payload['platform'], 'android');
    });

    test(
      'interleaved legacy and typed traffic keeps both lanes intact',
      () async {
        final legacy = <String>[];
        final typed = <PartnerMessage>[];
        router.legacyText.listen(legacy.add);
        router.messages.listen(typed.add);

        source.add('thinking of you');
        source.add(zoneMessage(ts: now));
        source.add('and you again');
        await Future<void>.delayed(Duration.zero);

        expect(legacy, ['thinking of you', 'and you again']);
        expect(typed, hasLength(1));
      },
    );

    test('a missing seq or payload decodes with safe defaults', () {
      final minimal = jsonEncode({
        'env': 1,
        'type': 'green_status',
        'ts': now.millisecondsSinceEpoch,
      });
      final decoded = PartnerMessageCodec.decode(minimal);
      expect(decoded, isNotNull);
      expect(decoded!.seq, 0);
      expect(decoded.payload, isEmpty);
    });

    test('unknown types are swallowed silently', () async {
      final received = <PartnerMessage>[];
      router.messages.listen(received.add);
      final legacy = <String>[];
      router.legacyText.listen(legacy.add);

      source.add(
        jsonEncode({
          'env': 1,
          'type': 'hologram_handshake',
          'ts': now.millisecondsSinceEpoch,
          'seq': 1,
          'payload': const <String, dynamic>{},
        }),
      );
      await Future<void>.delayed(Duration.zero);

      expect(received, isEmpty);
      expect(legacy, isEmpty);
    });
  });
}
