// Copyright © 2025 Healthy Consent, Public Benefit Corp. All rights reserved.

// Dart imports:
import 'dart:async';

// Flutter imports:
import 'package:flutter/material.dart';

// Project imports:
import 'package:steadyyes/presentation/widgets/base_scaffold.dart';
import 'package:steadyyes/root_bottom_navigation.dart';
import 'package:steadyyes/service/biometric_pin_authentication.dart';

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
      await Navigator.of(context).pushReplacement(
        MaterialPageRoute<void>(builder: (_) => const RootBottomNavigation()),
      );
    } else if (mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Authentication failed')));
    }
  }

  @override
  Widget build(final BuildContext context) => const BaseScaffold(
    title: 'Unlock Steady Yes!',
    body: Center(child: CircularProgressIndicator()),
    canGoBack: false,
  );
}
