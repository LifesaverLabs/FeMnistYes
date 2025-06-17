// Copyright © 2025 Healthy Consent, Public Benefit Corp. All rights reserved.

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/consent_type.dart';
import '../bloc/consent_bloc.dart';
import '../bloc/consent_event.dart';

class OptionalConsentsWidget extends StatelessWidget {
  final List<ConsentType> optionalConsents;
  final Map<ConsentTypeId, bool> selections;

  const OptionalConsentsWidget({
    super.key,
    required this.optionalConsents,
    required this.selections,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Header
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.grey[50],
            border: Border(
              bottom: BorderSide(color: Colors.grey[300]!),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Optional Agreements',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'These agreements are optional. You can change your choices later in settings.',
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.grey[600],
                ),
              ),
            ],
          ),
        ),

        // Optional consent list
        Expanded(
          child: ListView.separated(
            padding: const EdgeInsets.all(20),
            itemCount: optionalConsents.length,
            separatorBuilder: (context, index) => const SizedBox(height: 16),
            itemBuilder: (context, index) {
              final consent = optionalConsents[index];
              final isSelected = selections[consent.id] ?? false;

              return Container(
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey[300]!),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: CheckboxListTile(
                  value: isSelected,
                  onChanged: (bool? value) {
                    context.read<ConsentBloc>().add(
                      ConsentToggleOptional(
                        consentTypeId: consent.id,
                        isAccepted: value ?? false,
                      ),
                    );
                  },
                  title: Text(
                    consent.name,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 4),
                      Text(
                        consent.description,
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey[600],
                        ),
                      ),
                      const SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: _getCategoryColor(consent.category),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          _getCategoryLabel(consent.category),
                          style: const TextStyle(
                            fontSize: 12,
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                  controlAffinity: ListTileControlAffinity.leading,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  activeColor: Colors.blue,
                  checkColor: Colors.white,
                ),
              );
            },
          ),
        ),

        // Action buttons
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white,
            border: Border(
              top: BorderSide(color: Colors.grey[300]!),
            ),
          ),
          child: Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () {
                    context.read<ConsentBloc>().add(ConsentSkipOptional());
                  },
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    side: BorderSide(color: Colors.grey[400]!),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  child: const Text(
                    'Skip',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: ElevatedButton(
                  onPressed: () {
                    context.read<ConsentBloc>().add(ConsentSubmitOptional());
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  child: const Text(
                    'Continue',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Color _getCategoryColor(ConsentCategory category) {
    switch (category) {
      case ConsentCategory.marketing:
        return Colors.purple;
      case ConsentCategory.privacy:
        return Colors.blue;
      case ConsentCategory.research:
        return Colors.green;
      case ConsentCategory.safety:
        return Colors.orange;
      default:
        return Colors.grey;
    }
  }

  String _getCategoryLabel(ConsentCategory category) {
    switch (category) {
      case ConsentCategory.marketing:
        return 'Marketing';
      case ConsentCategory.privacy:
        return 'Privacy';
      case ConsentCategory.research:
        return 'Research';
      case ConsentCategory.safety:
        return 'Safety';
      default:
        return 'General';
    }
  }
}