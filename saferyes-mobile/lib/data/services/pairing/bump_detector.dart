// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'dart:async';
import 'dart:math';

import 'package:saferyes/core/util/clock.dart';
import 'package:sensors_plus/sensors_plus.dart';

/// One gravity-excluded accelerometer sample, in m/s² per axis.
///
/// A plain record keeps the detection math free of sensor-plugin types:
/// production wires `userAccelerometerEventStream()` in (see
/// [BumpDetector.fromUserAccelerometer]); tests wire a `StreamController`
/// of synthetic samples in.
typedef BumpSample = ({double x, double y, double z});

/// A detected phone bump.
class BumpEvent {
  const BumpEvent({required this.at, required this.magnitude});

  /// When the bump was detected (device clock).
  final DateTime at;

  /// Peak acceleration magnitude that crossed the threshold, in m/s².
  final double magnitude;
}

/// Detects the sharp accelerometer spike of two phones tapped together
/// (bump-to-pair).
///
/// Detection is a magnitude threshold on the gravity-excluded stream with
/// a refractory period, so one physical bump (which reads as several
/// spikes a few milliseconds apart) emits exactly one [BumpEvent]. The
/// detector only listens while [arm]ed — never in the background — and
/// the caller owns tearing it down via [disarm]/[dispose] when leaving
/// the bump screen.
///
/// Two phones' bumps are then matched by timestamp: the coordinator on
/// each side exchanges bump times and accepts the rendezvous only when
/// [correlate] holds — anything further apart is a coincidence, not the
/// couple's shared bump.
class BumpDetector {
  BumpDetector({
    required this.samples,
    final Clock clock = const SystemClock(),
    this.threshold = defaultThreshold,
    this.refractory = defaultRefractory,
  }) : _clock = clock;

  /// Production wiring: gravity-excluded samples from sensors_plus.
  factory BumpDetector.fromUserAccelerometer({
    final Clock clock = const SystemClock(),
    final double threshold = defaultThreshold,
    final Duration refractory = defaultRefractory,
  }) => BumpDetector(
    samples: userAccelerometerEventStream().map(
      (final event) => (x: event.x, y: event.y, z: event.z),
    ),
    clock: clock,
    threshold: threshold,
    refractory: refractory,
  );

  /// A deliberate tap-together spikes well past this; walking, pocket
  /// jostle, and setting the phone down stay well under it.
  static const double defaultThreshold = 18;

  /// One physical bump rings for a few hundred milliseconds.
  static const Duration defaultRefractory = Duration(milliseconds: 600);

  /// How far apart the two phones' bump timestamps may be and still count
  /// as the same physical bump. An intent gate against accidental
  /// rendezvous with a nearby stranger's bump, not a security gate.
  static const Duration correlationWindow = Duration(seconds: 3);

  /// Whether bumps at [a] and [b] (one timestamp per phone) fall inside
  /// the [correlationWindow]. Pure math, exposed for the coordinator and
  /// its tests.
  static bool correlate(final DateTime a, final DateTime b) =>
      a.difference(b).abs() <= correlationWindow;

  /// Gravity-excluded accelerometer samples (m/s²).
  final Stream<BumpSample> samples;

  /// Minimum acceleration magnitude (m/s²) that counts as a bump.
  final double threshold;

  /// Window after a bump during which further spikes are the same bump.
  final Duration refractory;

  final Clock _clock;
  final StreamController<BumpEvent> _bumps =
      StreamController<BumpEvent>.broadcast();
  StreamSubscription<BumpSample>? _subscription;
  DateTime? _lastBumpAt;

  /// Detected bumps; emits only while [armed].
  Stream<BumpEvent> get bumps => _bumps.stream;

  /// Whether the detector is currently listening to the sensor.
  bool get armed => _subscription != null;

  /// Start listening. Idempotent — arming twice never double-subscribes.
  void arm() {
    _subscription ??= samples.listen(_onSample);
  }

  /// Stop listening (leaves [bumps] open so the detector can re-[arm]).
  void disarm() {
    unawaited(_subscription?.cancel());
    _subscription = null;
  }

  /// Tear down permanently.
  Future<void> dispose() async {
    disarm();
    await _bumps.close();
  }

  void _onSample(final BumpSample sample) {
    final magnitude = sqrt(
      sample.x * sample.x + sample.y * sample.y + sample.z * sample.z,
    );
    if (magnitude < threshold) {
      return;
    }
    final now = _clock.now();
    final last = _lastBumpAt;
    if (last != null && now.difference(last) < refractory) {
      return; // Still ringing from the same physical bump.
    }
    _lastBumpAt = now;
    _bumps.add(BumpEvent(at: now, magnitude: magnitude));
  }
}
