// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

// Flutter imports:
import 'package:flutter/material.dart';

// Project imports:
import 'package:safeword/models/experience_preferences.dart';

/// Four selectable cards, one per [ExperienceDivision], with the warm
/// one-liner definitions. Shared by onboarding and Settings so the
/// spectrum always looks and reads the same.
class ExperienceDivisionPicker extends StatelessWidget {
  const ExperienceDivisionPicker({
    required this.value,
    required this.onChanged,
    super.key,
  });

  final ExperienceDivision value;
  final ValueChanged<ExperienceDivision> onChanged;

  @override
  Widget build(final BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      children: [
        for (final division in ExperienceDivision.values)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Card(
              elevation: division == value ? 3 : 1,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
                side: division == value
                    ? BorderSide(color: theme.colorScheme.primary, width: 2)
                    : BorderSide.none,
              ),
              child: ListTile(
                title: Text(
                  division.displayName,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: division == value
                        ? FontWeight.bold
                        : FontWeight.w500,
                  ),
                ),
                subtitle: Text(division.definition),
                trailing: division == value
                    ? Icon(Icons.check_circle, color: theme.colorScheme.primary)
                    : const Icon(Icons.circle_outlined),
                onTap: () => onChanged(division),
              ),
            ),
          ),
      ],
    );
  }
}
