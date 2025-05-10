import 'package:flutter/material.dart';
import 'package:saferyes/presentation/widgets/google_maps_place_picker.dart';

class PlacePickerScreen extends StatelessWidget {
  const PlacePickerScreen({super.key, required this.consentMode, required this.practiceMode});

  final String consentMode;
  final bool practiceMode;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: GoogleMapsPlacePicker(
        consentMode: consentMode,
        practiceMode: practiceMode,
      ),
    );
  }
}