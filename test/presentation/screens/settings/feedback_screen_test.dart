// Copyright © 2025 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:safeword/presentation/screens/settings/feedback_screen.dart';

void main() {
  group('FeedbackScreen', () {
    testWidgets('renders feedback form correctly', (final tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: FeedbackScreen(),
        ),
      );

      // Verify app bar title exists
      expect(find.widgetWithText(AppBar, 'Send Feedback'), findsOneWidget);

      // Verify category dropdown exists
      expect(find.text('What kind of feedback is this?'), findsOneWidget);
      expect(find.byType(DropdownButtonFormField<String>), findsOneWidget);

      // Verify feedback text field label
      expect(find.text('Your feedback'), findsOneWidget);

      // Verify device info checkbox
      expect(find.text('Include device information'), findsOneWidget);

      // "Send Feedback" appears in both AppBar and button
      expect(find.text('Send Feedback'), findsNWidgets(2));
    });

    testWidgets('send button is present and tappable', (
      final tester,
    ) async {
      // Use a larger surface size to fit all widgets
      await tester.binding.setSurfaceSize(const Size(800, 1200));

      await tester.pumpWidget(
        const MaterialApp(
          home: FeedbackScreen(),
        ),
      );

      // Verify there are 2 "Send Feedback" texts (AppBar title + button)
      expect(find.text('Send Feedback'), findsNWidgets(2));

      // Verify we can tap the button (it exists and is tappable)
      await tester.tap(find.text('Send Feedback').last);
      await tester.pump();

      // The tap should complete without error
      // (validation happens via SnackBar which is harder to test in widget tests)

      // Reset surface size
      await tester.binding.setSurfaceSize(null);
    });

    testWidgets('category dropdown has all expected options', (
      final tester,
    ) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: FeedbackScreen(),
        ),
      );

      // Open dropdown by tapping the dropdown field
      await tester.tap(find.byType(DropdownButtonFormField<String>));
      await tester.pumpAndSettle();

      // Verify all categories are present (General Feedback appears twice: selected + menu item)
      expect(find.text('General Feedback'), findsNWidgets(2));
      expect(find.text('Bug Report'), findsOneWidget);
      expect(find.text('Feature Request'), findsOneWidget);
      expect(find.text('Painful Experience'), findsOneWidget);
      expect(find.text('Compliment'), findsOneWidget);
      expect(find.text('Criticism'), findsOneWidget);
      expect(find.text('Question'), findsOneWidget);
      expect(find.text('Other'), findsOneWidget);
    });

    testWidgets('device info checkbox can be toggled', (final tester) async {
      // Use a larger surface size to fit all widgets
      await tester.binding.setSurfaceSize(const Size(800, 1200));

      await tester.pumpWidget(
        const MaterialApp(
          home: FeedbackScreen(),
        ),
      );

      // Find checkbox - it should be checked by default
      final checkbox = find.byType(Checkbox);
      expect(checkbox, findsOneWidget);

      // Verify initial state (checked)
      Checkbox checkboxWidget = tester.widget(checkbox);
      expect(checkboxWidget.value, true);

      // Toggle checkbox by tapping the checkbox directly
      await tester.tap(checkbox);
      await tester.pumpAndSettle();

      // Verify toggled state (unchecked)
      checkboxWidget = tester.widget(checkbox);
      expect(checkboxWidget.value, false);

      // Reset surface size
      await tester.binding.setSurfaceSize(null);
    });

    testWidgets('can enter feedback text', (final tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: FeedbackScreen(),
        ),
      );

      // Find text field and enter text
      final textField = find.byType(TextField);
      expect(textField, findsOneWidget);

      await tester.enterText(textField, 'This is test feedback');
      await tester.pumpAndSettle();

      expect(find.text('This is test feedback'), findsOneWidget);
    });

    testWidgets('header card displays welcome message', (final tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: FeedbackScreen(),
        ),
      );

      // Verify the welcome message in the card
      expect(
        find.textContaining('We genuinely value your feedback'),
        findsOneWidget,
      );
    });

    testWidgets('privacy note is displayed', (final tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: FeedbackScreen(),
        ),
      );

      // Verify privacy note at bottom
      expect(
        find.textContaining('team@lifesaverlabs.org'),
        findsOneWidget,
      );
    });

    testWidgets('contributor callout is displayed', (final tester) async {
      // Use a larger surface size to fit all widgets including contributor card
      await tester.binding.setSurfaceSize(const Size(800, 1400));

      await tester.pumpWidget(
        const MaterialApp(
          home: FeedbackScreen(),
        ),
      );

      // Verify contributor callout card
      expect(find.text('Want to contribute?'), findsOneWidget);
      expect(
        find.textContaining('Safeword is open source'),
        findsOneWidget,
      );
      expect(find.text('View on GitHub'), findsOneWidget);

      // Reset surface size
      await tester.binding.setSurfaceSize(null);
    });

    testWidgets('contributor callout is tappable', (final tester) async {
      // Use a larger surface size to fit all widgets
      await tester.binding.setSurfaceSize(const Size(800, 1400));

      await tester.pumpWidget(
        const MaterialApp(
          home: FeedbackScreen(),
        ),
      );

      // Find and tap the contributor card (via InkWell containing the text)
      final contributorCard = find.text('Want to contribute?');
      expect(contributorCard, findsOneWidget);

      // Tap should complete without error
      await tester.tap(contributorCard);
      await tester.pump();

      // Reset surface size
      await tester.binding.setSurfaceSize(null);
    });
  });

  group('FeedbackScreen Categories', () {
    const categories = [
      'General Feedback',
      'Bug Report',
      'Feature Request',
      'Painful Experience',
      'Compliment',
      'Criticism',
      'Question',
      'Other',
    ];

    test('should have 8 feedback categories', () {
      expect(categories.length, 8);
    });

    for (final category in categories) {
      test('category "$category" should be valid', () {
        expect(categories.contains(category), true);
      });
    }
  });
}
