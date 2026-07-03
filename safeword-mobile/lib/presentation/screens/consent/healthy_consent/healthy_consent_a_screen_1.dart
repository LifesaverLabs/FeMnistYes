// Copyright © 2026 Healthy Consent, Public Benefit Corp. All rights reserved.

// Flutter imports:
import 'package:flutter/material.dart';

// Project imports:
import 'package:safeword/presentation/widgets/base_scaffold.dart';
import 'package:safeword/presentation/widgets/consent_flow_progress.dart';

class HealthyConsentAScreen1 extends StatelessWidget {
  const HealthyConsentAScreen1({
    required this.consentMode,
    required this.practiceMode,
    super.key,
  });

  final String consentMode;
  final bool practiceMode;

  @override
  Widget build(final BuildContext context) => BaseScaffold(
    title: 'Welcome!',
    canGoBack: true,
    body: SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            ConsentFlowProgress(
              consentMode: consentMode,
              step: ConsentFlowStep.intro,
            ),
            const SizedBox(height: 20),
            Image.asset(
              'assets/gifs/french_kiss_lesbian.webp', // 🎉 celebratory animation
              height: 200,
              fit: BoxFit.cover,
              errorBuilder: (final context, final error, final stackTrace) =>
                  const SizedBox(height: 200, child: Center(child: Text('🎉'))),
            ),
            /*
              Lottie.asset(
                'assets/animations/celebration.json', // 🎉 Find a fitting Lottie asset
                height: 200,
                repeat: true,
              ),
              */
            const SizedBox(height: 20),
            const Text(
              '🎉 Congratulations!',
              style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            const Text(
              "You're about to try Healthy Consent — a new way to connect safely and responsibly.",
              style: TextStyle(fontSize: 16),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
            const Text(
              'If you fully complete this process, you can earn an ✨ Outstanding O ✨ and help build a better, safer world.',
              style: TextStyle(fontSize: 16),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
            const Text(
              "This will take a few minutes. It'll be worth it and it'll get easier next time.",
              style: TextStyle(fontSize: 14, color: Colors.black),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 18),
            ElevatedButton(
              onPressed: () {
                Navigator.of(context).pushNamed(
                  '/birthControl',
                  arguments: {
                    'consentMode': consentMode,
                    'practiceMode': practiceMode,
                  },
                );
              },
              style: ElevatedButton.styleFrom(
                minimumSize: const Size(double.infinity, 48),
              ),
              child: const Text("Let's Start!"),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    ),
  );
}
