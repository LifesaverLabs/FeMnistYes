// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

// Flutter imports:
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

// Project imports:
import 'package:safeword/models/couple_configuration.dart';
import 'package:safeword/presentation/screens/consent/healthy_consent/genetics_screen_screen.dart';
import 'package:safeword/presentation/screens/consent/home_screen/consent_home_screen.dart';
import 'package:safeword/presentation/screens/consent/severity_screen.dart';
import 'package:safeword/presentation/screens/settings/settings_home_screen.dart';
import 'package:safeword/presentation/widgets/emergency_help_button.dart';

/// Machine-checked accessibility floor (APP-309): every tappable thing
/// is big enough to hit and labeled for screen readers, on the screens
/// we can pump without a database. New screens should join this list.
void main() {
  Future<void> expectMeetsGuidelines(final WidgetTester tester) async {
    final handle = tester.ensureSemantics();
    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    handle.dispose();
  }

  group('a11y guidelines (APP-309)', () {
    testWidgets('consent home', (final tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: ConsentHomeScreen(
            coupleLoader: () async => CoupleConfiguration.of(
              userDisplayName: 'Sam',
              partnerDisplayName: 'Alex',
            ),
          ),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 900));
      await expectMeetsGuidelines(tester);
    });

    testWidgets('severity (handling what happened)', (final tester) async {
      await tester.pumpWidget(
        const MaterialApp(home: SeverityScreen(consentSessionId: 's-1')),
      );
      await expectMeetsGuidelines(tester);
    });

    testWidgets('genetics', (final tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: GeneticsScreen(
            consentMode: 'Healthy Consent',
            practiceMode: false,
          ),
        ),
      );
      await expectMeetsGuidelines(tester);
    });

    testWidgets('settings home', (final tester) async {
      await tester.pumpWidget(
        const MaterialApp(home: SettingsHomeScreen()),
      );
      await expectMeetsGuidelines(tester);
    });

    testWidgets('emergency help button', (final tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(floatingActionButton: EmergencyHelpButton()),
        ),
      );
      await expectMeetsGuidelines(tester);
    });
  });
}
