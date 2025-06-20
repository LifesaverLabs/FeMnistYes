// Copyright © 2025 Healthy Consent, Public Benefit Corp. All rights reserved.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:steadyyes/presentation/widgets/retention_slider_widget.dart';
import 'package:steadyyes/cubit/retention_management/retention_management_state.dart';

void main() {
  group('RetentionSliderWidget', () {
    testWidgets('should display all retention period options', (WidgetTester tester) async {
      // Arrange
      RetentionPeriod? selectedPeriod = RetentionPeriod.sixMonths;
      
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: RetentionSliderWidget(
              currentPeriod: selectedPeriod,
              onPeriodChanged: (period) {
                selectedPeriod = period;
              },
            ),
          ),
        ),
      );

      // Act & Assert
      expect(find.text('Delete after reading'), findsOneWidget);
      expect(find.text('24 hours'), findsOneWidget);
      expect(find.text('1 week'), findsOneWidget);
      expect(find.text('1 month'), findsOneWidget);
      expect(find.text('3 months'), findsOneWidget);
      expect(find.text('6 months'), findsOneWidget);
      expect(find.text('12 months'), findsOneWidget);
      expect(find.text('Keep forever'), findsOneWidget);
    });

    testWidgets('should show privacy risk indicators', (WidgetTester tester) async {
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

    testWidgets('should show low risk for moderate retention periods', (WidgetTester tester) async {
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

    testWidgets('should update value when slider is moved', (WidgetTester tester) async {
      // Arrange
      RetentionPeriod? selectedPeriod = RetentionPeriod.sixMonths;
      
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: RetentionSliderWidget(
              currentPeriod: selectedPeriod,
              onPeriodChanged: (period) {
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

    testWidgets('should show impact visualization', (WidgetTester tester) async {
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

    testWidgets('should show warning dialog for risky periods', (WidgetTester tester) async {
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

      // Act - Change to indefinite retention
      final slider = find.byType(Slider);
      await tester.drag(slider, const Offset(300, 0)); // Drag to end
      await tester.pumpAndSettle();

      // Assert
      expect(warningShown, isTrue);
    });

    testWidgets('should be disabled when specified', (WidgetTester tester) async {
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

    testWidgets('should display custom labels when provided', (WidgetTester tester) async {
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
      expect(find.text('7 Days'), findsOneWidget);
      expect(find.text('1 Day'), findsOneWidget);
    });

    testWidgets('should show description text for current selection', (WidgetTester tester) async {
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
      expect(find.text('Your data will be automatically deleted after 3 months'), findsOneWidget);
    });

    testWidgets('should handle null initial value', (WidgetTester tester) async {
      // Arrange
      RetentionPeriod? selectedPeriod;
      
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: RetentionSliderWidget(
              currentPeriod: null,
              onPeriodChanged: (period) {
                selectedPeriod = period;
              },
            ),
          ),
        ),
      );

      // Assert - Should default to 6 months
      final slider = find.byType(Slider);
      expect(slider, findsOneWidget);
      
      // Interact to get value
      await tester.tap(find.text('6 months'));
      await tester.pumpAndSettle();
      
      expect(selectedPeriod, isNotNull);
    });
  });
}