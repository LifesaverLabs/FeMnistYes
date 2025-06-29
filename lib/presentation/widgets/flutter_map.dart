// Copyright © 2025 Healthy Consent, Public Benefit Corp. All rights reserved.

// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_map_location_marker/flutter_map_location_marker.dart';

class FlutterMapLocationConfirmation extends StatelessWidget {
  const FlutterMapLocationConfirmation({super.key});

  @override
  Widget build(final BuildContext context) => FlutterMap(
    children: [
      TileLayer(
        urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
        maxZoom: 19,
      ),
      const CurrentLocationLayer(), // <-- add layer here
    ],
  );
}
