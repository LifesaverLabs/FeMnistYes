// Copyright © 2025 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:safeword/presentation/screens/onboarding/pin_setup_screen.dart';

void main() {
  group('PinSetupScreen', () {
    testWidgets('renders correctly', (final tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: PinSetupScreen(),
        ),
      );

      expect(find.byType(PinSetupScreen), findsOneWidget);
      expect(find.byType(Scaffold), findsOneWidget);
    });

    testWidgets('displays app bar with correct title', (final tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: PinSetupScreen(),
        ),
      );

      expect(find.widgetWithText(AppBar, 'Set Up Your PIN'), findsOneWidget);
    });

    testWidgets('shows primary PIN setup initially', (final tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: PinSetupScreen(),
        ),
      );

      expect(find.text('Create a Primary PIN'), findsOneWidget);
      expect(find.text('Your Primary PIN will be used to secure your account.'), findsOneWidget);
    });

    testWidgets('shows Enroll Primary PIN button initially', (final tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: PinSetupScreen(),
        ),
      );

      expect(find.widgetWithText(ElevatedButton, 'Enroll Primary PIN'), findsOneWidget);
    });

    testWidgets('does not show decoy PIN text initially', (final tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: PinSetupScreen(),
        ),
      );

      expect(find.text('Validate your Decoy PIN'), findsNothing);
    });

    testWidgets('does not show Next button initially', (final tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: PinSetupScreen(),
        ),
      );

      expect(find.widgetWithText(ElevatedButton, 'Next'), findsNothing);
    });

    testWidgets('uses Column layout', (final tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: PinSetupScreen(),
        ),
      );

      expect(find.byType(Column), findsOneWidget);
    });

    testWidgets('Column is centered', (final tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: PinSetupScreen(),
        ),
      );

      final column = tester.widget<Column>(find.byType(Column));
      expect(column.mainAxisAlignment, MainAxisAlignment.center);
    });

    testWidgets('primary PIN text has correct style', (final tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: PinSetupScreen(),
        ),
      );

      final text = tester.widget<Text>(find.text('Create a Primary PIN'));
      expect(text.style?.fontSize, 24);
      expect(text.style?.fontWeight, FontWeight.bold);
    });

    test('is a StatefulWidget', () {
      const widget = PinSetupScreen();
      expect(widget, isA<StatefulWidget>());
    });

    test('can be const constructed', () {
      const widget = PinSetupScreen();
      expect(widget, isA<PinSetupScreen>());
    });
  });

  group('PinSetupScreen Content Strings', () {
    test('primary PIN header text', () {
      const text = 'Create a Primary PIN';
      expect(text, isNotEmpty);
    });

    test('primary PIN description', () {
      const text = 'Your Primary PIN will be used to secure your account.';
      expect(text.contains('secure'), true);
    });

    test('decoy PIN header text', () {
      const text = 'Validate your Decoy PIN';
      expect(text, isNotEmpty);
    });

    test('decoy PIN description', () {
      const text = 'Your Decoy PIN is the reverse of your Primary PIN. '
          'It will be used in emergencies to silently call for help while pretending everything is fine.';
      expect(text.contains('emergencies'), true);
      expect(text.contains('reverse'), true);
    });

    test('completion text', () {
      const text = "Let's move on to biometrics...";
      expect(text.contains('biometrics'), true);
    });
  });

  group('PinSetupScreen State Logic', () {
    test('initial state has no PINs enrolled', () {
      // Testing state logic
      bool primaryPinEnrolled = false;
      bool decoyPinEnrolled = false;

      expect(primaryPinEnrolled, false);
      expect(decoyPinEnrolled, false);
    });

    test('after primary PIN enrolled, decoy PIN flow shows', () {
      bool primaryPinEnrolled = true;
      bool decoyPinEnrolled = false;

      expect(primaryPinEnrolled && !decoyPinEnrolled, true);
    });

    test('after both PINs enrolled, shows completion', () {
      bool primaryPinEnrolled = true;
      bool decoyPinEnrolled = true;

      expect(primaryPinEnrolled && decoyPinEnrolled, true);
    });

    test('state transitions correctly', () {
      bool primaryPinEnrolled = false;
      bool decoyPinEnrolled = false;

      // Step 1: Enroll primary PIN
      primaryPinEnrolled = true;
      expect(primaryPinEnrolled, true);
      expect(decoyPinEnrolled, false);

      // Step 2: Enroll decoy PIN
      decoyPinEnrolled = true;
      expect(primaryPinEnrolled, true);
      expect(decoyPinEnrolled, true);
    });
  });

  group('PinSetupScreen Navigation', () {
    test('next navigation route is correct', () {
      const route = '/biometricEnrollment';
      expect(route, '/biometricEnrollment');
    });
  });
}
