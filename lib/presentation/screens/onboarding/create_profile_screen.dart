// Copyright © 2026 Healthy Consent, Public Benefit Corp. All rights reserved.

// Flutter imports:
import 'package:flutter/material.dart';
// Package imports:
import 'package:flutter_bloc/flutter_bloc.dart';
// Project imports:
import 'package:safeword/cubit/onboarding/onboarding_cubit.dart';
import 'package:safeword/presentation/widgets/base_scaffold.dart';

class CreateProfileScreen extends StatefulWidget {
  const CreateProfileScreen({super.key});

  @override
  State<CreateProfileScreen> createState() => _CreateProfileScreenState();
}

class _CreateProfileScreenState extends State<CreateProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _displayNameController = TextEditingController();
  final _emergencyContactController = TextEditingController();

  String? _selectedGender;
  String? _selectedPronouns;

  final List<String> _genderOptions = ['male', 'female', 'other'];
  final List<String> _pronounOptions = ['he/him', 'she/her', 'they/them'];

  @override
  void dispose() {
    _emailController.dispose();
    _displayNameController.dispose();
    _emergencyContactController.dispose();
    super.dispose();
  }

  void _submitProfile() {
    if (_formKey.currentState?.validate() ?? false) {
      final cubit = context.read<OnboardingCubit>();
      cubit.createProfile(
        email: _emailController.text,
        displayName: _displayNameController.text,
        gender: _selectedGender,
        pronouns: _selectedPronouns,
        emergencyContact: _emergencyContactController.text.isNotEmpty
            ? _emergencyContactController.text
            : null,
      );
    }
  }

  @override
  Widget build(final BuildContext context) {
    final theme = Theme.of(context);

    return BaseScaffold(
      title: 'Create Your Profile',
      canGoBack: true,
      body: BlocConsumer<OnboardingCubit, OnboardingState>(
        listener: (final context, final state) {
          if (state is OnboardingError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: Colors.red,
              ),
            );
          } else if (state is OnboardingProfileCompleted) {
            // Navigate to personal details
            context.read<OnboardingCubit>().proceedToPersonalDetails();
            Navigator.of(context).pushNamed('/onboardingPersonalDetails');
          }
        },
        builder: (final context, final state) {
          final isLoading = state is OnboardingProfileValidating;

          return DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [Colors.blue.shade50, Colors.green.shade50],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Header with icon
                    Center(
                      child: Column(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: Colors.blue.shade100,
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              Icons.person_add_rounded,
                              size: 48,
                              color: Colors.blue.shade700,
                            ),
                          ),
                          const SizedBox(height: 16),
                          Text(
                            "Let's get to know you",
                            style: theme.textTheme.headlineSmall?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: Colors.grey.shade800,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'This information helps us create your secure account',
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: Colors.grey.shade600,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 32),

                    // Email field
                    Text(
                      'Email Address',
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: Colors.grey.shade700,
                      ),
                    ),
                    const SizedBox(height: 8),
                    TextFormField(
                      controller: _emailController,
                      keyboardType: TextInputType.emailAddress,
                      decoration: InputDecoration(
                        hintText: 'your@email.com',
                        prefixIcon: const Icon(Icons.email_outlined),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        filled: true,
                        fillColor: Colors.white,
                      ),
                      validator: (final value) {
                        if (value == null || value.isEmpty) {
                          return 'Please enter your email address';
                        }
                        final cubit = context.read<OnboardingCubit>();
                        if (!cubit.isValidEmail(value)) {
                          return 'Please enter a valid email address';
                        }
                        return null;
                      },
                    ),

                    const SizedBox(height: 24),

                    // Display name field
                    Text(
                      'Display Name',
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: Colors.grey.shade700,
                      ),
                    ),
                    const SizedBox(height: 8),
                    TextFormField(
                      controller: _displayNameController,
                      decoration: InputDecoration(
                        hintText: "How you'd like to be called",
                        prefixIcon: const Icon(Icons.person_outline),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        filled: true,
                        fillColor: Colors.white,
                      ),
                      validator: (final value) {
                        if (value == null || value.isEmpty) {
                          return 'Please enter your display name';
                        }
                        final cubit = context.read<OnboardingCubit>();
                        if (!cubit.isValidDisplayName(value)) {
                          return 'Display name must be between 2 and 50 characters';
                        }
                        return null;
                      },
                    ),

                    const SizedBox(height: 24),

                    // Gender field
                    Text(
                      'Gender (Optional)',
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: Colors.grey.shade700,
                      ),
                    ),
                    const SizedBox(height: 8),
                    DropdownButtonFormField<String>(
                      initialValue: _selectedGender,
                      decoration: InputDecoration(
                        hintText: 'Select your gender',
                        prefixIcon: const Icon(Icons.people_outline),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        filled: true,
                        fillColor: Colors.white,
                      ),
                      items: _genderOptions
                          .map(
                            (final gender) => DropdownMenuItem<String>(
                              value: gender,
                              child: Text(
                                gender.substring(0, 1).toUpperCase() +
                                    gender.substring(1),
                              ),
                            ),
                          )
                          .toList(),
                      onChanged: (final value) {
                        setState(() {
                          _selectedGender = value;
                          // Auto-select corresponding pronouns
                          if (value == 'male') {
                            _selectedPronouns = 'he/him';
                          } else if (value == 'female') {
                            _selectedPronouns = 'she/her';
                          } else if (value == 'other') {
                            _selectedPronouns = 'they/them';
                          }
                        });
                      },
                    ),

                    const SizedBox(height: 24),

                    // Pronouns field
                    Text(
                      'Pronouns (Optional)',
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: Colors.grey.shade700,
                      ),
                    ),
                    const SizedBox(height: 8),
                    DropdownButtonFormField<String>(
                      initialValue: _selectedPronouns,
                      decoration: InputDecoration(
                        hintText: 'Select your pronouns',
                        prefixIcon: const Icon(Icons.language_outlined),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        filled: true,
                        fillColor: Colors.white,
                      ),
                      items: _pronounOptions
                          .map(
                            (final pronouns) => DropdownMenuItem<String>(
                              value: pronouns,
                              child: Text(pronouns),
                            ),
                          )
                          .toList(),
                      onChanged: (final value) {
                        setState(() {
                          _selectedPronouns = value;
                        });
                      },
                    ),

                    const SizedBox(height: 24),

                    // Emergency contact field
                    Text(
                      'Emergency Contact (Optional)',
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: Colors.grey.shade700,
                      ),
                    ),
                    const SizedBox(height: 8),
                    TextFormField(
                      controller: _emergencyContactController,
                      keyboardType: TextInputType.phone,
                      decoration: InputDecoration(
                        hintText: 'Phone number or email',
                        prefixIcon: const Icon(Icons.emergency_outlined),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        filled: true,
                        fillColor: Colors.white,
                      ),
                    ),

                    const SizedBox(height: 32),

                    // Privacy notice
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.blue.shade50,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.blue.shade200),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(Icons.security, color: Colors.blue.shade700),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Privacy First',
                                  style: theme.textTheme.titleSmall?.copyWith(
                                    fontWeight: FontWeight.bold,
                                    color: Colors.blue.shade800,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  'Your information is encrypted and stored securely on your device. We never share your personal data.',
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    color: Colors.blue.shade700,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 32),

                    // Continue button
                    SizedBox(
                      width: double.infinity,
                      height: 56,
                      child: ElevatedButton(
                        onPressed: isLoading ? null : _submitProfile,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.green.shade600,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                          elevation: 2,
                        ),
                        child: isLoading
                            ? const SizedBox(
                                height: 20,
                                width: 20,
                                child: CircularProgressIndicator(
                                  color: Colors.white,
                                  strokeWidth: 2,
                                ),
                              )
                            : const Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(
                                    'Continue',
                                    style: TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  SizedBox(width: 8),
                                  Icon(Icons.arrow_forward_rounded),
                                ],
                              ),
                      ),
                    ),

                    const SizedBox(height: 16),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
