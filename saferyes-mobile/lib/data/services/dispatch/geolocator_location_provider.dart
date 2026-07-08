// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'package:geolocator/geolocator.dart';

import 'package:saferyes/data/services/dispatch/location_provider.dart';

/// The real device-GPS [LocationProvider], backed by the `geolocator` plugin.
///
/// Injected only at the device entry point (`main`). It handles the location
/// permission dance and always fails soft: if the service is off, permission is
/// denied, or a fresh fix times out, it falls back to the last known position
/// and finally to `null` — SOS dispatch then proceeds with the place label
/// alone rather than blocking on GPS.
///
/// Precision matters here: a safe place must pin to a building, not a
/// neighborhood. `LocationSettings` already defaults to
/// [LocationAccuracy.best] (GNSS, not a coarse network estimate), so the
/// real precision killer is the platform PERMISSION, not the request:
/// Android 12+/iOS 14+ let the user grant "Approximate" location, which caps
/// accuracy at ~1–3 km no matter what accuracy we ask for. We detect that
/// ([LocationAccuracyStatus.reduced]), try a one-time upgrade to full
/// (precise) accuracy, and flag the fix as [GpsFix.reduced] so the UI can
/// tell the user to switch on Precise location instead of silently pinning
/// to a 2 km circle. We also treat any reading wider than 100 m as reduced,
/// since even a precise grant reads coarse when GNSS hasn't locked.
///
/// The iOS `NSLocationWhenInUseUsageDescription` and Android
/// `ACCESS_FINE_LOCATION` / `ACCESS_COARSE_LOCATION` permissions are already
/// declared (MANDATORY_INTEGRATION_SETUP), so no manifest change is needed.
class GeolocatorLocationProvider implements LocationProvider {
  const GeolocatorLocationProvider({this.timeout = const Duration(seconds: 10)});

  /// How long to wait for a fresh high-accuracy fix before falling back to the
  /// last known position. Kept short so an SOS never stalls on GPS, but long
  /// enough for a cold GNSS lock to settle.
  final Duration timeout;

  /// Purpose key for the iOS temporary-full-accuracy prompt; must match a
  /// `NSLocationTemporaryUsageDescriptionDictionary` entry in Info.plist.
  static const String _fullAccuracyPurposeKey = 'PreciseSafePlace';

  @override
  Future<GpsFix?> currentFix() async {
    try {
      if (!await Geolocator.isLocationServiceEnabled()) {
        return _lastKnown(reduced: false);
      }
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        return _lastKnown(reduced: false);
      }

      // If the OS granted only "Approximate" location, ask once to upgrade to
      // full (precise) accuracy — the fix is worthless for a safe place
      // otherwise.
      bool reduced = await _isReduced();
      if (reduced) {
        final LocationAccuracyStatus upgraded = await Geolocator
            .requestTemporaryFullAccuracy(purposeKey: _fullAccuracyPurposeKey)
            .timeout(timeout, onTimeout: () => LocationAccuracyStatus.reduced);
        reduced = upgraded != LocationAccuracyStatus.precise;
      }

      final Position position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(),
      ).timeout(timeout);
      return _toFix(position, reduced: reduced);
    } on Object {
      // Timeout or platform error → best-effort last-known, else null.
      return _lastKnown(reduced: false);
    }
  }

  /// True when the OS is currently limited to approximate/coarse location.
  /// Any error resolves to `false` (assume precise) so a platform without the
  /// concept never falsely warns.
  Future<bool> _isReduced() async {
    try {
      return await Geolocator.getLocationAccuracy() ==
          LocationAccuracyStatus.reduced;
    } on Object {
      return false;
    }
  }

  Future<GpsFix?> _lastKnown({required final bool reduced}) async {
    try {
      final Position? last = await Geolocator.getLastKnownPosition();
      return last == null ? null : _toFix(last, reduced: reduced);
    } on Object {
      return null;
    }
  }

  GpsFix _toFix(final Position p, {required final bool reduced}) => GpsFix(
    latitude: p.latitude,
    longitude: p.longitude,
    accuracyMeters: p.accuracy,
    // A precise grant can still report a coarse reading indoors; treat a very
    // wide reading as reduced too, so the UI's guidance is honest.
    reduced: reduced || p.accuracy > 100,
  );
}
