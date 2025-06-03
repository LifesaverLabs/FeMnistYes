import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/consent_repository_impl.dart';
import '../bloc/consent_bloc.dart';
import '../bloc/consent_event.dart';
import '../bloc/consent_state.dart';
import '../widgets/age_verification_widget.dart';
import '../widgets/consent_document_widget.dart';
import '../widgets/optional_consents_widget.dart';

class ConsentOnboardingScreen extends StatelessWidget {
  final String userId;

  const ConsentOnboardingScreen({
    super.key,
    required this.userId,
  });

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => ConsentBloc(
        repository: ConsentRepositoryImpl(),
        userId: userId,
      )..add(ConsentStartAgeVerification()),
      child: Scaffold(
        appBar: AppBar(
          title: const Text('User Agreements'),
          backgroundColor: Colors.white,
          foregroundColor: Colors.black,
          elevation: 0,
        ),
        body: BlocConsumer<ConsentBloc, ConsentState>(
          listener: (context, state) {
            if (state is ConsentCompleted) {
              // Navigate back to onboarding flow
              Navigator.of(context).pop(true); // Return true to indicate completion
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
          builder: (context, state) {
            return Column(
              children: [
                // Progress indicator
                if (state is ConsentProgress) _buildProgressIndicator(state),
                
                // Main content
                Expanded(
                  child: _buildContent(context, state),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildProgressIndicator(ConsentProgress state) {
    return Container(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          Text(
            'Step ${state.currentStep} of ${state.totalSteps}',
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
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
  }

  Widget _buildContent(BuildContext context, ConsentState state) {
    switch (state.runtimeType) {
      case ConsentInitial _:
        return const Center(
          child: CircularProgressIndicator(),
        );

      case ConsentLoading _:
        return const Center(
          child: CircularProgressIndicator(),
        );

      case ConsentAgeVerification _:
        return const AgeVerificationWidget();

      case ConsentAgeVerified _:
        return const Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.check_circle,
                size: 64,
                color: Colors.green,
              ),
              SizedBox(height: 16),
              Text(
                'Age Verified!',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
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

      case ConsentAgeVerificationFailed _:
        final failedState = state as ConsentAgeVerificationFailed;
        return _buildErrorState(context, failedState.message);

      case ConsentDocumentDisplay _:
        final docState = state as ConsentDocumentDisplay;
        return ConsentDocumentWidget(
          document: docState.document,
          consentType: docState.consentType,
          hasScrolledToBottom: docState.hasScrolledToBottom,
          canAccept: docState.canAccept,
        );

      case ConsentOptionalDisplay _:
        final optionalState = state as ConsentOptionalDisplay;
        return OptionalConsentsWidget(
          optionalConsents: optionalState.optionalConsents,
          selections: optionalState.selections,
        );

      case ConsentProgress _:
        final progressState = state as ConsentProgress;
        return Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.check_circle,
                size: 64,
                color: Colors.blue,
              ),
              SizedBox(height: 16),
              Text(
                'Progress Updated',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: 8),
              Text(
                'Step ${progressState.currentStep} of ${progressState.totalSteps} completed',
                style: TextStyle(fontSize: 16),
                textAlign: TextAlign.center,
              ),
              SizedBox(height: 16),
              CircularProgressIndicator(),
            ],
          ),
        );

      case ConsentDeclineWarning _:
        final warningState = state as ConsentDeclineWarning;
        return _buildDeclineWarning(context, warningState);

      case ConsentError _:
        final errorState = state as ConsentError;
        return _buildErrorState(context, errorState.message);

      case ConsentCompleted _:
        return const Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.check_circle,
                size: 64,
                color: Colors.green,
              ),
              SizedBox(height: 16),
              Text(
                'Consent Setup Complete!',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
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
              Icon(
                Icons.error_outline,
                size: 64,
                color: Colors.orange,
              ),
              SizedBox(height: 16),
              Text(
                'Unexpected State',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: 8),
              Text(
                'State: ${state.runtimeType}',
                style: TextStyle(fontSize: 14, color: Colors.grey),
                textAlign: TextAlign.center,
              ),
              SizedBox(height: 16),
              ElevatedButton(
                onPressed: () {
                  context.read<ConsentBloc>().add(ConsentStartAgeVerification());
                },
                child: Text('Restart'),
              ),
            ],
          ),
        );
    }
  }

  Widget _buildErrorState(BuildContext context, String message) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.error_outline,
              size: 64,
              color: Colors.red,
            ),
            const SizedBox(height: 16),
            Text(
              'Unable to Continue',
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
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
                Navigator.of(context).pop(false); // Return false to indicate failure
              },
              child: const Text('Go Back'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDeclineWarning(BuildContext context, ConsentDeclineWarning state) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.warning,
              size: 64,
              color: Colors.orange,
            ),
            const SizedBox(height: 16),
            Text(
              'Required Agreement',
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'You must accept the ${state.consentType.name} to use Safer Yes!',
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
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.grey,
                  ),
                  child: const Text('Go Back'),
                ),
                ElevatedButton(
                  onPressed: () {
                    context.read<ConsentBloc>().add(ConsentConfirmDecline());
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.red,
                  ),
                  child: const Text('Exit App'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}