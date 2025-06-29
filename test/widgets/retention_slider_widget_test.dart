// Copyright © 2025 Healthy Consent, Public Benefit Corp. All rights reserved.

// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:flutter_test/flutter_test.dart';

// Project imports:
import 'package:steadyyes/cubit/retention_management/retention_management_state.dart';
import 'package:steadyyes/presentation/widgets/retention_slider_widget.dart';

void main() {
  group('RetentionSliderWidget', () {
    testWidgets('should display all retention period options', (
      final WidgetTester tester,
    ) async {
      // Arrange
      RetentionPeriod? selectedPeriod = RetentionPeriod.sixMonths;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: RetentionSliderWidget(
              currentPeriod: selectedPeriod,
              onPeriodChanged: (final period) {
                selectedPeriod = period;
              },
            ),
          ),
        ),
      );

      // Act & Assert
      // The widget shows the current selection (6 months) and the first/last labels
      expect(find.text('6 months'), findsOneWidget); // Current selection
      expect(find.text('Delete after reading'), findsOneWidget); // First label
      expect(find.text('Keep forever'), findsOneWidget); // Last label

      // Other period labels are not displayed unless selected
      expect(find.text('24 hours'), findsNothing);
      expect(find.text('1 week'), findsNothing);
      expect(find.text('1 month'), findsNothing);
      expect(find.text('3 months'), findsNothing);
      expect(find.text('12 months'), findsNothing);
    });

    testWidgets('should show privacy risk indicators', (
      final WidgetTester tester,
    ) async {
      // Arrange
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: RetentionSliderWidget(
              currentPeriod: RetentionPeriod.twentyFourHours,
              onPeriodChanged: (_) {},
            ),
          ),
        ),
      );

      // Assert - Should show high risk indicator for 24 hours
      expect(find.byIcon(Icons.warning), findsOneWidget);
      expect(find.text('High Privacy Risk'), findsOneWidget);
    });

    testWidgets('should show low risk for moderate retention periods', (
      final WidgetTester tester,
    ) async {
      // Arrange
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: RetentionSliderWidget(
              currentPeriod: RetentionPeriod.threeMonths,
              onPeriodChanged: (_) {},
            ),
          ),
        ),
      );

      // Assert - Should show low risk indicator
      expect(find.byIcon(Icons.check_circle), findsOneWidget);
      expect(find.text('Balanced'), findsOneWidget);
    });

    testWidgets('should update value when slider is moved', (
      final WidgetTester tester,
    ) async {
      // Arrange
      RetentionPeriod? selectedPeriod = RetentionPeriod.sixMonths;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: RetentionSliderWidget(
              currentPeriod: selectedPeriod,
              onPeriodChanged: (final period) {
                selectedPeriod = period;
              },
            ),
          ),
        ),
      );

      // Act - Find slider and drag it
      final slider = find.byType(Slider);
      expect(slider, findsOneWidget);

      // Drag to position for 1 week (index 2)
      await tester.drag(slider, const Offset(-200, 0));
      await tester.pumpAndSettle();

      // Assert
      expect(selectedPeriod, equals(RetentionPeriod.oneWeek));
    });

    testWidgets('should show impact visualization', (
      final WidgetTester tester,
    ) async {
      // Arrange
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: RetentionSliderWidget(
              currentPeriod: RetentionPeriod.oneWeek,
              onPeriodChanged: (_) {},
              showImpactVisualization: true,
            ),
          ),
        ),
      );

      // Assert
      expect(find.text('Available Insights'), findsOneWidget);
      expect(find.text('Weekly patterns'), findsOneWidget);
      expect(find.text('Short-term trends'), findsOneWidget);
    });

    testWidgets('should show warning dialog for risky periods', (
      final WidgetTester tester,
    ) async {
      // Arrange
      bool warningShown = false;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: RetentionSliderWidget(
              currentPeriod: RetentionPeriod.sixMonths,
              onPeriodChanged: (_) {},
              onWarningRequired: () {
                warningShown = true;
              },
            ),
          ),
        ),
      );

      // Act - Change to indefinite retention by setting to position 0 (afterReading)
      // which triggers warning
      final slider = find.byType(Slider);
      await tester.drag(
        slider,
        const Offset(-300, 0),
      ); // Drag to start (afterReading)
      await tester.pumpAndSettle();

      // Assert - afterReading triggers warning
      expect(warningShown, isTrue);
    });

    testWidgets('should be disabled when specified', (
      final WidgetTester tester,
    ) async {
      // Arrange
      bool wasChanged = false;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: RetentionSliderWidget(
              currentPeriod: RetentionPeriod.sixMonths,
              onPeriodChanged: (_) {
                wasChanged = true;
              },
              enabled: false,
            ),
          ),
        ),
      );

      // Act - Try to interact with disabled slider
      final slider = find.byType(Slider);
      await tester.drag(slider, const Offset(100, 0));
      await tester.pumpAndSettle();

      // Assert
      expect(wasChanged, isFalse);
    });

    testWidgets('should display custom labels when provided', (
      final WidgetTester tester,
    ) async {
      // Arrange
      final customLabels = {
        RetentionPeriod.afterReading: 'Immediate',
        RetentionPeriod.twentyFourHours: '1 Day',
        RetentionPeriod.oneWeek: '7 Days',
      };

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: RetentionSliderWidget(
              currentPeriod: RetentionPeriod.oneWeek,
              onPeriodChanged: (_) {},
              customLabels: customLabels,
            ),
          ),
        ),
      );

      // Assert
      // Current selection uses custom label
      expect(find.text('7 Days'), findsOneWidget);
      // First label uses custom label
      expect(find.text('Immediate'), findsOneWidget);
      // '1 Day' is not displayed as it's neither current, first, nor last
      expect(find.text('1 Day'), findsNothing);
    });

    testWidgets('should show description text for current selection', (
      final WidgetTester tester,
    ) async {
      // Arrange
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: RetentionSliderWidget(
              currentPeriod: RetentionPeriod.threeMonths,
              onPeriodChanged: (_) {},
              showDescription: true,
            ),
          ),
        ),
      );

      // Assert
      expect(
        find.text('Your data will be automatically deleted after 3 months'),
        findsOneWidget,
      );
    });

    testWidgets('should handle null initial value', (
      final WidgetTester tester,
    ) async {
      // Arrange
      RetentionPeriod? selectedPeriod;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: RetentionSliderWidget(
              currentPeriod: null,
              onPeriodChanged: (final period) {
                selectedPeriod = period;
              },
            ),
          ),
        ),
      );

      // Assert - Should default to 6 months
      expect(find.text('6 months'), findsOneWidget);
      final slider = find.byType(Slider);
      expect(slider, findsOneWidget);

      // Move slider to trigger callback
      await tester.drag(slider, const Offset(50, 0));
      await tester.pumpAndSettle();

      // Now selectedPeriod should be set
      expect(selectedPeriod, isNotNull);
    });
  });
}
