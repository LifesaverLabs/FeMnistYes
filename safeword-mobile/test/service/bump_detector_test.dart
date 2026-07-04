// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

// Dart imports:
import 'dart:async';

// Package imports:
import 'package:flutter_test/flutter_test.dart';

// Project imports:
import 'package:safeword/service/bump_detector.dart';

void main() {
  late StreamController<BumpSample> samples;
  late List<BumpEvent> bumps;
  late DateTime now;
  late BumpDetector detector;

  setUp(() {
    // Broadcast, like the sensors_plus accelerometer stream — the detector
    // re-listens on re-arm.
    samples = StreamController<BumpSample>.broadcast();
    bumps = [];
    now = DateTime(2026, 7, 1, 21);
    detector = BumpDetector(samples: samples.stream, clock: () => now)
      ..bumps.listen(bumps.add)
      ..arm();
  });

  tearDown(() async {
    await detector.dispose();
    await samples.close();
  });

  Future<void> pump() => Future<void>.delayed(Duration.zero);

  group('BumpDetector', () {
    test('a sharp spike above the threshold is one bump', () async {
      samples.add((x: 0, y: 0, z: 25)); // ~25 m/s² — a real tap together
      await pump();

      expect(bumps, hasLength(1));
      expect(bumps.single.at, now);
      expect(bumps.single.magnitude, closeTo(25, 0.001));
    });

    test('everyday jostling below the threshold never fires', () async {
      // Walking, pocket movement, setting the phone down.
      samples
        ..add((x: 1.2, y: 0.8, z: 2.0))
        ..add((x: 3.0, y: 2.0, z: 4.0))
        ..add((x: 0, y: 0, z: 17.9)); // just under the default 18
      await pump();

      expect(bumps, isEmpty);
    });

    test('magnitude combines all three axes', () async {
      // 12² + 12² + 12² = 432 → √432 ≈ 20.8, over threshold even though
      // no single axis is.
      samples.add((x: 12, y: 12, z: 12));
      await pump();

      expect(bumps, hasLength(1));
    });

    test('the refractory period swallows the bounce', () async {
      // One physical bump reads as several spikes a few ms apart.
      samples.add((x: 0, y: 0, z: 30));
      await pump();
      now = now.add(const Duration(milliseconds: 100));
      samples.add((x: 0, y: 0, z: 28));
      await pump();

      expect(bumps, hasLength(1));

      // A second deliberate bump after the refractory period counts.
      now = now.add(const Duration(milliseconds: 700));
      samples.add((x: 0, y: 0, z: 26));
      await pump();

      expect(bumps, hasLength(2));
    });

    test('disarm stops listening; re-arm resumes', () async {
      detector.disarm();
      samples.add((x: 0, y: 0, z: 40));
      await pump();
      expect(bumps, isEmpty);
      expect(detector.armed, isFalse);

      detector.arm();
      samples.add((x: 0, y: 0, z: 40));
      await pump();
      expect(bumps, hasLength(1));
      expect(detector.armed, isTrue);
    });

    test('arm is idempotent — no double subscriptions', () async {
      detector
        ..arm()
        ..arm();
      samples.add((x: 0, y: 0, z: 40));
      await pump();
      expect(bumps, hasLength(1));
    });
  });
}
