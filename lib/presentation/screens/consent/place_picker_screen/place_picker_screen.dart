import 'package:flutter/material.dart';
import 'package:healthyconsent/presentation/widgets/google_maps_place_picker.dart';

class PlacePickerScreen extends StatelessWidget {
  const PlacePickerScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: GoogleMapsPlacePicker(),
    );
  }
}