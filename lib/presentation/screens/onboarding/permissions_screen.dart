// Copyright © 2025 Healthy Consent, Public Benefit Corp. All rights reserved.

// Dart imports:
import 'dart:async';
import 'dart:io';

// Flutter imports:
import 'package:flutter/material.dart';
// Package imports:
import 'package:permission_handler/permission_handler.dart';
// Project imports:
import 'package:safeword/main.dart' show navigatorKey;
import 'package:safeword/service/global_wake_word_service.dart';
import 'package:safeword/service/notification_service.dart';
import 'package:safeword/service/onboarding_service.dart';

class PermissionsScreen extends StatefulWidget {
  const PermissionsScreen({super.key});

  @override
  State<PermissionsScreen> createState() => _PermissionsScreenState();
}

class _PermissionsScreenState extends State<PermissionsScreen> {
  bool notificationPermissionGranted = false;
  bool locationPermissionGranted = false;
  bool displayOverlayPermissionGranted = false;
  final notificationService = NotificationService();

  bool get allPermissionsGranted =>
      notificationPermissionGranted &&
      locationPermissionGranted &&
      displayOverlayPermissionGranted;

  @override
  void initState() {
    super.initState();
    _checkExistingPermissions();
  }

  Future<void> _checkExistingPermissions() async {
    // Check notification permission
    if (Platform.isAndroid) {
      final notificationStatus = await Permission.notification.status;
      setState(() {
        notificationPermissionGranted = notificationStatus.isGranted;
      });
    } else {
      // For iOS, assume granted since we can't easily check
      setState(() {
        notificationPermissionGranted = true;
      });
    }

    // Check location permission
    final locationStatus = await Permission.location.status;
    setState(() {
      locationPermissionGranted = locationStatus.isGranted;
    });

    // Check display overlay permission
    if (Platform.isAndroid) {
      final overlayStatus = await Permission.systemAlertWindow.status;
      setState(() {
        displayOverlayPermissionGranted = overlayStatus.isGranted;
      });
    } else {
      // iOS doesn't need this permission
      setState(() {
        displayOverlayPermissionGranted = true;
      });
    }
  }

  @override
  Widget build(final BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Permissions')),
    body: Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Text(
            'App Permissions',
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 20),
          const Text(
            'Grant the final permissions needed for Safeword to work properly.',
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 40),

          // Notification Permission Card
          _buildPermissionCard(
            title: 'Notifications',
            description: 'Get important safety alerts and consent check-ins',
            icon: Icons.notifications,
            isGranted: notificationPermissionGranted,
            onRequest: _requestNotificationPermission,
          ),

          const SizedBox(height: 16),

          // Location Permission Card
          _buildPermissionCard(
            title: 'Location Access',
            description:
                'Enable location tracking for safety features and emergency services',
            icon: Icons.location_on,
            isGranted: locationPermissionGranted,
            onRequest: _requestLocationPermission,
          ),

          const SizedBox(height: 16),

          // Display Overlay Permission Card (Android only)
          if (Platform.isAndroid)
            _buildPermissionCard(
              title: 'Display Over Other Apps',
              description:
                  'Show emergency alerts even when other apps are open',
              icon: Icons.window,
              isGranted: displayOverlayPermissionGranted,
              onRequest: _requestDisplayOverlayPermission,
            ),

          const SizedBox(height: 40),

          if (allPermissionsGranted)
            ElevatedButton(
              onPressed: () async {
                final navigator = Navigator.of(context);
                final onboardingService = OnboardingService();
                await onboardingService.completeOnboarding();
                debugPrint('Onboarding completed');

                // Start the global wake word service now that onboarding is complete
                try {
                  debugPrint(
                    '[PermissionsScreen] Starting global wake word service...',
                  );
                  final globalWakeWordService = GlobalWakeWordService();
                  globalWakeWordService.initialize(navigatorKey: navigatorKey);
                  await globalWakeWordService.startListening();
                  debugPrint(
                    '[PermissionsScreen] Global wake word service started',
                  );
                } catch (e) {
                  debugPrint(
                    '[PermissionsScreen] Error starting global wake word service: $e',
                  );
                }

                if (!mounted) {
                  return;
                }
                await navigator.pushReplacementNamed('/root');
              },
              child: const Text('Finish Setup'),
            )
          else
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.orange.shade50,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.orange.shade200),
              ),
              child: Row(
                children: [
                  Icon(Icons.info_outline, color: Colors.orange.shade700),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Please grant all permissions to continue',
                      style: TextStyle(color: Colors.orange.shade700),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    ),
  );

  Widget _buildPermissionCard({
    required final String title,
    required final String description,
    required final IconData icon,
    required final bool isGranted,
    required final VoidCallback onRequest,
  }) => Container(
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(12),
      border: Border.all(
        color: isGranted ? Colors.green.shade300 : Colors.grey.shade300,
        width: isGranted ? 2 : 1,
      ),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: isGranted ? Colors.green.shade50 : Colors.blue.shade50,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(
                icon,
                color: isGranted ? Colors.green.shade700 : Colors.blue.shade700,
                size: 24,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        title,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      if (isGranted) ...[
                        const SizedBox(width: 8),
                        Icon(
                          Icons.check_circle,
                          color: Colors.green.shade600,
                          size: 20,
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    description,
                    style: TextStyle(color: Colors.grey.shade600, fontSize: 14),
                  ),
                ],
              ),
            ),
          ],
        ),
        if (!isGranted) ...[
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: onRequest,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blue.shade600,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              child: const Text('Grant Permission'),
            ),
          ),
        ],
      ],
    ),
  );

  Future<void> _requestNotificationPermission() async {
    if (Platform.isIOS) {
      // For iOS, request via NotificationService
      final granted = await notificationService.requestIOSPermissions();
      setState(() {
        notificationPermissionGranted = granted;
      });
    } else if (Platform.isAndroid) {
      // For Android, request via permission_handler
      final status = await Permission.notification.request();
      setState(() {
        notificationPermissionGranted = status.isGranted;
      });

      if (!status.isGranted) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text(
                'Notification permission is required for safety alerts',
              ),
              backgroundColor: Colors.orange,
            ),
          );
        }
      }
    }
  }

  Future<void> _requestLocationPermission() async {
    final status = await Permission.location.request();
    setState(() {
      locationPermissionGranted = status.isGranted;
    });

    if (!status.isGranted) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Location permission is required for safety features and emergency services',
            ),
            backgroundColor: Colors.orange,
          ),
        );
      }
    }
  }

  Future<void> _requestDisplayOverlayPermission() async {
    if (Platform.isAndroid) {
      // Request the permission directly using permission_handler
      final status = await Permission.systemAlertWindow.request();
      setState(() {
        displayOverlayPermissionGranted = status.isGranted;
      });

      if (!status.isGranted) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text(
                'Display overlay permission is required for emergency alerts',
              ),
              backgroundColor: Colors.orange,
            ),
          );
        }
      }
    } else {
      // iOS doesn't need this permission
      setState(() {
        displayOverlayPermissionGranted = true;
      });
    }
  }
}
