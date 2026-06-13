// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

// Flutter imports:
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

// Project imports:
import 'package:safeword/models/experience_preferences.dart';
import 'package:safeword/presentation/screens/consent/ground_rules/ground_rules_screen.dart';

void main() {
  group('GroundRulePair.toggleableAt', () {
    test('a rule with no yes-variant is never toggleable', () {
      const rule = GroundRulePair(noText: 'No choking');
      for (final division in ExperienceDivision.values) {
        expect(rule.toggleableAt(division), isFalse);
      }
    });

    test('a conservative-tier rule toggles at every division', () {
      const rule = GroundRulePair(
        noText: 'No dirty talk',
        yesText: 'Dirty talk',
      );
      for (final division in ExperienceDivision.values) {
        expect(rule.toggleableAt(division), isTrue);
      }
    });

    test('a higher-tier rule only toggles once the division reaches it', () {
      const rule = GroundRulePair(
        noText: 'No X',
        yesText: 'Yes X',
        minimumDivision: ExperienceDivision.liberal,
      );
      expect(rule.toggleableAt(ExperienceDivision.conservative), isFalse);
      expect(rule.toggleableAt(ExperienceDivision.centripetal), isFalse);
      expect(rule.toggleableAt(ExperienceDivision.liberal), isTrue);
      expect(rule.toggleableAt(ExperienceDivision.libertine), isTrue);
    });

    test('anal play: Open Waters for a gay male couple, Libertine for '
        'everyone else (David 2026-06-13)', () {
      const analPlay = GroundRulePair(
        noText: 'No anal play or anal sex',
        yesText: "Yes, we're open to butt play",
        minimumDivision: ExperienceDivision.libertine,
        maleCoupleMinimumDivision: ExperienceDivision.liberal,
      );
      // Gay male couple: toggles at Open Waters.
      expect(
        analPlay.toggleableAt(ExperienceDivision.liberal, maleCouple: true),
        isTrue,
      );
      // Lesbian / heterosexual / unknown: needs Hedonist Libertine.
      expect(analPlay.toggleableAt(ExperienceDivision.liberal), isFalse);
      expect(analPlay.toggleableAt(ExperienceDivision.libertine), isTrue);
    });
  });

  group('GroundRulesScreen division gating', () {
    final rules = [
      const GroundRulePair(noText: 'No choking'), // firm always
      const GroundRulePair(
        noText: 'No dirty talk',
        yesText: 'Dirty talk',
      ), // conservative-tier toggle
      const GroundRulePair(
        noText: 'No spicy thing',
        yesText: 'Spicy thing',
        minimumDivision: ExperienceDivision.libertine,
      ), // gated to the top
    ];

    testWidgets('a libertine-tier rule is firm at conservative', (
      final tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          home: GroundRulesScreen(
            consentMode: 'Ground Rules',
            practiceMode: false,
            rules: rules,
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Page 1 (non-negotiable) holds the firm rule AND the gated one.
      expect(find.text('No choking'), findsOneWidget);
      expect(find.text('No spicy thing'), findsOneWidget);
      // The spicy 'yes' variant is not on offer.
      expect(find.text('Spicy thing'), findsNothing);
    });

    testWidgets('the gated rule leaves the firm page at libertine', (
      final tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          home: GroundRulesScreen(
            consentMode: 'Ground Rules',
            practiceMode: false,
            effectiveDivision: ExperienceDivision.libertine,
            rules: rules,
          ),
        ),
      );
      await tester.pumpAndSettle();

      // At libertine the spicy rule is now customizable, so it's no
      // longer on the visible non-negotiable page — while the truly firm
      // rule still is. (The customizable page is offstage in the
      // PageView until swiped.)
      expect(find.text('No choking'), findsOneWidget);
      expect(find.text('No spicy thing'), findsNothing);
    });
  });
}
