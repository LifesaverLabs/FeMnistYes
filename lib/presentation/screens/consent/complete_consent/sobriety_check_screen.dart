// Copyright © 2026 Healthy Consent, Public Benefit Corp. All rights reserved.

// Flutter imports:
import 'package:flutter/material.dart';

// Project imports:
import 'package:safeword/presentation/theme/app_colors.dart';
import 'package:safeword/presentation/widgets/base_scaffold.dart';
import 'package:safeword/presentation/widgets/consent_flow_progress.dart';
import 'package:safeword/service/biometric_pin_authentication.dart';

class _ConsentItem {
  _ConsentItem(this.text);
  final String text;
  bool checked = false;
}

class SobrietyCheckScreen extends StatefulWidget {
  const SobrietyCheckScreen({
    required this.consentMode,
    required this.practiceMode,
    super.key,
  });

  final String consentMode;
  final bool practiceMode;

  @override
  State<SobrietyCheckScreen> createState() => _SobrietyCheckScreenState();
}

class _SobrietyCheckScreenState extends State<SobrietyCheckScreen> {
  void _callEmergencyServices() {
    // TODO(dmc): Implement actual emergency call logic, e.g., launch dialer or show dialog.
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Emergency services have been contacted.'),
        backgroundColor: AppColors.stop,
      ),
    );
  }

  late String consentMode;
  late bool practiceMode;

  final List<String> _intoxicationLevels = [
    'Sober and certain',
    'Slightly tipsy/buzzed',
    'Moderately intoxicated',
    'Highly intoxicated',
  ];
  String? _selectedIntoxication;

  @override
  void initState() {
    consentMode = widget.consentMode;
    practiceMode = widget.practiceMode;
    super.initState();
  }

  final List<_ConsentItem> _items = [
    _ConsentItem("I'm certain I'm sober enough to consent."),
    _ConsentItem("I swear I won't go any farther than my partner wishes."),
  ];

  bool get _allChecked => _items.every((final item) => item.checked);

  bool get _isHighlyIntoxicated =>
      _selectedIntoxication == 'Highly intoxicated';

  bool get _intoxicationRequiresWarning =>
      _selectedIntoxication == 'Moderately intoxicated' || _isHighlyIntoxicated;

  bool get _canContinue =>
      _allChecked && _selectedIntoxication != null && !_isHighlyIntoxicated;

  void _checkAllItems() {
    setState(() {
      for (final item in _items) {
        item.checked = true;
      }
    });
  }

  void _onCheckboxChanged(final int index, final bool? value) {
    setState(() {
      _items[index].checked = value ?? false;
    });
  }

  void _showOverrideDialog(final BuildContext callerContext) {
    showDialog<void>(
      context: context, // Use the widget's context instead
      builder: (final dialogContext) => AlertDialog(
        title: const Text('Consent Warning'),
        content: const Text(
          "We're not sure if it's even legal for you to consent when moderately intoxicated. Do you want to have sex anyway? "
          "This could be reclassified as an sexual assault or a rape now or later if you do. It's very risky.",
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Cancel'),
          ),
          TextButton(
            style: TextButton.styleFrom(
              backgroundColor: AppColors.stop,
              foregroundColor: Colors.white,
            ),
            onPressed: () async {
              if (!mounted) {
                return;
              }
              // Store context-dependent operations before async
              final scaffoldMessenger = ScaffoldMessenger.of(context);
              final navigator = Navigator.of(context);

              final success = await authenticateUser(callerContext);

              if (!mounted) {
                return;
              }

              final message = success
                  ? 'Authenticated.'
                  : 'Authentication failed. Consent not given.';

              if (success) {
                if (dialogContext.mounted) {
                  Navigator.of(dialogContext).pop();
                }

                if (!mounted) {
                  return;
                }
                // Show the warning snackbar for apeOverride
                scaffoldMessenger.showSnackBar(
                  const SnackBar(
                    content: Text(
                      'We logged a risky sexual assault override. Please be very careful. Use your safewords.',
                    ),
                  ),
                );

                // Navigate using stored navigator
                await navigator.pushNamed(
                  '/stdTalk',
                  arguments: {
                    'consentMode': consentMode,
                    'practiceMode': practiceMode,
                    'partner1Name': 'Adam',
                    'partner2Name': 'Eve',
                    'partner1TestedAgo': '3 months ago',
                    'partner2TestedAgo': '5 days ago',
                    'partner1Evidence': 'Self-reported',
                    'partner2Evidence': 'Verified from Medical Records',
                  },
                );
              } else {
                if (dialogContext.mounted) {
                  ScaffoldMessenger.of(
                    dialogContext,
                  ).showSnackBar(SnackBar(content: Text(message)));
                }
              }
            },
            child: const Text('Consent Anyway'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(final BuildContext context) {
    final Color buttonColor = _allChecked ? AppColors.go : Colors.grey.shade400;
    final theme = Theme.of(context);

    return BaseScaffold(
      title: 'Complete Consent',
      canGoBack: true,
      body: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [Colors.blue.shade50, AppColors.brand.shade50],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Column(
          children: [
            const SizedBox(height: 12),
            ConsentFlowProgress(
              consentMode: consentMode,
              step: ConsentFlowStep.sobriety,
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.verified_user_rounded,
                  color: Colors.blue.shade700,
                  size: 36,
                ),
                const SizedBox(width: 12),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Consent Capacity',
                      style: theme.textTheme.headlineMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      'Be totally honest',
                      style: theme.textTheme.bodyLarge?.copyWith(
                        color: Colors.black,
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 10),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Current intoxication level',
                    style: theme.textTheme.bodyLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 6),
                  DropdownButtonFormField<String>(
                    initialValue: _selectedIntoxication,
                    decoration: InputDecoration(
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                      filled: true,
                      fillColor: Colors.white,
                    ),
                    items: _intoxicationLevels
                        .map(
                          (final level) => DropdownMenuItem(
                            value: level,
                            child: Text(level),
                          ),
                        )
                        .toList(),
                    onChanged: (final value) {
                      setState(() {
                        _selectedIntoxication = value;
                      });
                    },
                  ),
                  if (_selectedIntoxication != null &&
                      _intoxicationRequiresWarning)
                    Padding(
                      padding: const EdgeInsets.only(top: 10),
                      child: Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: AppColors.stop.shade100,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: AppColors.stop.shade400,
                            width: 1.5,
                          ),
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Icon(
                              Icons.warning_amber_rounded,
                              color: AppColors.stop.shade700,
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                'Warning: Legal consent is not possible if you are too intoxicated. Proceeding may constitute sexual assault or rape.',
                                style: TextStyle(
                                  color: AppColors.stop.shade800,
                                  fontWeight: FontWeight.bold,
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
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Align(
                alignment: Alignment.centerRight,
                child: OutlinedButton.icon(
                  onPressed: _checkAllItems,
                  icon: const Icon(
                    Icons.checklist_rounded,
                    color: AppColors.go,
                  ),
                  label: const Text('Check All After Reading'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.go.shade700,
                    side: BorderSide(color: AppColors.go.shade200),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(24),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 10),
            Expanded(
              child: ListView.separated(
                padding: const EdgeInsets.symmetric(
                  horizontal: 18,
                  vertical: 10,
                ),
                itemCount: _items.length,
                separatorBuilder: (final context, final index) =>
                    const SizedBox(height: 12),
                itemBuilder: (final context, final index) => Card(
                  elevation: 2,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: CheckboxListTile(
                    title: Text(
                      _items[index].text,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    value: _items[index].checked,
                    onChanged: (final value) =>
                        _onCheckboxChanged(index, value),
                    activeColor: Colors.blue.shade600,
                    controlAffinity: ListTileControlAffinity.leading,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 18,
                      vertical: 6,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(18),
                    ),
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(18),
              child: Builder(
                builder: (final localContext) => Column(
                  children: [
                    SizedBox(
                      width: double.infinity,
                      height: 54,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: buttonColor,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(28),
                          ),
                          textStyle: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                          elevation: _allChecked ? 4 : 0,
                        ),
                        onPressed: (!_canContinue || _isHighlyIntoxicated)
                            ? null
                            : () async {
                                if (_intoxicationRequiresWarning) {
                                  _showOverrideDialog(context);
                                  return;
                                }
                                if (_canContinue) {
                                  if (!mounted) {
                                    return;
                                  }
                                  // Store navigator before async operation
                                  final navigator = Navigator.of(context);

                                  final success = await authenticateUser(
                                    context,
                                  );
                                  if (!mounted) {
                                    return;
                                  }
                                  if (success) {
                                    // Since apeOverride is false here, no snackbar is shown
                                    // Navigate directly using stored navigator
                                    await navigator.pushNamed(
                                      '/stdTalk',
                                      arguments: {
                                        'consentMode': consentMode,
                                        'practiceMode': practiceMode,
                                        'partner1Name': 'Adam',
                                        'partner2Name': 'Eve',
                                        'partner1TestedAgo': '3 months ago',
                                        'partner2TestedAgo': '5 days ago',
                                        'partner1Evidence': 'Self-reported',
                                        'partner2Evidence':
                                            'Verified from Medical Records',
                                      },
                                    );
                                  }
                                }
                              },
                        child: _intoxicationRequiresWarning
                            ? const Text('Override Cautiously')
                            : const Text('Continue'),
                      ),
                    ),
                    if (_isHighlyIntoxicated)
                      Padding(
                        padding: const EdgeInsets.only(top: 16),
                        child: SizedBox(
                          width: double.infinity,
                          height: 54,
                          child: ElevatedButton.icon(
                            icon: const Icon(
                              Icons.local_hospital,
                              color: Colors.white,
                            ),
                            label: const Text(
                              'Call Emergency Services',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.stop.shade700,
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(28),
                              ),
                              textStyle: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                              elevation: 6,
                            ),
                            onPressed: _callEmergencyServices,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }
}
