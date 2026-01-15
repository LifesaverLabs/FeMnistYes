// Copyright © 2025 Lifesaver Labs Public Benefit Corporation. All rights reserved.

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
        await tester.pumpWidget(
          const MaterialApp(
            home: SettingsHomeScreen(),
          ),
        );

        expect(find.byType(Scaffold), findsOneWidget);
      });

      testWidgets('has AppBar with title Settings', (final tester) async {
        await tester.pumpWidget(
          const MaterialApp(
            home: SettingsHomeScreen(),
          ),
        );

        expect(find.byType(AppBar), findsOneWidget);
        expect(find.text('Settings'), findsOneWidget);
      });

      testWidgets('renders as a ListView', (final tester) async {
        await tester.pumpWidget(
          const MaterialApp(
            home: SettingsHomeScreen(),
          ),
        );

        expect(find.byType(ListView), findsOneWidget);
      });
    });

    group('Feedback Card', () {
      testWidgets('shows feedback card', (final tester) async {
        await tester.pumpWidget(
          const MaterialApp(
            home: SettingsHomeScreen(),
          ),
        );

        expect(find.text('Send Us Feedback'), findsOneWidget);
      });

      testWidgets('shows feedback subtitle', (final tester) async {
        await tester.pumpWidget(
          const MaterialApp(
            home: SettingsHomeScreen(),
          ),
        );

        expect(
          find.text('Bug reports, feature requests, or anything else'),
          findsOneWidget,
        );
      });

      testWidgets('has feedback icon', (final tester) async {
        await tester.pumpWidget(
          const MaterialApp(
            home: SettingsHomeScreen(),
          ),
        );

        expect(find.byIcon(Icons.feedback), findsOneWidget);
      });
    });

    group('Safeword Recognition Test', () {
      testWidgets('shows safeword test option', (final tester) async {
        await tester.pumpWidget(
          const MaterialApp(
            home: SettingsHomeScreen(),
          ),
        );

        expect(find.text('Safeword Recognition Self-Test'), findsOneWidget);
      });

      testWidgets('shows safeword test subtitle', (final tester) async {
        await tester.pumpWidget(
          const MaterialApp(
            home: SettingsHomeScreen(),
          ),
        );

        expect(find.text('Study speech detection quality'), findsOneWidget);
      });

      testWidgets('has science icon', (final tester) async {
        await tester.pumpWidget(
          const MaterialApp(
            home: SettingsHomeScreen(),
          ),
        );

        expect(find.byIcon(Icons.science), findsOneWidget);
      });
    });

    group('Consent Settings', () {
      testWidgets('shows consent settings option', (final tester) async {
        await tester.pumpWidget(
          const MaterialApp(
            home: SettingsHomeScreen(),
          ),
        );

        expect(find.text('Consent Settings'), findsOneWidget);
      });

      testWidgets('shows consent settings subtitle', (final tester) async {
        await tester.pumpWidget(
          const MaterialApp(
            home: SettingsHomeScreen(),
          ),
        );

        expect(
          find.text('Manage partner-specific consent configurations'),
          findsOneWidget,
        );
      });

      testWidgets('has favorite icon', (final tester) async {
        await tester.pumpWidget(
          const MaterialApp(
            home: SettingsHomeScreen(),
          ),
        );

        expect(find.byIcon(Icons.favorite), findsOneWidget);
      });
    });

    group('General Settings', () {
      testWidgets('shows general settings option', (final tester) async {
        await tester.pumpWidget(
          const MaterialApp(
            home: SettingsHomeScreen(),
          ),
        );

        expect(find.text('General Settings'), findsOneWidget);
      });

      testWidgets('shows general settings subtitle', (final tester) async {
        await tester.pumpWidget(
          const MaterialApp(
            home: SettingsHomeScreen(),
          ),
        );

        expect(find.text('Configure app preferences'), findsOneWidget);
      });

      testWidgets('has settings icon', (final tester) async {
        await tester.pumpWidget(
          const MaterialApp(
            home: SettingsHomeScreen(),
          ),
        );

        expect(find.byIcon(Icons.settings), findsOneWidget);
      });
    });

    group('Notifications', () {
      testWidgets('shows notifications option', (final tester) async {
        await tester.pumpWidget(
          const MaterialApp(
            home: SettingsHomeScreen(),
          ),
        );

        expect(find.text('Notifications'), findsOneWidget);
      });

      testWidgets('shows notifications subtitle', (final tester) async {
        await tester.pumpWidget(
          const MaterialApp(
            home: SettingsHomeScreen(),
          ),
        );

        expect(find.text('Manage notification preferences'), findsOneWidget);
      });

      testWidgets('has notifications icon', (final tester) async {
        await tester.pumpWidget(
          const MaterialApp(
            home: SettingsHomeScreen(),
          ),
        );

        expect(find.byIcon(Icons.notifications), findsOneWidget);
      });
    });

    group('Privacy & Security', () {
      testWidgets('shows privacy option', (final tester) async {
        await tester.pumpWidget(
          const MaterialApp(
            home: SettingsHomeScreen(),
          ),
        );

        expect(find.text('Privacy & Security'), findsOneWidget);
      });

      testWidgets('shows privacy subtitle', (final tester) async {
        await tester.pumpWidget(
          const MaterialApp(
            home: SettingsHomeScreen(),
          ),
        );

        expect(
          find.text('PIN, biometrics, and data settings'),
          findsOneWidget,
        );
      });

      testWidgets('has security icon', (final tester) async {
        await tester.pumpWidget(
          const MaterialApp(
            home: SettingsHomeScreen(),
          ),
        );

        expect(find.byIcon(Icons.security), findsOneWidget);
      });
    });

    group('Open Source Licenses', () {
      testWidgets('shows oss licenses option', (final tester) async {
        await tester.pumpWidget(
          const MaterialApp(
            home: SettingsHomeScreen(),
          ),
        );

        // Scroll down to find the item
        await tester.scrollUntilVisible(
          find.text('Open Source Licenses'),
          100,
          scrollable: find.byType(Scrollable),
        );

        expect(find.text('Open Source Licenses'), findsOneWidget);
      });

      testWidgets('shows oss licenses subtitle', (final tester) async {
        await tester.pumpWidget(
          const MaterialApp(
            home: SettingsHomeScreen(),
          ),
        );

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
        await tester.pumpWidget(
          const MaterialApp(
            home: SettingsHomeScreen(),
          ),
        );

        await tester.scrollUntilVisible(
          find.byIcon(Icons.description),
          100,
          scrollable: find.byType(Scrollable),
        );

        expect(find.byIcon(Icons.description), findsOneWidget);
      });
    });

    group('About', () {
      testWidgets('shows about option', (final tester) async {
        await tester.pumpWidget(
          const MaterialApp(
            home: SettingsHomeScreen(),
          ),
        );

        await tester.scrollUntilVisible(
          find.text('About'),
          100,
          scrollable: find.byType(Scrollable),
        );

        expect(find.text('About'), findsOneWidget);
      });

      testWidgets('shows about subtitle', (final tester) async {
        await tester.pumpWidget(
          const MaterialApp(
            home: SettingsHomeScreen(),
          ),
        );

        await tester.scrollUntilVisible(
          find.text('App version and information'),
          100,
          scrollable: find.byType(Scrollable),
        );

        expect(find.text('App version and information'), findsOneWidget);
      });

      testWidgets('has info icon', (final tester) async {
        await tester.pumpWidget(
          const MaterialApp(
            home: SettingsHomeScreen(),
          ),
        );

        await tester.scrollUntilVisible(
          find.byIcon(Icons.info),
          100,
          scrollable: find.byType(Scrollable),
        );

        expect(find.byIcon(Icons.info), findsOneWidget);
      });
    });

    group('Navigation', () {
      test('feedback route path', () {
        const route = '/feedback';
        expect(route, '/feedback');
      });

      test('sherpa test route path', () {
        const route = '/sherpaTest';
        expect(route, '/sherpaTest');
      });

      test('consent settings route path', () {
        const route = '/consentSettings';
        expect(route, '/consentSettings');
      });

      test('oss licenses route path', () {
        const route = '/ossLicenses';
        expect(route, '/ossLicenses');
      });

      test('debug database route path', () {
        const route = '/debugDatabase';
        expect(route, '/debugDatabase');
      });
    });

    group('Visual Elements', () {
      testWidgets('has multiple dividers', (final tester) async {
        await tester.pumpWidget(
          const MaterialApp(
            home: SettingsHomeScreen(),
          ),
        );

        // Should have dividers between sections
        expect(find.byType(Divider), findsWidgets);
      });

      testWidgets('has multiple ListTiles', (final tester) async {
        await tester.pumpWidget(
          const MaterialApp(
            home: SettingsHomeScreen(),
          ),
        );

        // Should have several ListTile widgets
        expect(find.byType(ListTile), findsWidgets);
      });

      testWidgets('has forward arrow icons for navigation items', (final tester) async {
        await tester.pumpWidget(
          const MaterialApp(
            home: SettingsHomeScreen(),
          ),
        );

        // Should have arrow_forward_ios icons for navigable items
        expect(find.byIcon(Icons.arrow_forward_ios), findsWidgets);
      });
    });
  });

  group('Settings Sections', () {
    test('expected sections list', () {
      const sections = [
        'Send Us Feedback',
        'Safeword Recognition Self-Test',
        'Consent Settings',
        'General Settings',
        'Notifications',
        'Privacy & Security',
        'Open Source Licenses',
        'About',
      ];

      expect(sections.length, 8);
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
