import 'package:flutter/material.dart';
import 'package:saferyes/presentation/widgets/google_maps_place_picker.dart';
import 'dart:math';
import 'dart:convert';
import 'package:geolocator/geolocator.dart';
import 'package:shared_preferences/shared_preferences.dart';

class PlacePickerScreen extends StatefulWidget {
  const PlacePickerScreen({super.key, required this.consentMode, required this.practiceMode});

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
    _future = _decideScreen(context);
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<Widget>(
      future: _future,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        } else if (snapshot.hasError) {
          return Center(child: Text('Error: \\${snapshot.error}'));
        } else {
          return snapshot.data!;
        }
      },
    );
  }

  Future<Widget> _decideScreen(BuildContext context) async {
    // Get current location
    // Get current location
    final position = await _getCurrentLocation();
    final known = await _findMatchingKnownLocation(position);
    // It's important to check mounted after async calls if context will be used.
    // This initial check remains.
    if (!mounted) return const SizedBox.shrink(); 

    if (known != null) {
      // Check mounted *immediately* before using context for showDialog
      if (mounted) { 
        final confirmed = await showDialog<bool>( 
          context: context, 
          builder: (ctx) => AlertDialog(
            title: Text('Confirm Location'),
            content: Text('Are you at "${known['label']}"?'),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(ctx).pop(false),
                child: Text('No'),
              ),
              ElevatedButton(
                onPressed: () => Navigator.of(ctx).pop(true),
                child: Text('Yes'),
              ),
            ],
          ),
        );
        
        // Check mounted again after the await for showDialog, before using context again
        if (mounted) { 
          if (confirmed == true && !_hasNavigated) {
            _hasNavigated = true;
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (mounted) { // Check inside post frame callback
                Navigator.of(context).pushReplacementNamed(
                  '/safewordRefresher',
                  arguments: {
                    'consentMode': widget.consentMode,
                    'practiceMode': widget.practiceMode
                  },
                );
              }
            });
            return const SizedBox.shrink();
          } else if (!_hasNavigated) {
            _hasNavigated = true;
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (mounted) { // Check inside post frame callback
                Navigator.of(context).pushReplacementNamed(
                  '/googleMapsPlacePicker',
                  arguments: {
                    'consentMode': widget.consentMode,
                    'practiceMode': widget.practiceMode
                  },
                );
              }
            });
            return const SizedBox.shrink(); 
          }
        } else { // else for if (mounted) after showDialog
          return const SizedBox.shrink();
        }
      } else { // else for if (mounted) before showDialog
         return const SizedBox.shrink(); 
      }
    }
    // Otherwise, open the picker
    if (mounted) { // Check before returning GoogleMapsPlacePicker
        return GoogleMapsPlacePicker(
          consentMode: widget.consentMode,
          practiceMode: widget.practiceMode,
        );
    } else {
        return const SizedBox.shrink();
    }
  }

  Future<Map<String, dynamic>?> _findMatchingKnownLocation(Position current) async {
    // Use shared_preferences to retrieve known locations
    final prefs = await SharedPreferences.getInstance();
    final knownList = prefs.getStringList('safer_yes_known_locations') ?? [];
    debugPrint('Known locations: $knownList');
    for (final locStr in knownList) {
      final loc = Map<String, dynamic>.from(jsonDecode(locStr));
      final double lat = loc['lat'];
      final double lng = loc['lng'];
      final double dist = _distanceMeters(current.latitude, current.longitude, lat, lng);
      // print('Comparing to known: $lat, $lng, distance: $dist');
      if (dist < 30) {
        return loc;
      }
    }
    return null;
  }

  double _distanceMeters(double lat1, double lng1, double lat2, double lng2) {
    const R = 6371000.0; // Earth radius in meters
    final dLat = _deg2rad(lat2 - lat1);
    final dLng = _deg2rad(lng2 - lng1);
    final a =
        (sin(dLat / 2) * sin(dLat / 2)) +
        cos(_deg2rad(lat1)) * cos(_deg2rad(lat2)) *
            (sin(dLng / 2) * sin(dLng / 2));
    final c = 2 * atan2(sqrt(a), sqrt(1 - a));
    return R * c;
  }

  double _deg2rad(double deg) => deg * (pi / 180.0);

  Future<Position> _getCurrentLocation() async {
    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied ||
        permission == LocationPermission.deniedForever) {
      permission = await Geolocator.requestPermission();
    }
    // TODO: Consider using platform-specific settings (AndroidSettings, AppleSettings)
    // if more control over location service parameters is needed.
    const locationSettings = LocationSettings(
      accuracy: LocationAccuracy.best,
      // distanceFilter: 100, // Example: only trigger an update if the device moved 100 meters.
      // timeLimit: Duration(seconds: 10), // Example: stop listening after 10 seconds.
    );
    return await Geolocator.getCurrentPosition(locationSettings: locationSettings);
  }
}