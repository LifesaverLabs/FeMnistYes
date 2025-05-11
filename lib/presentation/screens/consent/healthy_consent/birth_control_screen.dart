import 'dart:math';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:saferyes/navigation_keys.dart';
import 'package:saferyes/presentation/widgets/base_scaffold.dart';
import 'package:saferyes/presentation/widgets/contact_your_reps.dart';
import 'package:url_launcher/url_launcher.dart';

class BirthControlOption {
  final String name;
  double failureRate; // Now mutable to update dynamically
  bool selected;

  BirthControlOption({
    required this.name,
    required this.failureRate,
    this.selected = false,
  });

  double get score {
    if (failureRate <= 0) return 5.0; // or another upper bound
    return -log(failureRate) / log(10);
  }
}

class HealthyConsentBirthControlScreen extends StatefulWidget {
  const HealthyConsentBirthControlScreen({super.key, required this.consentMode, required this.practiceMode});

  final String consentMode;
  final bool practiceMode;

  @override
  State<HealthyConsentBirthControlScreen> createState() =>
      _HealthyConsentBirthControlScreenState();
}

class _HealthyConsentBirthControlScreenState
    extends State<HealthyConsentBirthControlScreen>
    with SingleTickerProviderStateMixin {
  int femaleAge = 29;
  late String consentMode;
  late bool practiceMode; 

  final List<BirthControlOption> options = [
    BirthControlOption(
      name: "We Want to Get Pregnant",
      failureRate: 0.0,
    ), // Placeholder failureRate, it's replaced/substituted based on femaleAge in initState()
    BirthControlOption(name: "Copper IUD", failureRate: 0.008),
    BirthControlOption(name: "Hormonal Implant", failureRate: 0.001),
    BirthControlOption(name: "Hormonal IUD", failureRate: 0.008),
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

  final List<Set<String>> discouragedCombinations = [
    {"Hormonal Implant", "Hormonal IUD"},
    {"Hormonal Implant", "Hormonal Pill"},
    {"Hormonal IUD", "Hormonal Pill"},
    {"Copper IUD", "Hormonal IUD"},
  ];

  List<String> getDiscouragedCombinationWarnings() {
    final selected =
        options.where((o) => o.selected).map((o) => o.name).toSet();
    final discouragedComboStrings = <String>[];

    for (final combo in discouragedCombinations) {
      if (combo.every((method) => selected.contains(method))) {
        discouragedComboStrings.add(combo.join(" and "));
      }
    }

    return discouragedComboStrings;
  }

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
      options
          .firstWhere((o) => o.name == "We Want to Get Pregnant")
          .failureRate = baseRate;
    });
  }

  @override
  void initState() {
    super.initState();
    consentMode = widget.consentMode;
    practiceMode = widget.practiceMode;
    initializeBaseRate();
  }

  Widget getPredictedPregnancyOutcomesWidget(bool aboveVisionTen, bool aboveVisionOne, bool aboveVisionZero) {
    final selected = options.where((o) => o.selected).toList();
    if (selected.any((o) => o.name == "We Want to Get Pregnant")) {
      return RichText(
        key: const ValueKey("We wish you the very best"),
        textAlign: TextAlign.center,
        text: TextSpan(
          style: const TextStyle(fontSize: 18, color: Colors.green),
          children: [
            const TextSpan(
              text: "We wish you the best getting pregnant!! ",
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const TextSpan(
              text:
                  "Please remember to take your prenatal vitamins. If there's any way we can help please let us know at ",
            ),
            TextSpan(
              text: "support@healthyconsent.com",
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                decoration: TextDecoration.underline,
              ),
              recognizer:
                  TapGestureRecognizer()
                    ..onTap = () async {
                      final Uri emailUri = Uri(
                        scheme: 'mailto',
                        path: 'support@healthyconsent.com',
                      );
                      if (await canLaunchUrl(emailUri)) {
                        await launchUrl(emailUri);
                      } else {
                        // Handle error
                        print("Could not launch email client");
                      }
                    },
            ),
          ],
        ),
      );
    }
    final effectiveRate =
        selected.isEmpty
            ? options.firstWhere((o) => o.name == "No Method").failureRate
            : 1 - selected.fold(1.0, (prev, o) => prev * o.failureRate);

    final annualAccidents = ((1 - effectiveRate) * 10000).round();
    final likelyDeaths = (annualAccidents * 0.6).round();

    final per10KaboveVisionZero = "Per 10,000 couples like you each year...\n$annualAccidents unplanned pregnancies\n$likelyDeaths unwanted pregnancies killed";
    final per10KvisionZero = "Per 10,000 couples like you each year...\n0 unplanned or unwanted pregnancies\n🎉🧑‍🍼👩‍🍼🎉";
    final per10K = aboveVisionZero ? per10KaboveVisionZero : per10KvisionZero;

    return Text(per10K,
      key: ValueKey("Per 10,000 couples"),
      style: TextStyle(
        fontSize: 18,
        color: aboveVisionTen ? Colors.red : aboveVisionOne ? Colors.lime.shade600 : aboveVisionZero ? Colors.green : Colors.green.shade900,
      ),
      textAlign: TextAlign.center,
    );
  }

  double get combinedFailureRate {
    final selected = options.where((o) => o.selected).toList();
    if (selected.isEmpty) {
      return options.firstWhere((o) => o.name == "No Method").failureRate;
    }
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
    final discouragedWarnings = getDiscouragedCombinationWarnings();

    final selected = options.where((o) => o.selected).toList();
    final effectiveRate =
        selected.isEmpty
            ? options.firstWhere((o) => o.name == "No Method").failureRate
            : 1 - selected.fold(1.0, (prev, o) => prev * o.failureRate);

    final annualLikelyAccidents = ((1 - effectiveRate) * 10000).round();
    final annualLikelyDeaths = (annualLikelyAccidents * 0.6).round();

    final aboveVisionZero = annualLikelyAccidents > 0 || annualLikelyDeaths > 0;
    final aboveVisionOne = annualLikelyAccidents > 1 || annualLikelyDeaths > 1;
    final aboveVisionTen = annualLikelyAccidents > 10 || annualLikelyDeaths > 10;

    final wantToGetPregnant = selected.any(
      (o) => o.name == "We Want to Get Pregnant",
    );

    return BaseScaffold(
      title: "Village Dead Baby Prevention",
      overrideNavigator: consentNavigatorKey.currentState,
      canGoBack: true,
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
                    key: ValueKey(option.name),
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
                if (discouragedWarnings.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "⚠️ While we can't provide medical advice, we understand that the following combinations are discouraged medically:",
                          style: const TextStyle(
                            fontSize: 14,
                            color: Colors.black,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 4),
                        ...discouragedWarnings.map(
                          (combo) => Padding(
                            padding: const EdgeInsets.symmetric(vertical: 2.0),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  "• ",
                                  style: TextStyle(color: Colors.black),
                                ),
                                Expanded(
                                  child: Text(
                                    combo,
                                    style: const TextStyle(
                                      fontSize: 14,
                                      color: Colors.black,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 500),
                  child: getPredictedPregnancyOutcomesWidget(aboveVisionTen, aboveVisionOne, aboveVisionZero),
                ),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed:
                      () => _showConfirmationDialog(
                        context,
                        annualLikelyAccidents,
                        annualLikelyDeaths,
                        aboveVisionZero,
                        wantToGetPregnant,
                      ),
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

  Widget _confirmationDialogVisionZeroOrPregnancy(
    bool aboveVisionZero,
    bool wantToGetPregnant,
    int annualLikelyAccidents,
    int annualLikelyDeaths,
  ) {
    if (aboveVisionZero && !wantToGetPregnant) {
      return Text(
        "If you're perfectly adherent like this all year, your village of 10K will have "
        "$annualLikelyAccidents accidental pregnancies per year and $annualLikelyDeaths will likely be unwanted.\n\nAre you ok with that?",
      );
    } else if (!wantToGetPregnant) {
      return Text(
        "Good choices. We're so proud of you. If everyone in our US behaved like you both did, we'd cut the abortion and dead baby count dramatically from 90,000 per month to less than 1,000 per month. We're proud of you for following through on conscience to prevent and avoid regrettable village abortions.",
      );
    } else {
      return Text(
        "Out of 10,000 women your age, $annualLikelyAccidents are likely to get pregnant in one year. Good luck and goodspeed!",
      );
    }
  }

  void _showConfirmationDialog(
    BuildContext context,
    int annualLikelyAccidents,
    int annualLikelyDeaths,
    bool aboveVisionZero,
    bool wantToGetPregnant,
  ) async {
    showDialog(
      context: context,
      builder:
          (dialogContext) => AlertDialog(
            title:
                aboveVisionZero
                    ? const Text("Are you OK with unplanned parenthood?")
                    : const Text("Stay consistent, you're doing good"),
            content: _confirmationDialogVisionZeroOrPregnancy(
              aboveVisionZero,
              wantToGetPregnant,
              annualLikelyAccidents,
              annualLikelyDeaths,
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
                  consentNavigatorKey.currentState?.pushNamed(
                    '/geneticsscreen',
                    arguments: {'consentMode': consentMode, 'practiceMode': practiceMode}
                  ); // Navigate
                },
                child: const Text("Confirm"),
              ),
            ],
          ),
    );
  }
}
