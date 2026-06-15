// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'package:flutter_test/flutter_test.dart';
import 'package:safeword/cubit/location/location_cubit.dart';

void main() {
  group('LocationInitial', () {
    test('can be instantiated', () {
      final state = LocationInitial();
      expect(state, isA<LocationState>());
    });

    test('is a LocationState', () {
      final state = LocationInitial();
      expect(state, isA<LocationInitial>());
    });
  });

  group('LocationLoading', () {
    test('can be instantiated', () {
      final state = LocationLoading();
      expect(state, isA<LocationState>());
    });

    test('is a LocationState', () {
      final state = LocationLoading();
      expect(state, isA<LocationLoading>());
    });
  });

  group('LocationSaved', () {
    test('creates with required fields', () {
      final state = LocationSaved(
        locationId: 1,
        message: 'Location saved successfully',
      );

      expect(state.locationId, 1);
      expect(state.message, 'Location saved successfully');
    });

    test('is a LocationState', () {
      final state = LocationSaved(locationId: 1, message: 'Saved');
      expect(state, isA<LocationState>());
    });

    test('stores different location IDs', () {
      final state1 = LocationSaved(locationId: 1, message: 'First');
      final state2 = LocationSaved(locationId: 100, message: 'Second');
      final state3 = LocationSaved(locationId: 999, message: 'Third');

      expect(state1.locationId, 1);
      expect(state2.locationId, 100);
      expect(state3.locationId, 999);
    });

    test('stores different messages', () {
      final state1 = LocationSaved(locationId: 1, message: 'Home saved');
      final state2 = LocationSaved(locationId: 2, message: 'Work saved');
      final state3 = LocationSaved(
        locationId: 3,
        message: 'New location added',
      );

      expect(state1.message, 'Home saved');
      expect(state2.message, 'Work saved');
      expect(state3.message, 'New location added');
    });

    test('handles empty message', () {
      final state = LocationSaved(locationId: 1, message: '');
      expect(state.message, isEmpty);
    });

    test('handles zero location ID', () {
      final state = LocationSaved(locationId: 0, message: 'Test');
      expect(state.locationId, 0);
    });
  });

  group('LocationsLoaded', () {
    test('creates with empty list', () {
      final state = LocationsLoaded(locations: const []);
      expect(state.locations, isEmpty);
    });

    test('creates with single location', () {
      final state = LocationsLoaded(
        locations: const [
          {
            'id': 1,
            'label': 'Home',
            'latitude': 37.7749,
            'longitude': -122.4194,
          },
        ],
      );

      expect(state.locations.length, 1);
      expect(state.locations.first['label'], 'Home');
    });

    test('creates with multiple locations', () {
      final state = LocationsLoaded(
        locations: const [
          {'id': 1, 'label': 'Home'},
          {'id': 2, 'label': 'Work'},
          {'id': 3, 'label': 'Gym'},
        ],
      );

      expect(state.locations.length, 3);
    });

    test('is a LocationState', () {
      final state = LocationsLoaded(locations: const []);
      expect(state, isA<LocationState>());
    });

    test('location contains all expected fields', () {
      final state = LocationsLoaded(
        locations: const [
          {
            'id': 1,
            'label': 'Home',
            'latitude': 37.7749,
            'longitude': -122.4194,
            'address': '123 Main St',
            'floor': '2',
            'room': 'Apt 201',
            'gateCode': '1234',
            'isBedroom': true,
            'accuracyMeters': 5.0,
          },
        ],
      );

      final location = state.locations.first;
      expect(location['id'], 1);
      expect(location['label'], 'Home');
      expect(location['latitude'], 37.7749);
      expect(location['longitude'], -122.4194);
      expect(location['address'], '123 Main St');
      expect(location['floor'], '2');
      expect(location['room'], 'Apt 201');
      expect(location['gateCode'], '1234');
      expect(location['isBedroom'], true);
      expect(location['accuracyMeters'], 5.0);
    });
  });

  group('NearbyLocationsLoaded', () {
    test('creates with empty list', () {
      final state = NearbyLocationsLoaded(locations: const []);
      expect(state.locations, isEmpty);
    });

    test('creates with nearby locations', () {
      final state = NearbyLocationsLoaded(
        locations: const [
          {'id': 1, 'label': 'Nearby Place', 'distance': 100.0},
          {'id': 2, 'label': 'Another Nearby', 'distance': 250.0},
        ],
      );

      expect(state.locations.length, 2);
    });

    test('is a LocationState', () {
      final state = NearbyLocationsLoaded(locations: const []);
      expect(state, isA<LocationState>());
    });

    test('locations sorted by distance', () {
      final locations = [
        {'id': 1, 'label': 'Far', 'distance': 500.0},
        {'id': 2, 'label': 'Near', 'distance': 50.0},
        {'id': 3, 'label': 'Medium', 'distance': 200.0},
      ];
      locations.sort(
        (final a, final b) =>
            (a['distance']! as double).compareTo(b['distance']! as double),
      );

      final state = NearbyLocationsLoaded(locations: locations);

      expect(state.locations[0]['distance'] as double, 50.0);
      expect(state.locations[1]['distance'] as double, 200.0);
      expect(state.locations[2]['distance'] as double, 500.0);
    });
  });

  group('LocationError', () {
    test('creates with error message', () {
      final state = LocationError(message: 'Failed to save location');
      expect(state.message, 'Failed to save location');
    });

    test('is a LocationState', () {
      final state = LocationError(message: 'Error');
      expect(state, isA<LocationState>());
    });

    test('handles empty message', () {
      final state = LocationError(message: '');
      expect(state.message, isEmpty);
    });

    test('common error messages', () {
      final permissionError = LocationError(
        message: 'Location permission denied',
      );
      final networkError = LocationError(message: 'Network error');
      final validationError = LocationError(message: 'Invalid coordinates');

      expect(permissionError.message, contains('permission'));
      expect(networkError.message, contains('Network'));
      expect(validationError.message, contains('Invalid'));
    });
  });

  group('LocationDuplicateFound', () {
    test('creates with required fields', () {
      final state = LocationDuplicateFound(
        existingLocation: const {'id': 1, 'label': 'Home'},
        message: 'A similar location already exists',
      );

      expect(state.existingLocation['id'], 1);
      expect(state.message, 'A similar location already exists');
    });

    test('is a LocationState', () {
      final state = LocationDuplicateFound(
        existingLocation: const {},
        message: 'Duplicate',
      );
      expect(state, isA<LocationState>());
    });

    test('existing location contains full data', () {
      final state = LocationDuplicateFound(
        existingLocation: const {
          'id': 5,
          'label': 'Home',
          'latitude': 37.7749,
          'longitude': -122.4194,
          'address': '123 Main St',
        },
        message: 'Location already saved',
      );

      expect(state.existingLocation['id'], 5);
      expect(state.existingLocation['label'], 'Home');
      expect(state.existingLocation['latitude'], 37.7749);
      expect(state.existingLocation['longitude'], -122.4194);
      expect(state.existingLocation['address'], '123 Main St');
    });

    test('handles empty existing location', () {
      final state = LocationDuplicateFound(
        existingLocation: const {},
        message: 'Duplicate found',
      );

      expect(state.existingLocation, isEmpty);
    });
  });

  group('State Type Checking', () {
    test('LocationInitial is sealed under LocationState', () {
      final state = LocationInitial();
      expect(state, isA<LocationState>());
    });

    test('LocationLoading is sealed under LocationState', () {
      final state = LocationLoading();
      expect(state, isA<LocationState>());
    });

    test('LocationSaved is sealed under LocationState', () {
      final state = LocationSaved(locationId: 1, message: 'Test');
      expect(state, isA<LocationState>());
    });

    test('LocationsLoaded is sealed under LocationState', () {
      final state = LocationsLoaded(locations: const []);
      expect(state, isA<LocationState>());
    });

    test('NearbyLocationsLoaded is sealed under LocationState', () {
      final state = NearbyLocationsLoaded(locations: const []);
      expect(state, isA<LocationState>());
    });

    test('LocationError is sealed under LocationState', () {
      final state = LocationError(message: 'Error');
      expect(state, isA<LocationState>());
    });

    test('LocationDuplicateFound is sealed under LocationState', () {
      final state = LocationDuplicateFound(
        existingLocation: const {},
        message: 'Dup',
      );
      expect(state, isA<LocationState>());
    });
  });

  group('Location Data Scenarios', () {
    test('home location scenario', () {
      final homeLocation = {
        'id': 1,
        'label': 'Home',
        'latitude': 37.7749,
        'longitude': -122.4194,
        'address': '123 Main Street, San Francisco, CA',
        'floor': null,
        'room': 'Master Bedroom',
        'gateCode': null,
        'isBedroom': true,
        'accuracyMeters': 10.0,
      };

      final state = LocationsLoaded(locations: [homeLocation]);
      expect(state.locations.first['isBedroom'], true);
    });

    test('apartment location scenario', () {
      final aptLocation = {
        'id': 2,
        'label': 'Apartment',
        'latitude': 40.7128,
        'longitude': -74.0060,
        'address': '456 Park Avenue, New York, NY',
        'floor': '15',
        'room': 'Unit 15B',
        'gateCode': '#9876',
        'isBedroom': false,
        'accuracyMeters': 5.0,
      };

      final state = LocationsLoaded(locations: [aptLocation]);
      expect(state.locations.first['gateCode'], '#9876');
      expect(state.locations.first['floor'], '15');
    });

    test('GPS-only location scenario', () {
      final gpsLocation = {
        'id': 3,
        'label': 'Current Location',
        'latitude': 34.0522,
        'longitude': -118.2437,
        'address': null,
        'floor': null,
        'room': null,
        'gateCode': null,
        'isBedroom': false,
        'accuracyMeters': 50.0,
      };

      final state = LocationsLoaded(locations: [gpsLocation]);
      expect(state.locations.first['address'], null);
      expect(state.locations.first['accuracyMeters'], 50.0);
    });
  });
}
