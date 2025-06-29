// Copyright © 2025 Healthy Consent, Public Benefit Corp. All rights reserved.

// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:flutter_map_location_marker/flutter_map_location_marker.dart';

Widget build() => const CurrentLocationLayer(
  style: LocationMarkerStyle(
    marker: DefaultLocationMarker(
      child: Icon(Icons.navigation, color: Colors.white),
    ),
    markerSize: Size(40, 40),
    markerDirection: MarkerDirection.heading,
  ),
);
