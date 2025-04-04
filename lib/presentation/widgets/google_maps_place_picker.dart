import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:healthyconsent/service/secret_manager.dart';
import 'package:place_picker_google/place_picker_google.dart';
import 'package:geolocator/geolocator.dart';

class GoogleMapsPlacePicker extends StatelessWidget {
  const GoogleMapsPlacePicker({super.key});

  Future<String> _getGoogleMapsApiKey() async {
    final googleMapsApiKey = await SecretManager.getSecret(
      "GOOGLE_MAPS_API_KEY",
    );
    return googleMapsApiKey!;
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

  @override
  Widget build(BuildContext context) {
    return FutureBuilder(
      future: Future.wait([
        _getGoogleMapsApiKey(),
        _getCurrentLocation(),
      ]),
      builder: (context, AsyncSnapshot<List<Object>> snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        } else if (snapshot.hasError || !snapshot.hasData) {
          return const Center(child: Text("Error loading map dependencies"));
        }

        final apiKey = snapshot.data![0] as String;
        final initialLocation = snapshot.data![1] as LatLng;

        return PlacePicker(
          apiKey: apiKey,
          onPlacePicked: (LocationResult result) {
            debugPrint("Place picked: ${result.formattedAddress}");
            Navigator.of(context).pushNamed('/listening');
          },
          initialLocation: initialLocation,
          searchInputConfig: const SearchInputConfig(
            padding: EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
            autofocus: false,
            textDirection: TextDirection.ltr,
          ),
          searchInputDecorationConfig: const SearchInputDecorationConfig(
            hintText: "Search for a building, street or ...",
          ),
        );
      },
    );
  }
}
