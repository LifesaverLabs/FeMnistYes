// Copyright © 2026 Healthy Consent, Public Benefit Corp. All rights reserved.

// Flutter imports:
import 'package:flutter/material.dart';

// Project imports:
import 'package:safeword/data/birth_control_data.dart';
import 'package:safeword/presentation/theme/app_colors.dart';
import 'package:safeword/presentation/widgets/base_scaffold.dart';
import 'package:safeword/presentation/widgets/consent_flow_progress.dart';
import 'package:safeword/presentation/widgets/contact_your_reps.dart';
import 'package:safeword/presentation/widgets/score_progress_widget.dart';

/// Represents a selectable birth control option with youthtime-based scoring.
class BirthControlOption {
  BirthControlOption({
    required this.name,
    required this.annualFailureRate,
    this.selected = false,
    this.category = 'General',
  });

  final String name;
  final String category;

  /// Annual failure rate (typical use) - can be updated for age-based options
  double annualFailureRate;
  bool selected;

  /// Calculates youthtime failures per 100,000 couples over 12 years.
  ///
  /// We use 100,000 (not 10,000) to align with true Five Nines reliability:
  /// - Score 5.0 = 1 per 100k = 99.999% (five nines)
  /// - Score 4.0 = 10 per 100k = 99.99% (four nines)
  /// - Score 3.0 = 100 per 100k = 99.9% (three nines)
  /// - Score 2.0 = 1,000 per 100k = 99% (two nines)
  /// - Score 1.0 = 10,000 per 100k = 90% (one nine)
  int get youthtimeFailuresPerHundredThousand {
    if (annualFailureRate <= 0) {
      return 0;
    }
    final youthtimeFailure = BirthControlCalculator.calculateYouthtimeFailure(
      annualFailureRate,
    );
    return (youthtimeFailure * 100000).round();
  }

  /// Calculates the Five Nines score (0.0 - 6.0).
  double get score {
    if (annualFailureRate <= 0) {
      return BirthControlCalculator.maxScore;
    }
    return BirthControlCalculator.calculateScore(
      youthtimeFailuresPerHundredThousand.toDouble(),
    );
  }

  /// Returns formatted score for display.
  String get scoreDisplay => score.toStringAsFixed(1);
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

  /// Birth control options with annual failure rates (typical use).
  /// "We Want to Get Pregnant" and "No Method" use age-based rates.
  final List<BirthControlOption> options = [
    BirthControlOption(
      name: 'We Want to Get Pregnant',
      annualFailureRate: 0, // Set based on age
      category: 'Special',
    ),
    BirthControlOption(
      name: 'Hormonal Implant',
      annualFailureRate: 0.001,
      category: 'LARC',
    ),
    BirthControlOption(
      name: 'Copper IUD',
      annualFailureRate: 0.008,
      category: 'LARC',
    ),
    BirthControlOption(
      name: 'Hormonal IUD',
      annualFailureRate: 0.008,
      category: 'LARC',
    ),
    BirthControlOption(
      name: 'Vasectomy',
      annualFailureRate: 0.0015,
      category: 'Permanent',
    ),
    BirthControlOption(
      name: 'Tubal Ligation',
      annualFailureRate: 0.005,
      category: 'Permanent',
    ),
    BirthControlOption(
      name: 'Hormonal Pill',
      annualFailureRate: 0.07,
      category: 'Hormonal',
    ),
    BirthControlOption(
      name: 'Condoms',
      annualFailureRate: 0.13,
      category: 'Barrier',
    ),
    BirthControlOption(
      name: 'Pull Out Method',
      annualFailureRate: 0.20,
      category: 'Behavioral',
    ),
    BirthControlOption(
      name: 'Cycle Timing (FAM)',
      annualFailureRate: 0.24,
      category: 'Natural',
    ),
    BirthControlOption(
      name: 'Known Infertility',
      annualFailureRate: 0.0001,
      category: 'Medical',
    ),
    BirthControlOption(
      name: 'No Method',
      annualFailureRate: 0, // Set based on age
      category: 'None',
    ),
  ];

  List<String> getDiscouragedCombinationWarnings() {
    final selectedNames = options
        .where((final o) => o.selected)
        .map((final o) => o.name)
        .toSet();
    return DiscouragedCombinations.getWarnings(selectedNames);
  }

  double getBaseRateForUser() => AgeBasedFertility.getRate(femaleAge);

  void initializeBaseRate() {
    final baseRate = getBaseRateForUser();
    setState(() {
      options.firstWhere((final o) => o.name == 'No Method').annualFailureRate =
          baseRate;
      options
              .firstWhere((final o) => o.name == 'We Want to Get Pregnant')
              .annualFailureRate =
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

  /// Calculates combined annual failure rate for selected methods.
  double get combinedAnnualFailure {
    final selected = options
        .where((final o) => o.selected && o.name != 'No Method')
        .toList();

    if (selected.isEmpty) {
      return getBaseRateForUser();
    }

    // Get all annual failure rates from selected methods
    final rates = selected.map((final o) => o.annualFailureRate).toList();

    // Calculate combined failure and adjust for age
    final combinedAgeless =
        BirthControlCalculator.calculateCombinedAnnualFailure(rates);

    // Apply age adjustment
    final ageBasedRate = getBaseRateForUser();
    return BirthControlCalculator.calculateAgeAdjustedFailure(
      combinedAgeless,
      ageBasedRate,
    );
  }

  /// Calculates combined youthtime failures per 100,000 couples.
  ///
  /// We use 100,000 to align with true Five Nines reliability scoring.
  int get combinedYouthtimeFailures {
    final youthtimeFailure = BirthControlCalculator.calculateYouthtimeFailure(
      combinedAnnualFailure,
    );
    return (youthtimeFailure * 100000).round();
  }

  /// Calculates the combined Five Nines score.
  double get combinedScore => BirthControlCalculator.calculateScore(
    combinedYouthtimeFailures.toDouble(),
  );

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

  Widget _buildMethodTile(final BirthControlOption option) {
    final isSpecial =
        option.name == 'We Want to Get Pregnant' || option.name == 'No Method';

    return CheckboxListTile(
      key: ValueKey(option.name),
      title: Text(option.name),
      subtitle: isSpecial
          ? Text(
              'Based on age $femaleAge fertility rate',
              style: const TextStyle(fontSize: 12, fontStyle: FontStyle.italic),
            )
          : Row(
              children: [
                CompactScoreWidget(
                  score: option.score,
                  maxScore: BirthControlCalculator.maxScore,
                ),
                const SizedBox(width: 8),
                Text(
                  '(~${BirthControlCalculator.formatFailures(option.youthtimeFailuresPerHundredThousand)}/100k)',
                  style: TextStyle(fontSize: 11, color: Colors.grey[600]),
                ),
              ],
            ),
      value: option.selected,
      onChanged: (final val) {
        onOptionSelected(option);
      },
    );
  }

  Widget _buildPregnancyOutcomesWidget() {
    final selected = options.where((final o) => o.selected).toList();

    if (selected.any((final o) => o.name == 'We Want to Get Pregnant')) {
      return RichText(
        key: const ValueKey('We wish you the very best'),
        textAlign: TextAlign.center,
        text: const TextSpan(
          style: TextStyle(fontSize: 18, color: AppColors.go),
          children: [
            TextSpan(
              text: 'We wish you the best getting pregnant!! ',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            TextSpan(text: 'Please remember to take your prenatal vitamins.\n'),
          ],
        ),
      );
    }

    final failures = combinedYouthtimeFailures;
    final abortions = (failures * 0.6).round();

    // Generate unique key based on selection
    final selectionKey = options
        .where((final o) => o.selected)
        .map((final o) => o.name)
        .join(',');

    if (failures == 0) {
      return Text(
        'Per 100,000 couples like you over 12 years...\n'
        '0 unplanned or unwanted pregnancies',
        key: ValueKey('Per100K-$selectionKey'),
        style: TextStyle(fontSize: 16, color: AppColors.go.shade700),
        textAlign: TextAlign.center,
      );
    }

    return Text(
      'Per 100,000 couples like you over 12 years...\n'
      '~${BirthControlCalculator.formatFailures(failures)} unplanned pregnancies\n'
      '~${BirthControlCalculator.formatFailures(abortions)} likely aborted',
      key: ValueKey('Per100K-$selectionKey'),
      style: TextStyle(
        fontSize: 16,
        color: failures > 10000
            ? AppColors.stop
            : failures > 1000
            ? AppColors.warn
            : AppColors.go,
      ),
      textAlign: TextAlign.center,
    );
  }

  @override
  Widget build(final BuildContext context) {
    final discouragedWarnings = getDiscouragedCombinationWarnings();
    final selected = options.where((final o) => o.selected).toList();
    final failures = combinedYouthtimeFailures;

    final wantToGetPregnant = selected.any(
      (final o) => o.name == 'We Want to Get Pregnant',
    );
    final aboveVisionZero = failures > 0 && !wantToGetPregnant;

    return BaseScaffold(
      title: 'Birth Control',
      canGoBack: true,
      body: Column(
        children: [
          const SizedBox(height: 12),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: ConsentFlowProgress(
              consentMode: widget.consentMode,
              step: ConsentFlowStep.birthControl,
            ),
          ),
          const Center(
            child: Text(
              'Build Your Protection Stack',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
          ),
          const SizedBox(height: 4),
          const Center(
            child: Text(
              'Layer methods to reach Five Nines (99.999%)',
              style: TextStyle(fontSize: 14, color: Colors.grey),
            ),
          ),
          const SizedBox(height: 8),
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
                  for (
                    int age = AgeBasedFertility.minAge;
                    age <= AgeBasedFertility.maxAge;
                    age++
                  )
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
          // Score Progress Widget
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: ScoreProgressWidget(
              score: combinedScore,
              maxScore: BirthControlCalculator.maxScore,
              failuresPerHundredThousand: failures,
              showFailuresText: false,
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: ListView(
              children: [
                const ContactYourRepsReversibleSpermBlock(),
                ...options.map(_buildMethodTile),
              ],
            ),
          ),
          const Divider(),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Column(
              children: [
                if (discouragedWarnings.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          "⚠️ While we can't provide medical advice, we understand "
                          'that the following combinations are discouraged medically:',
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
                  child: _buildPregnancyOutcomesWidget(),
                ),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: () => _showConfirmationDialog(
                    context,
                    failures,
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

  Widget _buildConfirmationContent(
    final int failures,
    final bool aboveVisionZero,
    final bool wantToGetPregnant,
  ) {
    final abortions = (failures * 0.6).round();

    if (aboveVisionZero && !wantToGetPregnant) {
      return Text(
        "If you're perfectly adherent like this over 12 years (your 'Youthtime'), "
        'your village of 100K couples will have '
        '~${BirthControlCalculator.formatFailures(failures)} unplanned pregnancies '
        'and ~${BirthControlCalculator.formatFailures(abortions)} will likely be aborted.\n\n'
        'Are you ok with that?',
      );
    } else if (!wantToGetPregnant) {
      return const Text(
        "Excellent choices! You've achieved Five Nines reliability. "
        "If everyone behaved like you both did, we'd cut unplanned pregnancies "
        'and abortions by over 99.9%. '
        "We're proud of you for following through on conscience.",
      );
    } else {
      final fertilityRate = (getBaseRateForUser() * 100).toStringAsFixed(0);
      return Text(
        'At age $femaleAge, you have approximately $fertilityRate% annual fertility. '
        'Good luck and Godspeed on your journey to parenthood!',
      );
    }
  }

  Future<void> _showConfirmationDialog(
    final BuildContext context,
    final int failures,
    final bool aboveVisionZero,
    final bool wantToGetPregnant,
  ) async {
    await showDialog<void>(
      context: context,
      builder: (final dialogContext) => AlertDialog(
        title: aboveVisionZero
            ? const Text('Are you OK with unplanned parenthood?')
            : wantToGetPregnant
            ? const Text('Ready for parenthood?')
            : const Text('Five Nines achieved!'),
        content: _buildConfirmationContent(
          failures,
          aboveVisionZero,
          wantToGetPregnant,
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
              Navigator.of(dialogContext).pop();
              Navigator.of(context).pushNamed(
                '/geneticsScreen',
                arguments: {
                  'consentMode': consentMode,
                  'practiceMode': practiceMode,
                },
              );
            },
            child: const Text('Confirm'),
          ),
        ],
      ),
    );
  }
}
