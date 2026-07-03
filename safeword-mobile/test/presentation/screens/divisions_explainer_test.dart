// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

// Flutter imports:
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

// Project imports:
import 'package:safeword/models/experience_preferences.dart';
import 'package:safeword/presentation/screens/learnmore/divisions_explainer_screen.dart';

void main() {
  testWidgets('explains every lane and the cozier-wins rule', (
    final tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(home: DivisionsExplainerScreen()),
    );
    await tester.pumpAndSettle();

    for (final division in ExperienceDivision.values) {
      expect(find.text(division.displayName), findsOneWidget);
      expect(find.text(division.definition), findsOneWidget);
    }
    expect(find.text('When two lanes meet'), findsOneWidget);
    expect(find.textContaining('cozier of your two'), findsOneWidget);
  });
}
