// Copyright © 2025 Healthy Consent, Public Benefit Corp. All rights reserved.

import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';

/// Service to determine recording consent requirements based on user location
class RecordingComplianceService {
  static const int onePartyConsent = 1;
  static const int twoPartyConsent = 2;

  /// Map of all US states and territories with their recording consent requirements
  /// 1 = One-party consent (only one party needs to consent to recording)
  /// 2 = Two-party consent (all parties must consent to recording)
  static const Map<String, int> recordingConsentRequirementsMap = {
    // Two-party consent states
    'California': twoPartyConsent,
    'Connecticut': twoPartyConsent,
    'Florida': twoPartyConsent,
    'Illinois': twoPartyConsent,
    'Maryland': twoPartyConsent,
    'Massachusetts': twoPartyConsent,
    'Michigan': twoPartyConsent,
    'Montana': twoPartyConsent,
    'Nevada': twoPartyConsent,
    'New Hampshire': twoPartyConsent,
    'Pennsylvania': twoPartyConsent,
    'Washington': twoPartyConsent,
    
    // One-party consent states
    'Alabama': onePartyConsent,
    'Alaska': onePartyConsent,
    'Arizona': onePartyConsent,
    'Arkansas': onePartyConsent,
    'Colorado': onePartyConsent,
    'Delaware': onePartyConsent,
    'Georgia': onePartyConsent,
    'Hawaii': onePartyConsent,
    'Idaho': onePartyConsent,
    'Indiana': onePartyConsent,
    'Iowa': onePartyConsent,
    'Kansas': onePartyConsent,
    'Kentucky': onePartyConsent,
    'Louisiana': onePartyConsent,
    'Maine': onePartyConsent,
    'Minnesota': onePartyConsent,
    'Mississippi': onePartyConsent,
    'Missouri': onePartyConsent,
    'Nebraska': onePartyConsent,
    'New Jersey': onePartyConsent,
    'New Mexico': onePartyConsent,
    'New York': onePartyConsent,
    'North Carolina': onePartyConsent,
    'North Dakota': onePartyConsent,
    'Ohio': onePartyConsent,
    'Oklahoma': onePartyConsent,
    'Oregon': onePartyConsent,
    'Rhode Island': onePartyConsent,
    'South Carolina': onePartyConsent,
    'South Dakota': onePartyConsent,
    'Tennessee': onePartyConsent,
    'Texas': onePartyConsent,
    'Utah': onePartyConsent,
    'Vermont': onePartyConsent,
    'Virginia': onePartyConsent,
    'West Virginia': onePartyConsent,
    'Wisconsin': onePartyConsent,
    'Wyoming': onePartyConsent,
    
    // Federal territories (generally follow federal one-party consent)
    'District of Columbia': onePartyConsent,
    'Puerto Rico': onePartyConsent,
    'US Virgin Islands': onePartyConsent,
    'American Samoa': onePartyConsent,
    'Guam': onePartyConsent,
    'Northern Mariana Islands': onePartyConsent,
  };

  /// Get the current device location
  static Future<Position?> _getCurrentPosition() async {
    try {
      // Check if location services are enabled
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        debugPrint('[RecordingCompliance] Location services are disabled');
        return null;
      }

      // Check location permissions
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          debugPrint('[RecordingCompliance] Location permission denied');
          return null;
        }
      }

      if (permission == LocationPermission.deniedForever) {
        debugPrint('[RecordingCompliance] Location permission permanently denied');
        return null;
      }

      // Get current position with high accuracy
      return await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.best,
          timeLimit: Duration(seconds: 5),
        ),
      );
    } catch (e) {
      debugPrint('[RecordingCompliance] Error getting location: $e');
      return null;
    }
  }

  /// Get location details from coordinates using reverse geocoding
  static Future<LocationDetails?> _getLocationFromCoordinates(double latitude, double longitude) async {
    try {
      List<Placemark> placemarks = await placemarkFromCoordinates(latitude, longitude);
      
      if (placemarks.isNotEmpty) {
        final placemark = placemarks.first;
        final country = placemark.country;
        final state = placemark.administrativeArea;
        
        debugPrint('[RecordingCompliance] Detected country: $country, state: $state');
        
        return LocationDetails(
          country: country,
          state: state,
        );
      }
    } catch (e) {
      debugPrint('[RecordingCompliance] Error in reverse geocoding: $e');
    }
    return null;
  }

  /// Check if the user is in the United States
  static bool _isInUnitedStates(String? country) {
    if (country == null) return false;
    
    // Check for various forms of United States country names
    final usNames = [
      'United States',
      'United States of America',
      'USA',
      'US',
      'America',
    ];
    
    return usNames.any((name) => 
      country.toLowerCase().contains(name.toLowerCase())
    );
  }

  /// Get recording consent requirements for the current location
  static Future<RecordingComplianceResult> getRecordingRequirements() async {
    try {
      // Get current position
      final position = await _getCurrentPosition();
      if (position == null) {
        return RecordingComplianceResult(
          requiresTwoPartyConsent: false,
          stateName: null,
          countryName: null,
          isInUnitedStates: false,
          error: 'Unable to determine location. Location access is required.',
        );
      }

      // Get location details from coordinates
      final locationDetails = await _getLocationFromCoordinates(position.latitude, position.longitude);
      if (locationDetails == null) {
        return RecordingComplianceResult(
          requiresTwoPartyConsent: false,
          stateName: null,
          countryName: null,
          isInUnitedStates: false,
          error: 'Unable to determine location from GPS coordinates',
        );
      }

      final isInUS = _isInUnitedStates(locationDetails.country);
      
      // If not in the United States, disallow app use
      if (!isInUS) {
        return RecordingComplianceResult(
          requiresTwoPartyConsent: false,
          stateName: locationDetails.state,
          countryName: locationDetails.country,
          isInUnitedStates: false,
          error: 'This app is only available for use within the United States',
        );
      }

      // Look up consent requirements for US state
      final consentRequirement = recordingConsentRequirementsMap[locationDetails.state];
      if (consentRequirement == null) {
        debugPrint('[RecordingCompliance] Unknown US state: ${locationDetails.state}, defaulting to two-party consent');
        return RecordingComplianceResult(
          requiresTwoPartyConsent: true,
          stateName: locationDetails.state,
          countryName: locationDetails.country,
          isInUnitedStates: true,
          error: 'Unknown state, defaulting to two-party consent for safety',
        );
      }

      return RecordingComplianceResult(
        requiresTwoPartyConsent: consentRequirement == twoPartyConsent,
        stateName: locationDetails.state,
        countryName: locationDetails.country,
        isInUnitedStates: true,
        error: null,
      );
    } catch (e) {
      debugPrint('[RecordingCompliance] Error determining recording requirements: $e');
      return RecordingComplianceResult(
        requiresTwoPartyConsent: true, // Default to most restrictive for safety
        stateName: null,
        countryName: null,
        isInUnitedStates: false,
        error: 'Error determining location: $e',
      );
    }
  }

  /// Check if a specific state requires two-party consent
  static bool requiresTwoPartyConsent(String stateName) {
    final requirement = recordingConsentRequirementsMap[stateName];
    return requirement == twoPartyConsent;
  }

  /// Get all states that require two-party consent
  static List<String> getTwoPartyConsentStates() {
    return recordingConsentRequirementsMap.entries
        .where((entry) => entry.value == twoPartyConsent)
        .map((entry) => entry.key)
        .toList();
  }

  /// Get all states that require only one-party consent
  static List<String> getOnePartyConsentStates() {
    return recordingConsentRequirementsMap.entries
        .where((entry) => entry.value == onePartyConsent)
        .map((entry) => entry.key)
        .toList();
  }
}

/// Helper class for location details
class LocationDetails {
  final String? country;
  final String? state;

  const LocationDetails({
    this.country,
    this.state,
  });
}

/// Result class for recording compliance checks
class RecordingComplianceResult {
  final bool requiresTwoPartyConsent;
  final String? stateName;
  final String? countryName;
  final bool isInUnitedStates;
  final String? error;

  const RecordingComplianceResult({
    required this.requiresTwoPartyConsent,
    this.stateName,
    this.countryName,
    required this.isInUnitedStates,
    this.error,
  });

  bool get isSuccess => error == null;
  bool get hasLocationData => stateName != null;
  bool get canUseApp => isInUnitedStates && error == null;

  @override
  String toString() {
    return 'RecordingComplianceResult(requiresTwoPartyConsent: $requiresTwoPartyConsent, stateName: $stateName, countryName: $countryName, isInUnitedStates: $isInUnitedStates, error: $error)';
  }
}