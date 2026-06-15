// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:flutter_bloc/flutter_bloc.dart';

// Project imports:
import 'package:safeword/cubit/partner_management/partner_management_cubit.dart';
import 'package:safeword/models/partner_verification.dart';

/// Dialog for recording a manual verification of the current partner.
///
/// Records the chosen [VerificationType] (pending review) via
/// [PartnerManagementCubit.addVerification]. Expects the cubit to be
/// provided above it — callers opening it with `showDialog` must re-provide
/// the cubit with `BlocProvider.value`, since dialogs build in their own
/// route.
class AddVerificationDialog extends StatefulWidget {
  const AddVerificationDialog({super.key});

  @override
  State<AddVerificationDialog> createState() => _AddVerificationDialogState();
}

class _AddVerificationDialogState extends State<AddVerificationDialog> {
  VerificationType _type = VerificationType.photo;
  final TextEditingController _notesController = TextEditingController();

  @override
  void dispose() {
    _notesController.dispose();
    super.dispose();
  }

  void _submit() {
    final notes = _notesController.text.trim();
    context.read<PartnerManagementCubit>().addVerification(
      type: _type,
      verificationData: {'source': 'manual_entry'},
      notes: notes.isEmpty ? null : notes,
    );
    Navigator.of(context).pop();
  }

  @override
  Widget build(final BuildContext context) => AlertDialog(
    title: const Text('Add Verification'),
    content: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        DropdownButtonFormField<VerificationType>(
          initialValue: _type,
          decoration: const InputDecoration(labelText: 'Verification type'),
          items: VerificationType.values
              .map(
                (final type) => DropdownMenuItem(
                  value: type,
                  child: Text(type.displayName),
                ),
              )
              .toList(),
          onChanged: (final type) {
            if (type != null) {
              setState(() => _type = type);
            }
          },
        ),
        const SizedBox(height: 8),
        Text(_type.description, style: Theme.of(context).textTheme.bodySmall),
        const SizedBox(height: 16),
        TextField(
          controller: _notesController,
          decoration: const InputDecoration(labelText: 'Notes (optional)'),
          maxLines: 2,
        ),
      ],
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.of(context).pop(),
        child: const Text('Cancel'),
      ),
      ElevatedButton(onPressed: _submit, child: const Text('Save')),
    ],
  );
}
