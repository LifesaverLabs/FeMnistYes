// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'dart:async';

import 'package:flutter_test/flutter_test.dart';

import 'package:saferyes/core/util/clock.dart';
import 'package:saferyes/data/services/pairing/bump_detector.dart';

void main() {
  group('BumpDetector', () {
    late StreamController<BumpSample> samples;
    late FixedClock clock;
    late BumpDetector detector;
    late List<BumpEvent> events;

    setUp(() {
      // Broadcast, matching production: userAccelerometerEventStream() is a
      // broadcast stream, which is what makes disarm → re-arm possible.
      samples = StreamController<BumpSample>.broadcast();
      clock = FixedClock(DateTime(2026, 7, 3, 20));
      detector = BumpDetector(samples: samples.stream, clock: clock);
      events = [];
      detector.bumps.listen(events.add);
    });

    tearDown(() async {
      await detector.dispose();
      await samples.close();
    });

    Future<void> pump() => Future<void>.delayed(Duration.zero);

    test('a sharp spike emits exactly one BumpEvent', () async {
      detector.arm();
      // Synthetic tap-together trace: rest, spike ringing, rest.
      samples
        ..add((x: 0.1, y: 0.2, z: 0.1))
        ..add((x: 25, y: 3, z: 2))
        ..add((x: 21, y: 1, z: 0.5)) // Same bump still ringing.
        ..add((x: 0.3, y: 0.1, z: 0.2));
      await pump();

      expect(events, hasLength(1));
      expect(events.single.at, clock.now());
      expect(
        events.single.magnitude,
        greaterThan(BumpDetector.defaultThreshold),
      );
    });

    test('everyday motion below the threshold emits nothing', () async {
      detector.arm();
      // Walking / pocket jostle / setting the phone down: ~1–8 m/s².
      samples
        ..add((x: 1.2, y: 0.8, z: 0.4))
        ..add((x: 4, y: 3, z: 2))
        ..add((x: 6, y: 4, z: 3))
        ..add((x: 0.2, y: 0.1, z: 9.5));
      await pump();

      expect(events, isEmpty);
    });

    test('magnitude combines all three axes', () async {
      detector.arm();
      // Each axis is under threshold; the vector magnitude (~19.6) is not.
      samples.add((x: 11, y: 11, z: 11));
      await pump();

      expect(events, hasLength(1));
    });

    test('spikes after the refractory period are separate bumps', () async {
      detector.arm();
      samples.add((x: 30, y: 0, z: 0));
      await pump();
      clock.advance(
        BumpDetector.defaultRefractory + const Duration(milliseconds: 1),
      );
      samples.add((x: 30, y: 0, z: 0));
      await pump();

      expect(events, hasLength(2));
      expect(events[1].at, clock.now());
    });

    test('spikes inside the refractory period are the same bump', () async {
      detector.arm();
      samples.add((x: 30, y: 0, z: 0));
      await pump();
      clock.advance(const Duration(milliseconds: 100));
      samples.add((x: 40, y: 0, z: 0));
      await pump();

      expect(events, hasLength(1));
    });

    test(
      'disarm stops detection; re-arm resumes without double events',
      () async {
        detector.arm();
        detector.arm(); // Idempotent.
        expect(detector.armed, isTrue);

        detector.disarm();
        expect(detector.armed, isFalse);
        samples.add((x: 50, y: 0, z: 0));
        await pump();
        expect(events, isEmpty);

        detector.arm();
        samples.add((x: 50, y: 0, z: 0));
        await pump();
        expect(events, hasLength(1));
      },
    );

    test('threshold is configurable', () async {
      final gentle = BumpDetector(
        samples: samples.stream,
        clock: clock,
        threshold: 5,
      );
      final gentleEvents = <BumpEvent>[];
      gentle.bumps.listen(gentleEvents.add);
      gentle.arm();

      samples.add((x: 6, y: 0, z: 0));
      await pump();
      expect(gentleEvents, hasLength(1));
      await gentle.dispose();
    });
  });

  group('BumpDetector.correlate (timestamp correlation window)', () {
    final base = DateTime(2026, 7, 3, 20);

    test('bump times within the window correlate', () {
      expect(BumpDetector.correlate(base, base), isTrue);
      expect(
        BumpDetector.correlate(base, base.add(BumpDetector.correlationWindow)),
        isTrue,
      );
      expect(
        BumpDetector.correlate(base.add(const Duration(seconds: 2)), base),
        isTrue,
      );
    });

    test('bump times outside the window do not correlate', () {
      expect(
        BumpDetector.correlate(
          base,
          base.add(
            BumpDetector.correlationWindow + const Duration(milliseconds: 1),
          ),
        ),
        isFalse,
      );
      expect(
        BumpDetector.correlate(base.subtract(const Duration(hours: 1)), base),
        isFalse,
      );
    });
  });
}
