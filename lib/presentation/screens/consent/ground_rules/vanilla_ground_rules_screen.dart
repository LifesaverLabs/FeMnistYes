import 'package:flutter/material.dart';
import 'package:saferyes/presentation/widgets/base_scaffold.dart';

class VanillaGroundRulesScreen extends StatelessWidget {
  final String consentMode;
  final bool practiceMode;

  const VanillaGroundRulesScreen({
    Key? key,
    required this.consentMode,
    required this.practiceMode,
  }) : super(key: key);

  static const Color safetyOrange = Color(0xFFFF6600);

  @override
  Widget build(BuildContext context) {
    return BaseScaffold(
      title: "Vanilla Ground Rules",
      canGoBack: true,
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 32.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Image.asset(
                'assets/logos/healthy_consent_hand_heart_logo.png',
                height: 120,
                width: 120,
                fit: BoxFit.contain,
              ),
              const SizedBox(height: 24),
              Text(
                'Vanilla Ground Rules',
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: safetyOrange,
                    ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 12),
              Text(
                'These ground rules help ensure everyone feels safe, respected, and comfortable during your first sexual experience together. Always communicate and respect boundaries.',
                style: Theme.of(context).textTheme.bodyMedium,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 28),
              ..._groundRules.map((rule) => Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8.0),
                    child: _GroundRuleTile(rule: rule),
                  )),
              ElevatedButton(
                onPressed: () {
                  Navigator.of(context).pushReplacementNamed('/listening', arguments: {
                    'consentMode': consentMode,
                    'practiceMode': practiceMode,
                  });
                },
                child: Text("We Agree")
            ),
            ],
          ),
        ),
      ),
    );
  }
}

const List<String> _groundRules = [
  "No recording (photos/videos) during sex",
  "No pressure to continue or go further",
  "No penetration without clear consent",
  "No anal play or sex",
  "No slapping",
  "No biting",
  "No hair pulling",
  "Never ever any choking",
  "No unprotected sex",
  "No cumming in anyone's mouth or eyes -- if you cum, cum in a condom or on a towel or the floor",
  "No dirty talk unless you both want to, and then by all means, let loose!",
  "Don't mindlessly copy porn scripts or scenes",
  "No ghosting after sex",
];

class _GroundRuleTile extends StatelessWidget {
  final String rule;
  const _GroundRuleTile({required this.rule});

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 18),
        child: Row(
          children: [
            Icon(Icons.check_circle_outline, color: VanillaGroundRulesScreen.safetyOrange),
            const SizedBox(width: 14),
            Expanded(
              child: Text(
                rule,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontSize: 16),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
