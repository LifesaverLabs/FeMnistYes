import 'package:flutter/material.dart';
import 'package:saferyes/service/onboarding_service.dart';

class PermissionsScreen extends StatelessWidget {
  const PermissionsScreen({super.key});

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
            ElevatedButton(
              onPressed: () async {
                final onboardingService = OnboardingService();
                await onboardingService.completeOnboarding();
                print("Onboarding completed");
                Navigator.pushReplacementNamed(context, '/root');
              },
              child: const Text('Finish'),
            ),
          ],
        ),
      ),
    );
  }
}
