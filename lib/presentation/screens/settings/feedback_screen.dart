// Copyright © 2025 Lifesaver Labs Public Benefit Corporation. All rights reserved.

// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:device_info_plus/device_info_plus.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:url_launcher/url_launcher.dart';

// ignore_for_file: deprecated_member_use

/// A screen for users to send feedback, bug reports, feature requests,
/// or any other comments to the Safeword team.
class FeedbackScreen extends StatefulWidget {
  const FeedbackScreen({super.key});

  @override
  State<FeedbackScreen> createState() => _FeedbackScreenState();
}

class _FeedbackScreenState extends State<FeedbackScreen> {
  final TextEditingController _feedbackController = TextEditingController();
  String _selectedCategory = 'General Feedback';
  bool _includeDeviceInfo = true;
  bool _isSending = false;

  static const List<String> _categories = [
    'General Feedback',
    'Bug Report',
    'Feature Request',
    'Painful Experience',
    'Compliment',
    'Criticism',
    'Question',
    'Other',
  ];

  static const String _feedbackEmail = 'team@lifesaverlabs.org';
  static const String _githubUrl = 'https://github.com/LifesaverLabs/safeword';

  @override
  void dispose() {
    _feedbackController.dispose();
    super.dispose();
  }

  Future<String> _getDeviceInfo() async {
    try {
      final deviceInfo = DeviceInfoPlugin();
      final packageInfo = await PackageInfo.fromPlatform();

      final StringBuffer info = StringBuffer();
      info.writeln('\n\n---');
      info.writeln('App Version: ${packageInfo.version} (${packageInfo.buildNumber})');

      final iosInfo = await deviceInfo.iosInfo;
      info.writeln('Device: ${iosInfo.model}');
      info.writeln('iOS Version: ${iosInfo.systemVersion}');
      info.writeln('Device Name: ${iosInfo.name}');

      return info.toString();
    } catch (e) {
      try {
        final deviceInfo = DeviceInfoPlugin();
        final packageInfo = await PackageInfo.fromPlatform();

        final StringBuffer info = StringBuffer();
        info.writeln('\n\n---');
        info.writeln('App Version: ${packageInfo.version} (${packageInfo.buildNumber})');

        final androidInfo = await deviceInfo.androidInfo;
        info.writeln('Device: ${androidInfo.model}');
        info.writeln('Android Version: ${androidInfo.version.release}');
        info.writeln('Manufacturer: ${androidInfo.manufacturer}');

        return info.toString();
      } catch (e2) {
        return '\n\n---\nDevice info unavailable';
      }
    }
  }

  Future<void> _sendFeedback() async {
    if (_feedbackController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter your feedback before sending.'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    setState(() {
      _isSending = true;
    });

    try {
      String body = _feedbackController.text;

      if (_includeDeviceInfo) {
        body += await _getDeviceInfo();
      }

      final subject = Uri.encodeComponent('Safeword Feedback: $_selectedCategory');
      final encodedBody = Uri.encodeComponent(body);

      final mailtoUri = Uri.parse(
        'mailto:$_feedbackEmail?subject=$subject&body=$encodedBody',
      );

      if (await canLaunchUrl(mailtoUri)) {
        await launchUrl(mailtoUri);

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Opening email client...'),
              backgroundColor: Colors.green,
            ),
          );
        }
      } else {
        if (mounted) {
          _showEmailFallbackDialog();
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isSending = false;
        });
      }
    }
  }

  Future<void> _openGitHub() async {
    final uri = Uri.parse(_githubUrl);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  void _showEmailFallbackDialog() {
    showDialog<void>(
      context: context,
      builder: (final context) => AlertDialog(
        title: const Text('Email Not Available'),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Unable to open email client. Please send your feedback manually to:',
            ),
            SizedBox(height: 16),
            SelectableText(
              _feedbackEmail,
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: Colors.blue,
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(final BuildContext context) => Scaffold(
        appBar: AppBar(
          title: const Text('Send Feedback'),
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header message
              Card(
                color: Colors.blue.shade50,
                child: const Padding(
                  padding: EdgeInsets.all(16),
                  child: Row(
                    children: [
                      Icon(Icons.favorite, color: Colors.pink, size: 32),
                      SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          "We genuinely value your feedback! Whether it's a bug, "
                          'a feature idea, a painful experience, or just a thought '
                          'you want to share — we want to hear from you.',
                          style: TextStyle(fontSize: 14),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // Category selector
              const Text(
                'What kind of feedback is this?',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              DropdownButtonFormField<String>(
                value: _selectedCategory,
                decoration: const InputDecoration(
                  border: OutlineInputBorder(),
                  contentPadding: EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                ),
                items: _categories.map((final category) {
                  IconData icon;
                  switch (category) {
                    case 'Bug Report':
                      icon = Icons.bug_report;
                    case 'Feature Request':
                      icon = Icons.lightbulb;
                    case 'Painful Experience':
                      icon = Icons.healing;
                    case 'Compliment':
                      icon = Icons.thumb_up;
                    case 'Criticism':
                      icon = Icons.feedback;
                    case 'Question':
                      icon = Icons.help;
                    case 'Other':
                      icon = Icons.more_horiz;
                    default:
                      icon = Icons.chat;
                  }
                  return DropdownMenuItem<String>(
                    value: category,
                    child: Row(
                      children: [
                        Icon(icon, size: 20),
                        const SizedBox(width: 12),
                        Text(category),
                      ],
                    ),
                  );
                }).toList(),
                onChanged: (final value) {
                  if (value != null) {
                    setState(() {
                      _selectedCategory = value;
                    });
                  }
                },
              ),
              const SizedBox(height: 24),

              // Feedback text field
              const Text(
                'Your feedback',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: _feedbackController,
                maxLines: 8,
                decoration: InputDecoration(
                  hintText: _getHintText(),
                  border: const OutlineInputBorder(),
                  alignLabelWithHint: true,
                ),
              ),
              const SizedBox(height: 16),

              // Device info toggle
              CheckboxListTile(
                value: _includeDeviceInfo,
                onChanged: (final value) {
                  setState(() {
                    _includeDeviceInfo = value ?? true;
                  });
                },
                title: const Text('Include device information'),
                subtitle: const Text(
                  'Helps us diagnose issues (app version, device model)',
                ),
                controlAffinity: ListTileControlAffinity.leading,
                contentPadding: EdgeInsets.zero,
              ),
              const SizedBox(height: 24),

              // Send button
              SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton.icon(
                  onPressed: _isSending ? null : _sendFeedback,
                  icon: _isSending
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Icon(Icons.send),
                  label: Text(
                    _isSending ? 'Opening email...' : 'Send Feedback',
                    style: const TextStyle(fontSize: 16),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue,
                    foregroundColor: Colors.white,
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Privacy note
              const Text(
                'Your feedback will be sent to team@lifesaverlabs.org via your '
                "device's email client. We read every message and appreciate "
                'your time helping us improve Safeword.',
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),

              // Contributor callout
              Card(
                color: Colors.green.shade50,
                child: InkWell(
                  onTap: _openGitHub,
                  borderRadius: BorderRadius.circular(12),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Row(
                          children: [
                            Icon(Icons.code, color: Colors.green, size: 28),
                            SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                'Want to contribute?',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                            Icon(
                              Icons.open_in_new,
                              color: Colors.green,
                              size: 20,
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        const Text(
                          'Safeword is open source! Anyone can get involved — '
                          'suggest new features, report bugs, or contribute code '
                          'directly to help make this app better for everyone.',
                          style: TextStyle(fontSize: 14),
                        ),
                        const SizedBox(height: 12),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.green.shade100,
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: const Text(
                            'View on GitHub',
                            style: TextStyle(
                              color: Colors.green,
                              fontWeight: FontWeight.w600,
                              fontSize: 13,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      );

  String _getHintText() {
    switch (_selectedCategory) {
      case 'Bug Report':
        return 'Please describe what happened, what you expected to happen, '
            'and the steps to reproduce the issue...';
      case 'Feature Request':
        return 'What feature would you like to see? How would it help you?';
      case 'Painful Experience':
        return "We're sorry something was painful. Please share what happened "
            'so we can work to make it better...';
      case 'Compliment':
        return 'Thank you! What did you enjoy about Safeword?';
      case 'Criticism':
        return 'We appreciate honest criticism. What could we do better?';
      case 'Question':
        return 'What would you like to know?';
      default:
        return 'Share your thoughts with us...';
    }
  }
}
