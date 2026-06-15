// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

// Package imports:
import 'package:drift/drift.dart' hide Column;

// Flutter imports:
import 'package:flutter/material.dart';

// Project imports:
import 'package:safeword/database/drift_database.dart';

/// Card widget for configuring STD test reminder settings
class StdReminderSettingsCard extends StatefulWidget {
  const StdReminderSettingsCard({required this.userId, super.key});

  final String userId;

  @override
  State<StdReminderSettingsCard> createState() =>
      _StdReminderSettingsCardState();
}

class _StdReminderSettingsCardState extends State<StdReminderSettingsCard> {
  bool _isLoading = true;
  bool _reminderEnabled = true;
  int _frequencyDays = 90;
  DateTime? _nextReminderDate;

  static const Map<int, String> _frequencyOptions = {
    30: '1 month',
    90: '3 months',
    180: '6 months',
    365: '1 year',
  };

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    setState(() => _isLoading = true);

    try {
      final db = await SafewordDatabase.instance;
      final settings = await (db.select(
        db.stdTestReminderSettings,
      )..where((final t) => t.userId.equals(widget.userId))).getSingleOrNull();

      if (settings != null) {
        setState(() {
          _reminderEnabled = settings.reminderEnabled;
          _frequencyDays = settings.reminderFrequencyDays;
          _nextReminderDate = settings.nextReminderDate;
          _isLoading = false;
        });
      } else {
        // Create default settings
        await _createDefaultSettings();
        setState(() => _isLoading = false);
      }
    } catch (e) {
      debugPrint('Error loading reminder settings: $e');
      setState(() => _isLoading = false);
    }
  }

  Future<void> _createDefaultSettings() async {
    try {
      final db = await SafewordDatabase.instance;
      final now = DateTime.now();

      await db
          .into(db.stdTestReminderSettings)
          .insert(
            StdTestReminderSettingsCompanion.insert(
              userId: widget.userId,
              reminderEnabled: const Value(true),
              reminderFrequencyDays: const Value(90),
              nextReminderDate: Value(now.add(const Duration(days: 90))),
            ),
          );

      setState(() {
        _reminderEnabled = true;
        _frequencyDays = 90;
        _nextReminderDate = now.add(const Duration(days: 90));
      });
    } catch (e) {
      debugPrint('Error creating default settings: $e');
    }
  }

  Future<void> _updateSettings() async {
    try {
      final db = await SafewordDatabase.instance;
      final now = DateTime.now();
      final nextReminder = now.add(Duration(days: _frequencyDays));

      await (db.update(
        db.stdTestReminderSettings,
      )..where((final t) => t.userId.equals(widget.userId))).write(
        StdTestReminderSettingsCompanion(
          reminderEnabled: Value(_reminderEnabled),
          reminderFrequencyDays: Value(_frequencyDays),
          nextReminderDate: Value(nextReminder),
          updatedAt: Value(now),
        ),
      );

      setState(() => _nextReminderDate = nextReminder);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Reminder settings updated'),
            backgroundColor: Colors.green,
            duration: Duration(seconds: 2),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error updating settings: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  String _formatDate(final DateTime date) {
    final months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return '${months[date.month - 1]} ${date.day}, ${date.year}';
  }

  @override
  Widget build(final BuildContext context) {
    if (_isLoading) {
      return const Card(
        margin: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Center(child: CircularProgressIndicator()),
        ),
      );
    }

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.notifications_active,
                  color: _reminderEnabled ? Colors.orange : Colors.grey,
                  size: 24,
                ),
                const SizedBox(width: 12),
                const Expanded(
                  child: Text(
                    'STI Test Reminders',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                  ),
                ),
                Switch(
                  value: _reminderEnabled,
                  onChanged: (final value) {
                    setState(() => _reminderEnabled = value);
                    _updateSettings();
                  },
                  activeTrackColor: Colors.orange.shade200,
                  activeThumbColor: Colors.orange,
                ),
              ],
            ),
            if (_reminderEnabled) ...[
              const SizedBox(height: 12),
              Row(
                children: [
                  const Text('Remind me every: '),
                  const SizedBox(width: 8),
                  DropdownButton<int>(
                    value: _frequencyDays,
                    underline: Container(
                      height: 1,
                      color: Colors.grey.shade400,
                    ),
                    items: _frequencyOptions.entries
                        .map(
                          (final e) => DropdownMenuItem<int>(
                            value: e.key,
                            child: Text(e.value),
                          ),
                        )
                        .toList(),
                    onChanged: (final value) {
                      if (value != null) {
                        setState(() => _frequencyDays = value);
                        _updateSettings();
                      }
                    },
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: Colors.orange.shade50,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.event, size: 18, color: Colors.orange),
                    const SizedBox(width: 8),
                    Text(
                      _nextReminderDate != null
                          ? 'Next reminder: ${_formatDate(_nextReminderDate!)}'
                          : 'Based on your most recent test',
                      style: TextStyle(
                        fontSize: 13,
                        color: Colors.orange.shade800,
                      ),
                    ),
                  ],
                ),
              ),
            ],
            if (!_reminderEnabled) ...[
              const SizedBox(height: 8),
              Text(
                'Enable reminders to stay on top of your sexual health testing.',
                style: TextStyle(fontSize: 13, color: Colors.grey.shade600),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
