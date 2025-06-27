// Copyright © 2025 Healthy Consent, Public Benefit Corp. All rights reserved.

part of 'location_cubit.dart';

@immutable
sealed class LocationState {}

final class LocationInitial extends LocationState {}

final class LocationLoading extends LocationState {}

final class LocationSaved extends LocationState {

  LocationSaved({required this.locationId, required this.message});
  final int locationId;
  final String message;
}

final class LocationsLoaded extends LocationState {

  LocationsLoaded({required this.locations});
  final List<Map<String, dynamic>> locations;
}

final class NearbyLocationsLoaded extends LocationState {

  NearbyLocationsLoaded({required this.locations});
  final List<Map<String, dynamic>> locations;
}

final class LocationError extends LocationState {

  LocationError({required this.message});
  final String message;
}

final class LocationDuplicateFound extends LocationState {

  LocationDuplicateFound({
    required this.existingLocation,
    required this.message,
  });
  final Map<String, dynamic> existingLocation;
  final String message;
}
