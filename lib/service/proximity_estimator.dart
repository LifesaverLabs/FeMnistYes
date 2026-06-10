// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

/// Closeness band derived from smoothed RSSI relative to the per-couple
/// reference captured at pairing. Deliberately coarse: BLE signal strength
/// supports zones honestly, never meters.
enum ProximityZone { touching, sameRoom, far, outOfRange }

/// A point-in-time closeness estimate.
class ProximityEstimate {
  const ProximityEstimate({
    required this.zone,
    required this.bars,
    this.smoothedRssi,
  });

  static const ProximityEstimate outOfRange = ProximityEstimate(
    zone: ProximityZone.outOfRange,
    bars: 0,
  );

  final ProximityZone zone;

  /// Signal strength indicator, 0–4.
  final int bars;

  /// EMA-smoothed RSSI in dBm; null when out of range.
  final int? smoothedRssi;
}

/// Pure RSSI → zone pipeline: EMA smoothing, outlier rejection, hysteresis,
/// and debounce, all relative to [referenceRssi] — the signal strength
/// recorded during the QR pairing ceremony when the phones were inches
/// apart. No I/O, no clock; one instance per connection.
class ProximityEstimator {
  ProximityEstimator({this.referenceRssi = defaultReferenceRssi});

  /// Fallback reference for pairings recorded before calibration existed.
  static const int defaultReferenceRssi = -45;

  /// EMA weight of each new sample (~6s time constant at a 2s poll).
  static const double emaAlpha = 0.3;

  /// Samples deviating more than this from the EMA are rejected as
  /// outliers...
  static const int outlierThresholdDb = 15;

  /// ...unless this many arrive consecutively — then the device genuinely
  /// moved and the EMA re-seeds.
  static const int outlierReseedCount = 3;

  /// Consecutive polls a new zone must persist before the change commits.
  static const int debouncePolls = 2;

  /// Hysteresis: a zone is left this many dB below its entry bound.
  static const int exitHysteresisDb = 4;

  static const int _touchingEnterDb = 10;
  static const int _sameRoomEnterDb = 30;

  final int referenceRssi;

  double? _ema;
  ProximityZone _zone = ProximityZone.outOfRange;
  ProximityZone? _pendingZone;
  int _pendingCount = 0;
  int _consecutiveOutliers = 0;

  /// The latest estimate ([ProximityEstimate.outOfRange] before any sample
  /// or after [reset]).
  ProximityEstimate get current => _ema == null
      ? ProximityEstimate.outOfRange
      : ProximityEstimate(
          zone: _zone,
          bars: _bars(_ema!),
          smoothedRssi: _ema!.round(),
        );

  /// Folds one RSSI sample into the estimate and returns the result.
  ProximityEstimate addSample(final int rssi) {
    final ema = _ema;
    if (ema == null) {
      // First sample: seed and commit the zone immediately.
      _ema = rssi.toDouble();
      _zone = _candidateZone(rssi.toDouble());
      _pendingZone = null;
      _pendingCount = 0;
      return current;
    }

    if ((rssi - ema).abs() > outlierThresholdDb) {
      _consecutiveOutliers++;
      if (_consecutiveOutliers < outlierReseedCount) {
        return current; // Rejected; estimate unchanged.
      }
      // Sustained shift: the device genuinely moved. Re-seed.
      _ema = rssi.toDouble();
    } else {
      _ema = emaAlpha * rssi + (1 - emaAlpha) * ema;
    }
    _consecutiveOutliers = 0;

    final candidate = _candidateZone(_ema!);
    if (candidate == _zone) {
      _pendingZone = null;
      _pendingCount = 0;
    } else {
      if (candidate == _pendingZone) {
        _pendingCount++;
      } else {
        _pendingZone = candidate;
        _pendingCount = 1;
      }
      if (_pendingCount >= debouncePolls) {
        _zone = candidate;
        _pendingZone = null;
        _pendingCount = 0;
      }
    }
    return current;
  }

  /// Clears all state (connection lost); the next sample re-seeds.
  void reset() {
    _ema = null;
    _zone = ProximityZone.outOfRange;
    _pendingZone = null;
    _pendingCount = 0;
    _consecutiveOutliers = 0;
  }

  /// Zone for a smoothed value, with exit hysteresis: the bound to LEAVE
  /// the current zone sits [exitHysteresisDb] below the bound to enter it.
  ProximityZone _candidateZone(final double smoothed) {
    final touchingFloor =
        referenceRssi -
        _touchingEnterDb -
        (_zone == ProximityZone.touching ? exitHysteresisDb : 0);
    final sameRoomFloor =
        referenceRssi -
        _sameRoomEnterDb -
        (_zone == ProximityZone.touching || _zone == ProximityZone.sameRoom
            ? exitHysteresisDb
            : 0);
    if (smoothed >= touchingFloor) {
      return ProximityZone.touching;
    }
    if (smoothed >= sameRoomFloor) {
      return ProximityZone.sameRoom;
    }
    return ProximityZone.far;
  }

  int _bars(final double smoothed) {
    final delta = referenceRssi - smoothed;
    if (delta <= 8) {
      return 4;
    } else if (delta <= 16) {
      return 3;
    } else if (delta <= 24) {
      return 2;
    } else if (delta <= 32) {
      return 1;
    }
    return 0;
  }
}
