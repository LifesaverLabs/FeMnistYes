import 'dart:async';

import 'package:app_links/app_links.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:safeword/cubit/location/location_cubit.dart';
import 'package:shared_preferences/shared_preferences.dart';

class DeepLinkService {
  factory DeepLinkService() => _instance;

  DeepLinkService._internal() : _appLinks = AppLinks();
  static final DeepLinkService _instance = DeepLinkService._internal();

  final AppLinks _appLinks;
  StreamSubscription<Uri>? _linkSubscription;
  Uri? _pendingDeepLink;
  GlobalKey<NavigatorState>? _navigatorKey;
  void Function(Uri)? _onLinkReceived;
  bool _isAuthenticated = false;

  static DeepLinkService get instance => _instance;

  /// Update the authentication state and process pending deep links if authenticated
  void setAuthenticated({required final bool isAuthenticated}) {
    debugPrint(
      'DeepLinkService: Authentication state changed to: $isAuthenticated',
    );
    _isAuthenticated = isAuthenticated;

    // If just became authenticated and we have a navigator key, process pending deep links
    if (isAuthenticated && _navigatorKey != null) {
      Future.microtask(() => processPendingDeepLink(_navigatorKey!));
    }
  }

  Future<void> initialize({
    required final GlobalKey<NavigatorState> navigatorKey,
    final void Function(Uri)? onLinkReceived,
    final bool isAuthenticated = true,
  }) async {
    try {
      // Store navigator key and callback for later use
      _navigatorKey = navigatorKey;
      _onLinkReceived = onLinkReceived;
      _isAuthenticated = isAuthenticated;

      debugPrint(
        'DeepLinkService: Initializing with isAuthenticated=$isAuthenticated',
      );

      // Handle initial link if app was launched from a deep link
      final initialUri = await _appLinks.getInitialLink();
      if (initialUri != null) {
        debugPrint('DeepLinkService: Initial deep link: $initialUri');
        if (_isAuthenticated) {
          _handleDeepLink(initialUri, navigatorKey, onLinkReceived);
        } else {
          debugPrint(
            'DeepLinkService: App not authenticated yet, storing deep link for later processing',
          );
          await storePendingDeepLink(initialUri);
        }
      }

      // Listen for incoming links while app is running
      await _linkSubscription?.cancel();
      _linkSubscription = _appLinks.uriLinkStream.listen(
        (final Uri uri) {
          debugPrint(
            'DeepLinkService: Received deep link: $uri (authenticated: $_isAuthenticated)',
          );
          if (_isAuthenticated && _navigatorKey != null) {
            _handleDeepLink(uri, _navigatorKey!, _onLinkReceived);
          } else {
            debugPrint(
              'DeepLinkService: App not authenticated yet, storing deep link for later processing',
            );
            storePendingDeepLink(uri);
          }
        },
        onError: (final Object error) {
          // This error is expected when the app receives a deep link before authentication completes
          // The deep link is stored as pending and will be processed after authentication
          debugPrint(
            'DeepLinkService: Deep link received before routing ready (expected): $error',
          );
        },
      );
    } catch (e) {
      debugPrint('DeepLinkService: Failed to initialize: $e');
    }
  }

  void _handleDeepLink(
    final Uri uri,
    final GlobalKey<NavigatorState> navigatorKey,
    final void Function(Uri)? onLinkReceived,
  ) {
    debugPrint('DeepLinkService: _handleDeepLink called with URI: $uri');

    // Call custom handler if provided
    if (onLinkReceived != null) {
      debugPrint('DeepLinkService: Using custom handler');
      onLinkReceived(uri);
      return;
    }

    // Handle both URI formats: safeword://listening (host-based) and safeword:///listening (path-based)
    String path;
    if (uri.path.isNotEmpty && uri.path != '/') {
      // Path-based URL like safeword:///listening
      path = uri.path;
    } else if (uri.host.isNotEmpty) {
      // Host-based URL like safeword://listening
      path = '/${uri.host}';
    } else {
      // Fallback
      path = '/';
    }

    final queryParams = uri.queryParameters;

    debugPrint(
      'DeepLinkService: Handling path: $path with params: $queryParams',
    );

    // Navigate based on the path
    final navigator = navigatorKey.currentState;
    if (navigator == null) {
      debugPrint('DeepLinkService: Navigator not available');
      return;
    }

    debugPrint(
      'DeepLinkService: Navigator available, proceeding with navigation',
    );
    debugPrint(
      'DeepLinkService: The current path in deep_link_service is: $path',
    );

    // Route targets below must exist in main.dart's route table — a name
    // that isn't registered throws at runtime (APP-309: every commented
    // suffix like '_screen' here used to do exactly that).
    switch (path) {
      case '/consent':
        navigator.pushReplacementNamed('/consentHome');
      case '/consentSettings':
      case '/consentsettings': // Handle lowercase from host parsing
        navigator.pushReplacementNamed('/consentSettings');
      case '/history':
        // History lives behind the tab shell's PIN/biometric gate; the
        // shell is the only correct entry point for it.
        navigator.pushReplacementNamed('/root');
      case '/emergency':
        navigator.pushReplacementNamed('/emergency');
      case '/profile':
        navigator.pushReplacementNamed('/partnerProfile');
      case '/listening':
        debugPrint('DeepLinkService: Navigating to /listening screen');
        final listeningArgs = <String, dynamic>{
          'consentMode': queryParams['consentMode'] ?? 'Fast Bystander',
          'practiceMode': queryParams['practiceMode'] == 'true',
        };

        // Add location parameters if provided
        if (queryParams.containsKey('lat') && queryParams.containsKey('lng')) {
          final locationData = _decodeLocationFromQueryParams(queryParams);
          if (locationData != null) {
            listeningArgs['emergencyLatitude'] = locationData['latitude'];
            listeningArgs['emergencyLongitude'] = locationData['longitude'];
            listeningArgs['emergencyAddress'] = locationData['address'];
            listeningArgs['emergencyLabel'] = locationData['label'];
            listeningArgs['emergencyFloor'] = locationData['floor'];
            listeningArgs['emergencyRoom'] = locationData['room'];
            listeningArgs['emergencyGateCode'] = locationData['gateCode'];
            listeningArgs['emergencyAccuracyMeters'] =
                locationData['accuracyMeters'];
            listeningArgs['emergencyIsBedroom'] = locationData['isBedroom'];
            debugPrint(
              'DeepLinkService: Emergency location added to listening screen arguments',
            );
          }
        }

        navigator.pushReplacementNamed('/listening', arguments: listeningArgs);
        debugPrint('DeepLinkService: Navigation command sent to /listening');
      case '/onboarding':
        navigator.pushReplacementNamed('/onboardingWelcome');
      case '/pairing':
      case '/pair':
        if (queryParams.containsKey('code')) {
          navigator.pushReplacementNamed(
            '/pairPartnerDevice',
            arguments: {'code': queryParams['code']},
          );
        } else {
          navigator.pushReplacementNamed('/pairPartnerDevice');
        }
      case '/sherpaTest':
      case '/sherpatest': // Handle lowercase from host parsing
        navigator.pushReplacementNamed('/sherpaTest');
      case '/location':
        _handleLocationDeepLink(navigator.context, queryParams);
      default:
        // If no specific route matches, you could navigate to home or show a message
        debugPrint('DeepLinkService: Unknown path: $path');
      // Optionally navigate to home
      // navigator.pushNamedAndRemoveUntil('/', (route) => false);
    }
  }

  /// Handle location deep links and process location data
  void _handleLocationDeepLink(
    final BuildContext context,
    final Map<String, String> queryParams,
  ) {
    debugPrint(
      'DeepLinkService: Handling location deep link with params: $queryParams',
    );

    try {
      // Decode location data from query parameters
      final locationData = _decodeLocationFromQueryParams(queryParams);

      if (locationData == null) {
        debugPrint(
          'DeepLinkService: Invalid location data in query parameters',
        );
        return;
      }

      // Get the LocationCubit and save the location
      final locationCubit = context.read<LocationCubit>();

      locationCubit.saveLocation(
        latitude: locationData['latitude'] as double,
        longitude: locationData['longitude'] as double,
        label: locationData['label'] as String,
        address: locationData['address'] as String,
        floor: locationData['floor'] as String?,
        room: locationData['room'] as String?,
        gateCode: locationData['gateCode'] as String?,
        accuracyMeters: locationData['accuracyMeters'] as double?,
        isBedroom: locationData['isBedroom'] as bool? ?? false,
      );

      debugPrint('DeepLinkService: Location saved successfully from deep link');
    } catch (e) {
      debugPrint('DeepLinkService: Error handling location deep link: $e');
    }
  }

  /// Decode location data from query parameters
  Map<String, dynamic>? _decodeLocationFromQueryParams(
    final Map<String, String> queryParams,
  ) {
    try {
      // Required parameters
      final latStr = queryParams['lat'];
      final lngStr = queryParams['lng'];
      final label = queryParams['label'];
      final address = queryParams['address'];

      if (latStr == null ||
          lngStr == null ||
          label == null ||
          address == null) {
        debugPrint('DeepLinkService: Missing required location parameters');
        return null;
      }

      final latitude = double.tryParse(latStr);
      final longitude = double.tryParse(lngStr);

      if (latitude == null || longitude == null) {
        debugPrint('DeepLinkService: Invalid latitude or longitude values');
        return null;
      }

      // Optional parameters
      final floor = queryParams['floor'];
      final room = queryParams['room'];
      final gateCode = queryParams['gateCode'];
      final accuracyStr = queryParams['accuracy'];
      final isBedroomStr = queryParams['isBedroom'];

      final accuracyMeters = accuracyStr != null
          ? double.tryParse(accuracyStr)
          : null;
      final isBedroom = isBedroomStr == 'true' || isBedroomStr == '1';

      return {
        'latitude': latitude,
        'longitude': longitude,
        'label': Uri.decodeComponent(label),
        'address': Uri.decodeComponent(address),
        'floor': floor != null ? Uri.decodeComponent(floor) : null,
        'room': room != null ? Uri.decodeComponent(room) : null,
        'gateCode': gateCode != null ? Uri.decodeComponent(gateCode) : null,
        'accuracyMeters': accuracyMeters,
        'isBedroom': isBedroom,
      };
    } catch (e) {
      debugPrint('DeepLinkService: Error decoding location parameters: $e');
      return null;
    }
  }

  /// Encode location data into query parameters for deep link creation
  static String encodeLocationToDeepLink({
    required final double latitude,
    required final double longitude,
    required final String label,
    required final String address,
    final String? floor,
    final String? room,
    final String? gateCode,
    final double? accuracyMeters,
    final bool isBedroom = false,
  }) {
    final params = <String, String>{
      'lat': latitude.toString(),
      'lng': longitude.toString(),
      'label': Uri.encodeComponent(label),
      'address': Uri.encodeComponent(address),
    };

    if (floor != null && floor.isNotEmpty) {
      params['floor'] = Uri.encodeComponent(floor);
    }
    if (room != null && room.isNotEmpty) {
      params['room'] = Uri.encodeComponent(room);
    }
    if (gateCode != null && gateCode.isNotEmpty) {
      params['gateCode'] = Uri.encodeComponent(gateCode);
    }
    if (accuracyMeters != null) {
      params['accuracy'] = accuracyMeters.toString();
    }
    if (isBedroom) {
      params['isBedroom'] = 'true';
    }

    final queryString = params.entries
        .map((final e) => '${e.key}=${e.value}')
        .join('&');

    return 'safeword://location?$queryString';
  }

  /// Encode listening screen deep link with optional emergency location
  static String encodeListeningScreenDeepLink({
    final String consentMode = 'Fast Bystander',
    final bool practiceMode = false,
    final double? emergencyLatitude,
    final double? emergencyLongitude,
    final String? emergencyLabel,
    final String? emergencyAddress,
    final String? emergencyFloor,
    final String? emergencyRoom,
    final String? emergencyGateCode,
    final double? emergencyAccuracyMeters,
    final bool emergencyIsBedroom = false,
  }) {
    final params = <String, String>{
      'consentMode': Uri.encodeComponent(consentMode),
      if (practiceMode) 'practiceMode': 'true',
    };

    // Add location parameters if provided
    if (emergencyLatitude != null && emergencyLongitude != null) {
      params['lat'] = emergencyLatitude.toString();
      params['lng'] = emergencyLongitude.toString();

      if (emergencyLabel != null) {
        params['label'] = Uri.encodeComponent(emergencyLabel);
      }
      if (emergencyAddress != null) {
        params['address'] = Uri.encodeComponent(emergencyAddress);
      }
      if (emergencyFloor != null && emergencyFloor.isNotEmpty) {
        params['floor'] = Uri.encodeComponent(emergencyFloor);
      }
      if (emergencyRoom != null && emergencyRoom.isNotEmpty) {
        params['room'] = Uri.encodeComponent(emergencyRoom);
      }
      if (emergencyGateCode != null && emergencyGateCode.isNotEmpty) {
        params['gateCode'] = Uri.encodeComponent(emergencyGateCode);
      }
      if (emergencyAccuracyMeters != null) {
        params['accuracy'] = emergencyAccuracyMeters.toString();
      }
      if (emergencyIsBedroom) {
        params['isBedroom'] = 'true';
      }
    }

    final queryString = params.entries
        .map((final e) => '${e.key}=${e.value}')
        .join('&');

    return 'safeword://listening?$queryString';
  }

  /// Store a deep link to be processed later (e.g., after authentication)
  Future<void> storePendingDeepLink(final Uri uri) async {
    debugPrint('DeepLinkService: Storing pending deep link: $uri');
    _pendingDeepLink = uri;

    // Also persist to SharedPreferences in case app is killed
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('pending_deep_link', uri.toString());
  }

  /// Retrieve and clear any pending deep link
  Future<Uri?> retrievePendingDeepLink() async {
    Uri? pendingLink = _pendingDeepLink;

    // If no in-memory link, check SharedPreferences
    if (pendingLink == null) {
      final prefs = await SharedPreferences.getInstance();
      final storedLink = prefs.getString('pending_deep_link');
      if (storedLink != null) {
        pendingLink = Uri.tryParse(storedLink);
      }
    }

    // Clear the pending link
    if (pendingLink != null) {
      await clearPendingDeepLink();
    }

    debugPrint('DeepLinkService: Retrieved pending deep link: $pendingLink');
    return pendingLink;
  }

  /// Clear any stored pending deep link
  Future<void> clearPendingDeepLink() async {
    _pendingDeepLink = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('pending_deep_link');
    debugPrint('DeepLinkService: Cleared pending deep link');
  }

  /// Process a pending deep link with navigation context
  Future<void> processPendingDeepLink(
    final GlobalKey<NavigatorState> navigatorKey,
  ) async {
    final pendingLink = await retrievePendingDeepLink();
    if (pendingLink != null) {
      debugPrint('DeepLinkService: Processing pending deep link: $pendingLink');
      _handleDeepLink(pendingLink, navigatorKey, null);
    }
  }

  void dispose() {
    _linkSubscription?.cancel();
  }
}
