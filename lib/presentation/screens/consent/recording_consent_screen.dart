// Copyright © 2026 Healthy Consent, Public Benefit Corp. All rights reserved.

import 'package:flutter/material.dart';
import 'package:safeword/models/consent_topic_config.dart';
import 'package:safeword/presentation/theme/app_colors.dart';
import 'package:safeword/presentation/widgets/base_scaffold.dart';

class RecordingConsentScreen extends StatefulWidget {
  const RecordingConsentScreen({
    super.key,
    this.currentConfig,
    this.partnerId,
    this.consentMode = 'Complete Consent',
  });

  final ConsentTopicConfig? currentConfig;
  final int? partnerId;
  final String consentMode;

  @override
  State<RecordingConsentScreen> createState() => _RecordingConsentScreenState();
}

class _RecordingConsentScreenState extends State<RecordingConsentScreen> {
  // Conflict recording settings
  bool _enableConflictRecording = true;
  bool _recordOnYellowScore = true;
  bool _recordOnRedScore = true;
  bool _recordOnSafeword = true;

  // Recording triggers
  bool _recordOnConsentWithdrawal = true;
  bool _recordOnDiscomfortSignal = true;
  bool _recordOnEmergencyButton = true;

  // Recording behavior
  bool _requireNotification = true;
  bool _continueUntilResolution = true;
  int _maxRecordingMinutes = 30;

  // Privacy & storage
  bool _encryptRecordings = true;
  bool _localStorageOnly = true;
  bool _requireBiometricAccess = true;

  // Data retention
  String _retentionPeriod = '90 days';
  bool _autoDelete = false;
  bool _allowExportForLegal = true;

  @override
  void initState() {
    super.initState();
    _loadExistingConfig();
  }

  void _loadExistingConfig() {
    if (widget.currentConfig != null) {
      final configData = widget.currentConfig!.configData;

      // Conflict recording settings
      _enableConflictRecording =
          (configData['enableConflictRecording'] as bool?) ?? true;
      _recordOnYellowScore =
          (configData['recordOnYellowScore'] as bool?) ?? true;
      _recordOnRedScore = (configData['recordOnRedScore'] as bool?) ?? true;
      _recordOnSafeword = (configData['recordOnSafeword'] as bool?) ?? true;

      // Recording triggers
      _recordOnConsentWithdrawal =
          (configData['recordOnConsentWithdrawal'] as bool?) ?? true;
      _recordOnDiscomfortSignal =
          (configData['recordOnDiscomfortSignal'] as bool?) ?? true;
      _recordOnEmergencyButton =
          (configData['recordOnEmergencyButton'] as bool?) ?? true;

      // Recording behavior
      _requireNotification =
          (configData['requireNotification'] as bool?) ?? true;
      _continueUntilResolution =
          (configData['continueUntilResolution'] as bool?) ?? true;
      _maxRecordingMinutes = (configData['maxRecordingMinutes'] as int?) ?? 30;

      // Privacy settings
      _encryptRecordings = (configData['encryptRecordings'] as bool?) ?? true;
      _localStorageOnly = (configData['localStorageOnly'] as bool?) ?? true;
      _requireBiometricAccess =
          (configData['requireBiometricAccess'] as bool?) ?? true;

      // Retention
      _retentionPeriod =
          (configData['retentionPeriod'] as String?) ?? '90 days';
      _autoDelete = (configData['autoDelete'] as bool?) ?? false;
      _allowExportForLegal =
          (configData['allowExportForLegal'] as bool?) ?? true;
    }
  }

  int _calculateScoreContribution() {
    int score = 0;

    // Base points for having conflict recording enabled
    if (_enableConflictRecording) {
      score += 15;
    }

    // Additional points for safety features
    if (_recordOnYellowScore) {
      score += 3;
    }
    if (_recordOnRedScore) {
      score += 5;
    }
    if (_recordOnSafeword) {
      score += 5;
    }
    if (_recordOnConsentWithdrawal) {
      score += 3;
    }
    if (_requireNotification) {
      score += 2;
    }
    if (_encryptRecordings) {
      score += 3;
    }
    if (_requireBiometricAccess) {
      score += 2;
    }
    if (_allowExportForLegal) {
      score += 2;
    }

    return score.clamp(0, 40);
  }

  String _generateSummary() {
    if (!_enableConflictRecording) {
      return 'Conflict recording disabled';
    }

    final triggers = <String>[];

    if (_recordOnYellowScore || _recordOnRedScore) {
      triggers.add('Low consent scores');
    }

    if (_recordOnSafeword) {
      triggers.add('Safeword');
    }

    if (triggers.isEmpty) {
      return 'Conflict recording enabled';
    }

    return 'Records on: ${triggers.join(', ')}';
  }

  void _saveConfiguration() {
    final config = ConsentTopicConfig(
      topicId: 'recording_consent',
      partnerId: widget.partnerId ?? 0,
      configData: {
        // Conflict recording settings
        'enableConflictRecording': _enableConflictRecording,
        'recordOnYellowScore': _recordOnYellowScore,
        'recordOnRedScore': _recordOnRedScore,
        'recordOnSafeword': _recordOnSafeword,
        // Recording triggers
        'recordOnConsentWithdrawal': _recordOnConsentWithdrawal,
        'recordOnDiscomfortSignal': _recordOnDiscomfortSignal,
        'recordOnEmergencyButton': _recordOnEmergencyButton,
        // Recording behavior
        'requireNotification': _requireNotification,
        'continueUntilResolution': _continueUntilResolution,
        'maxRecordingMinutes': _maxRecordingMinutes,
        // Privacy settings
        'encryptRecordings': _encryptRecordings,
        'localStorageOnly': _localStorageOnly,
        'requireBiometricAccess': _requireBiometricAccess,
        // Retention
        'retentionPeriod': _retentionPeriod,
        'autoDelete': _autoDelete,
        'allowExportForLegal': _allowExportForLegal,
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

    return BaseScaffold(
      title: 'Conflict Recording Settings',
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
                        Icon(Icons.mic_external_on, color: theme.primaryColor),
                        const SizedBox(width: 8),
                        Text(
                          'Conflict Recording',
                          style: theme.textTheme.titleLarge,
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'If something goes wrong, Safeword can quietly keep an '
                      'audio record — so the truth of the moment is '
                      'protected, for both of you.',
                      style: theme.textTheme.bodyMedium,
                    ),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: AppColors.warn.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.warning,
                            color: AppColors.warn,
                            size: 20,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'Recording only wakes up during a consent '
                              'conflict (yellow or red scores). The rest of '
                              'your time together is never recorded.',
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: AppColors.warn[700],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: AppColors.go.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: AppColors.go.withValues(alpha: 0.3),
                        ),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.stop_circle,
                            color: AppColors.go,
                            size: 20,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'Conflict recordings AUTOMATICALLY STOP when:\n• Green safeword is spoken\n• Consent session ends\n• Consent is restored',
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: AppColors.go[700],
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Master Switch
            Card(
              child: SwitchListTile(
                title: const Text('Enable Conflict Recording'),
                subtitle: const Text(
                  'Automatically record when consent issues detected',
                ),
                value: _enableConflictRecording,
                onChanged: (final value) {
                  setState(() {
                    _enableConflictRecording = value;
                  });
                },
                secondary: Icon(
                  _enableConflictRecording
                      ? Icons.shield
                      : Icons.shield_outlined,
                  color: _enableConflictRecording ? AppColors.go : Colors.grey,
                ),
              ),
            ),
            const SizedBox(height: 20),

            // Recording Triggers
            _buildSectionHeader(context, Icons.sensors, 'Recording Triggers'),
            Card(
              child: Column(
                children: [
                  CheckboxListTile(
                    title: Row(
                      children: [
                        Container(
                          width: 20,
                          height: 20,
                          decoration: BoxDecoration(
                            color: Colors.yellow,
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ),
                        const SizedBox(width: 8),
                        const Text('Yellow Score (Caution)'),
                      ],
                    ),
                    subtitle: const Text(
                      'Record when consent score drops to yellow',
                    ),
                    value: _recordOnYellowScore,
                    onChanged: _enableConflictRecording
                        ? (final value) {
                            setState(
                              () => _recordOnYellowScore = value ?? false,
                            );
                          }
                        : null,
                  ),
                  const Divider(height: 1),
                  CheckboxListTile(
                    title: Row(
                      children: [
                        Container(
                          width: 20,
                          height: 20,
                          decoration: BoxDecoration(
                            color: AppColors.stop,
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ),
                        const SizedBox(width: 8),
                        const Text('Red Score (Stop)'),
                      ],
                    ),
                    subtitle: const Text(
                      'Record when consent score drops to red',
                    ),
                    value: _recordOnRedScore,
                    onChanged: _enableConflictRecording
                        ? (final value) {
                            setState(() => _recordOnRedScore = value ?? false);
                          }
                        : null,
                  ),
                  const Divider(height: 1),
                  CheckboxListTile(
                    title: const Text('Safeword Detected'),
                    subtitle: const Text('Record when safeword is spoken'),
                    value: _recordOnSafeword,
                    onChanged: _enableConflictRecording
                        ? (final value) {
                            setState(() => _recordOnSafeword = value ?? false);
                          }
                        : null,
                  ),
                  const Divider(height: 1),
                  CheckboxListTile(
                    title: const Text('Consent Withdrawal'),
                    subtitle: const Text('Record when "no" or "stop" detected'),
                    value: _recordOnConsentWithdrawal,
                    onChanged: _enableConflictRecording
                        ? (final value) {
                            setState(
                              () => _recordOnConsentWithdrawal = value ?? false,
                            );
                          }
                        : null,
                  ),
                  const Divider(height: 1),
                  CheckboxListTile(
                    title: const Text('Discomfort Signal'),
                    subtitle: const Text(
                      'Record on distress sounds or keywords',
                    ),
                    value: _recordOnDiscomfortSignal,
                    onChanged: _enableConflictRecording
                        ? (final value) {
                            setState(
                              () => _recordOnDiscomfortSignal = value ?? false,
                            );
                          }
                        : null,
                  ),
                  const Divider(height: 1),
                  CheckboxListTile(
                    title: const Text('Emergency Button'),
                    subtitle: const Text(
                      'Record when emergency button pressed',
                    ),
                    value: _recordOnEmergencyButton,
                    onChanged: _enableConflictRecording
                        ? (final value) {
                            setState(
                              () => _recordOnEmergencyButton = value ?? false,
                            );
                          }
                        : null,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Recording Behavior
            _buildSectionHeader(context, Icons.settings, 'Recording Behavior'),
            Card(
              child: Column(
                children: [
                  SwitchListTile(
                    title: const Text('Show Notification'),
                    subtitle: const Text(
                      'Display notification when recording active',
                    ),
                    value: _requireNotification,
                    onChanged: _enableConflictRecording
                        ? (final value) {
                            setState(() => _requireNotification = value);
                          }
                        : null,
                  ),
                  const Divider(height: 1),
                  SwitchListTile(
                    title: const Text('Continue Until Resolution'),
                    subtitle: const Text(
                      'Keep recording until consent restored or session ends',
                    ),
                    value: _continueUntilResolution,
                    onChanged: _enableConflictRecording
                        ? (final value) {
                            setState(() => _continueUntilResolution = value);
                          }
                        : null,
                  ),
                  const Divider(height: 1),
                  ListTile(
                    title: const Text('Maximum Recording Duration'),
                    subtitle: Text('Stop after $_maxRecordingMinutes minutes'),
                    trailing: DropdownButton<int>(
                      value: _maxRecordingMinutes,
                      items: const [
                        DropdownMenuItem(value: 10, child: Text('10 min')),
                        DropdownMenuItem(value: 20, child: Text('20 min')),
                        DropdownMenuItem(value: 30, child: Text('30 min')),
                        DropdownMenuItem(value: 60, child: Text('60 min')),
                      ],
                      onChanged: _enableConflictRecording
                          ? (final value) {
                              setState(() => _maxRecordingMinutes = value!);
                            }
                          : null,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Privacy & Security
            _buildSectionHeader(context, Icons.lock, 'Privacy & Security'),
            Card(
              child: Column(
                children: [
                  SwitchListTile(
                    title: const Text('Encrypt Recordings'),
                    subtitle: const Text('Use end-to-end encryption'),
                    value: _encryptRecordings,
                    onChanged: (final value) {
                      setState(() => _encryptRecordings = value);
                    },
                    secondary: const Icon(Icons.lock, color: AppColors.go),
                  ),
                  const Divider(height: 1),
                  SwitchListTile(
                    title: const Text('Local Storage Only'),
                    subtitle: const Text('Never upload to cloud'),
                    value: _localStorageOnly,
                    onChanged: (final value) {
                      setState(() => _localStorageOnly = value);
                    },
                    secondary: const Icon(
                      Icons.phone_android,
                      color: Colors.blue,
                    ),
                  ),
                  const Divider(height: 1),
                  SwitchListTile(
                    title: const Text('Biometric Lock'),
                    subtitle: const Text(
                      'Require biometrics to access recordings',
                    ),
                    value: _requireBiometricAccess,
                    onChanged: (final value) {
                      setState(() => _requireBiometricAccess = value);
                    },
                    secondary: const Icon(
                      Icons.fingerprint,
                      color: AppColors.brand,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Legal & Retention
            _buildSectionHeader(context, Icons.gavel, 'Legal & Retention'),
            Card(
              child: Column(
                children: [
                  ListTile(
                    title: const Text('Retention Period'),
                    subtitle: Text('Keep recordings for $_retentionPeriod'),
                    trailing: DropdownButton<String>(
                      value: _retentionPeriod,
                      items: const [
                        DropdownMenuItem(
                          value: '30 days',
                          child: Text('30 days'),
                        ),
                        DropdownMenuItem(
                          value: '90 days',
                          child: Text('90 days'),
                        ),
                        DropdownMenuItem(
                          value: '6 months',
                          child: Text('6 months'),
                        ),
                        DropdownMenuItem(
                          value: '1 year',
                          child: Text('1 year'),
                        ),
                        DropdownMenuItem(
                          value: '3 years',
                          child: Text('3 years'),
                        ),
                      ],
                      onChanged: (final value) {
                        setState(() => _retentionPeriod = value!);
                      },
                    ),
                  ),
                  const Divider(height: 1),
                  SwitchListTile(
                    title: const Text('Auto-Delete'),
                    subtitle: const Text(
                      'Automatically delete after retention period',
                    ),
                    value: _autoDelete,
                    onChanged: (final value) {
                      setState(() => _autoDelete = value);
                    },
                  ),
                  const Divider(height: 1),
                  SwitchListTile(
                    title: const Text('Legal Export'),
                    subtitle: const Text('Allow export for legal proceedings'),
                    value: _allowExportForLegal,
                    onChanged: (final value) {
                      setState(() => _allowExportForLegal = value);
                    },
                    secondary: const Icon(
                      Icons.file_download,
                      color: AppColors.warn,
                    ),
                  ),
                ],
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
                  'Save Recording Settings',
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

  Widget _buildSectionHeader(
    final BuildContext context,
    final IconData icon,
    final String title,
  ) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: Row(
      children: [
        Icon(icon, size: 20, color: Theme.of(context).primaryColor),
        const SizedBox(width: 8),
        Text(
          title,
          style: Theme.of(
            context,
          ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
        ),
      ],
    ),
  );
}
