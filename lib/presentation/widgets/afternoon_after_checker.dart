// Copyright © 2025 Healthy Consent, Public Benefit Corp. All rights reserved.

import 'package:flutter/material.dart';
import 'package:steadyyes/service/afternoon_after_service.dart';
import 'dart:async';

/// A widget that checks for pending "Afternoon After" check-ins
/// and shows a dialog to prompt the user to complete the check-in
class AfternoonAfterChecker extends StatefulWidget {
  final Widget child;

  const AfternoonAfterChecker({
    super.key,
    required this.child,
  });

  @override
  State<AfternoonAfterChecker> createState() => _AfternoonAfterCheckerState();
}

class _AfternoonAfterCheckerState extends State<AfternoonAfterChecker> {
  final AfternoonAfterService _service = AfternoonAfterService();
  Timer? _checkTimer;
  DateTime? _lastPromptTime;
  
  @override
  void initState() {
    super.initState();
    // Check for pending check-ins after the widget is built
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _checkForPendingCheckIn();
    });
    
    // Set up a periodic timer to check for pending check-ins
    // This ensures we catch check-ins that become due while the app is running
    _checkTimer = Timer.periodic(const Duration(minutes: 15), (timer) {
      _checkForPendingCheckIn();
    });
  }
  
  @override
  void dispose() {
    _checkTimer?.cancel();
    super.dispose();
  }

  Future<void> _checkForPendingCheckIn() async {
    // Don't check too frequently if the user has already been prompted
    if (_lastPromptTime != null) {
      final now = DateTime.now();
      final difference = now.difference(_lastPromptTime!);
      
      // If we've shown a prompt in the last 2 hours, don't show it again
      if (difference.inHours < 2) {
        return;
      }
    }
    
    // Check if there's a pending check-in
    final hasPendingCheckIn = await _service.hasPendingCheckIn();
    if (!hasPendingCheckIn || !mounted) {
      return;
    }

    // Get the check-in data
    final checkInData = await _service.getPendingCheckInData();
    if (checkInData == null || !mounted) {
      return;
    }
    
    // Update the last prompt time
    _lastPromptTime = DateTime.now();

    // Show a dialog to prompt the user to complete the check-in
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Consent Check-In Due'),
          content: const Text(
            'You have a pending consent check-in from a recent event. '
            'Would you like to complete it now?',
          ),
          actions: <Widget>[
            TextButton(
              child: const Text('Later'),
              onPressed: () {
                Navigator.of(context).pop();
                // We'll remind them again later
                debugPrint('User chose to complete the check-in later');
              },
            ),
            TextButton(
              child: const Text('Complete Now'),
              onPressed: () {
                Navigator.of(context).pop();
                // Navigate to the AfternoonAfterScreen
                Navigator.of(context).pushNamed(
                  '/afternoonAfter',
                  arguments: checkInData,
                );
              },
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return widget.child;
  }
}
