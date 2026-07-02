// Copyright © 2026 Healthy Consent, Public Benefit Corp. All rights reserved.

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:safeword/models/consent_topic_config.dart';
import 'package:safeword/presentation/theme/app_colors.dart';
import 'package:safeword/presentation/widgets/base_scaffold.dart';

class STDTalkDiscussionScreen extends StatefulWidget {
  const STDTalkDiscussionScreen({
    super.key,
    this.currentConfig,
    this.partnerId,
    this.consentMode = 'Complete Consent',
  });

  final ConsentTopicConfig? currentConfig;
  final int? partnerId;
  final String consentMode;

  @override
  State<STDTalkDiscussionScreen> createState() =>
      _STDTalkDiscussionScreenState();
}

class _STDTalkDiscussionScreenState extends State<STDTalkDiscussionScreen> {
  // Testing status
  bool _selfTested = false;
  bool _partnerTested = false;
  DateTime? _selfTestDate;
  DateTime? _partnerTestDate;

  // Test results
  final Map<String, bool> _selfResults = {};
  final Map<String, bool> _partnerResults = {};

  // Discussion topics
  final Map<String, bool> _discussedTopics = {};

  // Common STDs to track
  // ignore: unused_field
  final List<String> _stdTypes = [
    'HIV',
    'Hepatitis B',
    'Hepatitis C',
    'Syphilis',
    'Gonorrhea',
    'Chlamydia',
    'Herpes (HSV)',
    'HPV',
    'Other',
  ];

  // Discussion topics
  final List<String> _topics = [
    'Testing history discussed',
    'Testing frequency agreed',
    'Disclosure responsibilities agreed',
    'Protection methods discussed',
    'Emergency protocol established',
  ];

  @override
  void initState() {
    super.initState();
    _loadExistingConfig();
  }

  void _loadExistingConfig() {
    if (widget.currentConfig != null) {
      final configData = widget.currentConfig!.configData;

      _selfTested = (configData['selfTested'] as bool?) ?? false;
      _partnerTested = (configData['partnerTested'] as bool?) ?? false;

      if (configData['selfTestDate'] != null) {
        _selfTestDate = DateTime.parse(configData['selfTestDate'] as String);
      }
      if (configData['partnerTestDate'] != null) {
        _partnerTestDate = DateTime.parse(
          configData['partnerTestDate'] as String,
        );
      }

      if (configData['selfResults'] != null) {
        _selfResults.addAll(
          Map<String, bool>.from(configData['selfResults'] as Map),
        );
      }
      if (configData['partnerResults'] != null) {
        _partnerResults.addAll(
          Map<String, bool>.from(configData['partnerResults'] as Map),
        );
      }
      if (configData['discussedTopics'] != null) {
        _discussedTopics.addAll(
          Map<String, bool>.from(configData['discussedTopics'] as Map),
        );
      }
    }
  }

  int _calculateScoreContribution() {
    int score = 0;

    // Points for testing status
    if (_selfTested) {
      score += 5;
    }
    if (_partnerTested) {
      score += 5;
    }

    // Points for recent testing (within 3 months)
    if (_selfTestDate != null) {
      final daysSinceTest = DateTime.now().difference(_selfTestDate!).inDays;
      if (daysSinceTest <= 90) {
        score += 5;
      }
    }
    if (_partnerTestDate != null) {
      final daysSinceTest = DateTime.now().difference(_partnerTestDate!).inDays;
      if (daysSinceTest <= 90) {
        score += 5;
      }
    }

    // Points for discussion topics
    final discussedCount = _discussedTopics.values.where((final v) => v).length;
    score += discussedCount * 2;

    return score.clamp(0, 30);
  }

  String _generateSummary() {
    final parts = <String>[];

    if (_selfTested && _partnerTested) {
      parts.add('Both tested');
    } else if (_selfTested) {
      parts.add('Self tested');
    } else if (_partnerTested) {
      parts.add('Partner tested');
    } else {
      parts.add('Not tested');
    }

    final discussedCount = _discussedTopics.values.where((final v) => v).length;
    if (discussedCount > 0) {
      parts.add('$discussedCount topics discussed');
    }

    if (parts.isEmpty) {
      return 'Not completed with partner';
    }

    return parts.join(', ');
  }

  void _saveConfiguration() {
    if (!_selfTested && !_partnerTested) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Please indicate testing status for at least one person',
          ),
          backgroundColor: AppColors.warn,
        ),
      );
      return;
    }

    final config = ConsentTopicConfig(
      topicId: 'std_talk',
      partnerId: widget.partnerId ?? 0,
      configData: {
        'selfTested': _selfTested,
        'partnerTested': _partnerTested,
        'selfTestDate': _selfTestDate?.toIso8601String(),
        'partnerTestDate': _partnerTestDate?.toIso8601String(),
        'selfResults': _selfResults,
        'partnerResults': _partnerResults,
        'discussedTopics': _discussedTopics,
      },
      summary: _generateSummary(),
      completedAt: DateTime.now(),
      scoreContribution: _calculateScoreContribution(),
      version: 1,
      createdAt: widget.currentConfig?.createdAt ?? DateTime.now(),
      updatedAt: DateTime.now(),
      refreshIntervalDays: 90, // Refresh every 3 months
    );

    Navigator.of(context).pop(config);
  }

  Future<void> _selectTestDate(final bool isSelf) async {
    final date = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime.now().subtract(const Duration(days: 365 * 2)),
      lastDate: DateTime.now(),
      helpText: isSelf ? 'Your last test date' : "Partner's last test date",
    );

    if (date != null) {
      setState(() {
        if (isSelf) {
          _selfTestDate = date;
        } else {
          _partnerTestDate = date;
        }
      });
    }
  }

  @override
  Widget build(final BuildContext context) {
    final theme = Theme.of(context);

    return BaseScaffold(
      title: 'STD Discussion',
      canGoBack: true,
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Introduction
            Card(
              color: theme.primaryColor.withValues(alpha: 0.1),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          Icons.health_and_safety,
                          color: theme.primaryColor,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          'Sexual Health Discussion',
                          style: theme.textTheme.titleLarge,
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'This helps track testing status and important discussions about sexual health with your partner.',
                      style: theme.textTheme.bodyMedium,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Medical Records link card
            Card(
              color: AppColors.go.shade50,
              child: InkWell(
                onTap: () => Navigator.pushNamed(context, '/stdDocuments'),
                borderRadius: BorderRadius.circular(12),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      Icon(
                        Icons.folder_open,
                        color: AppColors.go.shade700,
                        size: 32,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Medical Records',
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Upload and manage your STD test documents',
                              style: theme.textTheme.bodySmall,
                            ),
                          ],
                        ),
                      ),
                      Icon(
                        Icons.arrow_forward_ios,
                        color: AppColors.go.shade700,
                        size: 16,
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Testing Status Section
            Text(
              'Testing Status',
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),

            // Self testing
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Checkbox(
                          value: _selfTested,
                          onChanged: (final value) {
                            setState(() {
                              _selfTested = value ?? false;
                              if (!_selfTested) {
                                _selfTestDate = null;
                                _selfResults.clear();
                              }
                            });
                          },
                        ),
                        Text(
                          'I have been tested',
                          style: theme.textTheme.titleMedium,
                        ),
                      ],
                    ),
                    if (_selfTested) ...[
                      const SizedBox(height: 12),
                      InkWell(
                        onTap: () => _selectTestDate(true),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            border: Border.all(color: Colors.grey),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(Icons.calendar_today, size: 20),
                              const SizedBox(width: 8),
                              Text(
                                _selfTestDate != null
                                    ? 'Last tested: ${DateFormat('MMM d, yyyy').format(_selfTestDate!)}'
                                    : 'Select test date',
                                style: theme.textTheme.bodyLarge,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),

            // Partner testing
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Checkbox(
                          value: _partnerTested,
                          onChanged: (final value) {
                            setState(() {
                              _partnerTested = value ?? false;
                              if (!_partnerTested) {
                                _partnerTestDate = null;
                                _partnerResults.clear();
                              }
                            });
                          },
                        ),
                        Text(
                          'Partner has been tested',
                          style: theme.textTheme.titleMedium,
                        ),
                      ],
                    ),
                    if (_partnerTested) ...[
                      const SizedBox(height: 12),
                      InkWell(
                        onTap: () => _selectTestDate(false),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            border: Border.all(color: Colors.grey),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(Icons.calendar_today, size: 20),
                              const SizedBox(width: 8),
                              Text(
                                _partnerTestDate != null
                                    ? 'Last tested: ${DateFormat('MMM d, yyyy').format(_partnerTestDate!)}'
                                    : 'Select test date',
                                style: theme.textTheme.bodyLarge,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Discussion Topics Section
            Text(
              'Discussion Topics',
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              "Check off topics you've discussed with your partner:",
              style: theme.textTheme.bodyMedium,
            ),
            const SizedBox(height: 16),

            ..._topics.map(
              (final topic) => Card(
                margin: const EdgeInsets.only(bottom: 8),
                child: CheckboxListTile(
                  title: Text(topic),
                  value: _discussedTopics[topic] ?? false,
                  onChanged: (final value) {
                    setState(() {
                      _discussedTopics[topic] = value ?? false;
                    });
                  },
                  controlAffinity: ListTileControlAffinity.leading,
                ),
              ),
            ),

            const SizedBox(height: 24),

            // Score display
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: theme.primaryColor.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.stars, color: theme.primaryColor),
                  const SizedBox(width: 8),
                  Text(
                    'Score Contribution: +${_calculateScoreContribution()} pts',
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: theme.primaryColor,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Save button
            SizedBox(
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
                  'Save Discussion',
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
