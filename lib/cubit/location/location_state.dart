// Copyright © 2025 Healthy Consent, Public Benefit Corp. All rights reserved.

part of 'location_cubit.dart';

@immutable
sealed class LocationState {}

final class LocationInitial extends LocationState {}

final class LocationLoading extends LocationState {}

final class LocationSaved extends LocationState {
  final int locationId;
  final String message;

  LocationSaved({required this.locationId, required this.message});
}

final class LocationsLoaded extends LocationState {
  final List<Map<String, dynamic>> locations;

  LocationsLoaded({required this.locations});
}

final class NearbyLocationsLoaded extends LocationState {
  final List<Map<String, dynamic>> locations;

  NearbyLocationsLoaded({required this.locations});
}

final class LocationError extends LocationState {
  final String message;

  LocationError({required this.message});
}

final class LocationDuplicateFound extends LocationState {
  final Map<String, dynamic> existingLocation;
  final String message;

  LocationDuplicateFound({
    required this.existingLocation,
    required this.message,
  });
}
