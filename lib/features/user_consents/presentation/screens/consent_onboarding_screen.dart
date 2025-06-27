// Copyright © 2025 Healthy Consent, Public Benefit Corp. All rights reserved.

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:steadyyes/features/user_consents/data/consent_repository_impl.dart';
import 'package:steadyyes/features/user_consents/presentation/bloc/consent_bloc.dart';
import 'package:steadyyes/features/user_consents/presentation/bloc/consent_event.dart';
import 'package:steadyyes/features/user_consents/presentation/bloc/consent_state.dart';
import 'package:steadyyes/features/user_consents/presentation/widgets/age_confirmation_widget.dart';
import 'package:steadyyes/features/user_consents/presentation/widgets/age_verification_widget.dart';
import 'package:steadyyes/features/user_consents/presentation/widgets/consent_document_widget.dart';
import 'package:steadyyes/features/user_consents/presentation/widgets/optional_consents_widget.dart';

class ConsentOnboardingScreen extends StatelessWidget {

  const ConsentOnboardingScreen({
    required this.userId, super.key,
    this.birthDate,
  });
  final String userId;
  final DateTime? birthDate;

  @override
  Widget build(final BuildContext context) => BlocProvider(
      create: (final context) =>
          ConsentBloc(repository: ConsentRepositoryImpl(), userId: userId)
            ..add(ConsentStartAgeVerification()),
      child: Scaffold(
        appBar: AppBar(
          title: const Text('User Agreements'),
          backgroundColor: Colors.white,
          foregroundColor: Colors.black,
          elevation: 0,
        ),
        body: BlocConsumer<ConsentBloc, ConsentState>(
          listener: (final context, final state) {
            if (state is ConsentCompleted) {
              // Navigate back to onboarding flow
              Navigator.of(
                context,
              ).pop(true); // Return true to indicate completion
            } else if (state is ConsentError) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(state.message),
                  backgroundColor: Colors.red,
                  action: SnackBarAction(
                    label: 'Retry',
                    textColor: Colors.white,
                    onPressed: () {
                      context.read<ConsentBloc>().add(ConsentRetryFromError());
                    },
                  ),
                ),
              );
            }
          },
          builder: (final context, final state) => Column(
              children: [
                // Progress indicator
                if (state is ConsentProgress) _buildProgressIndicator(state),

                // Main content
                Expanded(child: _buildContent(context, state)),
              ],
            ),
        ),
      ),
    );

  Widget _buildProgressIndicator(final ConsentProgress state) => Container(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          Text(
            'Step ${state.currentStep} of ${state.totalSteps}',
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          LinearProgressIndicator(
            value: state.currentStep / state.totalSteps,
            backgroundColor: Colors.grey[300],
            valueColor: const AlwaysStoppedAnimation<Color>(Colors.blue),
          ),
        ],
      ),
    );

  Widget _buildContent(final BuildContext context, final ConsentState state) {
    switch (state) {
      case ConsentInitial():
        return const Center(child: CircularProgressIndicator());

      case ConsentLoading():
        return const Center(child: CircularProgressIndicator());

      case ConsentAgeVerification():
        return birthDate != null
            ? AgeConfirmationWidget(birthDate: birthDate!)
            : const AgeVerificationWidget();

      case ConsentAgeVerified():
        return const Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.check_circle, size: 64, color: Colors.green),
              SizedBox(height: 16),
              Text(
                'Age Verified!',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 8),
              Text(
                'Proceeding to user agreements...',
                style: TextStyle(fontSize: 16),
                textAlign: TextAlign.center,
              ),
              SizedBox(height: 16),
              CircularProgressIndicator(),
            ],
          ),
        );

      case ConsentAgeVerificationFailed(:final message):
        return _buildErrorState(context, message);

      case ConsentDocumentDisplay(
        :final document,
        :final consentType,
        :final hasScrolledToBottom,
        :final canAccept,
      ):
        return ConsentDocumentWidget(
          document: document,
          consentType: consentType,
          hasScrolledToBottom: hasScrolledToBottom,
          canAccept: canAccept,
        );

      case ConsentOptionalDisplay(:final optionalConsents, :final selections):
        return OptionalConsentsWidget(
          optionalConsents: optionalConsents,
          selections: selections,
        );

      case ConsentProgress(:final currentStep, :final totalSteps):
        return Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.check_circle, size: 64, color: Colors.blue),
              const SizedBox(height: 16),
              const Text(
                'Progress Updated',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Text(
                'Step $currentStep of $totalSteps completed',
                style: const TextStyle(fontSize: 16),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              const CircularProgressIndicator(),
            ],
          ),
        );

      case ConsentDeclineWarning():
        return _buildDeclineWarning(context, state);

      case ConsentError(:final message):
        return _buildErrorState(context, message);

      case ConsentCompleted():
        return const Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.check_circle, size: 64, color: Colors.green),
              SizedBox(height: 16),
              Text(
                'Consent Setup Complete!',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 8),
              Text(
                'Thank you for completing the user agreements.',
                style: TextStyle(fontSize: 16),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        );

      default:
        return Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error_outline, size: 64, color: Colors.orange),
              const SizedBox(height: 16),
              const Text(
                'Unexpected State',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Text(
                'State: ${state.runtimeType}',
                style: const TextStyle(fontSize: 14, color: Colors.grey),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () {
                  context.read<ConsentBloc>().add(
                    ConsentStartAgeVerification(),
                  );
                },
                child: const Text('Restart'),
              ),
            ],
          ),
        );
    }
  }

  Widget _buildErrorState(final BuildContext context, final String message) => Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, size: 64, color: Colors.red),
            const SizedBox(height: 16),
            const Text(
              'Unable to Continue',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              message,
              style: const TextStyle(fontSize: 16),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () {
                Navigator.of(
                  context,
                ).pop(false); // Return false to indicate failure
              },
              child: const Text('Go Back'),
            ),
          ],
        ),
      ),
    );

  Widget _buildDeclineWarning(
    final BuildContext context,
    final ConsentDeclineWarning state,
  ) => Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.warning, size: 64, color: Colors.orange),
            const SizedBox(height: 16),
            const Text(
              'Required Agreement',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              'You must accept the ${state.consentType.name} to use Steady Yes!',
              style: const TextStyle(fontSize: 16),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                ElevatedButton(
                  onPressed: () {
                    context.read<ConsentBloc>().add(ConsentCancelDecline());
                  },
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.grey),
                  child: const Text('Go Back'),
                ),
                ElevatedButton(
                  onPressed: () {
                    context.read<ConsentBloc>().add(ConsentConfirmDecline());
                  },
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
                  child: const Text('Exit App'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
}
