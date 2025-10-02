import 'dart:async';

import 'package:app_links/app_links.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class DeepLinkService {
  factory DeepLinkService() => _instance;

  DeepLinkService._internal() : _appLinks = AppLinks();
  static final DeepLinkService _instance = DeepLinkService._internal();

  final AppLinks _appLinks;
  StreamSubscription<Uri>? _linkSubscription;
  Uri? _pendingDeepLink;

  static DeepLinkService get instance => _instance;

  Future<void> initialize({
    required final GlobalKey<NavigatorState> navigatorKey,
    final void Function(Uri)? onLinkReceived,
    final bool isAuthenticated = true,
  }) async {
    try {
      // Handle initial link if app was launched from a deep link
      final initialUri = await _appLinks.getInitialLink();
      if (initialUri != null) {
        debugPrint('DeepLinkService: Initial deep link: $initialUri');
        if (isAuthenticated) {
          _handleDeepLink(initialUri, navigatorKey, onLinkReceived);
        } else {
          await storePendingDeepLink(initialUri);
        }
      }

      // Listen for incoming links while app is running
      await _linkSubscription?.cancel();
      _linkSubscription = _appLinks.uriLinkStream.listen(
        (final Uri uri) {
          debugPrint('DeepLinkService: Received deep link: $uri');
          if (isAuthenticated) {
            _handleDeepLink(uri, navigatorKey, onLinkReceived);
          } else {
            storePendingDeepLink(uri);
          }
        },
        onError: (final Object error) {
          debugPrint('DeepLinkService: Error receiving link: $error');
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

    debugPrint('DeepLinkService: Handling path: $path with params: $queryParams');

    // Navigate based on the path
    final navigator = navigatorKey.currentState;
    if (navigator == null) {
      debugPrint('DeepLinkService: Navigator not available');
      return;
    }

    debugPrint('DeepLinkService: Navigator available, proceeding with navigation');
    debugPrint('DeepLinkService: The current path in deep_link_service is: $path');

    // Example routing based on common paths
    switch (path) {
      case '/consent':
        navigator.pushReplacementNamed('/consent_screen');
      case '/consentSettings':
      case '/consentsettings': // Handle lowercase from host parsing
        navigator.pushReplacementNamed('/consentSettings');
      case '/history':
        navigator.pushReplacementNamed('/consent_history_screen');
      case '/emergency':
        navigator.pushReplacementNamed('/emergency_screen');
      case '/profile':
        navigator.pushReplacementNamed('/profile_screen');
      case '/listening':
        debugPrint('DeepLinkService: Navigating to /listening screen');
        navigator.pushReplacementNamed(
          '/listening',
          arguments: {
            'consentMode': queryParams['consentMode'] ?? 'Fast Bystander',
            'practiceMode': queryParams['practiceMode'] == 'true',
          },
        );
        debugPrint('DeepLinkService: Navigation command sent to /listening');
      case '/onboarding':
        navigator.pushReplacementNamed('/onboarding_welcome_screen');
      case '/pairing':
      case '/pair':
        if (queryParams.containsKey('code')) {
          navigator.pushReplacementNamed('/pairing_screen', arguments: {'code': queryParams['code']});
        } else {
          navigator.pushReplacementNamed('/pairing_screen');
        }
      case '/sherpaTest':
      case '/sherpatest': // Handle lowercase from host parsing
        navigator.pushReplacementNamed('/sherpaTest');
      default:
        // If no specific route matches, you could navigate to home or show a message
        debugPrint('DeepLinkService: Unknown path: $path');
      // Optionally navigate to home
      // navigator.pushNamedAndRemoveUntil('/', (route) => false);
    }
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
  Future<void> processPendingDeepLink(final GlobalKey<NavigatorState> navigatorKey) async {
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
