// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

// Flutter imports:
// Flutter's screen-rotation Orientation clashes with our model's.
import 'package:flutter/material.dart' hide Orientation;

// Project imports:
import 'package:safeword/database/drift_database.dart';
import 'package:safeword/models/experience_preferences.dart';
import 'package:safeword/presentation/widgets/base_scaffold.dart';
import 'package:safeword/presentation/widgets/community_protocols_card.dart';
import 'package:safeword/presentation/widgets/experience_division_picker.dart';
import 'package:safeword/service/experience_preferences_repository.dart';

/// Settings → Preferences (APP-307 FR-1.3): the onboarding "Your
/// experience" choices, revisitable. Changes save the moment they're
/// made.
class PreferencesScreen extends StatefulWidget {
  const PreferencesScreen({this.repository, super.key});

  /// Injectable for tests; defaults to the encrypted app database.
  final ExperiencePreferencesRepository? repository;

  @override
  State<PreferencesScreen> createState() => _PreferencesScreenState();
}

class _PreferencesScreenState extends State<PreferencesScreen> {
  ExperiencePreferencesRepository? _repository;
  ExperienceDivision _division = ExperienceDivision.conservative;
  Orientation _orientation = Orientation.undisclosed;
  bool _loaded = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final repository =
          widget.repository ??
          ExperiencePreferencesRepository(await SafewordDatabase.instance);
      final division = await repository.userDivision();
      final orientation = await repository.userOrientation();
      if (mounted) {
        setState(() {
          _repository = repository;
          _division = division;
          _orientation = orientation;
          _loaded = true;
        });
      }
    } catch (e) {
      debugPrint('Preferences screen could not open the database: $e');
    }
  }

  Future<void> _setDivision(final ExperienceDivision division) async {
    setState(() => _division = division);
    await _repository?.setUserDivision(division);
  }

  Future<void> _setOrientation(final Orientation orientation) async {
    setState(() => _orientation = orientation);
    await _repository?.setUserOrientation(orientation);
  }

  @override
  Widget build(final BuildContext context) {
    final theme = Theme.of(context);
    return BaseScaffold(
      title: 'Preferences',
      canGoBack: true,
      body: !_loaded
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Your lane', style: theme.textTheme.titleLarge),
                  const SizedBox(height: 4),
                  Text(
                    'Saved as you tap. Sessions follow the cozier of your '
                    'two lanes.',
                    style: theme.textTheme.bodyMedium,
                  ),
                  const SizedBox(height: 16),
                  ExperienceDivisionPicker(
                    value: _division,
                    onChanged: _setDivision,
                  ),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: TextButton.icon(
                      onPressed: () => Navigator.of(
                        context,
                      ).pushNamed('/divisionsLearnMore'),
                      icon: const Icon(Icons.help_outline, size: 18),
                      label: const Text('What do the lanes mean?'),
                    ),
                  ),
                  if (_division == ExperienceDivision.libertine) ...[
                    const SizedBox(height: 8),
                    const CommunityProtocolsCard(),
                  ],
                  const SizedBox(height: 24),
                  Text('I am…', style: theme.textTheme.titleLarge),
                  const SizedBox(height: 8),
                  DropdownButtonFormField<Orientation>(
                    initialValue: _orientation,
                    decoration: const InputDecoration(
                      border: OutlineInputBorder(),
                    ),
                    items: [
                      for (final orientation in Orientation.values)
                        DropdownMenuItem(
                          value: orientation,
                          child: Text(orientation.displayName),
                        ),
                    ],
                    onChanged: (final orientation) {
                      if (orientation != null) {
                        _setOrientation(orientation);
                      }
                    },
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Icon(Icons.lock, size: 16, color: theme.hintColor),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Stays on your phone. Your lane is shared only '
                          'when you pair.',
                          style: theme.textTheme.bodySmall,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
    );
  }
}
