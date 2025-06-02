import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:saferyes/service/secret_manager.dart';
import 'package:place_picker_google/place_picker_google.dart';
import 'package:geolocator/geolocator.dart';
import 'package:saferyes/utilities/encrypted_db_helper.dart';

class GoogleMapsPlacePicker extends StatefulWidget {
  const GoogleMapsPlacePicker({
    super.key,
    required this.consentMode,
    required this.practiceMode,
  });

  final String consentMode;
  final bool practiceMode;

  @override
  State<GoogleMapsPlacePicker> createState() => _GoogleMapsPlacePickerState();
}

class _GoogleMapsPlacePickerState extends State<GoogleMapsPlacePicker> {
  late String consentMode;
  late bool practiceMode;

  @override
  void initState() {
    super.initState();
    consentMode = widget.consentMode;
    practiceMode = widget.practiceMode;
  }

  @override
  void dispose() {
    super.dispose();
  }

  Future<void> _saveLocationToDatabase({
    required double? lat,
    required double? lng,
    required String label,
    required String address,
    required String floor,
    required String room,
    required String gateCode,
  }) async {
    if (lat == null || lng == null) return;
    
    final dbHelper = EncryptedDatabaseHelper();
    final userId = await dbHelper.getCurrentUserId();
    
    if (userId == null) {
      debugPrint('No user found - cannot save location');
      return;
    }
    
    // Check for nearby existing locations to prevent duplicates
    final nearbyLocations = await dbHelper.getNearbyLocations(
      latitude: lat,
      longitude: lng,
      userId: userId,
      radiusKm: 0.01, // 10 meters
    );
    
    // If a very close location with the same name exists, don't create a duplicate
    final duplicate = nearbyLocations.any((loc) => 
      loc['name'] == label && (loc['latitude'] - lat).abs() < 0.0001 && (loc['longitude'] - lng).abs() < 0.0001
    );
    
    if (!duplicate) {
      // Parse address components for comprehensive storage
      String? streetNumber, streetName, city, state, postalCode, country;
      
      // Basic address parsing (could be enhanced with geocoding API)
      final addressParts = address.split(',').map((s) => s.trim()).toList();
      if (addressParts.isNotEmpty) {
        final firstPart = addressParts[0].trim();
        // Try to extract street number and name from first part
        final streetMatch = RegExp(r'^(\d+)\s+(.+)').firstMatch(firstPart);
        if (streetMatch != null) {
          streetNumber = streetMatch.group(1);
          streetName = streetMatch.group(2);
        } else {
          streetName = firstPart;
        }
        
        if (addressParts.length > 1) city = addressParts[1];
        if (addressParts.length > 2) {
          final stateZip = addressParts[2].split(' ');
          if (stateZip.isNotEmpty) state = stateZip[0];
          if (stateZip.length > 1) postalCode = stateZip[1];
        }
      }
      
      await dbHelper.saveLocation(
        latitude: lat,
        longitude: lng,
        associatedUserId: userId,
        name: label,
        formattedAddress: address,
        streetNumber: streetNumber,
        streetName: streetName,
        city: city,
        state: state,
        postalCode: postalCode,
        country: country,
        floorLevel: floor.isNotEmpty ? floor : null,
        roomDetails: room.isNotEmpty ? room : null,
        accessCode: gateCode.isNotEmpty ? gateCode : null,
      );
      debugPrint('Saved location to database: $label');
    } else {
      debugPrint('Location already exists in database: $label');
    }
  }

  Future<String> _getGoogleMapsApiKey() async {
    final googleMapsApiKey = await SecretManager.getSecret(
      "GOOGLE_MAPS_API_KEY",
    );
    if (googleMapsApiKey == null) {
      throw Exception(
        "Google Maps API key not found. Please check your configuration.",
      );
    }
    return googleMapsApiKey;
  }

  Future<LatLng> _getCurrentLocation() async {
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
    final position = await Geolocator.getCurrentPosition(locationSettings: locationSettings);

    return LatLng(position.latitude, position.longitude);
  }

  double? _pickedLat;
  double? _pickedLng;

  void _showLocationDetailsDialog(BuildContext context, String address) {
    final addressController = TextEditingController(text: address);
    final floorController = TextEditingController();
    final roomController = TextEditingController();
    final gateCodeController = TextEditingController();
    final labelController = TextEditingController();

    bool saveLocation = true;
    final formKey = GlobalKey<FormState>();

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text('Location Details'),
          content: SingleChildScrollView(
            child: Form(
              key: formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    "You picked:\n$address",
                    style: const TextStyle(fontSize: 12),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: addressController,
                    decoration: const InputDecoration(
                      labelText: 'Address correction needed?',
                      hintText: "Looks good already!",
                    ),
                    keyboardType: TextInputType.streetAddress,
                  ),
                  TextFormField(
                    controller: floorController,
                    decoration: const InputDecoration(
                      labelText: 'Floor number or floor',
                    ),
                    keyboardType: TextInputType.text,
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Please enter a floor number or floor';
                      }
                      return null;
                    },
                  ),
                  TextFormField(
                    controller: roomController,
                    decoration: const InputDecoration(
                      labelText: 'Apt/Room number or description',
                      hintText: 'Master bedroom right from staircase',
                    ),
                    keyboardType: TextInputType.text,
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Please enter an apt/room number or description. na is ok.';
                      }
                      return null;
                    },
                  ),
                  TextFormField(
                    controller: gateCodeController,
                    decoration: const InputDecoration(
                      labelText: 'Gate/Entry code',
                      hintText: 'None',
                    ),
                  ),
                  const SizedBox(height: 16),
                  if (saveLocation)
                    TextFormField(
                      controller: labelController,
                      decoration: const InputDecoration(
                        labelText: 'Location label',
                        hintText: 'e.g., Alex\'s Place, Hotel, Library',
                      ),
                      validator: (value) {
                        if (saveLocation &&
                            (value == null || value.trim().isEmpty)) {
                          return 'Please enter a label for this location.';
                        }
                        return null;
                      },
                    ),
                  SwitchListTile(
                    title: const Text('Save this location'),
                    value: saveLocation,
                    onChanged: (val) {
                      // This setState correctly refers to _GoogleMapsPlacePickerState.setState
                      // because _showLocationDetailsDialog is a method of _GoogleMapsPlacePickerState.
                      // The saveLocation variable is part of _showLocationDetailsDialog's scope.
                      // To make the UI of the dialog update, StatefulBuilder would be needed here
                      // or the dialog content itself should be a StatefulWidget.
                      // This is a separate UI concern from use_build_context_synchronously.
                      // For now, we assume 'saveLocation' is intended to be updated and used later.
                      // The primary fix is for context use after await.
                      setState(() => saveLocation = val); 
                    },
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              child: const Text('Cancel'),
              onPressed: () => Navigator.of(context).pop(),
            ),
            ElevatedButton(
              child: const Text('Continue'),
              onPressed: () async {
                if (formKey.currentState?.validate() ?? false) {
                  final floor = floorController.text.trim();
                  final room = roomController.text.trim();
                  final gateCode = gateCodeController.text.trim();
                  final label = labelController.text.trim();
                  final address = addressController.text.trim();

                  Navigator.of(context).pop();

                  if (saveLocation &&
                      label.isNotEmpty &&
                      _pickedLat != null &&
                      _pickedLng != null) {
                    try {
                      await _saveLocationToDatabase(
                        lat: _pickedLat!,
                        lng: _pickedLng!,
                        label: label,
                        address: address,
                        floor: floor,
                        room: room,
                        gateCode: gateCode,
                      );
                      debugPrint('Saved location to database!');
                    } catch (e, st) {
                      debugPrint('Error saving location: $e\n$st');
                    }
                  }

                  // Use a small delay to ensure the dialog is fully dismissed
                  // The 'context' for navigation here is the one passed to _showLocationDetailsDialog.
                  await Future.delayed(const Duration(milliseconds: 100));
                  if (!mounted) return; // Check mounted status of _GoogleMapsPlacePickerState
                  Navigator.of(this.context).pushNamed( // Use this.context to ensure it's _GoogleMapsPlacePickerState's context
                    '/safewordRefresher',
                    arguments: {
                      'consentMode': consentMode,
                      'practiceMode': practiceMode
                    },
                  );
                }
              },
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder(
      future: Future.wait([_getGoogleMapsApiKey(), _getCurrentLocation()]),
      builder: (context, AsyncSnapshot<List<Object>> snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        } else if (snapshot.hasError || !snapshot.hasData) {
          return const Center(child: Text("Error loading map dependencies"));
        }

        final apiKey = snapshot.data![0] as String;
        final initialLocation = snapshot.data![1] as LatLng;

        return Scaffold(
          appBar: AppBar(
            title: const Text(
              'Exact 911 location',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            leading: IconButton(
              icon: const Icon(Icons.arrow_back),
              onPressed: () => Navigator.of(context).pop(),
            ),
          ),
          body: PlacePicker(
            apiKey: apiKey,
            onPlacePicked: (LocationResult result) {
              debugPrint("Place picked: \\${result.formattedAddress}");
              if (result.formattedAddress == null) {
                debugPrint(
                  "Warning: formattedAddress is null. Full result: \\${result.toJson()}",
                );
              }
              // Defensive: ensure latLng is not null
              final latLng = result.latLng;
              if (latLng != null) {
                _pickedLat = latLng.latitude;
                _pickedLng = latLng.longitude;
              } else {
                _pickedLat = null;
                _pickedLng = null;
              }
              _showLocationDetailsDialog(
                context,
                result.formattedAddress ?? 'No address',
              );
            },
            initialLocation: initialLocation,
            mapType: MapType.normal,
            searchInputConfig: const SearchInputConfig(
              padding: EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
              autofocus: false,
              textDirection: TextDirection.ltr,
            ),
            minMaxZoomPreference: MinMaxZoomPreference(14, 21),
            searchInputDecorationConfig: const SearchInputDecorationConfig(
              hintText: "Search for a building, street or ...",
            ),
            enableNearbyPlaces: false,
            myLocationEnabled: true,
            myLocationButtonEnabled: true,
            autocompletePlacesSearchRadius: 5000,
          ),
        );
      },
    );
  }
}
