// Copyright © 2026 Healthy Consent, Public Benefit Corp. All rights reserved.

// Flutter imports:
import 'package:flutter/material.dart';
// Package imports:
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
// Project imports:
import 'package:safeword/cubit/partner_management/partner_management_cubit.dart';
import 'package:safeword/cubit/partner_management/partner_management_state.dart';

/// Dialog for creating a new partner profile
class CreatePartnerDialog extends StatefulWidget {
  const CreatePartnerDialog({super.key});

  @override
  State<CreatePartnerDialog> createState() => _CreatePartnerDialogState();
}

class _CreatePartnerDialogState extends State<CreatePartnerDialog> {
  final _formKey = GlobalKey<FormState>();
  final _displayNameController = TextEditingController();
  final _realNameController = TextEditingController();
  final _bioController = TextEditingController();
  final _phoneController = TextEditingController();
  final _emailController = TextEditingController();
  final _pronounsController = TextEditingController();

  /// Optional partner gender for couple configuration (APP-307).
  String? _gender;
  static const _genderOptions = {
    'FEMALE': 'Woman',
    'MALE': 'Man',
    'NON_BINARY': 'Non-binary',
    'OTHER': 'Other',
    'PREFER_NOT_TO_SAY': 'Prefer not to say',
  };

  DateTime? _dateOfBirth;
  DateTime? _relationshipStartDate;
  String _relationshipType = 'dating';
  bool _isEmergencyContact = false;
  bool _isSubmitting = false;

  @override
  void dispose() {
    _displayNameController.dispose();
    _realNameController.dispose();
    _bioController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _pronounsController.dispose();
    super.dispose();
  }

  @override
  Widget build(
    final BuildContext context,
  ) => BlocListener<PartnerManagementCubit, PartnerManagementState>(
    listener: (final context, final state) {
      if (state is PartnerManagementCreated) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              "Partner '${state.partner.displayName}' created successfully",
            ),
            backgroundColor: Colors.green,
          ),
        );
        Navigator.of(context).pop();
      } else if (state is PartnerManagementError) {
        setState(() => _isSubmitting = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: ${state.message}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    },
    child: Dialog(
      child: Container(
        constraints: const BoxConstraints(maxWidth: 600),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                // Header
                Row(
                  children: [
                    const Icon(Icons.person_add, size: 32),
                    const SizedBox(width: 16),
                    Text(
                      'Create New Partner',
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                  ],
                ),
                const SizedBox(height: 24),

                // Basic Information Section
                Text(
                  'Basic Information',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 16),

                TextFormField(
                  controller: _displayNameController,
                  decoration: const InputDecoration(
                    labelText: 'Display Name*',
                    hintText: 'How you call your partner',
                    prefixIcon: Icon(Icons.person),
                  ),
                  validator: (final value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter a display name';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),

                TextFormField(
                  controller: _realNameController,
                  decoration: const InputDecoration(
                    labelText: 'Real Name (Optional)',
                    hintText: 'Legal name for verification',
                    prefixIcon: Icon(Icons.badge),
                  ),
                ),
                const SizedBox(height: 16),

                DropdownButtonFormField<String>(
                  initialValue: _gender,
                  decoration: const InputDecoration(
                    labelText: 'They are… (Optional)',
                    prefixIcon: Icon(Icons.favorite_outline),
                  ),
                  items: [
                    for (final entry in _genderOptions.entries)
                      DropdownMenuItem(
                        value: entry.key,
                        child: Text(entry.value),
                      ),
                  ],
                  onChanged: (final gender) => setState(() => _gender = gender),
                ),
                const SizedBox(height: 16),

                TextFormField(
                  controller: _pronounsController,
                  decoration: const InputDecoration(
                    labelText: 'Their Pronouns (Optional)',
                    hintText: 'e.g. she/her, they/them',
                    prefixIcon: Icon(Icons.chat_bubble_outline),
                  ),
                ),
                const SizedBox(height: 16),

                // Date of Birth
                ListTile(
                  leading: const Icon(Icons.cake),
                  title: const Text('Date of Birth'),
                  subtitle: Text(
                    _dateOfBirth != null
                        ? DateFormat.yMMMd().format(_dateOfBirth!)
                        : 'Not set',
                  ),
                  trailing: const Icon(Icons.calendar_today),
                  onTap: () async {
                    final date = await showDatePicker(
                      context: context,
                      initialDate: DateTime.now().subtract(
                        const Duration(days: 365 * 25),
                      ),
                      firstDate: DateTime(1900),
                      lastDate: DateTime.now(),
                    );
                    if (date != null) {
                      setState(() => _dateOfBirth = date);
                    }
                  },
                ),

                const SizedBox(height: 16),

                TextFormField(
                  controller: _bioController,
                  decoration: const InputDecoration(
                    labelText: 'Bio',
                    hintText: 'Tell us about your partner',
                    prefixIcon: Icon(Icons.description),
                  ),
                  maxLines: 3,
                ),

                const SizedBox(height: 24),
                const Divider(),
                const SizedBox(height: 16),

                // Contact Information Section
                Text(
                  'Contact Information',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 16),

                TextFormField(
                  controller: _phoneController,
                  decoration: const InputDecoration(
                    labelText: 'Phone Number',
                    hintText: '+1 (555) 123-4567',
                    prefixIcon: Icon(Icons.phone),
                  ),
                  keyboardType: TextInputType.phone,
                ),
                const SizedBox(height: 16),

                TextFormField(
                  controller: _emailController,
                  decoration: const InputDecoration(
                    labelText: 'Email Address',
                    hintText: 'partner@example.com',
                    prefixIcon: Icon(Icons.email),
                  ),
                  keyboardType: TextInputType.emailAddress,
                  validator: (final value) {
                    if (value != null && value.isNotEmpty) {
                      if (!RegExp(
                        r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$',
                      ).hasMatch(value)) {
                        return 'Please enter a valid email';
                      }
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),

                SwitchListTile(
                  title: const Text('Emergency Contact'),
                  subtitle: const Text('Can be contacted in case of emergency'),
                  value: _isEmergencyContact,
                  onChanged: (final value) =>
                      setState(() => _isEmergencyContact = value),
                ),

                const SizedBox(height: 24),
                const Divider(),
                const SizedBox(height: 16),

                // Relationship Information Section
                Text(
                  'Relationship Information',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 16),

                DropdownButtonFormField<String>(
                  initialValue: _relationshipType,
                  decoration: const InputDecoration(
                    labelText: 'Relationship Type',
                    prefixIcon: Icon(Icons.favorite),
                  ),
                  items: const [
                    DropdownMenuItem(value: 'dating', child: Text('Dating')),
                    DropdownMenuItem(value: 'serious', child: Text('Serious')),
                    DropdownMenuItem(value: 'engaged', child: Text('Engaged')),
                    DropdownMenuItem(value: 'married', child: Text('Married')),
                    DropdownMenuItem(value: 'casual', child: Text('Casual')),
                    DropdownMenuItem(value: 'other', child: Text('Other')),
                  ],
                  onChanged: (final value) =>
                      setState(() => _relationshipType = value!),
                ),
                const SizedBox(height: 16),

                ListTile(
                  leading: const Icon(Icons.calendar_month),
                  title: const Text('Relationship Start Date'),
                  subtitle: Text(
                    _relationshipStartDate != null
                        ? DateFormat.yMMMd().format(_relationshipStartDate!)
                        : 'Not set',
                  ),
                  trailing: const Icon(Icons.calendar_today),
                  onTap: () async {
                    final date = await showDatePicker(
                      context: context,
                      initialDate: DateTime.now(),
                      firstDate: DateTime(2000),
                      lastDate: DateTime.now(),
                    );
                    if (date != null) {
                      setState(() => _relationshipStartDate = date);
                    }
                  },
                ),

                const SizedBox(height: 32),

                // Action Buttons
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton(
                      onPressed: _isSubmitting
                          ? null
                          : () => Navigator.of(context).pop(),
                      child: const Text('Cancel'),
                    ),
                    const SizedBox(width: 16),
                    ElevatedButton.icon(
                      onPressed: _isSubmitting ? null : _submitForm,
                      icon: _isSubmitting
                          ? const SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(Icons.check),
                      label: Text(
                        _isSubmitting ? 'Creating...' : 'Create Partner',
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );

  void _submitForm() {
    if (_formKey.currentState!.validate()) {
      setState(() => _isSubmitting = true);

      context.read<PartnerManagementCubit>().createPartner(
        displayName: _displayNameController.text.trim(),
        realName: _realNameController.text.trim().isEmpty
            ? null
            : _realNameController.text.trim(),
        preferredPronouns: _pronounsController.text.trim().isEmpty
            ? null
            : _pronounsController.text.trim(),
        gender: _gender,
        bio: _bioController.text.trim().isEmpty
            ? null
            : _bioController.text.trim(),
        dateOfBirth: _dateOfBirth,
        phoneNumber: _phoneController.text.trim().isEmpty
            ? null
            : _phoneController.text.trim(),
        emailAddress: _emailController.text.trim().isEmpty
            ? null
            : _emailController.text.trim(),
        emergencyContact: _isEmergencyContact,
        relationshipType: _relationshipType,
        relationshipStartDate: _relationshipStartDate,
      );
    }
  }
}
