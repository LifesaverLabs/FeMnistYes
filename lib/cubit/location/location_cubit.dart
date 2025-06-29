// Copyright © 2025 Healthy Consent, Public Benefit Corp. All rights reserved.

// Dart imports:
import 'dart:math' as math;

// Flutter imports:
import 'package:flutter/foundation.dart';

// Package imports:
import 'package:flutter_bloc/flutter_bloc.dart';

// Project imports:
import 'package:steadyyes/database/drift_database.dart';
import 'package:steadyyes/database/drift_database_helper.dart';

part 'location_state.dart';

class LocationCubit extends Cubit<LocationState> {
  LocationCubit() : super(LocationInitial());

  Future<void> saveLocation({
    required final double latitude,
    required final double longitude,
    required final String label,
    required final String address,
    final String? floor,
    final String? room,
    final String? gateCode,
    final double? accuracyMeters,
    final bool isBedroom = false,
  }) async {
    try {
      emit(LocationLoading());

      // Get current user ID
      final userId = await DriftDatabaseHelper.getCurrentUserId();
      if (userId == null) {
        emit(LocationError(message: 'No user found - cannot save location'));
        return;
      }

      // Get all user locations and filter for nearby ones
      final allLocations = await DriftDatabaseHelper.getLocationsByUserId(
        userId,
      );
      final nearbyLocations = _filterLocationsByDistance(
        allLocations.map(_geoLocationToMap).toList(),
        latitude,
        longitude,
        0.01, // 10 meters radius
      );

      // If a very close location with the same name exists, don't create a duplicate
      final duplicate = nearbyLocations.any(
        (final loc) =>
            loc['name'] == label &&
            ((loc['latitude'] as double) - latitude).abs() < 0.0001 &&
            ((loc['longitude'] as double) - longitude).abs() < 0.0001,
      );

      if (duplicate) {
        final existingLocation = nearbyLocations.first;
        emit(
          LocationDuplicateFound(
            existingLocation: existingLocation,
            message: "Location '$label' already exists at this position",
          ),
        );
        return;
      }

      // Parse address components for comprehensive storage
      final addressComponents = _parseAddress(address);

      // Save the location
      final locationId = await DriftDatabaseHelper.saveLocation(
        latitude: latitude,
        longitude: longitude,
        associatedUserId: userId,
        name: label,
        formattedAddress: address,
        streetNumber: addressComponents['streetNumber'],
        streetName: addressComponents['streetName'],
        city: addressComponents['city'],
        state: addressComponents['state'],
        postalCode: addressComponents['postalCode'],
        country: addressComponents['country'],
        floorLevel: floor?.isNotEmpty ?? false ? floor : null,
        roomDetails: room?.isNotEmpty ?? false ? room : null,
        accessCode: gateCode?.isNotEmpty ?? false ? gateCode : null,
        accuracyMeters: accuracyMeters,
        isBedroom: isBedroom,
      );

      emit(
        LocationSaved(
          locationId: locationId,
          message: "Location '$label' saved successfully",
        ),
      );

      debugPrint('Location saved to database: $label (ID: $locationId)');
    } catch (e, stackTrace) {
      debugPrint('Error saving location: $e\n$stackTrace');
      emit(LocationError(message: 'Failed to save location: $e'));
    }
  }

  Future<void> loadNearbyLocations({
    required final double latitude,
    required final double longitude,
    final double radiusKm = 0.03, // 30 meters default
  }) async {
    try {
      emit(LocationLoading());

      final userId = await DriftDatabaseHelper.getCurrentUserId();
      if (userId == null) {
        emit(LocationError(message: 'No user found'));
        return;
      }

      // Get all user locations and filter by distance
      final allLocations = await DriftDatabaseHelper.getLocationsByUserId(
        userId,
      );
      final nearbyLocations = _filterLocationsByDistance(
        allLocations.map(_geoLocationToMap).toList(),
        latitude,
        longitude,
        radiusKm,
      );

      emit(NearbyLocationsLoaded(locations: nearbyLocations));
      debugPrint('Found ${nearbyLocations.length} nearby locations');
    } catch (e, stackTrace) {
      debugPrint('Error loading nearby locations: $e\n$stackTrace');
      emit(LocationError(message: 'Failed to load nearby locations: $e'));
    }
  }

  Future<void> loadUserLocations() async {
    try {
      emit(LocationLoading());

      final userId = await DriftDatabaseHelper.getCurrentUserId();
      if (userId == null) {
        emit(LocationError(message: 'No user found'));
        return;
      }

      final locations = await DriftDatabaseHelper.getLocationsByUserId(userId);
      emit(
        LocationsLoaded(locations: locations.map(_geoLocationToMap).toList()),
      );
    } catch (e, stackTrace) {
      debugPrint('Error loading user locations: $e\n$stackTrace');
      emit(LocationError(message: 'Failed to load locations: $e'));
    }
  }

  Future<void> deleteLocation(final int locationId) async {
    try {
      emit(LocationLoading());
      await DriftDatabaseHelper.deleteLocation(locationId);

      // Reload locations after deletion
      await loadUserLocations();
    } catch (e, stackTrace) {
      debugPrint('Error deleting location: $e\n$stackTrace');
      emit(LocationError(message: 'Failed to delete location: $e'));
    }
  }

  Future<void> updateLocationName(
    final int locationId,
    final String newName,
  ) async {
    try {
      emit(LocationLoading());
      await DriftDatabaseHelper.updateLocationName(locationId, newName);

      // Reload locations after update
      await loadUserLocations();
    } catch (e, stackTrace) {
      debugPrint('Error updating location name: $e\n$stackTrace');
      emit(LocationError(message: 'Failed to update location: $e'));
    }
  }

  Map<String, String?> _parseAddress(final String address) {
    // Basic address parsing (could be enhanced with geocoding API)
    String? streetNumber, streetName, city, state, postalCode, country;

    final addressParts = address.split(',').map((final s) => s.trim()).toList();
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

      if (addressParts.length > 1) {
        city = addressParts[1];
      }
      if (addressParts.length > 2) {
        final stateZip = addressParts[2].split(' ');
        if (stateZip.isNotEmpty) {
          state = stateZip[0];
        }
        if (stateZip.length > 1) {
          postalCode = stateZip[1];
        }
      }
    }

    return {
      'streetNumber': streetNumber,
      'streetName': streetName,
      'city': city,
      'state': state,
      'postalCode': postalCode,
      'country': country,
    };
  }

  /// Filter locations by distance using Haversine formula
  List<Map<String, dynamic>> _filterLocationsByDistance(
    final List<Map<String, dynamic>> locations,
    final double targetLat,
    final double targetLng,
    final double radiusKm,
  ) {
    final nearbyLocations = <Map<String, dynamic>>[];

    for (final location in locations) {
      final lat = location['latitude'] as double;
      final lng = location['longitude'] as double;
      final distance = _calculateHaversineDistance(
        targetLat,
        targetLng,
        lat,
        lng,
      );

      if (distance <= radiusKm) {
        // Add distance to the location data for sorting
        final locationWithDistance = Map<String, dynamic>.from(location);
        locationWithDistance['distance_km'] = distance;
        nearbyLocations.add(locationWithDistance);
      }
    }

    // Sort by distance (closest first)
    nearbyLocations.sort(
      (final a, final b) =>
          (a['distance_km'] as double).compareTo(b['distance_km'] as double),
    );

    return nearbyLocations;
  }

  /// Calculate distance between two points using Haversine formula
  double _calculateHaversineDistance(
    final double lat1,
    final double lng1,
    final double lat2,
    final double lng2,
  ) {
    const double earthRadiusKm = 6371;

    final double dLat = _degreesToRadians(lat2 - lat1);
    final double dLng = _degreesToRadians(lng2 - lng1);

    final double a =
        (math.sin(dLat / 2) * math.sin(dLat / 2)) +
        (math.cos(_degreesToRadians(lat1)) *
            math.cos(_degreesToRadians(lat2)) *
            math.sin(dLng / 2) *
            math.sin(dLng / 2));

    final double c = 2 * math.atan2(math.sqrt(a), math.sqrt(1 - a));

    return earthRadiusKm * c;
  }

  /// Convert degrees to radians
  double _degreesToRadians(final double degrees) => degrees * (math.pi / 180.0);

  /// Convert GeoLocation to Map for compatibility with existing UI code
  Map<String, dynamic> _geoLocationToMap(final GeoLocation loc) => {
    'location_id': loc.locationId,
    'latitude': loc.latitude,
    'longitude': loc.longitude,
    'accuracy_meters': loc.accuracyMeters,
    'associated_user_id': loc.associatedUserId,
    'is_bedroom': loc.isBedroom,
    'name': loc.name,
    'street_number': loc.streetNumber,
    'street_name': loc.streetName,
    'city': loc.city,
    'state': loc.state,
    'postal_code': loc.postalCode,
    'country': loc.country,
    'formatted_address': loc.formattedAddress,
    'place_id': loc.placeId,
    'floor_level': loc.floorLevel,
    'room_details': loc.roomDetails,
    'access_code': loc.accessCode,
    'location_notes': loc.locationNotes,
    'created_at': loc.createdAt.toIso8601String(),
  };
}
