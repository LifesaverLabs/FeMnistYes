// Copyright © 2025 Healthy Consent, Public Benefit Corp. All rights reserved.

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class FirstKissDateDialog extends StatefulWidget {
  const FirstKissDateDialog({
    super.key,
    required this.partnerName,
    required this.onDateSelected,
    required this.onSkip,
  });

  final String partnerName;
  final Function(DateTime?) onDateSelected;
  final VoidCallback onSkip;

  @override
  State<FirstKissDateDialog> createState() => _FirstKissDateDialogState();
}

class _FirstKissDateDialogState extends State<FirstKissDateDialog> {
  int _selectedOption = 0; // 0: already kissed, 1: haven't kissed, 2: skip
  DateTime? _selectedDate;

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('When was your first kiss?'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            'This helps us celebrate your kissaversary and track relationship milestones together.',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: 20),
          RadioListTile<int>(
            title: const Text('We\'ve already kissed'),
            subtitle: _selectedOption == 0 && _selectedDate != null
                ? Text(
                    'Date: ${DateFormat('MMMM d, yyyy').format(_selectedDate!)}',
                    style: Theme.of(context).textTheme.bodySmall,
                  )
                : null,
            value: 0,
            groupValue: _selectedOption,
            onChanged: (value) async {
              setState(() {
                _selectedOption = value!;
              });
              if (value == 0) {
                final date = await _selectDate(context, isPast: true);
                if (date != null) {
                  setState(() {
                    _selectedDate = date;
                  });
                }
              }
            },
          ),
          RadioListTile<int>(
            title: const Text('We haven\'t kissed yet'),
            subtitle: _selectedOption == 1 && _selectedDate != null
                ? Text(
                    'Planned: ${DateFormat('MMMM d, yyyy').format(_selectedDate!)}',
                    style: Theme.of(context).textTheme.bodySmall,
                  )
                : const Text(
                    'Set a future date for your first kiss',
                    style: TextStyle(fontSize: 12),
                  ),
            value: 1,
            groupValue: _selectedOption,
            onChanged: (value) async {
              setState(() {
                _selectedOption = value!;
              });
              if (value == 1) {
                final date = await _selectDate(context, isPast: false);
                if (date != null) {
                  setState(() {
                    _selectedDate = date;
                  });
                }
              }
            },
          ),
          RadioListTile<int>(
            title: const Text('Skip for now'),
            subtitle: const Text(
              'No milestone tracking',
              style: TextStyle(fontSize: 12),
            ),
            value: 2,
            groupValue: _selectedOption,
            onChanged: (value) {
              setState(() {
                _selectedOption = value!;
                _selectedDate = null;
              });
            },
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () {
            Navigator.of(context).pop();
          },
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: _canContinue()
              ? () {
                  if (_selectedOption == 2) {
                    widget.onSkip();
                  } else {
                    widget.onDateSelected(_selectedDate);
                  }
                }
              : null,
          child: const Text('Continue'),
        ),
      ],
    );
  }

  bool _canContinue() {
    if (_selectedOption == 2) {
      return true; // Skip option always valid
    }
    return _selectedDate != null;
  }

  Future<DateTime?> _selectDate(
    BuildContext context, {
    required bool isPast,
  }) async {
    final now = DateTime.now();
    final initialDate = isPast ? now : now.add(const Duration(days: 30));
    final firstDate = isPast ? DateTime(1900) : now;
    final lastDate = isPast ? now : DateTime(2100);

    return await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: firstDate,
      lastDate: lastDate,
      helpText: isPast
          ? 'Select your first kiss date'
          : 'Select planned first kiss date',
    );
  }
}
