// Copyright © 2025 Healthy Consent, Public Benefit Corp. All rights reserved.

// Dart imports:
import 'dart:math';

// Flutter imports:
import 'package:flutter/material.dart';

// Project imports:
import 'package:steadyyes/presentation/widgets/base_scaffold.dart';
import 'package:steadyyes/presentation/widgets/contact_your_reps.dart';

class BirthControlOption {
  BirthControlOption({
    required this.name,
    required this.failureRate,
    this.selected = false,
  });
  final String name;
  double failureRate; // Now mutable to update dynamically
  bool selected;

  double get score {
    if (failureRate <= 0) {
      return 5;
    } // or another upper bound
    return -log(failureRate) / log(10);
  }
}

class HealthyConsentBirthControlScreen extends StatefulWidget {
  const HealthyConsentBirthControlScreen({
    required this.consentMode,
    required this.practiceMode,
    super.key,
  });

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
      name: 'We Want to Get Pregnant',
      failureRate: 0,
    ), // Placeholder failureRate, it's replaced/substituted based on femaleAge in initState()
    BirthControlOption(name: 'Copper IUD', failureRate: 0.008),
    BirthControlOption(name: 'Hormonal Implant', failureRate: 0.001),
    BirthControlOption(name: 'Hormonal IUD', failureRate: 0.008),
    BirthControlOption(name: 'Hormonal Pill', failureRate: 0.07),
    BirthControlOption(name: 'Condoms', failureRate: 0.13),
    BirthControlOption(name: 'Pull Out Method', failureRate: 0.20),
    BirthControlOption(name: 'Cycle Timing (FAM)', failureRate: 0.24),
    BirthControlOption(name: 'Vasectomy', failureRate: 0.0015),
    BirthControlOption(name: 'Tubal Ligation', failureRate: 0.005),
    BirthControlOption(name: 'Known Infertility', failureRate: 0.0001),
    BirthControlOption(
      name: 'No Method',
      failureRate: 0,
    ), // Placeholder failureRate, it's replaced/substituted based on femaleAge in initState()
  ];

  final List<Set<String>> discouragedCombinations = [
    {'Hormonal Implant', 'Hormonal IUD'},
    {'Hormonal Implant', 'Hormonal Pill'},
    {'Hormonal IUD', 'Hormonal Pill'},
    {'Copper IUD', 'Hormonal IUD'},
  ];

  List<String> getDiscouragedCombinationWarnings() {
    final selected = options
        .where((final o) => o.selected)
        .map((final o) => o.name)
        .toSet();
    final discouragedComboStrings = <String>[];

    for (final combo in discouragedCombinations) {
      if (combo.every(selected.contains)) {
        discouragedComboStrings.add(combo.join(' and '));
      }
    }

    return discouragedComboStrings;
  }

  final Map<int, double> agePregnancyRates = Map.fromIterables(
    List.generate(61 - 18, (final i) => i + 18),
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

  double getBaseRateForUser() => agePregnancyRates[femaleAge] ?? 0.0;

  void initializeBaseRate() {
    final baseRate = getBaseRateForUser();
    setState(() {
      options.firstWhere((final o) => o.name == 'No Method').failureRate =
          baseRate;
      options
              .firstWhere((final o) => o.name == 'We Want to Get Pregnant')
              .failureRate =
          baseRate;
    });
  }

  @override
  void initState() {
    super.initState();
    consentMode = widget.consentMode;
    practiceMode = widget.practiceMode;
    initializeBaseRate();
  }

  Widget getPredictedPregnancyOutcomesWidget({
    required final bool aboveVisionTen,
    required final bool aboveVisionOne,
    required final bool aboveVisionZero,
  }) {
    final selected = options.where((final o) => o.selected).toList();
    if (selected.any((final o) => o.name == 'We Want to Get Pregnant')) {
      return RichText(
        key: const ValueKey('We wish you the very best'),
        textAlign: TextAlign.center,
        text: const TextSpan(
          style: TextStyle(fontSize: 18, color: Colors.green),
          children: [
            TextSpan(
              text: 'We wish you the best getting pregnant!! ',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            TextSpan(
              text:
                  'Please remember to take your prenatal vitamins.\n🎉🧑‍🍼👩‍🍼🎉',
            ),
          ],
        ),
      );
    }
    final effectiveRate = combinedPregnancyProbability;

    final annualAccidents = (effectiveRate * 10000).round();
    final likelyDeaths = (annualAccidents * 0.6).round();

    final per10KaboveVisionZero =
        'Per 10,000 couples like you each year...\n$annualAccidents unplanned pregnancies\n$likelyDeaths unwanted pregnancies aborted';
    const per10KvisionZero =
        'Per 10,000 couples like you each year...\n0 unplanned or unwanted pregnancies\n🎉🧑‍🍼👩‍🍼🎉';
    final per10K = annualAccidents > 0 || likelyDeaths > 0
        ? per10KaboveVisionZero
        : per10KvisionZero;

    final selectionKey = options
        .where((final o) => o.selected)
        .map((final o) => o.name)
        .join(',');
    return Text(
      per10K,
      key: ValueKey('Per10K-$selectionKey'),
      style: TextStyle(
        fontSize: 18,
        color: aboveVisionTen
            ? Colors.red
            : aboveVisionOne
            ? Colors.lime.shade600
            : aboveVisionZero
            ? Colors.green
            : Colors.green.shade900,
      ),
      textAlign: TextAlign.center,
    );
  }

  /// Probability of pregnancy with the selected methods.
  double get combinedPregnancyProbability {
    // Exclude 'No Method' if any other method is selected
    final selected = options
        .where((final o) => o.selected && o.name != 'No Method')
        .toList();
    final ageBasedPregnancyRate = options
        .firstWhere((final o) => o.name == 'No Method')
        .failureRate;
    if (selected.isEmpty) {
      // No method: just use the age-based rate
      return ageBasedPregnancyRate;
    }
    // Probability of NOT getting pregnant with all selected methods
    final combinedAgelessFailureRate = selected.fold<double>(
      1,
      (final prev, final o) => prev * o.failureRate,
    );
    // Probability of getting pregnant = ageBasedFailurRate * combinedAgelessFailureRate
    return ageBasedPregnancyRate *
        combinedAgelessFailureRate /
        0.85; // Normalizes combinedAgelessFailureRate to 25yo female with 0.85 pregnancy rate to adjust failure rate base rate so as not to doublecount age-based fertility loss
  }

  double get combinedScore {
    final failure = combinedPregnancyProbability;
    return min(10, -log(failure) / log(10));
  }

  void onOptionSelected(final BirthControlOption option) {
    setState(() {
      if (option.name == 'No Method') {
        // Unselect all other options
        for (final o in options) {
          o.selected = (o.name == 'No Method');
        }
      } else {
        // Unselect 'No Method'
        final noMethod = options.firstWhere((final o) => o.name == 'No Method');
        noMethod.selected = false;
        option.selected = !option.selected;
      }
    });
  }

  @override
  Widget build(final BuildContext context) {
    final discouragedWarnings = getDiscouragedCombinationWarnings();

    final selected = options.where((final o) => o.selected).toList();
    final unplannedPregnancyRate = combinedPregnancyProbability;

    final annualLikelyAccidents = (unplannedPregnancyRate * 10000).round();
    final annualLikelyDeaths = (annualLikelyAccidents * 0.6).round();

    final aboveVisionZero = annualLikelyAccidents > 0 || annualLikelyDeaths > 0;
    final aboveVisionOne = annualLikelyAccidents > 1 || annualLikelyDeaths > 1;
    final aboveVisionTen =
        annualLikelyAccidents > 10 || annualLikelyDeaths > 10;

    final wantToGetPregnant = selected.any(
      (final o) => o.name == 'We Want to Get Pregnant',
    );

    return BaseScaffold(
      title: 'Birth Control',
      canGoBack: true,
      body: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const SizedBox(height: 12),
          const Center(
            child: Text(
              'So, how badly do you want a baby?',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text(
                '♀ Age:',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(width: 8),
              DropdownButton<int>(
                value: femaleAge,
                items: [
                  for (int age = 18; age <= 60; age++)
                    DropdownMenuItem(value: age, child: Text(age.toString())),
                ],
                onChanged: (final int? newAge) {
                  if (newAge != null && newAge != femaleAge) {
                    setState(() {
                      femaleAge = newAge;
                    });
                    initializeBaseRate();
                  }
                },
              ),
            ],
          ),
          const Center(
            child: Text(
              "Be truthful, you're on the Honor Code",
              style: TextStyle(fontSize: 13),
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: ListView(
              children: [
                const ContactYourRepsReversibleSpermBlock(),
                ...options.map(
                  (final option) => CheckboxListTile(
                    key: ValueKey(option.name),
                    title: Text(option.name),
                    subtitle: Text(
                      'Score: ${option.score.toStringAsFixed(2)} / 5',
                      style: const TextStyle(fontSize: 12),
                    ),
                    value: option.selected,
                    onChanged: (final val) {
                      onOptionSelected(option);
                    },
                  ),
                ),
              ],
            ),
          ),
          const Divider(),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Column(
              children: [
                Center(
                  child: Text(
                    'Combined Score: ${combinedScore.toStringAsFixed(2)} / 5',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),

                const SizedBox(height: 8),
                if (discouragedWarnings.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          "⚠️ While we can't provide medical advice, we understand that the following combinations are discouraged medically:",
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.black,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 4),
                        ...discouragedWarnings.map(
                          (final combo) => Padding(
                            padding: const EdgeInsets.symmetric(vertical: 2),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  '• ',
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
                  switchInCurve: Curves.easeIn,
                  switchOutCurve: Curves.easeOut,
                  layoutBuilder: (final widget, final list) => widget!,
                  child: getPredictedPregnancyOutcomesWidget(
                    aboveVisionTen: aboveVisionTen,
                    aboveVisionOne: aboveVisionOne,
                    aboveVisionZero: aboveVisionZero,
                  ),
                ),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: () => _showConfirmationDialog(
                    context,
                    annualLikelyAccidents,
                    annualLikelyDeaths,
                    aboveVisionZero,
                    wantToGetPregnant,
                  ),
                  child: const Text('Confirm'),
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
    final bool aboveVisionZero,
    final bool wantToGetPregnant,
    final int annualLikelyAccidents,
    final int annualLikelyDeaths,
  ) {
    if (aboveVisionZero && !wantToGetPregnant) {
      return Text(
        "If you're perfectly adherent like this all year, your village of 10K will have "
        '$annualLikelyAccidents accidental pregnancies per year and $annualLikelyDeaths will likely be unwanted.\n\nAre you ok with that?',
      );
    } else if (!wantToGetPregnant) {
      return const Text(
        "Good choices. We're so proud of you. If everyone in our US behaved like you both did, we'd cut the abortion count dramatically from 90,000 per month to less than 1,000 per month. We're proud of you for following through on conscience to prevent and avoid regrettable village abortions.",
      );
    } else {
      return Text(
        'Out of 10,000 women your age, $annualLikelyAccidents are likely to get pregnant in one year. Good luck and goodspeed!',
      );
    }
  }

  Future<void> _showConfirmationDialog(
    final BuildContext context,
    final int annualLikelyAccidents,
    final int annualLikelyDeaths,
    final bool aboveVisionZero,
    final bool wantToGetPregnant,
  ) async {
    await showDialog<void>(
      context: context,
      builder: (final dialogContext) => AlertDialog(
        title: aboveVisionZero
            ? const Text('Are you OK with unplanned parenthood?')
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
            child: aboveVisionZero
                ? const Text('Add another layer')
                : const Text('Go back'),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(dialogContext).pop(); // Dismiss the dialog
              Navigator.of(context).pushNamed(
                '/geneticsScreen',
                arguments: {
                  'consentMode': consentMode,
                  'practiceMode': practiceMode,
                },
              ); // Navigate
            },
            child: const Text('Confirm'),
          ),
        ],
      ),
    );
  }
}
