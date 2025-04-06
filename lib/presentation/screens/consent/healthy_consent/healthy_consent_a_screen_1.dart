import 'package:flutter/material.dart';
import 'package:healthyconsent/navigation_keys.dart';
import 'package:healthyconsent/presentation/widgets/base_scaffold.dart';
import 'package:lottie/lottie.dart'; // Add this in pubspec.yaml

class HealthyConsentAScreen1 extends StatelessWidget {
  const HealthyConsentAScreen1({super.key});

  @override
  Widget build(BuildContext context) {
    return BaseScaffold(
      title: "Welcome!",
      overrideNavigator: consentNavigatorKey.currentState,
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            children: [
              const SizedBox(height: 20),
              Image.asset(
                'assets/gifs/french_kiss_lesbian.gif', // 🎉 celebratory GIF
                height: 200,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  return const SizedBox(
                    height: 200,
                    child: Center(child: Text("🎉")),
                  );
                },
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
                "🎉 Congratulations!",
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
                "If you fully complete this process, you can earn an ✨ Outstanding O ✨ and help build a better, safer world.",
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
                  consentNavigatorKey.currentState?.pushNamed(
                    '/birthcontrol',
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
}
