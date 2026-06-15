// Copyright © 2026 Healthy Consent, Public Benefit Corp. All rights reserved.

// Dart imports:
import 'dart:async';

// Flutter imports:
import 'package:flutter/foundation.dart';

// Package imports:
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';

/// Service to determine recording consent requirements based on user location
class RecordingComplianceService {
  // Private constructor to prevent instantiation
  RecordingComplianceService._();

  static const int onePartyConsent = 1;
  static const int twoPartyConsent = 2;

  /// Map of state abbreviations to full names
  static const Map<String, String> stateAbbreviations = {
    'AL': 'Alabama',
    'AK': 'Alaska',
    'AZ': 'Arizona',
    'AR': 'Arkansas',
    'CA': 'California',
    'CO': 'Colorado',
    'CT': 'Connecticut',
    'DE': 'Delaware',
    'FL': 'Florida',
    'GA': 'Georgia',
    'HI': 'Hawaii',
    'ID': 'Idaho',
    'IL': 'Illinois',
    'IN': 'Indiana',
    'IA': 'Iowa',
    'KS': 'Kansas',
    'KY': 'Kentucky',
    'LA': 'Louisiana',
    'ME': 'Maine',
    'MD': 'Maryland',
    'MA': 'Massachusetts',
    'MI': 'Michigan',
    'MN': 'Minnesota',
    'MS': 'Mississippi',
    'MO': 'Missouri',
    'MT': 'Montana',
    'NE': 'Nebraska',
    'NV': 'Nevada',
    'NH': 'New Hampshire',
    'NJ': 'New Jersey',
    'NM': 'New Mexico',
    'NY': 'New York',
    'NC': 'North Carolina',
    'ND': 'North Dakota',
    'OH': 'Ohio',
    'OK': 'Oklahoma',
    'OR': 'Oregon',
    'PA': 'Pennsylvania',
    'RI': 'Rhode Island',
    'SC': 'South Carolina',
    'SD': 'South Dakota',
    'TN': 'Tennessee',
    'TX': 'Texas',
    'UT': 'Utah',
    'VT': 'Vermont',
    'VA': 'Virginia',
    'WA': 'Washington',
    'WV': 'West Virginia',
    'WI': 'Wisconsin',
    'WY': 'Wyoming',
    'DC': 'District of Columbia',
    'PR': 'Puerto Rico',
    'VI': 'US Virgin Islands',
    'AS': 'American Samoa',
    'GU': 'Guam',
    'MP': 'Northern Mariana Islands',
  };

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
      final bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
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
        debugPrint(
          '[RecordingCompliance] Location permission permanently denied',
        );
        return null;
      }

      // Get current position with high accuracy
      return await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          timeLimit: Duration(seconds: 5),
        ),
      );
    } catch (e) {
      debugPrint('[RecordingCompliance] Error getting location: $e');
      return null;
    }
  }

  /// Get location details from coordinates using reverse geocoding
  static Future<LocationDetails?> _getLocationFromCoordinates(
    final double latitude,
    final double longitude,
  ) async {
    try {
      final List<Placemark> placemarks = await placemarkFromCoordinates(
        latitude,
        longitude,
      );

      if (placemarks.isNotEmpty) {
        final placemark = placemarks.first;
        final country = placemark.country;
        final state = placemark.administrativeArea;

        debugPrint(
          '[RecordingCompliance] Detected country: $country, state: $state',
        );

        return LocationDetails(country: country, state: state);
      }
    } catch (e) {
      debugPrint('[RecordingCompliance] Error in reverse geocoding: $e');
    }
    return null;
  }

  /// Check if the user is in the United States
  static bool _isInUnitedStates(final String? country) {
    if (country == null) {
      return false;
    }

    // Check for various forms of United States country names
    final usNames = [
      'United States',
      'United States of America',
      'USA',
      'US',
      'America',
    ];

    return usNames.any(
      (final name) => country.toLowerCase().contains(name.toLowerCase()),
    );
  }

  /// Get recording consent requirements for the current location
  static Future<RecordingComplianceResult> getRecordingRequirements() async {
    try {
      // Get current position
      final position = await _getCurrentPosition();
      if (position == null) {
        return const RecordingComplianceResult(
          requiresTwoPartyConsent: false,
          isInUnitedStates: false,
          error: 'Unable to determine location. Location access is required.',
        );
      }

      // Get location details from coordinates
      final locationDetails = await _getLocationFromCoordinates(
        position.latitude,
        position.longitude,
      );
      if (locationDetails == null) {
        return const RecordingComplianceResult(
          requiresTwoPartyConsent: false,
          isInUnitedStates: false,
          error: 'Unable to determine location from GPS coordinates',
        );
      }

      final isInUS = _isInUnitedStates(locationDetails.country);

      // Outside the United States the recording-consent laws are not in
      // our map, so conflict recording is unavailable — the rest of the
      // app keeps working (the caller gates only the recording feature).
      if (!isInUS) {
        return RecordingComplianceResult(
          requiresTwoPartyConsent: false,
          stateName: locationDetails.state,
          countryName: locationDetails.country,
          isInUnitedStates: false,
          error: 'Conflict recording is unavailable outside the United States',
        );
      }

      // Normalize the state name to handle abbreviations
      final normalizedStateName = _normalizeStateName(locationDetails.state);
      final originalStateName =
          locationDetails.state; // Keep original for result

      // Look up consent requirements for US state
      final consentRequirement = normalizedStateName != null
          ? recordingConsentRequirementsMap[normalizedStateName]
          : null;

      if (consentRequirement == null) {
        debugPrint(
          '[RecordingCompliance] Unknown US state: ${locationDetails.state} (normalized: $normalizedStateName), defaulting to two-party consent',
        );
        return RecordingComplianceResult(
          requiresTwoPartyConsent: true,
          stateName: originalStateName,
          countryName: locationDetails.country,
          isInUnitedStates: true,
          error: 'Unknown state, defaulting to two-party consent for safety',
        );
      }

      return RecordingComplianceResult(
        requiresTwoPartyConsent: consentRequirement == twoPartyConsent,
        stateName: originalStateName,
        countryName: locationDetails.country,
        isInUnitedStates: true,
      );
    } catch (e) {
      debugPrint(
        '[RecordingCompliance] Error determining recording requirements: $e',
      );
      return RecordingComplianceResult(
        requiresTwoPartyConsent: true, // Default to most restrictive for safety
        isInUnitedStates: false,
        error: 'Error determining location: $e',
      );
    }
  }

  /// Normalize state name by converting abbreviations to full names
  static String? _normalizeStateName(final String? stateName) {
    if (stateName == null || stateName.isEmpty) {
      return null;
    }

    // Trim whitespace
    final trimmed = stateName.trim();

    // Check if it's an abbreviation (2-3 characters)
    if (trimmed.length <= 3) {
      final upperCaseAbbr = trimmed.toUpperCase();
      // Look up in abbreviations map
      if (stateAbbreviations.containsKey(upperCaseAbbr)) {
        return stateAbbreviations[upperCaseAbbr];
      }
    }

    // Check if it's already a full state name (case-insensitive)
    for (final fullName in recordingConsentRequirementsMap.keys) {
      if (fullName.toLowerCase() == trimmed.toLowerCase()) {
        return fullName;
      }
    }

    // If not found, return the original (will be handled as unknown)
    return trimmed;
  }

  /// Check if a specific state requires two-party consent
  static bool requiresTwoPartyConsent(final String stateName) {
    final normalizedState = _normalizeStateName(stateName);
    if (normalizedState == null) {
      return true; // Default to two-party consent for safety
    }

    final requirement = recordingConsentRequirementsMap[normalizedState];
    return requirement == twoPartyConsent ||
        requirement == null; // Default to two-party if unknown
  }

  /// Get all states that require two-party consent
  static List<String> getTwoPartyConsentStates() =>
      recordingConsentRequirementsMap.entries
          .where((final entry) => entry.value == twoPartyConsent)
          .map((final entry) => entry.key)
          .toList();

  /// Get all states that require only one-party consent
  static List<String> getOnePartyConsentStates() =>
      recordingConsentRequirementsMap.entries
          .where((final entry) => entry.value == onePartyConsent)
          .map((final entry) => entry.key)
          .toList();

  /// Get the full state name from an abbreviation or return the original if already full
  static String? getFullStateName(final String stateNameOrAbbreviation) =>
      _normalizeStateName(stateNameOrAbbreviation);

  /// Get consent requirement (1 or 2) for a state by name or abbreviation
  static int? getConsentRequirement(final String stateNameOrAbbreviation) {
    final normalizedState = _normalizeStateName(stateNameOrAbbreviation);
    if (normalizedState == null) {
      return null;
    }
    return recordingConsentRequirementsMap[normalizedState];
  }
}

/// Helper class for location details
class LocationDetails {
  const LocationDetails({this.country, this.state});
  final String? country;
  final String? state;
}

/// Result class for recording compliance checks
class RecordingComplianceResult {
  const RecordingComplianceResult({
    required this.requiresTwoPartyConsent,
    required this.isInUnitedStates,
    this.stateName,
    this.countryName,
    this.error,
  });
  final bool requiresTwoPartyConsent;
  final String? stateName;
  final String? countryName;
  final bool isInUnitedStates;
  final String? error;

  bool get isSuccess => error == null;
  bool get hasLocationData => stateName != null;

  /// Whether the conflict-recording feature may operate here.
  ///
  /// Only recording is jurisdiction-gated: in an unrecognized location
  /// (outside the US, or undeterminable) the app runs normally with
  /// recording deactivated. Inside the US an unknown state still allows
  /// recording under the safe two-party default.
  bool get recordingAvailable => isInUnitedStates;

  @override
  String toString() =>
      'RecordingComplianceResult(requiresTwoPartyConsent: $requiresTwoPartyConsent, stateName: $stateName, countryName: $countryName, isInUnitedStates: $isInUnitedStates, error: $error)';
}
