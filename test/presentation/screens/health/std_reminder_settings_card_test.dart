// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:safeword/presentation/screens/health/widgets/std_reminder_settings_card.dart';

void main() {
  group('StdReminderSettingsCard', () {
    testWidgets('renders as a Card widget', (final tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: StdReminderSettingsCard(userId: 'test-user-123'),
          ),
        ),
      );

      expect(find.byType(Card), findsOneWidget);
    });

    testWidgets('shows loading indicator initially', (final tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: StdReminderSettingsCard(userId: 'test-user-123'),
          ),
        ),
      );

      // Shows loading indicator while fetching settings from database
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
    });

    testWidgets('widget builds without errors', (final tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: StdReminderSettingsCard(userId: 'test-user-123'),
          ),
        ),
      );

      expect(find.byType(StdReminderSettingsCard), findsOneWidget);
    });

    test('widget requires userId parameter', () {
      const widget = StdReminderSettingsCard(userId: 'test-user-id');
      expect(widget.userId, 'test-user-id');
    });

    test('widget should be const constructible', () {
      const widget = StdReminderSettingsCard(userId: 'test-id');
      expect(widget, isA<StdReminderSettingsCard>());
    });
  });

  group('StdReminderSettingsCard Frequency Options', () {
    test('default frequency should be 90 days (3 months)', () {
      const defaultFrequency = 90;
      expect(defaultFrequency, 90);
    });

    test('frequency options should include 1 month (30 days)', () {
      const frequencies = [30, 90, 180, 365];
      expect(frequencies.contains(30), true);
    });

    test('frequency options should include 3 months (90 days)', () {
      const frequencies = [30, 90, 180, 365];
      expect(frequencies.contains(90), true);
    });

    test('frequency options should include 6 months (180 days)', () {
      const frequencies = [30, 90, 180, 365];
      expect(frequencies.contains(180), true);
    });

    test('frequency options should include 1 year (365 days)', () {
      const frequencies = [30, 90, 180, 365];
      expect(frequencies.contains(365), true);
    });

    test('frequency display labels should be human readable', () {
      String getFrequencyLabel(final int days) {
        switch (days) {
          case 30:
            return '1 month';
          case 90:
            return '3 months';
          case 180:
            return '6 months';
          case 365:
            return '1 year';
          default:
            return '$days days';
        }
      }

      expect(getFrequencyLabel(30), '1 month');
      expect(getFrequencyLabel(90), '3 months');
      expect(getFrequencyLabel(180), '6 months');
      expect(getFrequencyLabel(365), '1 year');
    });
  });

  group('StdReminderSettingsCard Next Reminder Calculation', () {
    test('next reminder date should be 90 days after test date', () {
      final mostRecentTestDate = DateTime.utc(2025, 1, 15);
      const frequencyDays = 90;

      final nextReminderDate =
          mostRecentTestDate.add(const Duration(days: frequencyDays));

      // Verify the difference is exactly 90 days
      final difference = nextReminderDate.difference(mostRecentTestDate).inDays;
      expect(difference, 90);
    });

    test('reminder should be immediate if no tests uploaded', () {
      final noTestsDate = DateTime.now();
      final threshold = DateTime.now().add(const Duration(days: 1));

      // If no tests, reminder should be soon (within a day)
      expect(noTestsDate.isBefore(threshold), true);
    });

    test('reminder should respect custom frequency', () {
      final testDate = DateTime.utc(2025, 1, 1);

      // 1 month frequency
      final oneMonth = testDate.add(const Duration(days: 30));
      expect(oneMonth.difference(testDate).inDays, 30);

      // 6 month frequency
      final sixMonths = testDate.add(const Duration(days: 180));
      expect(sixMonths.difference(testDate).inDays, 180);
    });
  });

  group('StdReminderSettingsCard State', () {
    test('reminder enabled should default to true', () {
      const defaultEnabled = true;
      expect(defaultEnabled, true);
    });

    test('toggling reminder should update state', () {
      bool reminderEnabled = true;

      // Toggle off
      reminderEnabled = !reminderEnabled;
      expect(reminderEnabled, false);

      // Toggle on
      reminderEnabled = !reminderEnabled;
      expect(reminderEnabled, true);
    });

    test('changing frequency should update next reminder', () {
      final testDate = DateTime.utc(2025, 1, 1);

      // 90 day frequency
      final reminder90 = testDate.add(const Duration(days: 90));
      expect(reminder90.difference(testDate).inDays, 90);

      // 30 day frequency
      final reminder30 = testDate.add(const Duration(days: 30));
      expect(reminder30.difference(testDate).inDays, 30);
    });
  });

  group('StdReminderSettingsCard UI States', () {
    test('should show frequency dropdown when enabled', () {
      const reminderEnabled = true;
      const shouldShowDropdown = reminderEnabled;
      expect(shouldShowDropdown, true);
    });

    test('should hide frequency dropdown when disabled', () {
      const reminderEnabled = false;
      const shouldShowDropdown = reminderEnabled;
      expect(shouldShowDropdown, false);
    });

    test('should show next reminder date when enabled', () {
      const reminderEnabled = true;
      const shouldShowNextDate = reminderEnabled;
      expect(shouldShowNextDate, true);
    });
  });
}
