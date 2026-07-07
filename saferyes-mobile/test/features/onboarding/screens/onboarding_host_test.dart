// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_symbols_icons/symbols.dart';

import 'package:saferyes/domain/common.dart';
import 'package:saferyes/features/identity/cubit/identity_cubit.dart';
import 'package:saferyes/features/onboarding/cubit/onboarding_cubit.dart';
import 'package:saferyes/features/onboarding/cubit/onboarding_state.dart';
import 'package:saferyes/features/onboarding/screens/onboarding_host.dart';
import 'package:saferyes/l10n/app_localizations.dart';

class _Harness {
  _Harness({final PlanRole plan = PlanRole.none}) {
    identity = IdentityCubit();
    onboarding = OnboardingCubit(
      identity: identity,
      planSnapshot: () => (plan: plan, paired: true, trialActive: false),
    );
  }

  late final IdentityCubit identity;
  late final OnboardingCubit onboarding;

  Widget build() => MultiBlocProvider(
    providers: [
      BlocProvider<OnboardingCubit>.value(value: onboarding),
      BlocProvider<IdentityCubit>.value(value: identity),
    ],
    child: const MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: OnboardingHost(),
    ),
  );

  Future<void> pump(final WidgetTester tester) async {
    tester.view.physicalSize = const Size(1200, 2800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    onboarding.start();
    await tester.pumpWidget(build());
    await tester.pumpAndSettle();
  }
}

Future<void> _tapText(final WidgetTester tester, final String text) async {
  await tester.tap(find.text(text));
  await tester.pumpAndSettle();
}

Future<void> _tapIcon(final WidgetTester tester, final IconData icon) async {
  await tester.tap(find.byIcon(icon).first);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('drives the whole flow welcome → done and finishes', (
    final tester,
  ) async {
    final h = _Harness();
    await h.pump(tester);

    // ── Welcome carousel: four Next taps, then Get started → account. ──
    expect(h.onboarding.state.step, OnboardingStep.welcome);
    expect(find.textContaining('More closeness'), findsOneWidget);
    for (int i = 0; i < 4; i++) {
      await _tapText(tester, 'Next');
    }
    expect(h.onboarding.state.welcomePage, 4);
    await _tapText(tester, 'Get started');
    expect(h.onboarding.state.step, OnboardingStep.account);

    // ── Account pick: proceeding with a provider IS the agreement. ──
    expect(find.text('Create your account'), findsOneWidget);
    await _tapText(tester, 'Continue with Apple');
    expect(h.onboarding.state.termsAgreed, isTrue, reason: 'proceeding agrees');
    expect(h.onboarding.state.accountStep, OnboardingAccountStep.identity);

    // ── Identity: gate holds until DOB + state set, then advances. ──
    expect(find.text('A few things about you'), findsOneWidget);
    await _tapText(tester, 'Continue');
    expect(h.onboarding.state.step, OnboardingStep.account); // still gated

    h.identity.setDob('1990-01-01');
    h.identity.setMyState('CA');
    await tester.pumpAndSettle();
    expect(h.onboarding.identityReady, isTrue);
    await _tapText(tester, 'Continue');
    expect(h.onboarding.state.step, OnboardingStep.how);

    // ── How: recording-awareness gate. ──
    expect(find.text('How Safer Yes works'), findsOneWidget);
    await _tapText(tester, 'Continue');
    expect(h.onboarding.state.step, OnboardingStep.how); // still gated
    await _tapIcon(tester, Symbols.check_box_outline_blank);
    expect(h.onboarding.state.recordingAcknowledged, isTrue);
    await _tapText(tester, 'Continue');
    expect(h.onboarding.state.step, OnboardingStep.perms);

    // ── Perms: grant mic + bluetooth, then continue. ──
    expect(find.text('A few permissions'), findsOneWidget);
    await _tapIcon(tester, Symbols.mic);
    await _tapIcon(tester, Symbols.bluetooth);
    expect(h.onboarding.permsReady, isTrue);
    await _tapText(tester, 'Continue');
    expect(h.onboarding.state.step, OnboardingStep.lock);

    // ── Lock: four PIN taps, then continue. ──
    expect(find.text('Set a PIN'), findsOneWidget);
    for (int i = 0; i < 4; i++) {
      await _tapText(tester, '1');
    }
    expect(h.onboarding.pinSet, isTrue);
    await _tapText(tester, 'Continue');
    expect(h.onboarding.state.step, OnboardingStep.words);

    // ── Words. ──
    expect(find.text('Choose your safewords'), findsOneWidget);
    await _tapText(tester, 'Continue');
    expect(h.onboarding.state.step, OnboardingStep.voice);

    // ── Voice: three recordings, then continue. ──
    expect(find.text('Teach it your voice'), findsOneWidget);
    await _tapText(tester, 'Tap to record');
    await _tapText(tester, 'Record next phrase');
    await _tapText(tester, 'Record next phrase');
    expect(h.onboarding.voiceDone, isTrue);
    await _tapText(tester, 'Voiceprint ready — continue');
    expect(h.onboarding.state.step, OnboardingStep.check);

    // ── Check: prove each safeword lands (simulated pass ×2), confirm. ──
    expect(find.text('Prove they land'), findsOneWidget);
    await _tapText(tester, 'Tap, then say it');
    await _tapText(tester, 'Tap, then say it');
    expect(h.onboarding.checkDone, isTrue);
    await _tapText(tester, 'Safewords confirmed — continue');
    expect(h.onboarding.state.step, OnboardingStep.pair);

    // ── Pair: skip straight to the trial gate (plan == none). ──
    expect(find.text('Connect your partner'), findsOneWidget);
    await _tapText(tester, "Skip for now — I'll pair later");
    expect(h.onboarding.state.step, OnboardingStep.trial);

    // ── Trial: subscribe → done. ──
    expect(find.text('7 days free'), findsOneWidget);
    await _tapText(tester, 'Start 7-day free trial');
    expect(h.onboarding.state.step, OnboardingStep.done);

    // ── Done: enter the app. ──
    expect(find.text("You're all set"), findsOneWidget);
    await _tapText(tester, 'Enter Safer Yes');
    expect(h.onboarding.state.onboard, isFalse);
  });

  testWidgets('primary plan skips the trial step at the pair gate', (
    final tester,
  ) async {
    final h = _Harness(plan: PlanRole.primary);
    await h.pump(tester);
    h.onboarding.toPair();
    await tester.pumpAndSettle();

    await _tapText(tester, "Skip for now — I'll pair later");
    // trialNeeded is false for an active primary plan, so it lands on done.
    expect(h.onboarding.state.step, OnboardingStep.done);
  });

  testWidgets('email sub-form captures name + email then reaches identity', (
    final tester,
  ) async {
    final h = _Harness();
    await h.pump(tester);
    h.onboarding.welcomeSkip();
    await tester.pumpAndSettle();

    await _tapText(tester, 'Sign up with email');
    expect(h.onboarding.state.accountStep, OnboardingAccountStep.email);
    expect(find.text('Your details'), findsOneWidget);

    await tester.enterText(find.byType(TextField).at(0), 'Robin Diaz');
    await tester.enterText(find.byType(TextField).at(1), 'robin@example.com');
    await tester.pumpAndSettle();
    expect(h.onboarding.emailReady, isTrue);

    await _tapText(tester, 'Create account');
    expect(h.onboarding.state.accountStep, OnboardingAccountStep.identity);
    expect(h.onboarding.state.accountName, 'Robin Diaz');
    expect(h.onboarding.state.accountEmail, 'robin@example.com');
  });

  testWidgets('terms links open and close the legal viewer', (
    final tester,
  ) async {
    final h = _Harness();
    await h.pump(tester);
    h.onboarding.welcomeSkip();
    await tester.pumpAndSettle();

    // The account-step consent links are TextSpan recognizers; open via the
    // wired cubit method the way they do.
    h.onboarding.legalOpenTos();
    await tester.pumpAndSettle();
    expect(h.onboarding.state.legalDoc, LegalDoc.tos);
    // The viewer reproduces the load-bearing recording-consent clause.
    expect(find.text('4. The recording rule'), findsOneWidget);

    await _tapText(tester, 'Back');
    expect(h.onboarding.state.legalDoc, LegalDoc.none);
  });

  testWidgets('showOnboarding pushes a route that pops on finish', (
    final tester,
  ) async {
    final identity = IdentityCubit();
    final onboarding = OnboardingCubit(identity: identity);
    await tester.pumpWidget(
      MultiBlocProvider(
        providers: [
          BlocProvider<OnboardingCubit>.value(value: onboarding),
          BlocProvider<IdentityCubit>.value(value: identity),
        ],
        child: MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Builder(
            builder: (final ctx) => Scaffold(
              body: Center(
                child: ElevatedButton(
                  onPressed: () => showOnboarding(ctx),
                  child: const Text('open'),
                ),
              ),
            ),
          ),
        ),
      ),
    );

    await _tapText(tester, 'open');
    expect(find.textContaining('More closeness'), findsOneWidget);
    expect(onboarding.state.onboard, isTrue);

    onboarding.finish();
    await tester.pumpAndSettle();
    expect(find.text('open'), findsOneWidget); // route popped
  });

  testWidgets('pair step "needs the app" sub-step renders (QR inside the '
      'intrinsic-height step body)', (final tester) async {
    // Regression: QrImageView is built on a LayoutBuilder, which cannot
    // answer IntrinsicHeight's intrinsic-size queries — unwrapped it blanked
    // the whole step on device. The tight SizedBox around it must keep the
    // intrinsic walk from reaching the LayoutBuilder.
    final h = _Harness();
    await h.pump(tester);
    h.onboarding
      ..toPair()
      ..pairNeedsPartner();
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.text('Share invite link'), findsOneWidget);
  });
}
