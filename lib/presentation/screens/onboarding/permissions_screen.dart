import 'package:flutter/material.dart';
import 'package:saferyes/service/onboarding_service.dart';
import 'package:saferyes/service/wakeword_manager.dart';

class PermissionsScreen extends StatefulWidget {
  const PermissionsScreen({super.key});

  @override
  State<PermissionsScreen> createState() => _PermissionsScreenState();
}

class _PermissionsScreenState extends State<PermissionsScreen> {
  bool permissionsGranted = false;
  final wakeWordManager = WakeWordManager();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Permissions')),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text(
              'Grant Permissions',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),
            const Text(
              'We need some permissions to provide the best experience.',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 40),
            if (!permissionsGranted) ElevatedButton(
              onPressed: () async {
                await wakeWordManager.requestAudioPermissions();
                if (!mounted) return;
                setState(() {
                  permissionsGranted = true;
                });
              },
              child: const Text('Grant Permissions'),
            ),
            if (permissionsGranted) ElevatedButton(
              onPressed: () async {
                final navigator = Navigator.of(context);
                final onboardingService = OnboardingService();
                await onboardingService.completeOnboarding();
                debugPrint("Onboarding completed");
                if (!mounted) return;
                navigator.pushReplacementNamed('/root');
              },
              child: const Text('Finish'),
            ),
          ],
        ),
      ),
    );
  }
}
