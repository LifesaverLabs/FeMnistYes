// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:safeword/presentation/screens/onboarding/welcome_screen.dart';

void main() {
  group('WelcomeScreen', () {
    testWidgets('renders correctly', (final tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: WelcomeScreen(),
        ),
      );

      expect(find.byType(WelcomeScreen), findsOneWidget);
      expect(find.byType(Scaffold), findsOneWidget);
    });

    testWidgets('displays app bar with correct title', (final tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: WelcomeScreen(),
        ),
      );

      expect(find.widgetWithText(AppBar, 'Welcome to Safeword'), findsOneWidget);
    });

    testWidgets('displays welcome text', (final tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: WelcomeScreen(),
        ),
      );

      expect(find.text('Welcome to Safeword'), findsNWidgets(2)); // In app bar and body
    });

    testWidgets('displays setup instruction text', (final tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: WelcomeScreen(),
        ),
      );

      // Uses special Unicode apostrophe (') in source
      expect(
        find.textContaining('get started by setting up'),
        findsOneWidget,
      );
    });

    testWidgets('displays Get Started button', (final tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: WelcomeScreen(),
        ),
      );

      expect(find.widgetWithText(ElevatedButton, 'Get Started'), findsOneWidget);
    });

    testWidgets('Get Started button navigates to pin setup', (final tester) async {
      String? pushedRoute;

      await tester.pumpWidget(
        MaterialApp(
          home: const WelcomeScreen(),
          onGenerateRoute: (final settings) {
            pushedRoute = settings.name;
            return MaterialPageRoute<void>(
              builder: (final context) => const Scaffold(body: Text('Pin Setup')),
            );
          },
        ),
      );

      await tester.tap(find.text('Get Started'));
      await tester.pumpAndSettle();

      expect(pushedRoute, '/pinSetup');
    });

    testWidgets('uses Column layout', (final tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: WelcomeScreen(),
        ),
      );

      expect(find.byType(Column), findsOneWidget);
    });

    testWidgets('Column is centered', (final tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: WelcomeScreen(),
        ),
      );

      final column = tester.widget<Column>(find.byType(Column));
      expect(column.mainAxisAlignment, MainAxisAlignment.center);
    });

    testWidgets('welcome text has correct style', (final tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: WelcomeScreen(),
        ),
      );

      final textWidgets = tester.widgetList<Text>(find.text('Welcome to Safeword'));
      final bodyText = textWidgets.firstWhere(
        (final t) => t.style?.fontSize == 24,
        orElse: () => const Text(''),
      );

      expect(bodyText.style?.fontSize, 24);
      expect(bodyText.style?.fontWeight, FontWeight.bold);
    });

    test('is a StatelessWidget', () {
      const widget = WelcomeScreen();
      expect(widget, isA<StatelessWidget>());
    });

    test('can be const constructed', () {
      const widget = WelcomeScreen();
      expect(widget, isA<WelcomeScreen>());
    });
  });
}
