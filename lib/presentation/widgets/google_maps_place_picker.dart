import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:saferyes/service/secret_manager.dart';
import 'package:place_picker_google/place_picker_google.dart';
import 'package:geolocator/geolocator.dart';
import 'package:saferyes/presentation/tabs/consent_tab.dart';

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

    final position = await Geolocator.getCurrentPosition(
      desiredAccuracy: LocationAccuracy.best,
    );

    return LatLng(position.latitude, position.longitude);
  }

  void _showLocationDetailsDialog(BuildContext context, String address) {
    final addressController = TextEditingController(text: address);
    final floorController = TextEditingController();
    final roomController = TextEditingController();
    final gateCodeController = TextEditingController();
    final labelController = TextEditingController();

    bool saveLocation = true;
    final _formKey = GlobalKey<FormState>();

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text('Location Details'),
          content: SingleChildScrollView(
            child: Form(
              key: _formKey,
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
                  SwitchListTile(
                    title: const Text('Save this location'),
                    value: saveLocation,
                    onChanged: (val) {
                      setState(() => saveLocation = val);
                    },
                  ),
                  if (saveLocation)
                    TextFormField(
                      controller: labelController,
                      decoration: const InputDecoration(
                        labelText: 'Location label',
                        hintText: 'e.g., Alex\'s Place, Hotel, Library',
                      ),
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
              onPressed: () {
                if (_formKey.currentState?.validate() ?? false) {
                  final floor = floorController.text.trim();
                  final room = roomController.text;
                  final gateCode = gateCodeController.text;

                  // Close the dialog and wait for it to be dismissed
                  Navigator.of(context).pop();

                  // Use a small delay to ensure the dialog is fully dismissed
                  Future.delayed(const Duration(milliseconds: 100), () {
                    Navigator.of(context).pushReplacementNamed(
                      '/groundRules',
                      arguments: {
                        'consentMode': consentMode,
                        'practiceMode': practiceMode,
                      },
                    );
                  });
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
              debugPrint("Place picked: ${result.formattedAddress}");
              if (result.formattedAddress == null) {
                debugPrint(
                  "Warning: formattedAddress is null. Full result: ${result.toJson()}",
                );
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
