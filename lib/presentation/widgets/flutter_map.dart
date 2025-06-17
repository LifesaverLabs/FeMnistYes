// Copyright © 2025 Healthy Consent, Public Benefit Corp. All rights reserved.

import "package:flutter/material.dart";
import "package:flutter_map/flutter_map.dart";
import "package:flutter_map_location_marker/flutter_map_location_marker.dart";

class FlutterMapLocationConfirmation extends StatelessWidget {
  const FlutterMapLocationConfirmation({super.key});

  @override
  Widget build(BuildContext context) {
    return FlutterMap(
      children: [
        TileLayer(
          urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
          maxZoom: 19,
        ),
        CurrentLocationLayer(), // <-- add layer here
      ],
    );
  }
}

