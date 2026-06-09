// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:safeword/presentation/screens/history/history_home_screen.dart';

void main() {
  group('HistoryHerstoryHomeScreen', () {
    group('Widget Construction', () {
      test('can be const constructed', () {
        const screen = HistoryHerstoryHomeScreen();
        expect(screen, isA<HistoryHerstoryHomeScreen>());
      });

      test('is a StatelessWidget', () {
        const screen = HistoryHerstoryHomeScreen();
        expect(screen, isA<StatelessWidget>());
      });
    });

    group('Widget Rendering', () {
      testWidgets('renders without error', (final tester) async {
        await tester.pumpWidget(
          const MaterialApp(
            home: HistoryHerstoryHomeScreen(),
          ),
        );

        expect(find.byType(HistoryHerstoryHomeScreen), findsOneWidget);
      });

      testWidgets('renders Center widget', (final tester) async {
        await tester.pumpWidget(
          const MaterialApp(
            home: HistoryHerstoryHomeScreen(),
          ),
        );

        expect(find.byType(Center), findsOneWidget);
      });

      testWidgets('renders Text widget', (final tester) async {
        await tester.pumpWidget(
          const MaterialApp(
            home: HistoryHerstoryHomeScreen(),
          ),
        );

        expect(find.byType(Text), findsOneWidget);
      });

      testWidgets('displays correct title text', (final tester) async {
        await tester.pumpWidget(
          const MaterialApp(
            home: HistoryHerstoryHomeScreen(),
          ),
        );

        expect(find.text('History ⇌ Herstory Home Screen'), findsOneWidget);
      });
    });
  });
}
