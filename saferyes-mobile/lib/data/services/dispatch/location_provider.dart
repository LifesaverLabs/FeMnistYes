// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'package:meta/meta.dart';
import 'package:saferyes/data/services/dispatch/dispatch_service.dart'
    show DispatchLocation, DispatchService;
import 'package:saferyes/features/safety/cubit/safety_cubit.dart'
    show SafetyCubit;

/// A captured GPS fix — the device's real physical position, independent of
/// any network routing (a VPN reroutes packets, not the on-device GNSS fix, so
/// these coordinates are accurate whether or not a VPN is active).
@immutable
class GpsFix {
  const GpsFix({
    required this.latitude,
    required this.longitude,
    this.accuracyMeters,
    this.reduced = false,
  });

  final double latitude;
  final double longitude;

  /// Reported horizontal accuracy in metres, when the platform supplies it.
  final double? accuracyMeters;

  /// The OS was limited to approximate/coarse location (the Android
  /// "Approximate" toggle or iOS reduced accuracy), or the reading was too
  /// wide to trust for a safe place — so this fix is a wide circle, not a
  /// building-level pin. The UI surfaces a "turn on Precise location" hint
  /// rather than pretending the pin sharpened.
  final bool reduced;

  @override
  String toString() =>
      'GpsFix($latitude, $longitude, ±${accuracyMeters?.round()}m'
      '${reduced ? ', reduced' : ''})';
}

/// The device-location seam for SOS dispatch (spec 06 §2.1).
///
/// [SafetyCubit] captures a fix through this interface and lays it onto the
/// [DispatchLocation] it hands to the [DispatchService], so a real 911 text /
/// trusted-contact alert carries exact coordinates. The seam keeps the cubit
/// free of any platform plugin: tests and the demo run against
/// [NoLocationProvider] (no fix), and the device entry point injects the real
/// `GeolocatorLocationProvider`.
abstract class LocationProvider {
  /// A best-effort current fix, or null when location is unavailable, denied,
  /// or times out. Callers must degrade gracefully (dispatch still proceeds
  /// with the place label alone).
  Future<GpsFix?> currentFix();
}

/// The default provider: never captures a fix. Used in demo/tests and as the
/// [SafetyCubit] fallback so construction stays plugin-free.
class NoLocationProvider implements LocationProvider {
  const NoLocationProvider();

  @override
  Future<GpsFix?> currentFix() async => null;
}
