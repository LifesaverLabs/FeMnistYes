// Copyright © 2025 Healthy Consent, Public Benefit Corp. All rights reserved.

import 'package:flutter/material.dart';
import 'package:steadyyes/service/biometric_pin_authentication.dart';

class PinSetupScreen extends StatefulWidget {
  const PinSetupScreen({super.key});

  @override
  State<PinSetupScreen> createState() => _PinSetupScreenState();
}

class _PinSetupScreenState extends State<PinSetupScreen> {
  bool primaryPinEnrolled = false;
  bool decoyPinEnrolled = false;

  @override
  Widget build(final BuildContext context) => Scaffold(
      appBar: AppBar(title: const Text('Set Up Your PIN')),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (!primaryPinEnrolled)
              const Text(
                'Create a Primary PIN',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              ),
            if (primaryPinEnrolled && !decoyPinEnrolled)
              const Text(
                'Validate your Decoy PIN',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              ),
            if (primaryPinEnrolled && decoyPinEnrolled)
              const Text(
                "Let's move on to biometrics...",
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              ),
            const SizedBox(height: 20),
            if (!primaryPinEnrolled)
              const Text(
                'Your Primary PIN will be used to secure your account.',
                textAlign: TextAlign.center,
              ),
            if (primaryPinEnrolled && !decoyPinEnrolled)
              const Text(
                'Your Decoy PIN is the reverse of your Primary PIN. It will be used in emergencies to silently call for help while pretending everything is fine.',
                textAlign: TextAlign.center,
              ),
            const SizedBox(height: 40),
            if (!primaryPinEnrolled)
              ElevatedButton(
                onPressed: () async {
                  primaryPinEnrolled =
                      (await registerPin(context, 'steady_yes_primary_pin')) ==
                      PinRegistrationStatus.success;
                  setState(() {});
                },
                child: const Text('Enroll Primary PIN'),
              ),
            if (primaryPinEnrolled && !decoyPinEnrolled)
              ElevatedButton(
                onPressed: () async {
                  decoyPinEnrolled =
                      (await confirmPin(
                        context,
                        'steady_yes_decoy_pin',
                        'Decoy PIN',
                      )) ==
                      PinConfirmationStatus.success;
                  setState(() {});
                },
                child: const Text('Confirm Decoy PIN'),
              ),
            if (primaryPinEnrolled && decoyPinEnrolled)
              ElevatedButton(
                onPressed: () {
                  Navigator.pushNamed(context, '/biometricEnrollment');
                },
                child: const Text('Next'),
              ),
          ],
        ),
      ),
    );
}
