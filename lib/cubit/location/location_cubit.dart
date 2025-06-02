import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:saferyes/utilities/encrypted_db_helper.dart';

part 'location_state.dart';

class LocationCubit extends Cubit<LocationState> {
  final EncryptedDatabaseHelper _dbHelper;

  LocationCubit({EncryptedDatabaseHelper? dbHelper})
      : _dbHelper = dbHelper ?? EncryptedDatabaseHelper(),
        super(LocationInitial());

  Future<void> saveLocation({
    required double latitude,
    required double longitude,
    required String label,
    required String address,
    String? floor,
    String? room,
    String? gateCode,
    double? accuracyMeters,
    bool isBedroom = false,
  }) async {
    try {
      emit(LocationLoading());

      // Get current user ID
      final userId = await _dbHelper.getCurrentUserId();
      if (userId == null) {
        emit(LocationError(message: 'No user found - cannot save location'));
        return;
      }

      // Check for nearby existing locations to prevent duplicates
      final nearbyLocations = await _dbHelper.getNearbyLocations(
        latitude: latitude,
        longitude: longitude,
        userId: userId,
        radiusKm: 0.01, // 10 meters
      );

      // If a very close location with the same name exists, don't create a duplicate
      final duplicate = nearbyLocations.any((loc) =>
          loc['name'] == label &&
          (loc['latitude'] - latitude).abs() < 0.0001 &&
          (loc['longitude'] - longitude).abs() < 0.0001);

      if (duplicate) {
        final existingLocation = nearbyLocations.first;
        emit(LocationDuplicateFound(
          existingLocation: existingLocation,
          message: 'Location "$label" already exists at this position',
        ));
        return;
      }

      // Parse address components for comprehensive storage
      final addressComponents = _parseAddress(address);

      // Save the location
      final locationId = await _dbHelper.saveLocation(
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
        floorLevel: floor?.isNotEmpty == true ? floor : null,
        roomDetails: room?.isNotEmpty == true ? room : null,
        accessCode: gateCode?.isNotEmpty == true ? gateCode : null,
        accuracyMeters: accuracyMeters,
        isBedroom: isBedroom,
      );

      emit(LocationSaved(
        locationId: locationId,
        message: 'Location "$label" saved successfully',
      ));
      
      debugPrint('Location saved to database: $label (ID: $locationId)');
    } catch (e, stackTrace) {
      debugPrint('Error saving location: $e\n$stackTrace');
      emit(LocationError(message: 'Failed to save location: ${e.toString()}'));
    }
  }

  Future<void> loadNearbyLocations({
    required double latitude,
    required double longitude,
    double radiusKm = 0.03, // 30 meters default
  }) async {
    try {
      emit(LocationLoading());

      final userId = await _dbHelper.getCurrentUserId();
      if (userId == null) {
        emit(LocationError(message: 'No user found'));
        return;
      }

      final locations = await _dbHelper.getNearbyLocations(
        latitude: latitude,
        longitude: longitude,
        userId: userId,
        radiusKm: radiusKm,
      );

      emit(NearbyLocationsLoaded(locations: locations));
      debugPrint('Found ${locations.length} nearby locations');
    } catch (e, stackTrace) {
      debugPrint('Error loading nearby locations: $e\n$stackTrace');
      emit(LocationError(message: 'Failed to load nearby locations: ${e.toString()}'));
    }
  }

  Future<void> loadUserLocations() async {
    try {
      emit(LocationLoading());

      final userId = await _dbHelper.getCurrentUserId();
      if (userId == null) {
        emit(LocationError(message: 'No user found'));
        return;
      }

      final locations = await _dbHelper.getLocationsByUserId(userId);
      emit(LocationsLoaded(locations: locations));
    } catch (e, stackTrace) {
      debugPrint('Error loading user locations: $e\n$stackTrace');
      emit(LocationError(message: 'Failed to load locations: ${e.toString()}'));
    }
  }

  Future<void> deleteLocation(int locationId) async {
    try {
      emit(LocationLoading());
      await _dbHelper.deleteLocation(locationId);
      
      // Reload locations after deletion
      await loadUserLocations();
    } catch (e, stackTrace) {
      debugPrint('Error deleting location: $e\n$stackTrace');
      emit(LocationError(message: 'Failed to delete location: ${e.toString()}'));
    }
  }

  Future<void> updateLocationName(int locationId, String newName) async {
    try {
      emit(LocationLoading());
      await _dbHelper.updateLocationName(locationId, newName);
      
      // Reload locations after update
      await loadUserLocations();
    } catch (e, stackTrace) {
      debugPrint('Error updating location name: $e\n$stackTrace');
      emit(LocationError(message: 'Failed to update location: ${e.toString()}'));
    }
  }

  Map<String, String?> _parseAddress(String address) {
    // Basic address parsing (could be enhanced with geocoding API)
    String? streetNumber, streetName, city, state, postalCode, country;
    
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

    return {
      'streetNumber': streetNumber,
      'streetName': streetName,
      'city': city,
      'state': state,
      'postalCode': postalCode,
      'country': country,
    };
  }
}