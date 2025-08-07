// Copyright © 2025 Healthy Consent, Public Benefit Corp. All rights reserved.

import 'package:flutter/material.dart';
import 'package:safeword/models/consent_topic_config.dart';
import 'package:safeword/presentation/widgets/base_scaffold.dart';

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
  int? _age;
  final TextEditingController _ageController = TextEditingController();

  // Birth control method definitions
  final List<BirthControlMethod> _availableMethods = [
    // Hormonal Methods
    BirthControlMethod('Pill', 'Hormonal', 91, Icons.medication),
    BirthControlMethod('Patch', 'Hormonal', 91, Icons.healing),
    BirthControlMethod('Ring', 'Hormonal', 91, Icons.circle_outlined),
    BirthControlMethod('Shot', 'Hormonal', 94, Icons.vaccines),
    BirthControlMethod('Hormonal IUD', 'IUD', 99.2, Icons.medical_services),
    BirthControlMethod(
      'Copper IUD',
      'IUD',
      99.2,
      Icons.medical_services_outlined,
    ),
    BirthControlMethod('Implant', 'Hormonal', 99.95, Icons.insert_chart),

    // Barrier Methods
    BirthControlMethod('Male Condoms', 'Barrier', 85, Icons.shield),
    BirthControlMethod('Female Condoms', 'Barrier', 79, Icons.shield_outlined),
    BirthControlMethod('Diaphragm', 'Barrier', 88, Icons.circle),
    BirthControlMethod('Cervical Cap', 'Barrier', 71, Icons.circle_outlined),
    BirthControlMethod('Sponge', 'Barrier', 76, Icons.square_outlined),
    BirthControlMethod('Spermicide', 'Barrier', 72, Icons.science),

    // Permanent Methods
    BirthControlMethod('Vasectomy', 'Permanent', 99.85, Icons.cut),
    BirthControlMethod(
      'Tubal Ligation',
      'Permanent',
      99.5,
      Icons.medical_services,
    ),

    // Natural Methods
    BirthControlMethod(
      'Fertility Awareness',
      'Natural',
      76,
      Icons.calendar_today,
    ),
    BirthControlMethod('Withdrawal', 'Natural', 78, Icons.arrow_back),
    BirthControlMethod('Abstinence', 'Natural', 100, Icons.block),

    // Emergency
    BirthControlMethod(
      'Emergency Contraception',
      'Emergency',
      85,
      Icons.warning,
    ),
  ];

  @override
  void initState() {
    super.initState();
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
        for (final methodData in methods) {
          final method = _availableMethods.firstWhere(
            (final m) => m.name == methodData['name'],
            orElse: () => BirthControlMethod(
              methodData['name'] as String,
              methodData['type'] as String,
              (methodData['effectiveness'] as num).toDouble(),
              Icons.medical_services,
            ),
          );
          _selectedMethods.add(method);
        }
      }
    }
  }

  double _calculateCombinedEffectiveness() {
    if (_selectedMethods.isEmpty) return 0;
    if (_selectedMethods.length == 1) {
      return _selectedMethods.first.effectiveness;
    }

    // Calculate combined effectiveness using probability
    double failureRate = 1;
    for (final method in _selectedMethods) {
      failureRate *= (100 - method.effectiveness) / 100;
    }
    return (1 - failureRate) * 100;
  }

  int _calculateScoreContribution() {
    final effectiveness = _calculateCombinedEffectiveness();
    if (effectiveness >= 99) return 25;
    if (effectiveness >= 95) return 20;
    if (effectiveness >= 90) return 15;
    if (effectiveness >= 85) return 10;
    if (effectiveness >= 75) return 5;
    return 3;
  }

  String _generateSummary() {
    if (_selectedMethods.isEmpty) {
      return 'No birth control configured';
    }

    final methodNames = _selectedMethods.map((final m) => m.name).toList();
    String summary = methodNames.join(' + ');

    if (_age != null) {
      summary += ' (Age $_age)';
    }

    return summary;
  }

  void _saveConfiguration() {
    if (_selectedMethods.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select at least one birth control method'),
          backgroundColor: Colors.orange,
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
                'effectiveness': m.effectiveness,
              },
            )
            .toList(),
        'age': _age,
        'combinedEffectiveness': _calculateCombinedEffectiveness(),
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
    final combinedEffectiveness = _calculateCombinedEffectiveness();

    return BaseScaffold(
      title: 'Birth Control Configuration',
      canGoBack: true,
      body: Column(
        children: [
          // Header with effectiveness display
          Container(
            padding: const EdgeInsets.all(16),
            color: theme.primaryColor.withValues(alpha: 0.1),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Combined Effectiveness:',
                      style: theme.textTheme.titleMedium,
                    ),
                    Text(
                      '${combinedEffectiveness.toStringAsFixed(1)}%',
                      style: theme.textTheme.headlineSmall?.copyWith(
                        color: _getEffectivenessColor(combinedEffectiveness),
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                LinearProgressIndicator(
                  value: combinedEffectiveness / 100,
                  backgroundColor: Colors.grey[300],
                  valueColor: AlwaysStoppedAnimation<Color>(
                    _getEffectivenessColor(combinedEffectiveness),
                  ),
                  minHeight: 8,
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

          // Age input
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                const Icon(Icons.cake, size: 20),
                const SizedBox(width: 8),
                Text('Age (optional):', style: theme.textTheme.bodyLarge),
                const SizedBox(width: 16),
                SizedBox(
                  width: 80,
                  child: TextField(
                    controller: _ageController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      hintText: 'Age',
                      isDense: true,
                      contentPadding: EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                    ),
                    onChanged: (final value) {
                      setState(() {
                        _age = int.tryParse(value);
                      });
                    },
                  ),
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
                    subtitle: Text(
                      '${method.type} • ${method.effectiveness}% effective',
                      style: theme.textTheme.bodySmall,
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

  Color _getEffectivenessColor(final double effectiveness) {
    if (effectiveness >= 99) return Colors.green;
    if (effectiveness >= 95) return Colors.lightGreen;
    if (effectiveness >= 90) return Colors.blue;
    if (effectiveness >= 85) return Colors.orange;
    if (effectiveness >= 75) return Colors.deepOrange;
    return Colors.red;
  }

  @override
  void dispose() {
    _ageController.dispose();
    super.dispose();
  }
}

class BirthControlMethod {
  BirthControlMethod(this.name, this.type, this.effectiveness, this.icon);

  final String name;
  final String type;
  final double effectiveness;
  final IconData icon;

  @override
  bool operator ==(final Object other) =>
      identical(this, other) ||
      other is BirthControlMethod &&
          runtimeType == other.runtimeType &&
          name == other.name;

  @override
  int get hashCode => name.hashCode;
}
