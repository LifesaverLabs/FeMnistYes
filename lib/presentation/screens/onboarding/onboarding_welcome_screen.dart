// Copyright © 2026 Healthy Consent, Public Benefit Corp. All rights reserved.

// Flutter imports:
import 'package:flutter/material.dart';
// Package imports:
import 'package:flutter_bloc/flutter_bloc.dart';
// Project imports:
import 'package:safeword/cubit/onboarding/onboarding_cubit.dart';
import 'package:safeword/features/user_consents/data/consent_repository_impl.dart';
import 'package:safeword/features/user_consents/domain/consent_gate_service.dart';
import 'package:safeword/features/user_consents/domain/provisional_consent_subject.dart';
import 'package:safeword/presentation/widgets/base_scaffold.dart';

class OnboardingWelcomeScreen extends StatelessWidget {
  const OnboardingWelcomeScreen({
    super.key,
    this.consentGateOverride,
    this.subjectIdOverride,
  });

  /// Test seams (APP-310): the consent gate and provisional-subject
  /// lookups, injectable so widget tests need no database.
  final Future<bool> Function(String subjectId)? consentGateOverride;
  final Future<String> Function()? subjectIdOverride;

  @override
  Widget build(final BuildContext context) {
    final theme = Theme.of(context);

    return BaseScaffold(
      title: '',
      canGoBack: false,
      body: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [Colors.blue.shade50, Colors.purple.shade50],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Spacer(),

                // Logo or icon
                Container(
                  padding: const EdgeInsets.all(24),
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
                    Icons.favorite_rounded,
                    size: 64,
                    color: Colors.red.shade400,
                  ),
                ),

                const SizedBox(height: 40),

                // Welcome text
                Text(
                  'Welcome to Safeword',
                  style: theme.textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: Colors.grey.shade800,
                  ),
                  textAlign: TextAlign.center,
                ),

                const SizedBox(height: 16),

                // Subtitle
                Text(
                  'Your consent companion for steadier, consensual relationships',
                  style: theme.textTheme.bodyLarge?.copyWith(
                    color: Colors.grey.shade600,
                  ),
                  textAlign: TextAlign.center,
                ),

                const SizedBox(height: 32),

                // Feature highlights
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.9),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Column(
                    children: [
                      _buildFeatureRow(
                        Icons.shield_rounded,
                        'Privacy First',
                        'Your data stays on your device',
                        Colors.blue.shade600,
                      ),
                      const SizedBox(height: 16),
                      _buildFeatureRow(
                        Icons.mic_rounded,
                        'Voice Activated',
                        'Hands-free consent tracking',
                        Colors.green.shade600,
                      ),
                      const SizedBox(height: 16),
                      _buildFeatureRow(
                        Icons.emergency_rounded,
                        'Emergency Ready',
                        'Quick access to help when needed',
                        Colors.red.shade600,
                      ),
                    ],
                  ),
                ),

                const Spacer(),

                // Get Started button
                SizedBox(
                  width: double.infinity,
                  height: 56,
                  child: ElevatedButton(
                    onPressed: () async {
                      // Initialize the onboarding cubit
                      context.read<OnboardingCubit>().startProfileCreation();
                      final navigator = Navigator.of(context);
                      // Legal minimums come FIRST (APP-310 FR-2): age,
                      // terms, and privacy are confirmed before Safeword
                      // asks for any profile data. Recorded under a
                      // provisional id, re-keyed at profile creation.
                      final subjectId =
                          await (subjectIdOverride ??
                              ProvisionalConsentSubject().obtain)();
                      final gate =
                          consentGateOverride ??
                          ConsentGateService(
                            repository: ConsentRepositoryImpl(),
                          ).mandatoryConsentsCurrent;
                      if (!await gate(subjectId)) {
                        final accepted = await navigator.pushNamed(
                          '/onboardingConsents',
                          arguments: {'userId': subjectId},
                        );
                        if (accepted != true) {
                          return; // Declined or backed out — stay here.
                        }
                      }
                      await navigator.pushNamed('/onboardingCreateProfile');
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blue.shade600,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                      elevation: 2,
                    ),
                    child: const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          'Get Started',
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
      ),
    );
  }

  Widget _buildFeatureRow(
    final IconData icon,
    final String title,
    final String subtitle,
    final Color color,
  ) => Row(
    children: [
      Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(icon, color: color, size: 24),
      ),
      const SizedBox(width: 16),
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            Text(
              subtitle,
              style: TextStyle(color: Colors.grey.shade600, fontSize: 14),
            ),
          ],
        ),
      ),
    ],
  );
}
