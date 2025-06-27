// Copyright © 2025 Healthy Consent, Public Benefit Corp. All rights reserved.

import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:local_auth/local_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:steadyyes/presentation/screens/consent/severity_screen.dart';
import 'package:steadyyes/presentation/widgets/base_scaffold.dart';
import 'package:steadyyes/service/afternoon_after_service.dart';

class AfternoonAfterScreen extends StatefulWidget {

  const AfternoonAfterScreen({
    required this.consentSessionId, required this.eventEndTime, required this.finalEventScore, super.key,
  });
  final String consentSessionId;
  final DateTime eventEndTime;
  final int finalEventScore;

  /// Use this in your route table: '/afternoonafter': (context) => AfternoonAfterScreen.fromRoute(context)
  static Widget routeBuilder(final BuildContext context) =>
      AfternoonAfterScreen.fromRoute(context);

  /// Factory to build from ModalRoute arguments
  static AfternoonAfterScreen fromRoute(final BuildContext context) {
    final args =
        ModalRoute.of(context)!.settings.arguments! as Map<String, dynamic>;

    // Robustly parse eventEndTime
    late final DateTime eventEndTime;
    final eventEndTimeRaw = args['eventEndTime'];
    if (eventEndTimeRaw is DateTime) {
      eventEndTime = eventEndTimeRaw;
    } else if (eventEndTimeRaw is String) {
      eventEndTime = DateTime.parse(eventEndTimeRaw);
    } else {
      throw Exception('eventEndTime is not a DateTime or String');
    }

    return AfternoonAfterScreen(
      consentSessionId: args['consentSessionId'] as String,
      eventEndTime: eventEndTime,
      finalEventScore: args['finalEventScore'] as int,
    );
  }

  @override
  State<AfternoonAfterScreen> createState() => _AfternoonAfterScreenState();
}

class _AfternoonAfterScreenState extends State<AfternoonAfterScreen> {
  // Form controllers
  final _formKey = GlobalKey<FormState>();
  int _consentStrengthRating = 8; // Default value
  bool _feltPressured = false;
  bool _feltRespected = true;
  bool _wouldRepeat = true;
  String _additionalComments = '';
  bool _isSubmitting = false;

  // Controller for text field
  final TextEditingController _commentsController = TextEditingController();

  // Helper method to get color based on rating
  Color _getColorForRating(final int rating) {
    if (rating >= 8) return Colors.green;
    if (rating >= 6) return Colors.amber;
    if (rating >= 4) return Colors.orange;
    return Colors.red;
  }

  // Helper method to get description based on rating
  String _getRatingDescription(final int rating) {
    if (rating >= 8) return 'Strong consent was present';
    if (rating >= 6) return 'Consent was present but could be improved';
    if (rating >= 4) return 'Consent was questionable';
    return 'Consent was weak or absent';
  }

  @override
  void dispose() {
    _commentsController.dispose();
    super.dispose();
  }

  Future<void> _submitForm() async {
    setState(() {
      _isSubmitting = true;
    });

    // Biometric authentication
    final localAuth = LocalAuthentication();
    bool didAuthenticate = false;
    try {
      didAuthenticate = await localAuth.authenticate(
        localizedReason: 'Please authenticate to submit your consent check-in',
        options: const AuthenticationOptions(
          biometricOnly: true,
        ),
      );
    } catch (e) {
      setState(() {
        _isSubmitting = false;
      });
      // Ensure the widget is still mounted before showing the SnackBar
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Biometric authentication error: $e')),
      );
      return;
    }
    if (!didAuthenticate) {
      setState(() {
        _isSubmitting = false;
      });
      // Ensure the widget is still mounted before showing the SnackBar
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Biometric authentication failed. Submission cancelled.',
          ),
        ),
      );
      return;
    }

    if (_formKey.currentState!.validate()) {
      // Save form data
      _formKey.currentState!.save();

      // Create afternoon after report data
      final reportData = {
        'consentSessionId': widget.consentSessionId,
        'eventEndTime': widget.eventEndTime.toIso8601String(),
        'finalEventScore': widget.finalEventScore,
        'consentStrengthRating': _consentStrengthRating,
        'feltPressured': _feltPressured,
        'feltRespected': _feltRespected,
        'wouldRepeat': _wouldRepeat,
        'additionalComments': _additionalComments,
        'submissionTime': DateTime.now().toIso8601String(),
      };

      try {
        // Save report data using SharedPreferences for now
        // In a production app, this would be saved to a database
        final prefs = await SharedPreferences.getInstance();

        // Save the report data as a JSON string
        final reportKey =
            'report_${widget.consentSessionId}_${DateTime.now().millisecondsSinceEpoch}';
        await prefs.setString(reportKey, jsonEncode(reportData));

        // Add to the list of submitted reports
        final reportsList = prefs.getStringList('submitted_reports') ?? [];
        reportsList.add(reportKey);
        await prefs.setStringList('submitted_reports', reportsList);

        // Mark the check-in as completed
        final afternoonAfterService = AfternoonAfterService();
        await afternoonAfterService.markCheckInCompleted();

        // Show SeverityScreen if violation criteria met, else show success dialog
        setState(() {
          _isSubmitting = false;
        });
        // Ensure the widget is still mounted before navigating or showing dialog
        if (!mounted) return;
        if (_consentStrengthRating <= 5 || _feltPressured || !_feltRespected) {
          Future.microtask(() {
            // Ensure the widget is still mounted before navigating
            if (mounted) {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (final context) =>
                      SeverityScreen(consentSessionId: widget.consentSessionId),
                ),
              );
            }
          });
        } else {
          Future.microtask(() {
            // Ensure the widget is still mounted before showing dialog
            if (mounted) {
              _showSuccessDialog();
            }
          });
        }
      } catch (e) {
        // Handle error
        setState(() {
          _isSubmitting = false;
        });
        // Ensure the widget is still mounted before showing the SnackBar
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error submitting feedback: $e')),
        );
      }
    }
  }

  void _showSuccessDialog() {
    // Ensure the widget is still mounted before showing the dialog
    if (!mounted) return;
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (final BuildContext context) => AlertDialog(
          title: const Text('Thank You'),
          content: const Text(
            "Your consent check-in has been submitted. You're helping build a much happier, healthier, and safer consent culture.",
          ),
          actions: <Widget>[
            TextButton(
              child: const Text('Return to Home'),
              onPressed: () {
                // No direct await before this, but good practice if context could become stale.
                // However, the primary check is before showDialog.
                // If Navigator.of(context) itself was after an await, it would need a check.
                // Here, it's within a synchronous callback of a dialog displayed when mounted.
                Navigator.of(
                  context,
                ).pushNamedAndRemoveUntil('/root', (final route) => false);
              },
            ),
          ],
        ),
    );
  }

  @override
  Widget build(final BuildContext context) => BaseScaffold(
      title: 'Afternoon After Check-In',
      canGoBack: false,
      body: Stack(
        children: [
          SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Header card with gradient background
                  Card(
                    elevation: 3,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            const Color(
                              0xFF6200EE,
                            ).withAlpha((0.8 * 255).toInt()),
                            const Color(
                              0xFF6200EE,
                            ).withAlpha((0.6 * 255).toInt()),
                          ],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Row(
                            children: [
                              Icon(
                                Icons.check_circle,
                                color: Colors.white,
                                size: 24,
                              ),
                              SizedBox(width: 8),
                              Text(
                                'Consent Check-In',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          const Text(
                            'Your feedback helps ensure healthy consent practices. Please take a moment to reflect on your experience.',
                            style: TextStyle(color: Colors.white, fontSize: 14),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Session Date: ${DateFormat('MMM dd, yyyy').format(widget.eventEndTime)}',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 24),

                  // Consent strength rating
                  const Text(
                    'How would you rate the strength of consent in this experience?',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  Card(
                    elevation: 2,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                '1',
                                style: TextStyle(fontWeight: FontWeight.bold),
                              ),
                              Text(
                                '10',
                                style: TextStyle(fontWeight: FontWeight.bold),
                              ),
                            ],
                          ),
                          Slider(
                            value: _consentStrengthRating.toDouble(),
                            min: 1,
                            max: 10,
                            divisions: 9,
                            activeColor: _getColorForRating(
                              _consentStrengthRating,
                            ),
                            label: _consentStrengthRating.toString(),
                            onChanged: (final value) {
                              setState(() {
                                _consentStrengthRating = value.round();
                              });
                            },
                          ),
                          LinearProgressIndicator(
                            value: _consentStrengthRating / 10,
                            backgroundColor: Colors.grey[200],
                            valueColor: AlwaysStoppedAnimation<Color>(
                              _getColorForRating(_consentStrengthRating),
                            ),
                            minHeight: 10,
                            borderRadius: BorderRadius.circular(5),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            _getRatingDescription(_consentStrengthRating),
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: _getColorForRating(_consentStrengthRating),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 24),

                  // Yes/No questions
                  const Text(
                    'Please answer the following questions:',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 16),

                  // Did you feel pressured?
                  _buildYesNoQuestion(
                    'Did you feel pressured at any point during the experience?',
                    _feltPressured,
                    (final value) {
                      setState(() {
                        _feltPressured = value ?? false;
                      });
                    },
                  ),

                  const SizedBox(height: 16),

                  // Did you feel respected?
                  _buildYesNoQuestion(
                    'Did you feel your boundaries were respected?',
                    _feltRespected,
                    (final value) {
                      setState(() {
                        _feltRespected = value ?? true;
                      });
                    },
                  ),

                  const SizedBox(height: 16),

                  // Would you repeat?
                  _buildYesNoQuestion(
                    'Would you be comfortable repeating this experience?',
                    _wouldRepeat,
                    (final value) {
                      setState(() {
                        _wouldRepeat = value ?? true;
                      });
                    },
                  ),

                  const SizedBox(height: 24),

                  // Additional comments
                  Card(
                    elevation: 2,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Additional Comments',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 12),
                          TextFormField(
                            controller: _commentsController,
                            maxLines: 4,
                            decoration: InputDecoration(
                              hintText:
                                  'Share any additional thoughts about your experience...',
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                              filled: true,
                              fillColor: Colors.grey[50],
                            ),
                            onChanged: (final value) {
                              _additionalComments = value;
                            },
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 32),

                  // Submit button
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      onPressed: _isSubmitting ? null : _submitForm,
                      child: _isSubmitting
                          ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                valueColor: AlwaysStoppedAnimation<Color>(
                                  Colors.white,
                                ),
                              ),
                            )
                          : const Text(
                              'Submit Feedback',
                              style: TextStyle(fontSize: 16),
                            ),
                    ),
                  ),

                  const SizedBox(height: 16),

                  // Skip button
                  Center(
                    child: TextButton(
                      onPressed: () {
                        if (!mounted) return;
                        showDialog<void>(
                          context: context,
                          builder: (final dialogContext) => AlertDialog(
                              title: const Text('Skip Check-In?'),
                              content: const Text(
                                'Are you sure you want to skip this check-in? Your feedback helps improve consent practices.',
                              ),
                              actions: [
                                TextButton(
                                  child: const Text('Cancel'),
                                  onPressed: () {
                                    Navigator.of(dialogContext).pop();
                                  },
                                ),
                                ElevatedButton(
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.red.shade400,
                                    foregroundColor: Colors.white,
                                  ),
                                  child: const Text('Skip'),
                                  onPressed: () async {
                                    // Mark the check-in as completed even when skipped
                                    // Assuming markCheckInCompleted might be async in the future or involves async ops
                                    await AfternoonAfterService()
                                        .markCheckInCompleted();
                                    // Use dialogContext directly without mounted check since it's from the dialog
                                    if (dialogContext.mounted) {
                                      Navigator.of(
                                        dialogContext,
                                      ).pushNamedAndRemoveUntil(
                                        '/root',
                                        (final route) => false,
                                      );
                                    }
                                  },
                                ),
                              ],
                            ),
                        );
                      },
                      child: const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.skip_next, color: Colors.grey),
                          SizedBox(width: 8),
                          Text(
                            'Skip this check-in',
                            style: TextStyle(color: Colors.grey),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );

  Widget _buildYesNoQuestion(
    final String question,
    final bool value,
    final ValueChanged<bool?> onChanged,
  ) => Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              question,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: InkWell(
                    onTap: () => onChanged(true),
                    borderRadius: BorderRadius.circular(8),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      decoration: BoxDecoration(
                        color: value
                            ? Colors.green.withAlpha((0.2 * 255).toInt())
                            : Colors.grey.withAlpha((0.1 * 255).toInt()),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: value
                              ? Colors.green
                              : Colors.grey.withAlpha((0.3 * 255).toInt()),
                          width: 2,
                        ),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.check_circle,
                            color: value
                                ? Colors.green
                                : Colors.grey.withAlpha((0.5 * 255).toInt()),
                            size: 20,
                          ),
                          const SizedBox(width: 8),
                          const Text(
                            'Yes',
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: InkWell(
                    onTap: () => onChanged(false),
                    borderRadius: BorderRadius.circular(8),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      decoration: BoxDecoration(
                        color: !value
                            ? Colors.red.withAlpha((0.2 * 255).toInt())
                            : Colors.grey.withAlpha((0.1 * 255).toInt()),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: !value
                              ? Colors.red
                              : Colors.grey.withAlpha((0.3 * 255).toInt()),
                          width: 2,
                        ),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.cancel,
                            color: !value
                                ? Colors.red
                                : Colors.grey.withAlpha((0.5 * 255).toInt()),
                            size: 20,
                          ),
                          const SizedBox(width: 8),
                          const Text(
                            'No',
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
}
