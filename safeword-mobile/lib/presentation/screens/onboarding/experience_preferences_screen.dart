// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

// Flutter imports:
// Flutter's screen-rotation Orientation clashes with our model's.
import 'package:flutter/material.dart' hide Orientation;

// Package imports:
import 'package:flutter_bloc/flutter_bloc.dart';

// Project imports:
import 'package:safeword/cubit/onboarding/onboarding_cubit.dart';
import 'package:safeword/models/experience_preferences.dart';
import 'package:safeword/presentation/widgets/base_scaffold.dart';
import 'package:safeword/presentation/widgets/experience_division_picker.dart';

/// Onboarding step: "Your experience" (APP-307 FR-1.1).
///
/// Collects the experience division (required, defaults Conservative —
/// absence of information narrows, never widens) and orientation
/// (optional, Prefer-not-to-say honored). Both revisitable later in
/// Settings → Preferences.
class ExperiencePreferencesScreen extends StatefulWidget {
  const ExperiencePreferencesScreen({this.onContinue, super.key});

  /// Test seam; defaults to storing via [OnboardingCubit] and pushing
  /// the PIN setup step.
  final void Function(ExperienceDivision division, Orientation orientation)?
  onContinue;

  @override
  State<ExperiencePreferencesScreen> createState() =>
      _ExperiencePreferencesScreenState();
}

class _ExperiencePreferencesScreenState
    extends State<ExperiencePreferencesScreen> {
  ExperienceDivision _division = ExperienceDivision.conservative;
  Orientation _orientation = Orientation.undisclosed;

  void _continue() {
    final onContinue = widget.onContinue;
    if (onContinue != null) {
      onContinue(_division, _orientation);
      return;
    }
    context.read<OnboardingCubit>().setExperiencePreferences(
      division: _division.wire,
      orientation: _orientation == Orientation.undisclosed
          ? null
          : _orientation.wire,
    );
    context.read<OnboardingCubit>().proceedToPinSetup();
    Navigator.of(context).pushNamed('/onboardingPinSetup');
  }

  @override
  Widget build(final BuildContext context) {
    final theme = Theme.of(context);
    return BaseScaffold(
      title: 'Your Experience',
      canGoBack: true,
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('How wide is your world?', style: theme.textTheme.titleLarge),
            const SizedBox(height: 4),
            Text(
              'Pick your lane. Change it anytime.',
              style: theme.textTheme.bodyMedium,
            ),
            const SizedBox(height: 16),
            ExperienceDivisionPicker(
              value: _division,
              onChanged: (final division) =>
                  setState(() => _division = division),
            ),
            const SizedBox(height: 24),
            Text('I am…', style: theme.textTheme.titleLarge),
            const SizedBox(height: 8),
            DropdownButtonFormField<Orientation>(
              initialValue: _orientation,
              decoration: const InputDecoration(border: OutlineInputBorder()),
              items: [
                for (final orientation in Orientation.values)
                  DropdownMenuItem(
                    value: orientation,
                    child: Text(orientation.displayName),
                  ),
              ],
              onChanged: (final orientation) => setState(
                () => _orientation = orientation ?? Orientation.undisclosed,
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Icon(Icons.lock, size: 16, color: theme.hintColor),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Stays on your phone. Your lane is shared only when '
                    'you pair.',
                    style: theme.textTheme.bodySmall,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _continue,
                child: const Text('Continue'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
