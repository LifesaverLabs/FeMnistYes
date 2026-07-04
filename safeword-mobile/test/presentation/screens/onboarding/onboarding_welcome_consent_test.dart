// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

// Flutter imports:
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

// Project imports:
import 'package:safeword/cubit/onboarding/onboarding_cubit.dart';
import 'package:safeword/presentation/screens/onboarding/onboarding_welcome_screen.dart';

void main() {
  late GlobalKey<NavigatorState> navigatorKey;
  late List<String> pushed;

  Widget harness({required final bool consentsCurrent}) {
    navigatorKey = GlobalKey<NavigatorState>();
    pushed = [];
    return MaterialApp(
      navigatorKey: navigatorKey,
      onGenerateRoute: (final settings) {
        pushed.add(settings.name ?? '');
        return MaterialPageRoute<bool>(
          settings: settings,
          builder: (final _) => const SizedBox(),
        );
      },
      home: BlocProvider(
        create: (final _) => OnboardingCubit(),
        child: OnboardingWelcomeScreen(
          subjectIdOverride: () async => 'prov-test',
          consentGateOverride: (final _) async => consentsCurrent,
        ),
      ),
    );
  }

  Future<void> pumpHarness(
    final WidgetTester tester, {
    required final bool consentsCurrent,
  }) async {
    // The welcome layout is a Spacer column sized for a phone; the
    // default 800x600 test surface overflows and hides the CTA.
    tester.view.physicalSize = const Size(800, 1600);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(harness(consentsCurrent: consentsCurrent));
  }

  group('Welcome screen: legal minimums before PII (APP-310 FR-2)', () {
    testWidgets('routes to the agreements before profile creation', (
      final tester,
    ) async {
      await pumpHarness(tester, consentsCurrent: false);

      await tester.tap(find.text('Get Started'));
      await tester.pumpAndSettle();

      expect(pushed, contains('/onboardingConsents'));
      expect(pushed, isNot(contains('/onboardingCreateProfile')));
    });

    testWidgets('accepting the agreements proceeds to profile creation', (
      final tester,
    ) async {
      await pumpHarness(tester, consentsCurrent: false);
      await tester.tap(find.text('Get Started'));
      await tester.pumpAndSettle();

      // The consents flow completes (screen pops true)…
      navigatorKey.currentState!.pop(true);
      await tester.pumpAndSettle();

      // …and only then does profile creation begin.
      expect(pushed, contains('/onboardingCreateProfile'));
    });

    testWidgets('backing out of the agreements stays on welcome', (
      final tester,
    ) async {
      await pumpHarness(tester, consentsCurrent: false);
      await tester.tap(find.text('Get Started'));
      await tester.pumpAndSettle();

      navigatorKey.currentState!.pop(false);
      await tester.pumpAndSettle();

      expect(pushed, isNot(contains('/onboardingCreateProfile')));
      expect(find.text('Get Started'), findsOneWidget);
    });

    testWidgets('already-current consents (killed app mid-onboarding) skip '
        'straight to profile creation', (final tester) async {
      await pumpHarness(tester, consentsCurrent: true);

      await tester.tap(find.text('Get Started'));
      await tester.pumpAndSettle();

      expect(pushed, isNot(contains('/onboardingConsents')));
      expect(pushed, contains('/onboardingCreateProfile'));
    });
  });
}
