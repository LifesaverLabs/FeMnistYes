// Copyright © 2026 Healthy Consent, Public Benefit Corp. All rights reserved.

import 'package:flutter/material.dart';

import 'package:safeword/data/birth_control_data.dart';
import 'package:safeword/models/consent_topic_config.dart';
import 'package:safeword/presentation/theme/app_colors.dart';
import 'package:safeword/presentation/widgets/base_scaffold.dart';
import 'package:safeword/presentation/widgets/score_progress_widget.dart';

class BirthControlScreen extends StatefulWidget {
  const BirthControlScreen({
    super.key,
    this.currentConfig,
    this.partnerId,
    this.consentMode = 'Complete Consent',
  });

  final ConsentTopicConfig? currentConfig;
  final int? partnerId;
  final String consentMode;

  @override
  State<BirthControlScreen> createState() => _BirthControlScreenState();
}

class _BirthControlScreenState extends State<BirthControlScreen> {
  final List<BirthControlMethod> _selectedMethods = [];
  int _age = 29;
  final TextEditingController _ageController = TextEditingController();

  // Birth control method definitions with annual failure rates
  static const List<BirthControlMethod> _availableMethods = [
    // LARC (Long-Acting Reversible Contraception)
    BirthControlMethod('Hormonal Implant', 'LARC', 0.001, Icons.insert_chart),
    BirthControlMethod('Hormonal IUD', 'LARC', 0.008, Icons.medical_services),
    BirthControlMethod(
      'Copper IUD',
      'LARC',
      0.008,
      Icons.medical_services_outlined,
    ),

    // Permanent Methods
    BirthControlMethod('Vasectomy', 'Permanent', 0.0015, Icons.cut),
    BirthControlMethod(
      'Tubal Ligation',
      'Permanent',
      0.005,
      Icons.medical_services,
    ),

    // Hormonal Methods
    BirthControlMethod('Pill', 'Hormonal', 0.07, Icons.medication),
    BirthControlMethod('Patch', 'Hormonal', 0.07, Icons.healing),
    BirthControlMethod('Ring', 'Hormonal', 0.07, Icons.circle_outlined),
    BirthControlMethod('Shot', 'Hormonal', 0.04, Icons.vaccines),

    // Barrier Methods
    BirthControlMethod('Condoms', 'Barrier', 0.13, Icons.shield),
    BirthControlMethod(
      'Female Condoms',
      'Barrier',
      0.21,
      Icons.shield_outlined,
    ),
    BirthControlMethod('Diaphragm', 'Barrier', 0.17, Icons.circle),
    BirthControlMethod('Spermicide', 'Barrier', 0.21, Icons.science),

    // Natural Methods
    BirthControlMethod(
      'Cycle Timing (FAM)',
      'Natural',
      0.24,
      Icons.calendar_today,
    ),
    BirthControlMethod('Withdrawal', 'Natural', 0.20, Icons.arrow_back),

    // Special
    BirthControlMethod(
      'Known Infertility',
      'Medical',
      0.0001,
      Icons.medical_information,
    ),
  ];

  @override
  void initState() {
    super.initState();
    _ageController.text = _age.toString();
    _loadExistingConfig();
  }

  void _loadExistingConfig() {
    if (widget.currentConfig != null) {
      final configData = widget.currentConfig!.configData;

      // Load age
      if (configData['age'] != null) {
        _age = configData['age'] as int;
        _ageController.text = _age.toString();
      }

      // Load selected methods
      if (configData['methods'] != null) {
        final methods = configData['methods'] as List;
        for (final methodData in methods.cast<Map<String, dynamic>>()) {
          final method = _availableMethods.firstWhere(
            (final m) => m.name == methodData['name'],
            orElse: () => BirthControlMethod(
              methodData['name'] as String,
              methodData['type'] as String,
              (methodData['annualFailureRate'] as num).toDouble(),
              Icons.medical_services,
            ),
          );
          _selectedMethods.add(method);
        }
      }
    }
  }

  /// Calculates combined annual failure rate using the age-adjusted formula.
  double _calculateCombinedAnnualFailure() {
    if (_selectedMethods.isEmpty) {
      return AgeBasedFertility.getRate(_age);
    }

    // Get all annual failure rates from selected methods
    final rates = _selectedMethods
        .map((final m) => m.annualFailureRate)
        .toList();

    // Calculate combined failure and adjust for age
    final combinedAgeless =
        BirthControlCalculator.calculateCombinedAnnualFailure(rates);

    // Apply age adjustment
    final ageBasedRate = AgeBasedFertility.getRate(_age);
    return BirthControlCalculator.calculateAgeAdjustedFailure(
      combinedAgeless,
      ageBasedRate,
    );
  }

  /// Calculates combined youthtime failures per 100,000 couples.
  ///
  /// We use 100,000 to align with true Five Nines reliability scoring.
  int _calculateYouthtimeFailures() {
    final youthtimeFailure = BirthControlCalculator.calculateYouthtimeFailure(
      _calculateCombinedAnnualFailure(),
    );
    return (youthtimeFailure * 100000).round();
  }

  /// Calculates the combined Five Nines score.
  double _calculateCombinedScore() => BirthControlCalculator.calculateScore(
    _calculateYouthtimeFailures().toDouble(),
  );

  int _calculateScoreContribution() {
    final score = _calculateCombinedScore();
    // Score contribution based on Five Nines score
    if (score >= 5.0) {
      return 25;
    } // Five Nines achieved
    if (score >= 4.0) {
      return 22;
    }
    if (score >= 3.0) {
      return 18;
    }
    if (score >= 2.0) {
      return 14;
    }
    if (score >= 1.0) {
      return 10;
    }
    return 5;
  }

  String _generateSummary() {
    if (_selectedMethods.isEmpty) {
      return 'No birth control configured';
    }

    final methodNames = _selectedMethods.map((final m) => m.name).toList();
    String summary = methodNames.join(' + ');
    final score = _calculateCombinedScore();

    summary += ' (Score: ${score.toStringAsFixed(1)})';
    if (_age != 29) {
      summary += ' [Age $_age]';
    }

    return summary;
  }

  void _saveConfiguration() {
    if (_selectedMethods.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select at least one birth control method'),
          backgroundColor: AppColors.warn,
        ),
      );
      return;
    }

    final config = ConsentTopicConfig(
      topicId: 'birth_control',
      partnerId: widget.partnerId ?? 0,
      configData: {
        'methods': _selectedMethods
            .map(
              (final m) => {
                'name': m.name,
                'type': m.type,
                'annualFailureRate': m.annualFailureRate,
              },
            )
            .toList(),
        'age': _age,
        'combinedScore': _calculateCombinedScore(),
        'youthtimeFailures': _calculateYouthtimeFailures(),
      },
      summary: _generateSummary(),
      completedAt: DateTime.now(),
      scoreContribution: _calculateScoreContribution(),
      version: 1,
      createdAt: widget.currentConfig?.createdAt ?? DateTime.now(),
      updatedAt: DateTime.now(),
    );

    Navigator.of(context).pop(config);
  }

  @override
  Widget build(final BuildContext context) {
    final theme = Theme.of(context);
    final combinedScore = _calculateCombinedScore();
    final failures = _calculateYouthtimeFailures();

    return BaseScaffold(
      title: 'Birth Control Configuration',
      canGoBack: true,
      body: Column(
        children: [
          // Header with Five Nines Score display
          Container(
            padding: const EdgeInsets.all(16),
            color: theme.primaryColor.withValues(alpha: 0.1),
            child: Column(
              children: [
                const Text(
                  'Build Your Protection Stack',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Layer methods to reach Five Nines (99.999%)',
                  style: TextStyle(fontSize: 12, color: Colors.grey),
                ),
                const SizedBox(height: 12),
                ScoreProgressWidget(
                  score: combinedScore,
                  maxScore: BirthControlCalculator.maxScore,
                  failuresPerHundredThousand: failures,
                ),
                const SizedBox(height: 8),
                Text(
                  'Score Contribution: +${_calculateScoreContribution()} pts',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.primaryColor,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),

          // Age selector
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                const Icon(Icons.person, size: 20),
                const SizedBox(width: 8),
                const Text('♀ Age:', style: TextStyle(fontSize: 16)),
                const SizedBox(width: 16),
                DropdownButton<int>(
                  value: _age,
                  items: [
                    for (
                      int age = AgeBasedFertility.minAge;
                      age <= AgeBasedFertility.maxAge;
                      age++
                    )
                      DropdownMenuItem(value: age, child: Text(age.toString())),
                  ],
                  onChanged: (final int? newAge) {
                    if (newAge != null && newAge != _age) {
                      setState(() {
                        _age = newAge;
                        _ageController.text = _age.toString();
                      });
                    }
                  },
                ),
                const SizedBox(width: 16),
                Text(
                  '(${(AgeBasedFertility.getRate(_age) * 100).toStringAsFixed(0)}% base fertility)',
                  style: const TextStyle(fontSize: 12, color: Colors.grey),
                ),
              ],
            ),
          ),

          // Methods list
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: _availableMethods.length,
              itemBuilder: (final context, final index) {
                final method = _availableMethods[index];
                final isSelected = _selectedMethods.contains(method);

                return Card(
                  elevation: isSelected ? 4 : 1,
                  margin: const EdgeInsets.symmetric(vertical: 4),
                  color: isSelected
                      ? theme.primaryColor.withValues(alpha: 0.1)
                      : null,
                  child: ListTile(
                    leading: Icon(
                      method.icon,
                      color: isSelected ? theme.primaryColor : Colors.grey,
                    ),
                    title: Text(
                      method.name,
                      style: TextStyle(
                        fontWeight: isSelected
                            ? FontWeight.bold
                            : FontWeight.normal,
                      ),
                    ),
                    subtitle: Row(
                      children: [
                        Text(method.type, style: theme.textTheme.bodySmall),
                        const SizedBox(width: 8),
                        CompactScoreWidget(
                          score: method.score,
                          maxScore: BirthControlCalculator.maxScore,
                          showLabel: false,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          '(~${BirthControlCalculator.formatFailures(method.youthtimeFailures)}/100k)',
                          style: TextStyle(
                            fontSize: 10,
                            color: Colors.grey[600],
                          ),
                        ),
                      ],
                    ),
                    trailing: Checkbox(
                      value: isSelected,
                      onChanged: (final value) {
                        setState(() {
                          if (value ?? false) {
                            _selectedMethods.add(method);
                          } else {
                            _selectedMethods.remove(method);
                          }
                        });
                      },
                    ),
                    onTap: () {
                      setState(() {
                        if (isSelected) {
                          _selectedMethods.remove(method);
                        } else {
                          _selectedMethods.add(method);
                        }
                      });
                    },
                  ),
                );
              },
            ),
          ),

          // Save button
          Container(
            padding: const EdgeInsets.all(16),
            child: SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _saveConfiguration,
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: Text(
                  'Save Configuration',
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _ageController.dispose();
    super.dispose();
  }
}

/// Represents a birth control method with youthtime-based scoring.
@immutable
class BirthControlMethod {
  const BirthControlMethod(
    this.name,
    this.type,
    this.annualFailureRate,
    this.icon,
  );

  final String name;
  final String type;
  final double annualFailureRate;
  final IconData icon;

  /// Calculates youthtime failures per 100,000 couples over 12 years.
  ///
  /// We use 100,000 to align with true Five Nines reliability scoring.
  int get youthtimeFailures {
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
    return BirthControlCalculator.calculateScore(youthtimeFailures.toDouble());
  }

  @override
  bool operator ==(final Object other) =>
      identical(this, other) ||
      other is BirthControlMethod &&
          runtimeType == other.runtimeType &&
          name == other.name;

  @override
  int get hashCode => name.hashCode;
}
