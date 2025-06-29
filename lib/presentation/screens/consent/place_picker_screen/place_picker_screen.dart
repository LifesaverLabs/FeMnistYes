// Copyright © 2025 Healthy Consent, Public Benefit Corp. All rights reserved.

// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:geolocator/geolocator.dart';

// Project imports:
import 'package:steadyyes/cubit/location/location_cubit.dart';
import 'package:steadyyes/presentation/widgets/google_maps_place_picker.dart';

class PlacePickerScreen extends StatefulWidget {
  const PlacePickerScreen({
    required this.consentMode,
    required this.practiceMode,
    super.key,
  });

  final String consentMode;
  final bool practiceMode;

  @override
  State<PlacePickerScreen> createState() => _PlacePickerScreenState();
}

class _PlacePickerScreenState extends State<PlacePickerScreen> {
  late final Future<Widget> _future;
  bool _hasNavigated = false;

  @override
  void initState() {
    super.initState();
    _future = _decideScreen();
  }

  @override
  Widget build(final BuildContext context) => FutureBuilder<Widget>(
    future: _future,
    builder: (final context, final snapshot) {
      if (snapshot.connectionState == ConnectionState.waiting) {
        return const Center(child: CircularProgressIndicator());
      } else if (snapshot.hasError) {
        return Center(child: Text('Error: \\${snapshot.error}'));
      } else {
        return snapshot.data!;
      }
    },
  );

  Future<Widget> _decideScreen() async {
    // Get current location
    // Get current location
    final position = await _getCurrentLocation();
    final known = await _findMatchingKnownLocation(position);
    // It's important to check mounted after async calls if context will be used.
    // This initial check remains.
    if (!mounted) {
      return const SizedBox.shrink();
    }

    if (known != null) {
      // Check mounted *immediately* before using context for showDialog
      if (mounted) {
        final confirmed = await showDialog<bool>(
          context: context,
          builder: (final ctx) => AlertDialog(
            title: const Text('Confirm Location'),
            content: Text('Are you at "${known['label']}"?'),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(ctx).pop(false),
                child: const Text('No'),
              ),
              ElevatedButton(
                onPressed: () => Navigator.of(ctx).pop(true),
                child: const Text('Yes'),
              ),
            ],
          ),
        );

        // Check mounted again after the await for showDialog, before using context again
        if (mounted) {
          if ((confirmed ?? false) && !_hasNavigated) {
            _hasNavigated = true;
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (mounted) {
                // Check inside post frame callback
                Navigator.of(context).pushReplacementNamed(
                  '/safewordRefresher',
                  arguments: {
                    'consentMode': widget.consentMode,
                    'practiceMode': widget.practiceMode,
                  },
                );
              }
            });
            return const SizedBox.shrink();
          } else if (!_hasNavigated) {
            _hasNavigated = true;
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (mounted) {
                // Check inside post frame callback
                Navigator.of(context).pushReplacementNamed(
                  '/googleMapsPlacePicker',
                  arguments: {
                    'consentMode': widget.consentMode,
                    'practiceMode': widget.practiceMode,
                  },
                );
              }
            });
            return const SizedBox.shrink();
          }
        } else {
          // else for if (mounted) after showDialog
          return const SizedBox.shrink();
        }
      } else {
        // else for if (mounted) before showDialog
        return const SizedBox.shrink();
      }
    }
    // Otherwise, open the picker
    if (mounted) {
      // Check before returning GoogleMapsPlacePicker
      return GoogleMapsPlacePicker(
        consentMode: widget.consentMode,
        practiceMode: widget.practiceMode,
      );
    } else {
      return const SizedBox.shrink();
    }
  }

  Future<Map<String, dynamic>?> _findMatchingKnownLocation(
    final Position current,
  ) async {
    // Use LocationCubit to find nearby locations
    final locationCubit = context.read<LocationCubit>();

    // Load nearby locations
    await locationCubit.loadNearbyLocations(
      latitude: current.latitude,
      longitude: current.longitude,
    );

    // Check the current state
    final state = locationCubit.state;
    if (state is NearbyLocationsLoaded && state.locations.isNotEmpty) {
      final closest = state.locations.first;
      debugPrint('Found ${state.locations.length} nearby locations');
      return {
        'lat': closest['latitude'],
        'lng': closest['longitude'],
        'label': closest['name'] ?? 'Saved Location',
        'location_id': closest['location_id'],
      };
    }

    debugPrint('No nearby locations found');
    return null;
  }

  Future<Position> _getCurrentLocation() async {
    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied ||
        permission == LocationPermission.deniedForever) {
      permission = await Geolocator.requestPermission();
    }
    // TODO(dmc): Consider using platform-specific settings (AndroidSettings, AppleSettings)
    // if more control over location service parameters is needed.
    const locationSettings = LocationSettings(
      // distanceFilter: 100, // Example: only trigger an update if the device moved 100 meters.
      // timeLimit: Duration(seconds: 10), // Example: stop listening after 10 seconds.
    );
    return Geolocator.getCurrentPosition(locationSettings: locationSettings);
  }
}
