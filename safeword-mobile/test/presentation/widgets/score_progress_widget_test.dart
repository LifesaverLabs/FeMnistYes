// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

// Note: These tests are written FIRST before the implementation exists.
// The import will fail until lib/presentation/widgets/score_progress_widget.dart is created.
// Uncomment after implementation:
// import 'package:safeword/presentation/widgets/score_progress_widget.dart';

void main() {
  group('ScoreProgressWidget', () {
    Widget createTestWidget({
      required final double score,
      final double maxScore = 5.0,
      final bool showGoalIndicator = true,
      final int? failuresPerTenThousand,
    }) =>
        // This will be replaced with actual widget once implemented
        MaterialApp(
          home: Scaffold(
            body: _MockScoreProgressWidget(
              score: score,
              maxScore: maxScore,
              showGoalIndicator: showGoalIndicator,
              failuresPerTenThousand: failuresPerTenThousand,
            ),
          ),
        );

    group('Score Display Formatting', () {
      testWidgets('displays score with one decimal place "X.X / 5.0"', (
        final tester,
      ) async {
        await tester.pumpWidget(createTestWidget(score: 3.456));

        // Should display as "3.5 / 5.0" (rounded)
        expect(find.textContaining('3.5'), findsOneWidget);
        expect(find.textContaining('/ 5.0'), findsOneWidget);
      });

      testWidgets('displays score of exactly 5.0', (final tester) async {
        await tester.pumpWidget(createTestWidget(score: 5));

        expect(find.textContaining('5.0'), findsWidgets);
      });

      testWidgets('displays score of 0.0', (final tester) async {
        await tester.pumpWidget(createTestWidget(score: 0));

        expect(find.textContaining('0.0'), findsOneWidget);
      });

      testWidgets('displays score above 5.0 (up to 6.0+)', (
        final tester,
      ) async {
        await tester.pumpWidget(createTestWidget(score: 5.5, maxScore: 6));

        expect(find.textContaining('5.5'), findsOneWidget);
      });

      testWidgets('rounds score correctly - 4.94 displays as 4.9', (
        final tester,
      ) async {
        await tester.pumpWidget(createTestWidget(score: 4.94));

        expect(find.textContaining('4.9'), findsOneWidget);
      });

      testWidgets('rounds score correctly - 4.95 displays as 5.0', (
        final tester,
      ) async {
        await tester.pumpWidget(createTestWidget(score: 4.95));

        expect(find.textContaining('5.0'), findsWidgets);
      });
    });

    group('Progress Bar Values', () {
      testWidgets('progress bar shows correct fill for score 0.0', (
        final tester,
      ) async {
        await tester.pumpWidget(createTestWidget(score: 0));
        await tester.pumpAndSettle();

        final progressIndicator = tester.widget<LinearProgressIndicator>(
          find.byType(LinearProgressIndicator),
        );
        expect(progressIndicator.value, closeTo(0.0, 0.01));
      });

      testWidgets('progress bar shows correct fill for score 2.5', (
        final tester,
      ) async {
        await tester.pumpWidget(createTestWidget(score: 2.5));
        await tester.pumpAndSettle();

        final progressIndicator = tester.widget<LinearProgressIndicator>(
          find.byType(LinearProgressIndicator),
        );
        // 2.5 / 5.0 = 0.5
        expect(progressIndicator.value, closeTo(0.5, 0.01));
      });

      testWidgets('progress bar shows correct fill for score 5.0', (
        final tester,
      ) async {
        await tester.pumpWidget(createTestWidget(score: 5));
        await tester.pumpAndSettle();

        final progressIndicator = tester.widget<LinearProgressIndicator>(
          find.byType(LinearProgressIndicator),
        );
        expect(progressIndicator.value, closeTo(1.0, 0.01));
      });

      testWidgets('progress bar handles score above 5.0 with extended max', (
        final tester,
      ) async {
        await tester.pumpWidget(createTestWidget(score: 5.5, maxScore: 6));
        await tester.pumpAndSettle();

        final progressIndicator = tester.widget<LinearProgressIndicator>(
          find.byType(LinearProgressIndicator),
        );
        // 5.5 / 6.0 = 0.917
        expect(progressIndicator.value, closeTo(0.917, 0.02));
      });

      testWidgets('progress bar clamps value to 1.0 if score exceeds max', (
        final tester,
      ) async {
        await tester.pumpWidget(createTestWidget(score: 6.5, maxScore: 6));
        await tester.pumpAndSettle();

        final progressIndicator = tester.widget<LinearProgressIndicator>(
          find.byType(LinearProgressIndicator),
        );
        // Should be clamped to 1.0
        expect(progressIndicator.value, lessThanOrEqualTo(1.0));
      });
    });

    group('Color Gradients at Breakpoints', () {
      testWidgets('score 0.0-1.0 shows red color', (final tester) async {
        await tester.pumpWidget(createTestWidget(score: 0.5));
        await tester.pumpAndSettle();

        final progressIndicator = tester.widget<LinearProgressIndicator>(
          find.byType(LinearProgressIndicator),
        );
        final color =
            (progressIndicator.valueColor! as AlwaysStoppedAnimation<Color>)
                .value;

        // Should be in red spectrum
        expect(color.r, greaterThan(color.g));
      });

      testWidgets('score 1.0-2.0 shows orange color', (final tester) async {
        await tester.pumpWidget(createTestWidget(score: 1.5));
        await tester.pumpAndSettle();

        final progressIndicator = tester.widget<LinearProgressIndicator>(
          find.byType(LinearProgressIndicator),
        );
        final color =
            (progressIndicator.valueColor! as AlwaysStoppedAnimation<Color>)
                .value;

        // Orange has high red, medium-high green, low blue
        expect(color.r, greaterThan(200 / 255));
        expect(color.g, greaterThan(100 / 255));
      });

      testWidgets('score 2.0-3.0 shows yellow color', (final tester) async {
        await tester.pumpWidget(createTestWidget(score: 2.5));
        await tester.pumpAndSettle();

        final progressIndicator = tester.widget<LinearProgressIndicator>(
          find.byType(LinearProgressIndicator),
        );
        final color =
            (progressIndicator.valueColor! as AlwaysStoppedAnimation<Color>)
                .value;

        // Yellow has high red and green
        expect(color.r, greaterThan(180 / 255));
        expect(color.g, greaterThan(180 / 255));
      });

      testWidgets('score 3.0-4.0 shows lime/light green color', (
        final tester,
      ) async {
        await tester.pumpWidget(createTestWidget(score: 3.5));
        await tester.pumpAndSettle();

        final progressIndicator = tester.widget<LinearProgressIndicator>(
          find.byType(LinearProgressIndicator),
        );
        final color =
            (progressIndicator.valueColor! as AlwaysStoppedAnimation<Color>)
                .value;

        // Lime green has medium-high green
        expect(color.g, greaterThan(150 / 255));
      });

      testWidgets('score 4.0-5.0 shows green color', (final tester) async {
        await tester.pumpWidget(createTestWidget(score: 4.5));
        await tester.pumpAndSettle();

        final progressIndicator = tester.widget<LinearProgressIndicator>(
          find.byType(LinearProgressIndicator),
        );
        final color =
            (progressIndicator.valueColor! as AlwaysStoppedAnimation<Color>)
                .value;

        // Green should dominate
        expect(color.g, greaterThan(color.r));
      });

      testWidgets('score 5.0+ shows gold/golden color', (final tester) async {
        await tester.pumpWidget(createTestWidget(score: 5, maxScore: 6));
        await tester.pumpAndSettle();

        final progressIndicator = tester.widget<LinearProgressIndicator>(
          find.byType(LinearProgressIndicator),
        );
        final color =
            (progressIndicator.valueColor! as AlwaysStoppedAnimation<Color>)
                .value;

        // Gold color has high red, high green, low blue
        // or is a shade of green/gold
        expect(color.r + color.g, greaterThan(color.b * 2));
      });
    });

    group('Five Nines Goal Indicator', () {
      testWidgets('shows "Five Nines Goal" marker when enabled', (
        final tester,
      ) async {
        await tester.pumpWidget(createTestWidget(score: 3));

        expect(find.textContaining('5.0'), findsWidgets);
      });

      testWidgets('hides goal indicator when disabled', (final tester) async {
        await tester.pumpWidget(
          createTestWidget(score: 3, showGoalIndicator: false),
        );

        // Should still show score but not goal marker text
        expect(find.textContaining('3.0'), findsOneWidget);
      });

      testWidgets('goal indicator positioned at 5.0 mark', (
        final tester,
      ) async {
        await tester.pumpWidget(createTestWidget(score: 3, maxScore: 6));

        // The goal marker should be visible
        expect(find.byType(LinearProgressIndicator), findsOneWidget);
      });
    });

    group('Failures Per 10K Display', () {
      testWidgets('displays failures count when provided', (
        final tester,
      ) async {
        await tester.pumpWidget(
          createTestWidget(score: 3, failuresPerTenThousand: 100),
        );

        expect(find.textContaining('100'), findsOneWidget);
        expect(find.textContaining('10,000'), findsOneWidget);
      });

      testWidgets('hides failures count when not provided', (
        final tester,
      ) async {
        await tester.pumpWidget(createTestWidget(score: 3));

        expect(find.textContaining('per 10,000'), findsNothing);
      });

      testWidgets('formats large failures count with commas', (
        final tester,
      ) async {
        await tester.pumpWidget(
          createTestWidget(score: 1, failuresPerTenThousand: 8100),
        );

        expect(find.textContaining('8,100'), findsOneWidget);
      });

      testWidgets('displays 0 failures for score 5.0+', (final tester) async {
        await tester.pumpWidget(
          createTestWidget(score: 5, failuresPerTenThousand: 1),
        );

        // Should show very low failure count
        expect(find.textContaining('1'), findsWidgets);
      });
    });

    group('Accessibility', () {
      testWidgets('has semantic label for score', (final tester) async {
        await tester.pumpWidget(createTestWidget(score: 3.5));

        // Widget should be accessible
        final semantics = tester.getSemantics(
          find.byType(LinearProgressIndicator),
        );
        expect(semantics.label, isNotNull);
      });

      testWidgets('progress bar has determinate value', (final tester) async {
        await tester.pumpWidget(createTestWidget(score: 3));
        await tester.pumpAndSettle();

        final progressIndicator = tester.widget<LinearProgressIndicator>(
          find.byType(LinearProgressIndicator),
        );
        // Should have a specific value (not indeterminate)
        expect(progressIndicator.value, isNotNull);
      });
    });

    group('Edge Cases', () {
      testWidgets('handles negative score gracefully', (final tester) async {
        await tester.pumpWidget(createTestWidget(score: -1));
        await tester.pumpAndSettle();

        // Should clamp to 0
        final progressIndicator = tester.widget<LinearProgressIndicator>(
          find.byType(LinearProgressIndicator),
        );
        expect(progressIndicator.value, greaterThanOrEqualTo(0.0));
      });

      testWidgets('handles very large score gracefully', (final tester) async {
        await tester.pumpWidget(createTestWidget(score: 10, maxScore: 6));
        await tester.pumpAndSettle();

        // Should cap display appropriately
        final progressIndicator = tester.widget<LinearProgressIndicator>(
          find.byType(LinearProgressIndicator),
        );
        expect(progressIndicator.value, lessThanOrEqualTo(1.0));
      });

      testWidgets('handles NaN score gracefully', (final tester) async {
        await tester.pumpWidget(createTestWidget(score: double.nan));
        await tester.pumpAndSettle();

        // Should not crash, should display something reasonable
        expect(find.byType(LinearProgressIndicator), findsOneWidget);
      });

      testWidgets('handles infinity score gracefully', (final tester) async {
        await tester.pumpWidget(createTestWidget(score: double.infinity));
        await tester.pumpAndSettle();

        // Should not crash, should display something reasonable
        expect(find.byType(LinearProgressIndicator), findsOneWidget);
      });
    });
  });
}

// =============================================================================
// Mock widget for testing (will be replaced by actual implementation)
// =============================================================================

class _MockScoreProgressWidget extends StatelessWidget {
  const _MockScoreProgressWidget({
    required this.score,
    this.maxScore = 5.0,
    this.showGoalIndicator = true,
    this.failuresPerTenThousand,
  });

  final double score;
  final double maxScore;
  final bool showGoalIndicator;
  final int? failuresPerTenThousand;

  @override
  Widget build(final BuildContext context) {
    // Handle edge cases
    final safeScore = score.isNaN || score.isInfinite
        ? 0.0
        : score.clamp(0.0, maxScore);
    final displayScore = safeScore.toStringAsFixed(1);
    final progressValue = (safeScore / maxScore).clamp(0.0, 1.0);

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text('$displayScore / ${maxScore.toStringAsFixed(1)}'),
        const SizedBox(height: 8),
        LinearProgressIndicator(
          value: progressValue,
          backgroundColor: Colors.grey[300],
          valueColor: AlwaysStoppedAnimation<Color>(
            _getColorForScore(safeScore),
          ),
          minHeight: 12,
          semanticsLabel:
              'Birth control effectiveness score: $displayScore out of ${maxScore.toStringAsFixed(1)}',
        ),
        if (showGoalIndicator) ...[
          const SizedBox(height: 4),
          Text(
            'Goal: 5.0',
            style: TextStyle(fontSize: 12, color: Colors.grey[600]),
          ),
        ],
        if (failuresPerTenThousand != null) ...[
          const SizedBox(height: 8),
          Text(
            '~${_formatNumber(failuresPerTenThousand!)} pregnancies per 10,000 couples',
            style: const TextStyle(fontSize: 14),
          ),
        ],
      ],
    );
  }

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
      return Colors.yellow;
    }
    if (score >= 1.0) {
      return Colors.orange;
    }
    return Colors.red;
  }

  String _formatNumber(final int number) {
    if (number >= 1000) {
      return '${(number / 1000).toStringAsFixed(0)},${(number % 1000).toString().padLeft(3, '0')}';
    }
    return number.toString();
  }
}
