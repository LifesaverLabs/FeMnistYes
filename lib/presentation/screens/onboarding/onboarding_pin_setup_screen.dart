// Copyright © 2025 Healthy Consent, Public Benefit Corp. All rights reserved.

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:steadyyes/cubit/onboarding/onboarding_cubit.dart';
import 'package:steadyyes/presentation/widgets/base_scaffold.dart';
import 'package:steadyyes/service/biometric_pin_authentication.dart';

class OnboardingPinSetupScreen extends StatefulWidget {
  const OnboardingPinSetupScreen({super.key});

  @override
  State<OnboardingPinSetupScreen> createState() => _OnboardingPinSetupScreenState();
}

class _OnboardingPinSetupScreenState extends State<OnboardingPinSetupScreen> {
  bool primaryPinEnrolled = false;
  bool decoyPinEnrolled = false;
  bool isProcessing = false;

  Future<void> _enrollPrimaryPin() async {
    setState(() => isProcessing = true);
    
    final status = await registerPin(
      context,
      "steady_yes_primary_pin",
    );
    
    setState(() {
      isProcessing = false;
      primaryPinEnrolled = status == PinRegistrationStatus.success;
    });
    
    if (!mounted) return;
    
    switch (status) {
      case PinRegistrationStatus.pinTooShort:
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('PIN must be at least 4 digits'),
            backgroundColor: Colors.orange,
          ),
        );
        break;
      case PinRegistrationStatus.pinIsPalindrome:
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('PIN cannot be the same forwards and backwards'),
            backgroundColor: Colors.orange,
          ),
        );
        break;
      case PinRegistrationStatus.pinTooEasy:
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('PIN is too easy to guess. Please choose a more secure PIN'),
            backgroundColor: Colors.red,
          ),
        );
        break;
      case PinRegistrationStatus.storageError:
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Error saving PIN. Please try again'),
            backgroundColor: Colors.red,
          ),
        );
        break;
      default:
        break;
    }
  }

  Future<void> _confirmDecoyPin() async {
    setState(() => isProcessing = true);
    
    final status = await confirmPin(
      context,
      "steady_yes_decoy_pin",
      "Decoy PIN",
    );
    
    setState(() {
      isProcessing = false;
      decoyPinEnrolled = status == PinConfirmationStatus.success;
    });
    
    if (decoyPinEnrolled) {
      // Move to next step in onboarding
      if (mounted) {
        context.read<OnboardingCubit>().completePinSetup();
        Navigator.pushNamed(context, '/onboardingBiometricEnrollment');
      }
    } else if (status == PinConfirmationStatus.mismatch) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('PIN does not match. Remember: Decoy PIN is your Primary PIN reversed'),
            backgroundColor: Colors.orange,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return BaseScaffold(
      title: "Secure Your Account",
      canGoBack: true,
      body: BlocBuilder<OnboardingCubit, OnboardingState>(
        builder: (context, state) {
          return Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [Colors.green.shade50, Colors.blue.shade50],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                children: [
                  const SizedBox(height: 40),
                  
                  // Security icon
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.blue.shade200.withValues(alpha: 0.5),
                          blurRadius: 20,
                          offset: const Offset(0, 10),
                        ),
                      ],
                    ),
                    child: Icon(
                      !primaryPinEnrolled 
                        ? Icons.lock_outline 
                        : Icons.lock,
                      size: 48,
                      color: Colors.blue.shade700,
                    ),
                  ),
                  
                  const SizedBox(height: 32),
                  
                  // Title
                  Text(
                    !primaryPinEnrolled
                      ? 'Create Your Primary PIN'
                      : decoyPinEnrolled
                        ? 'PIN Setup Complete!'
                        : 'Confirm Your Decoy PIN',
                    style: theme.textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: Colors.grey.shade800,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  
                  const SizedBox(height: 16),
                  
                  // Description
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16.0),
                    child: Text(
                      !primaryPinEnrolled
                        ? 'Your Primary PIN will be used to secure your account and access sensitive features.'
                        : decoyPinEnrolled
                          ? 'Your PINs have been set up successfully. Let\'s continue with biometric authentication.'
                          : 'Your Decoy PIN is the reverse of your Primary PIN. It can be used in emergencies to silently call for help.',
                      style: theme.textTheme.bodyLarge?.copyWith(
                        color: Colors.grey.shade600,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                  
                  const SizedBox(height: 48),
                  
                  // PIN Status Cards
                  _buildPinStatusCard(
                    'Primary PIN',
                    primaryPinEnrolled,
                    'Your main security PIN',
                    Icons.shield,
                    Colors.blue,
                  ),
                  
                  const SizedBox(height: 16),
                  
                  _buildPinStatusCard(
                    'Decoy PIN',
                    decoyPinEnrolled,
                    'Emergency silent alert PIN',
                    Icons.emergency,
                    Colors.orange,
                  ),
                  
                  const SizedBox(height: 48),
                  
                  // Action button
                  if (!primaryPinEnrolled)
                    SizedBox(
                      width: double.infinity,
                      height: 56,
                      child: ElevatedButton(
                        onPressed: isProcessing ? null : _enrollPrimaryPin,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.blue.shade600,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                          elevation: 2,
                        ),
                        child: isProcessing
                          ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(
                                color: Colors.white,
                                strokeWidth: 2,
                              ),
                            )
                          : Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Icon(Icons.lock_outline),
                                const SizedBox(width: 8),
                                const Text(
                                  'Set Primary PIN',
                                  style: TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                      ),
                    ),
                  
                  if (primaryPinEnrolled && !decoyPinEnrolled)
                    SizedBox(
                      width: double.infinity,
                      height: 56,
                      child: ElevatedButton(
                        onPressed: isProcessing ? null : _confirmDecoyPin,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.orange.shade600,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                          elevation: 2,
                        ),
                        child: isProcessing
                          ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(
                                color: Colors.white,
                                strokeWidth: 2,
                              ),
                            )
                          : Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Icon(Icons.emergency_outlined),
                                const SizedBox(width: 8),
                                const Text(
                                  'Confirm Decoy PIN',
                                  style: TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                      ),
                    ),
                  
                  if (primaryPinEnrolled && decoyPinEnrolled)
                    SizedBox(
                      width: double.infinity,
                      height: 56,
                      child: ElevatedButton(
                        onPressed: () {
                          context.read<OnboardingCubit>().completePinSetup();
                          Navigator.pushNamed(context, '/onboardingBiometricEnrollment');
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.green.shade600,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                          elevation: 2,
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Text(
                              'Continue',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(width: 8),
                            const Icon(Icons.arrow_forward_rounded),
                          ],
                        ),
                      ),
                    ),
                  
                  const SizedBox(height: 32),
                  
                  // Security tips
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.blue.shade50,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.blue.shade200),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(Icons.info_outline, color: Colors.blue.shade700),
                            const SizedBox(width: 8),
                            Text(
                              'Security Tips',
                              style: theme.textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.bold,
                                color: Colors.blue.shade800,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          '• Choose a PIN that\'s easy to remember but hard to guess\n'
                          '• Avoid common patterns like 1234, 0000, or your birth year\n'
                          '• Don\'t use sequential or repeated numbers\n'
                          '• Your decoy PIN will automatically be your primary PIN reversed',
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
          );
        },
      ),
    );
  }

  Widget _buildPinStatusCard(
    String title,
    bool isSet,
    String description,
    IconData icon,
    Color color,
  ) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isSet ? color.withValues(alpha: 0.5) : Colors.grey.shade300,
        ),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(
              icon,
              color: color,
              size: 24,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(width: 8),
                    if (isSet)
                      Icon(
                        Icons.check_circle,
                        color: Colors.green.shade600,
                        size: 20,
                      ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  description,
                  style: TextStyle(
                    color: Colors.grey.shade600,
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}