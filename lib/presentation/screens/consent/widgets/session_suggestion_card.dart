// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

// Flutter imports:
import 'package:flutter/material.dart';

// Project imports:
import 'package:safeword/service/session_suggestion_service.dart';

/// Dismissible both-Green session suggestion shown at the top of the
/// consent home (PRD FR-3.2/FR-3.3). Renders nothing until the
/// [SessionSuggestionService] produces a suggestion; the rate limiter
/// already ran by then, so dismissing simply hides it.
class SessionSuggestionCard extends StatelessWidget {
  const SessionSuggestionCard({this.service, super.key});

  /// Injectable for tests; defaults to [SessionSuggestionService.appInstance].
  final SessionSuggestionService? service;

  @override
  Widget build(final BuildContext context) {
    final activeService = service ?? SessionSuggestionService.appInstance;
    if (activeService == null) {
      return const SizedBox.shrink();
    }
    return ValueListenableBuilder<SessionSuggestion?>(
      valueListenable: activeService.current,
      builder: (final context, final suggestion, _) {
        if (suggestion == null) {
          return const SizedBox.shrink();
        }
        return Card(
          elevation: 4,
          color: Theme.of(context).colorScheme.primaryContainer,
          margin: const EdgeInsets.only(bottom: 16),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Icon(
                  Icons.favorite,
                  size: 32,
                  color: Theme.of(context).colorScheme.primary,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        suggestion.title,
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 4),
                      Text(suggestion.body),
                    ],
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.close),
                  tooltip: 'Dismiss',
                  onPressed: activeService.dismiss,
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
