// Copyright © 2025 Healthy Consent, Public Benefit Corp. All rights reserved.

import 'package:flutter/material.dart';

class PartnerChangeConfirmationDialog extends StatelessWidget {
  const PartnerChangeConfirmationDialog({
    super.key,
    required this.oldName,
    required this.newName,
    required this.onConfirm,
    required this.onCancel,
  });

  final String oldName;
  final String newName;
  final VoidCallback onConfirm;
  final VoidCallback onCancel;

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Change Partner?'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Changing your partner\'s name will reset all your Consent Settings. You\'ll need to reconfigure:',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: 16),
          _buildBulletPoint(context, 'Birth Control preferences'),
          _buildBulletPoint(context, 'STD discussion status'),
          _buildBulletPoint(context, 'Recording permissions'),
          _buildBulletPoint(context, 'Safeword practice completion'),
          const SizedBox(height: 16),
          Text(
            'This action cannot be undone.',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.bold,
              color: Colors.red,
            ),
          ),
        ],
      ),
      actions: [
        TextButton(onPressed: onCancel, child: const Text('Cancel')),
        ElevatedButton(
          onPressed: onConfirm,
          style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
          child: const Text(
            'Confirm Change',
            style: TextStyle(color: Colors.white),
          ),
        ),
      ],
    );
  }

  Widget _buildBulletPoint(BuildContext context, String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('• ', style: TextStyle(fontSize: 16)),
          Expanded(
            child: Text(text, style: Theme.of(context).textTheme.bodyMedium),
          ),
        ],
      ),
    );
  }
}
