// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'package:flutter/material.dart';

/// A widget that displays a birth control effectiveness score with a progress bar.
///
/// The widget shows:
/// - A numeric score display (e.g., "3.5 / 5.0")
/// - A colored progress bar that fills based on the score
/// - Optional "Five Nines Goal" indicator at the 5.0 mark
/// - Optional failures per 100,000 couples display
///
/// This is a TRUE Five Nines reliability scale where each integer score
/// represents one "nine" of reliability:
/// - Score 5.0 = 1 per 100k = 99.999% (Five Nines) - Gold
/// - Score 4.0 = 10 per 100k = 99.99% (Four Nines) - Green
/// - Score 3.0 = 100 per 100k = 99.9% (Three Nines) - Light Green
/// - Score 2.0 = 1,000 per 100k = 99% (Two Nines) - Yellow
/// - Score 1.0 = 10,000 per 100k = 90% (One Nine) - Orange
/// - Score 0.0 = >10,000 per 100k = <90% (Zero Nines) - Red
class ScoreProgressWidget extends StatelessWidget {
  const ScoreProgressWidget({
    required this.score,
    this.maxScore = 5.0,
    this.showGoalIndicator = true,
    this.failuresPerHundredThousand,
    this.height = 12.0,
    this.showScoreText = true,
    this.showFailuresText = true,
    super.key,
  });

  /// The current score to display (typically 0.0-6.0)
  final double score;

  /// The maximum score for the progress bar (default 5.0, can be 6.0 for ultra-reliable)
  final double maxScore;

  /// Whether to show the "Five Nines Goal" indicator
  final bool showGoalIndicator;

  /// Optional number of failures per 100,000 couples to display
  final int? failuresPerHundredThousand;

  /// Height of the progress bar
  final double height;

  /// Whether to show the score text above the bar
  final bool showScoreText;

  /// Whether to show the failures text below the bar
  final bool showFailuresText;

  @override
  Widget build(final BuildContext context) {
    // Handle edge cases
    final safeScore = _getSafeScore(score);
    final displayScore = safeScore.toStringAsFixed(1);
    final progressValue = (safeScore / maxScore).clamp(0.0, 1.0);
    final theme = Theme.of(context);

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (showScoreText) ...[
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Score: $displayScore / ${maxScore.toStringAsFixed(1)}',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              if (safeScore >= 5.0)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: _goldColor,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Text(
                    'Five Nines',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 8),
        ],
        Stack(
          children: [
            // Background and progress bar
            ClipRRect(
              borderRadius: BorderRadius.circular(height / 2),
              child: LinearProgressIndicator(
                value: progressValue,
                backgroundColor: Colors.grey[300],
                valueColor: AlwaysStoppedAnimation<Color>(
                  _getColorForScore(safeScore),
                ),
                minHeight: height,
                semanticsLabel:
                    'Birth control effectiveness score: $displayScore out of ${maxScore.toStringAsFixed(1)}',
              ),
            ),
            // Goal indicator at 5.0 mark
            if (showGoalIndicator && maxScore > 5.0)
              Positioned(
                left: _calculateGoalPosition(context),
                top: 0,
                bottom: 0,
                child: Container(
                  width: 2,
                  color: Colors.black54,
                ),
              ),
          ],
        ),
        if (showGoalIndicator) ...[
          const SizedBox(height: 4),
          Text(
            'Goal: 5.0 (Five Nines - 99.999% reliable)',
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey[600],
            ),
          ),
        ],
        if (showFailuresText && failuresPerHundredThousand != null) ...[
          const SizedBox(height: 8),
          Text(
            '~${_formatNumber(failuresPerHundredThousand!)} pregnancies per 100,000 couples over 12 years',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: _getColorForScore(safeScore),
              fontWeight: FontWeight.w500,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ],
    );
  }

  /// Sanitizes the score to handle edge cases like NaN, infinity, and negatives.
  double _getSafeScore(final double rawScore) {
    if (rawScore.isNaN || rawScore.isInfinite) {
      return 0.0;
    }
    return rawScore.clamp(0.0, maxScore);
  }

  /// Returns the appropriate color based on the score value.
  Color _getColorForScore(final double score) {
    if (score >= 5.0) {
      return _goldColor;
    }
    if (score >= 4.0) {
      return Colors.green;
    }
    if (score >= 3.0) {
      return Colors.lightGreen;
    }
    if (score >= 2.0) {
      return Colors.yellow.shade700;
    }
    if (score >= 1.0) {
      return Colors.orange;
    }
    return Colors.red;
  }

  /// Gold color for "Five Nines" achievement.
  static const Color _goldColor = Color(0xFFFFD700);

  /// Calculates the horizontal position of the 5.0 goal marker.
  double _calculateGoalPosition(final BuildContext context) {
    // This is approximate - actual calculation would need LayoutBuilder
    final screenWidth = MediaQuery.of(context).size.width;
    const padding = 32.0; // Approximate padding
    final barWidth = screenWidth - padding;
    return (5.0 / maxScore) * barWidth;
  }

  /// Formats a number with comma separators for thousands.
  String _formatNumber(final int number) {
    if (number >= 1000) {
      final thousands = number ~/ 1000;
      final remainder = number % 1000;
      return '$thousands,${remainder.toString().padLeft(3, '0')}';
    }
    return number.toString();
  }
}

/// A compact version of the score progress widget for list items.
class CompactScoreWidget extends StatelessWidget {
  const CompactScoreWidget({
    required this.score,
    this.maxScore = 5.0,
    this.showLabel = true,
    super.key,
  });

  /// The score to display
  final double score;

  /// Maximum score for normalization
  final double maxScore;

  /// Whether to show the "Score:" label
  final bool showLabel;

  @override
  Widget build(final BuildContext context) {
    final safeScore = score.isNaN || score.isInfinite
        ? 0.0
        : score.clamp(0.0, maxScore);

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (showLabel)
          Text(
            'Score: ',
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey[600],
            ),
          ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
          decoration: BoxDecoration(
            color: _getColorForScore(safeScore).withValues(alpha: 0.2),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: _getColorForScore(safeScore),
              width: 1,
            ),
          ),
          child: Text(
            '${safeScore.toStringAsFixed(1)} / ${maxScore.toStringAsFixed(1)}',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: _getColorForScore(safeScore),
            ),
          ),
        ),
      ],
    );
  }

  /// Returns the appropriate color based on the score value.
  Color _getColorForScore(final double score) {
    if (score >= 5.0) {
      return const Color(0xFFFFD700); // Gold
    }
    if (score >= 4.0) {
      return Colors.green;
    }
    if (score >= 3.0) {
      return Colors.lightGreen;
    }
    if (score >= 2.0) {
      return Colors.yellow.shade700;
    }
    if (score >= 1.0) {
      return Colors.orange;
    }
    return Colors.red;
  }
}
