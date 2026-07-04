// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:flutter_bloc/flutter_bloc.dart';

// Project imports:
import 'package:safeword/cubit/partner_management/partner_management_cubit.dart';
import 'package:safeword/models/partner_device.dart';

/// Dialog for manually registering a trusted device for the current
/// partner (e.g. a Flic button) via [PartnerManagementCubit.addDevice].
///
/// Note: Bluetooth phone pairing should go through the QR-authenticated
/// flow (`/pairPartnerDevice`), which also raises verification; this dialog
/// is for simple device records. Expects the cubit to be provided above it
/// — callers opening it with `showDialog` must re-provide the cubit with
/// `BlocProvider.value`, since dialogs build in their own route.
class AddDeviceDialog extends StatefulWidget {
  const AddDeviceDialog({super.key});

  @override
  State<AddDeviceDialog> createState() => _AddDeviceDialogState();
}

class _AddDeviceDialogState extends State<AddDeviceDialog> {
  DeviceType _type = DeviceType.bluetooth;
  int _trustLevel = 1;
  final TextEditingController _identifierController = TextEditingController();
  final TextEditingController _nameController = TextEditingController();
  String? _identifierError;

  @override
  void dispose() {
    _identifierController.dispose();
    _nameController.dispose();
    super.dispose();
  }

  void _submit() {
    final identifier = _identifierController.text.trim();
    if (identifier.isEmpty) {
      setState(() => _identifierError = 'Enter a device identifier');
      return;
    }
    final name = _nameController.text.trim();
    context.read<PartnerManagementCubit>().addDevice(
      type: _type,
      identifier: identifier,
      name: name.isEmpty ? null : name,
      trustLevel: _trustLevel,
    );
    Navigator.of(context).pop();
  }

  @override
  Widget build(final BuildContext context) => AlertDialog(
    title: const Text('Add Trusted Device'),
    content: SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          DropdownButtonFormField<DeviceType>(
            initialValue: _type,
            decoration: const InputDecoration(labelText: 'Device type'),
            items: DeviceType.values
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
          const SizedBox(height: 16),
          TextField(
            controller: _identifierController,
            decoration: InputDecoration(
              labelText: 'Device identifier',
              helperText: 'Serial number, MAC address, or other unique id',
              errorText: _identifierError,
            ),
            onChanged: (_) {
              if (_identifierError != null) {
                setState(() => _identifierError = null);
              }
            },
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _nameController,
            decoration: const InputDecoration(
              labelText: 'Device name (optional)',
            ),
          ),
          const SizedBox(height: 16),
          DropdownButtonFormField<int>(
            initialValue: _trustLevel,
            decoration: const InputDecoration(labelText: 'Trust level'),
            items: [1, 2, 3, 4, 5]
                .map(
                  (final level) => DropdownMenuItem(
                    value: level,
                    child: Text('$level — ${level.trustLevelDescription}'),
                  ),
                )
                .toList(),
            onChanged: (final level) {
              if (level != null) {
                setState(() => _trustLevel = level);
              }
            },
          ),
        ],
      ),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.of(context).pop(),
        child: const Text('Cancel'),
      ),
      ElevatedButton(onPressed: _submit, child: const Text('Add Device')),
    ],
  );
}
