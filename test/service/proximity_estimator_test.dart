// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

// Package imports:
import 'package:flutter_test/flutter_test.dart';

// Project imports:
import 'package:safeword/service/proximity_estimator.dart';

void main() {
  // Reference RSSI captured at pairing (phones inches apart).
  const ref = -45;

  ProximityEstimator makeEstimator() => ProximityEstimator(referenceRssi: ref);

  /// Feeds [rssi] until the estimator's smoothed value and debounce settle.
  ProximityEstimate settle(
    final ProximityEstimator estimator,
    final int rssi, {
    final int samples = 12,
  }) {
    late ProximityEstimate estimate;
    for (var i = 0; i < samples; i++) {
      estimate = estimator.addSample(rssi);
    }
    return estimate;
  }

  group('ProximityEstimator zones', () {
    test('starts out of range before any sample', () {
      final estimator = makeEstimator();
      expect(estimator.current.zone, ProximityZone.outOfRange);
      expect(estimator.current.bars, 0);
      expect(estimator.current.smoothedRssi, isNull);
    });

    test('first sample at reference strength is touching with full bars', () {
      final estimator = makeEstimator();
      final estimate = estimator.addSample(ref);
      expect(estimate.zone, ProximityZone.touching);
      expect(estimate.bars, 4);
      expect(estimate.smoothedRssi, ref);
    });

    test('zone thresholds relative to the reference', () {
      // Fresh estimator per level: EMA seeds with the first sample.
      expect(settle(makeEstimator(), ref - 9).zone, ProximityZone.touching);
      expect(settle(makeEstimator(), ref - 11).zone, ProximityZone.sameRoom);
      expect(settle(makeEstimator(), ref - 29).zone, ProximityZone.sameRoom);
      expect(settle(makeEstimator(), ref - 31).zone, ProximityZone.far);
    });

    test('a zone change needs two consecutive polls (debounce)', () {
      final estimator = makeEstimator();
      settle(estimator, ref); // firmly touching

      // One sameRoom-level sample: candidate changes but zone must hold.
      // (Within the 15dB outlier window so it is accepted into the EMA.)
      final first = estimator.addSample(ref - 14);
      expect(first.zone, ProximityZone.touching);
    });

    test('hysteresis: hovering inside the exit band does not flap', () {
      final estimator = makeEstimator();
      settle(estimator, ref); // touching
      // R-12 is past the touching ENTER bound (R-10) but inside the EXIT
      // bound (R-14): an established touching zone must hold.
      final estimate = settle(estimator, ref - 12);
      expect(estimate.zone, ProximityZone.touching);
    });

    test('walking away transitions touching → sameRoom → far', () {
      final estimator = makeEstimator();
      settle(estimator, ref);
      expect(settle(estimator, ref - 20).zone, ProximityZone.sameRoom);
      expect(settle(estimator, ref - 38, samples: 30).zone, ProximityZone.far);
    });

    test('reset returns to out of range', () {
      final estimator = makeEstimator();
      settle(estimator, ref);
      estimator.reset();
      expect(estimator.current.zone, ProximityZone.outOfRange);
      expect(estimator.current.bars, 0);
      expect(estimator.current.smoothedRssi, isNull);
    });
  });

  group('ProximityEstimator smoothing and outliers', () {
    test('a single deep spike is rejected', () {
      final estimator = makeEstimator();
      final before = settle(estimator, ref);

      final spiked = estimator.addSample(-95);

      expect(spiked.zone, before.zone);
      expect(spiked.smoothedRssi, before.smoothedRssi);
    });

    test('three consecutive outliers re-seed the estimate', () {
      final estimator = makeEstimator();
      settle(estimator, ref);

      estimator.addSample(-95);
      estimator.addSample(-95);
      final reSeeded = estimator.addSample(-95);

      expect(reSeeded.smoothedRssi, -95);
      // The device genuinely moved; the zone follows (after debounce).
      expect(settle(estimator, -95).zone, ProximityZone.far);
    });

    test('EMA converges gradually, not instantly', () {
      final estimator = makeEstimator();
      estimator.addSample(ref); // seed
      final second = estimator.addSample(ref - 10);
      // alpha 0.3: -45*0.7 + -55*0.3 = -48
      expect(second.smoothedRssi, ref - 3);
    });
  });

  group('ProximityEstimator edges', () {
    test('uses the default reference for uncalibrated legacy pairings', () {
      final estimator = ProximityEstimator();
      expect(estimator.referenceRssi, ProximityEstimator.defaultReferenceRssi);
      // At the default reference strength: touching, full bars.
      final estimate = estimator.addSample(
        ProximityEstimator.defaultReferenceRssi,
      );
      expect(estimate.zone, ProximityZone.touching);
      expect(estimate.bars, 4);
    });

    test('approaching from far walks back up through the zones', () {
      final estimator = makeEstimator();
      expect(settle(estimator, ref - 40, samples: 20).zone, ProximityZone.far);
      expect(
        settle(estimator, ref - 20, samples: 20).zone,
        ProximityZone.sameRoom,
      );
      expect(settle(estimator, ref, samples: 20).zone, ProximityZone.touching);
    });

    test('re-seeds cleanly after a reset', () {
      final estimator = makeEstimator();
      settle(estimator, ref - 38, samples: 30);
      estimator.reset();

      final fresh = estimator.addSample(ref);
      // No debounce or hysteresis carried over: first sample commits.
      expect(fresh.zone, ProximityZone.touching);
      expect(fresh.smoothedRssi, ref);
    });
  });

  group('ProximityEstimator bars', () {
    test('bars map to reference-relative bands', () {
      expect(settle(makeEstimator(), ref - 8).bars, 4);
      expect(settle(makeEstimator(), ref - 9).bars, 3);
      expect(settle(makeEstimator(), ref - 16).bars, 3);
      expect(settle(makeEstimator(), ref - 17).bars, 2);
      expect(settle(makeEstimator(), ref - 24).bars, 2);
      expect(settle(makeEstimator(), ref - 25).bars, 1);
      expect(settle(makeEstimator(), ref - 32).bars, 1);
      expect(settle(makeEstimator(), ref - 33).bars, 0);
    });
  });
}
