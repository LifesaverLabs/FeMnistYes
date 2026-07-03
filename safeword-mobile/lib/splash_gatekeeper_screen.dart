// Copyright © 2026 Healthy Consent, Public Benefit Corp. All rights reserved.

// Dart imports:
import 'dart:async';

// Flutter imports:
import 'package:flutter/material.dart';
// Project imports:
import 'package:safeword/database/drift_database.dart';
import 'package:safeword/features/user_consents/data/consent_repository_impl.dart';
import 'package:safeword/features/user_consents/domain/consent_gate_service.dart';
import 'package:safeword/features/user_consents/presentation/screens/consent_onboarding_screen.dart';
import 'package:safeword/main.dart';
import 'package:safeword/presentation/widgets/base_scaffold.dart';
import 'package:safeword/root_bottom_navigation.dart';
import 'package:safeword/service/biometric_pin_authentication.dart';
import 'package:safeword/service/deep_link_service.dart';

class SplashGatekeeperScreen extends StatefulWidget {
  const SplashGatekeeperScreen({super.key});

  @override
  State<SplashGatekeeperScreen> createState() => _SplashGatekeeperScreenState();
}

class _SplashGatekeeperScreenState extends State<SplashGatekeeperScreen>
    with WidgetsBindingObserver {
  bool _authInProgress = false;
  bool _isAppLocked = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _attemptAuth();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(final AppLifecycleState state) {
    // Trigger auth on resume if app was previously locked
    if (state == AppLifecycleState.resumed &&
        _isAppLocked &&
        !_authInProgress) {
      _attemptAuth();
    }

    // Lock app on background
    if (state == AppLifecycleState.paused) {
      _isAppLocked = true;
    }
  }

  Future<void> _attemptAuth() async {
    _authInProgress = true;

    final success = await authenticateUser(context);
    _authInProgress = false;

    if (success && mounted) {
      _isAppLocked = false;
      debugPrint(
        'SplashGatekeeper: Authentication successful, processing navigation',
      );

      // Update deep link service authentication state
      final deepLinkService = DeepLinkService.instance;
      deepLinkService.setAuthenticated(isAuthenticated: true);

      if (mounted) {
        debugPrint(
          'SplashGatekeeper: Scheduling deep link processing after authentication completes',
        );
        // Schedule deep link processing with enough time for navigation and app initialization
        Future.delayed(const Duration(milliseconds: 3000), () {
          debugPrint('SplashGatekeeper: About to process pending deep link');
          deepLinkService.processPendingDeepLink(navigatorKey);
        });

        // Re-consent gate (APP-310 FR-3): ask once when a mandatory
        // document version changed, or when an existing install predates
        // recorded consents. Fails open — a lookup error never blocks
        // entry (the gate itself also fails open internally).
        try {
          final navigator = Navigator.of(context);
          final database = await SafewordDatabase.instance;
          final userId = await database.getCurrentUserId();
          if (userId != null && mounted) {
            final gate = ConsentGateService(
              repository: ConsentRepositoryImpl(),
            );
            if (!await gate.mandatoryConsentsCurrent(userId)) {
              await navigator.push<bool>(
                MaterialPageRoute<bool>(
                  builder: (final _) => ConsentOnboardingScreen(userId: userId),
                ),
              );
            }
          }
        } catch (e) {
          debugPrint('SplashGatekeeper: re-consent check skipped: $e');
        }
        if (!mounted) {
          return;
        }

        debugPrint('SplashGatekeeper: Navigating to root navigation');
        // Navigate to root without awaiting to avoid hanging on engine disconnection
        unawaited(
          Navigator.of(context).pushReplacement(
            MaterialPageRoute<void>(
              builder: (_) => const RootBottomNavigation(),
            ),
          ),
        );

        debugPrint('SplashGatekeeper: Navigation initiated');
      }
    } else if (mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Authentication failed')));
    }
  }

  @override
  Widget build(final BuildContext context) => const BaseScaffold(
    title: 'Unlock Safeword',
    body: Center(child: CircularProgressIndicator()),
    canGoBack: false,
  );
}
