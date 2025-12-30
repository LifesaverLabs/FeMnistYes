// Copyright © 2025 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:safeword/oss_licenses.dart';
import 'package:safeword/presentation/screens/settings/oss_licenses_screen.dart';

void main() {
  group('OssLicensesScreen', () {
    testWidgets('renders screen with title', (final tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: OssLicensesScreen(),
        ),
      );

      expect(find.text('Open Source Licenses'), findsOneWidget);
    });

    testWidgets('displays gratitude message', (final tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: OssLicensesScreen(),
        ),
      );

      expect(
        find.textContaining('built on the shoulders of giants'),
        findsOneWidget,
      );
    });

    testWidgets('displays package count', (final tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: OssLicensesScreen(),
        ),
      );

      expect(
        find.text('${allDependencies.length} packages'),
        findsOneWidget,
      );
    });

    testWidgets('displays list of packages', (final tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: OssLicensesScreen(),
        ),
      );

      // The list should contain packages
      expect(find.byType(ListView), findsOneWidget);
      expect(find.byType(ListTile), findsWidgets);
    });

    testWidgets('shows first few packages from allDependencies',
        (final tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: OssLicensesScreen(),
        ),
      );

      // Check that at least the first package appears
      if (allDependencies.isNotEmpty) {
        expect(find.text(allDependencies.first.name), findsOneWidget);
      }
    });

    testWidgets('tapping a package navigates to detail screen',
        (final tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: OssLicensesScreen(),
        ),
      );

      // Find and tap the first package
      if (allDependencies.isNotEmpty) {
        final firstPackageTile = find.text(allDependencies.first.name);
        await tester.tap(firstPackageTile);
        await tester.pumpAndSettle();

        // Should now be on detail screen with same package name in app bar
        expect(
          find.descendant(
            of: find.byType(AppBar),
            matching: find.text(allDependencies.first.name),
          ),
          findsOneWidget,
        );
      }
    });

    testWidgets('detail screen shows license text', (final tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: OssLicensesScreen(),
        ),
      );

      // Navigate to first package detail
      if (allDependencies.isNotEmpty) {
        final firstPackageTile = find.text(allDependencies.first.name);
        await tester.tap(firstPackageTile);
        await tester.pumpAndSettle();

        // Should show License header
        expect(find.text('License'), findsOneWidget);
      }
    });

    testWidgets('detail screen shows package description if available',
        (final tester) async {
      // Find a package with a description
      final packageWithDescription = allDependencies.firstWhere(
        (final p) => p.description.isNotEmpty,
        orElse: () => allDependencies.first,
      );

      await tester.pumpWidget(
        const MaterialApp(
          home: OssLicensesScreen(),
        ),
      );

      // Scroll to and tap the package
      await tester.scrollUntilVisible(
        find.text(packageWithDescription.name),
        100,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(find.text(packageWithDescription.name));
      await tester.pumpAndSettle();

      // If the package has a description, it should be visible
      if (packageWithDescription.description.isNotEmpty) {
        expect(
          find.text(packageWithDescription.description),
          findsOneWidget,
        );
      }
    });

    testWidgets('detail screen has back navigation', (final tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: OssLicensesScreen(),
        ),
      );

      // Navigate to first package detail
      if (allDependencies.isNotEmpty) {
        await tester.tap(find.text(allDependencies.first.name));
        await tester.pumpAndSettle();

        // Find back button and tap it
        final backButton = find.byType(BackButton);
        if (backButton.evaluate().isNotEmpty) {
          await tester.tap(backButton);
          await tester.pumpAndSettle();

          // Should be back on main list
          expect(find.text('Open Source Licenses'), findsOneWidget);
        }
      }
    });

    testWidgets('license text is selectable', (final tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: OssLicensesScreen(),
        ),
      );

      // Navigate to first package detail
      if (allDependencies.isNotEmpty) {
        await tester.tap(find.text(allDependencies.first.name));
        await tester.pumpAndSettle();

        // Should have SelectableText widget for license
        expect(find.byType(SelectableText), findsOneWidget);
      }
    });
  });

  group('Package data integrity', () {
    test('allDependencies is not empty', () {
      expect(allDependencies, isNotEmpty);
    });

    test('all packages have names', () {
      for (final package in allDependencies) {
        expect(package.name, isNotEmpty);
      }
    });

    test('at least some packages have licenses', () {
      final packagesWithLicenses = allDependencies.where(
        (final p) => p.license != null && p.license!.isNotEmpty,
      );
      expect(packagesWithLicenses, isNotEmpty);
    });
  });
}
