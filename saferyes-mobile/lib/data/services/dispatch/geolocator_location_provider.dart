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
/// The iOS `NSLocationWhenInUseUsageDescription` and Android
/// `ACCESS_FINE_LOCATION` / `ACCESS_COARSE_LOCATION` permissions are already
/// declared (MANDATORY_INTEGRATION_SETUP), so no manifest change is needed.
class GeolocatorLocationProvider implements LocationProvider {
  const GeolocatorLocationProvider({
    this.timeout = const Duration(seconds: 8),
  });

  /// How long to wait for a fresh high-accuracy fix before falling back to the
  /// last known position. Kept short so an SOS never stalls on GPS.
  final Duration timeout;

  @override
  Future<GpsFix?> currentFix() async {
    try {
      if (!await Geolocator.isLocationServiceEnabled()) {
        return _lastKnown();
      }
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        return _lastKnown();
      }
      final Position position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.best,
        ),
      ).timeout(timeout);
      return _toFix(position);
    } on Object {
      // Timeout or platform error → best-effort last-known, else null.
      return _lastKnown();
    }
  }

  Future<GpsFix?> _lastKnown() async {
    try {
      final Position? last = await Geolocator.getLastKnownPosition();
      return last == null ? null : _toFix(last);
    } on Object {
      return null;
    }
  }

  GpsFix _toFix(final Position p) => GpsFix(
    latitude: p.latitude,
    longitude: p.longitude,
    accuracyMeters: p.accuracy,
  );
}
