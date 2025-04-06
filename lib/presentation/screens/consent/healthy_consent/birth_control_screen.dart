import 'dart:math';
import 'package:flutter/material.dart';
import 'package:healthyconsent/navigation_keys.dart';
import 'package:healthyconsent/presentation/widgets/base_scaffold.dart';
import 'package:healthyconsent/presentation/widgets/contact_your_reps.dart';

class BirthControlOption {
  final String name;
  double failureRate; // Now mutable to update dynamically
  bool selected;

  BirthControlOption({
    required this.name,
    required this.failureRate,
    this.selected = false,
  });

  double get score => -log(failureRate) / log(10); // log base 10
}

class HealthyConsentBirthControlScreen extends StatefulWidget {
  const HealthyConsentBirthControlScreen({super.key});

  @override
  State<HealthyConsentBirthControlScreen> createState() =>
      _HealthyConsentBirthControlScreenState();
}

class _HealthyConsentBirthControlScreenState
    extends State<HealthyConsentBirthControlScreen>
    with SingleTickerProviderStateMixin {
  int femaleAge = 29;

  final List<BirthControlOption> options = [
    BirthControlOption(name: "Implant", failureRate: 0.001),
    BirthControlOption(name: "IUD (Copper or Hormonal)", failureRate: 0.008),
    BirthControlOption(name: "Hormonal Pill", failureRate: 0.07),
    BirthControlOption(name: "Condoms", failureRate: 0.13),
    BirthControlOption(name: "Pull Out Method", failureRate: 0.20),
    BirthControlOption(name: "Cycle Timing (FAM)", failureRate: 0.24),
    BirthControlOption(name: "Vasectomy", failureRate: 0.0015),
    BirthControlOption(name: "Tubal Ligation", failureRate: 0.005),
    BirthControlOption(name: "Known Infertility", failureRate: 0.0001),
    BirthControlOption(
      name: "No Method",
      failureRate: 0.0,
    ), // Placeholder failureRate, it's replaced/substituted based on femaleAge in initState()
  ];

  final Map<int, double> agePregnancyRates = Map.fromIterables(
    List.generate(61 - 18, (i) => i + 18),
    [
      0.90, // 18yo female
      0.89, // 19yo female
      0.89, // 20yo female
      0.88, // 21yo female
      0.88, // 22yo female
      0.87, // 23yo female
      0.86, // 24yo female
      0.85, // 25yo female
      0.84, // 26yo female
      0.83, // 27yo female
      0.81, // 28yo female
      0.78, // 29yo female
      0.75, // 30yo female
      0.72, // 31yo female
      0.68, // 32yo female
      0.63, // 33yo female
      0.58, // 34yo female
      0.52, // 35yo female
      0.46, // 36yo female
      0.40, // 37yo female
      0.33, // 38yo female
      0.26, // 39yo female
      0.20, // 40yo female
      0.14, // 41yo female
      0.10, // 42yo female
      0.07, // 43yo female
      0.04, // 44yo female
      0.02, // 45yo female
      0.015, // 46yo female
      0.01, // 47yo female
      0.008, // 48yo female
      0.006, // 49yo female
      0.004, // 50yo female
      0.003, // 51yo female
      0.002, // 52yo female
      0.0015, // 53yo female
      0.001, // 54yo female
      0.0008, // 55yo female
      0.0006, // 56yo female
      0.0004, // 57yo female
      0.0002, // 58yo female
      0.0001, // 59yo female
      0.0, // 60yo female
    ],
  );

  Future<int> getFemaleUserAge() async {
    await Future.delayed(const Duration(milliseconds: 200));
    return 29; // Replace with actual database query
  }

  Future<double> getBaseRateForUser() async {
    femaleAge = await getFemaleUserAge();
    return agePregnancyRates[femaleAge] ?? 0.0;
  }

  Future<void> initializeBaseRate() async {
    final baseRate = await getBaseRateForUser();
    setState(() {
      options.firstWhere((o) => o.name == "No Method").failureRate = baseRate;
    });
  }

  @override
  void initState() {
    super.initState();
    initializeBaseRate();
  }

  Future<String> getPredictedDeadBabiesText() async {
    final selected = options.where((o) => o.selected).toList();
    final effectiveRate =
        selected.isEmpty
            ? options.firstWhere((o) => o.name == "No Method").failureRate
            : 1 - selected.fold(1.0, (prev, o) => prev * o.failureRate);

    final annualAccidents = ((1 - effectiveRate) * 10000).round();
    final likelyDeaths = (annualAccidents * 0.6).round();
    return "Per 10,000 couples acting like you each year...\n$annualAccidents accidental pregnancies\n$likelyDeaths babies likely killed before birth.";
  }

  double get combinedFailureRate {
    final selected = options.where((o) => o.selected).toList();
    if (selected.isEmpty)
      return options.firstWhere((o) => o.name == "No Method").failureRate;
    final failureProduct = selected.fold(
      1.0,
      (prev, o) => prev * o.failureRate,
    );
    return failureProduct;
  }

  double get combinedScore {
    final failure = combinedFailureRate;
    return min(10.0, -log(failure) / log(10));
  }

  @override
  Widget build(BuildContext context) {
    return BaseScaffold(
      title: "Village Dead Baby Prevention",
      overrideNavigator: consentNavigatorKey.currentState,
      body: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const SizedBox(height: 12),
          Center(
            child: const Text(
              "Joint Birth Control?",
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
          ),
          Text(
            "♀Age: $femaleAge",
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          Center(
            child: Text(
              "Be truthful, you're on the Honor Code",
              style: const TextStyle(fontSize: 13),
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: ListView(
              children: [
                ...options.map((option) {
                  return CheckboxListTile(
                    title: Text(option.name),
                    subtitle: Text(
                      "Score: ${option.score.toStringAsFixed(2)} / 5",
                      style: const TextStyle(fontSize: 12),
                    ),
                    value: option.selected,
                    onChanged: (val) {
                      setState(() => option.selected = val ?? false);
                    },
                  );
                }),
                const ContactYourRepsReversibleSpermBlock(), // ⬅️ Add this widget to the end
              ],
            ),
          ),
          const Divider(),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: Column(
              children: [
                Center(
                  child: Text(
                    "Combined Score: ${combinedScore.toStringAsFixed(2)} / 5",
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),

                const SizedBox(height: 8),
                FutureBuilder<String>(
                  future: getPredictedDeadBabiesText(),
                  builder: (context, snapshot) {
                    if (!snapshot.hasData) {
                      return const CircularProgressIndicator();
                    }
                    return AnimatedSwitcher(
                      duration: const Duration(milliseconds: 500),
                      child: Text(
                        snapshot.data!,
                        key: ValueKey(snapshot.data),
                        style: const TextStyle(
                          fontSize: 18,
                          color: Colors.redAccent,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    );
                  },
                ),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: () => _showConfirmationDialog(context),
                  child: const Text("Confirm"),
                ),
                const SizedBox(height: 12),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _showConfirmationDialog(BuildContext context) async {
    final selected = options.where((o) => o.selected).toList();
    final effectiveRate =
        selected.isEmpty
            ? options.firstWhere((o) => o.name == "No Method").failureRate
            : 1 - selected.fold(1.0, (prev, o) => prev * o.failureRate);

    final annualLikelyAccidents = ((1 - effectiveRate) * 10000).round();
    final annualLikelyDeaths = (annualLikelyAccidents * 0.6).round();

    final aboveVisionZero = annualLikelyAccidents > 0 || annualLikelyDeaths > 0;

    showDialog(
      context: context,
      builder:
          (dialogContext) => AlertDialog(
            title:
                aboveVisionZero
                    ? const Text("Are you OK with that?")
                    : const Text("Stay consistent, you're doing good"),
            content:
                aboveVisionZero
                    ? Text(
                      "If you're perfectly adherent like this all year, your village of 10K will have "
                      "$annualLikelyAccidents accidental pregnancies per year and $annualLikelyDeaths will likely be killed.\n\nAre you ok with that?",
                    )
                    : Text(
                      "Good choices. We're so proud of you. If everyone in our US behaved like you both did, we'd cut the abortion and dead baby count dramatically from 90,000 per month to less than 1,000 per month. We're proud of you for following through on conscience to prevent and avoid regrettable village abortions.",
                    ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(dialogContext).pop(),
                child:
                    aboveVisionZero
                        ? const Text("Add another layer")
                        : const Text("Go back"),
              ),
              TextButton(
                onPressed: () {
                  Navigator.of(dialogContext).pop(); // Dismiss the dialog
                  print(
                    "ConsentNavKey currentState is: ${consentNavigatorKey.currentState}",
                  );
                  consentNavigatorKey.currentState?.pushNamed(
                    '/geneticsscreen',
                  ); // Navigate
                },
                child: const Text("Confirm"),
              ),
            ],
          ),
    );
  }
}
