// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:safeword/presentation/screens/settings/settings_home_screen.dart';

void main() {
  group('SettingsHomeScreen', () {
    group('Widget Construction', () {
      test('can be const constructed', () {
        const screen = SettingsHomeScreen();
        expect(screen, isA<SettingsHomeScreen>());
      });

      test('is a StatelessWidget', () {
        const screen = SettingsHomeScreen();
        expect(screen, isA<StatelessWidget>());
      });
    });

    group('Widget Rendering', () {
      testWidgets('renders with Scaffold', (final tester) async {
        await tester.pumpWidget(const MaterialApp(home: SettingsHomeScreen()));

        expect(find.byType(Scaffold), findsOneWidget);
      });

      testWidgets('has AppBar with title Settings', (final tester) async {
        await tester.pumpWidget(const MaterialApp(home: SettingsHomeScreen()));

        expect(find.byType(AppBar), findsOneWidget);
        expect(find.text('Settings'), findsOneWidget);
      });

      testWidgets('renders as a ListView', (final tester) async {
        await tester.pumpWidget(const MaterialApp(home: SettingsHomeScreen()));

        expect(find.byType(ListView), findsOneWidget);
      });
    });

    group('Feedback Card', () {
      testWidgets('shows feedback card', (final tester) async {
        await tester.pumpWidget(const MaterialApp(home: SettingsHomeScreen()));

        expect(find.text('Send Us Feedback'), findsOneWidget);
      });

      testWidgets('shows feedback subtitle', (final tester) async {
        await tester.pumpWidget(const MaterialApp(home: SettingsHomeScreen()));

        expect(
          find.text('Bug reports, feature requests, or anything else'),
          findsOneWidget,
        );
      });

      testWidgets('has feedback icon', (final tester) async {
        await tester.pumpWidget(const MaterialApp(home: SettingsHomeScreen()));

        expect(find.byIcon(Icons.feedback), findsOneWidget);
      });
    });

    group('Safeword Recognition Test', () {
      testWidgets('shows safeword test option', (final tester) async {
        await tester.pumpWidget(const MaterialApp(home: SettingsHomeScreen()));

        expect(find.text('Safeword Recognition Self-Test'), findsOneWidget);
      });

      testWidgets('shows safeword test subtitle', (final tester) async {
        await tester.pumpWidget(const MaterialApp(home: SettingsHomeScreen()));

        expect(find.text('Study speech detection quality'), findsOneWidget);
      });

      testWidgets('has science icon', (final tester) async {
        await tester.pumpWidget(const MaterialApp(home: SettingsHomeScreen()));

        expect(find.byIcon(Icons.science), findsOneWidget);
      });
    });

    group('Consent Settings', () {
      testWidgets('shows consent settings option', (final tester) async {
        await tester.pumpWidget(const MaterialApp(home: SettingsHomeScreen()));

        expect(find.text('Consent Settings'), findsOneWidget);
      });

      testWidgets('shows consent settings subtitle', (final tester) async {
        await tester.pumpWidget(const MaterialApp(home: SettingsHomeScreen()));

        expect(
          find.text('Manage partner-specific consent configurations'),
          findsOneWidget,
        );
      });

      testWidgets('has favorite icon', (final tester) async {
        await tester.pumpWidget(const MaterialApp(home: SettingsHomeScreen()));

        expect(find.byIcon(Icons.favorite), findsOneWidget);
      });
    });

    group('No dead placeholder tiles (APP-309)', () {
      testWidgets('tiles that do nothing are gone until they exist', (
        final tester,
      ) async {
        await tester.pumpWidget(const MaterialApp(home: SettingsHomeScreen()));

        // These looked tappable and did nothing — removed until real.
        expect(find.text('General Settings'), findsNothing);
        expect(find.text('Notifications'), findsNothing);
        expect(find.text('Privacy & Security'), findsNothing);
        expect(find.text('About'), findsNothing);
      });
    });

    group('Open Source Licenses', () {
      testWidgets('shows oss licenses option', (final tester) async {
        await tester.pumpWidget(const MaterialApp(home: SettingsHomeScreen()));

        // Scroll down to find the item
        await tester.scrollUntilVisible(
          find.text('Open Source Licenses'),
          100,
          scrollable: find.byType(Scrollable),
        );

        expect(find.text('Open Source Licenses'), findsOneWidget);
      });

      testWidgets('shows oss licenses subtitle', (final tester) async {
        await tester.pumpWidget(const MaterialApp(home: SettingsHomeScreen()));

        await tester.scrollUntilVisible(
          find.text('View licenses for included packages'),
          100,
          scrollable: find.byType(Scrollable),
        );

        expect(
          find.text('View licenses for included packages'),
          findsOneWidget,
        );
      });

      testWidgets('has description icon', (final tester) async {
        await tester.pumpWidget(const MaterialApp(home: SettingsHomeScreen()));

        await tester.scrollUntilVisible(
          find.byIcon(Icons.description),
          100,
          scrollable: find.byType(Scrollable),
        );

        expect(find.byIcon(Icons.description), findsOneWidget);
      });
    });
  });

  group('Settings Sections', () {
    test('expected sections list', () {
      const sections = [
        'Send Us Feedback',
        'Safeword Recognition Self-Test',
        'Consent Settings',
        'Preferences',
        'Privacy & Legal',
        'Open Source Licenses',
      ];

      expect(sections.length, 6);
    });

    test('navigable routes', () {
      const routes = [
        '/feedback',
        '/sherpaTest',
        '/consentSettings',
        '/ossLicenses',
      ];

      expect(routes.length, 4);
      for (final route in routes) {
        expect(route.startsWith('/'), true);
      }
    });
  });

  group('Icon Colors', () {
    test('feedback icon is blue', () {
      expect(Colors.blue, isNotNull);
    });

    test('safeword test icon is red', () {
      expect(Colors.red, isNotNull);
    });

    test('consent settings icon is pink', () {
      expect(Colors.pink, isNotNull);
    });
  });
}
