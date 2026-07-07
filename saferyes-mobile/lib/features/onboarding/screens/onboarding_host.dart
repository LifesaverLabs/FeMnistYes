// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:saferyes/core/theme/sy_colors.dart';
import 'package:saferyes/data/repositories/settings_store.dart'
    show SettingsStore;
import 'package:saferyes/features/identity/cubit/identity_cubit.dart';
import 'package:saferyes/features/onboarding/cubit/onboarding_cubit.dart';
import 'package:saferyes/features/onboarding/cubit/onboarding_state.dart';
import 'package:saferyes/features/onboarding/screens/account_step.dart';
import 'package:saferyes/features/onboarding/screens/legal_viewer.dart';
import 'package:saferyes/features/onboarding/screens/onboarding_widgets.dart';
import 'package:saferyes/features/onboarding/screens/pair_step.dart';
import 'package:saferyes/features/onboarding/screens/setup_steps.dart';
import 'package:saferyes/features/onboarding/screens/trial_step.dart';
import 'package:saferyes/features/onboarding/screens/welcome_step.dart';
import 'package:saferyes/features/partnership/cubit/partnership_cubit.dart';
import 'package:saferyes/features/partnership/screens/pairing_screen.dart';

/// The setup steps the progress bar spans (spec 06 §3.0, account…trial).
const List<OnboardingStep> _progressSteps = <OnboardingStep>[
  OnboardingStep.account,
  OnboardingStep.how,
  OnboardingStep.perms,
  OnboardingStep.lock,
  OnboardingStep.words,
  OnboardingStep.voice,
  OnboardingStep.check,
  OnboardingStep.pair,
  OnboardingStep.trial,
];

/// Pushes the onboarding flow as a fullscreen route, re-providing the ambient
/// [OnboardingCubit] and [IdentityCubit] so the pushed subtree keeps the same
/// state. Resolves when onboarding finishes (Enter Safer Yes) — the route pops
/// itself when [OnboardingState.onboard] goes false (but not when it exits to
/// resume after the real pairing flow).
///
/// [OnboardingHost] is exported for app.dart to embed directly as a first-run
/// gate; this launcher is for replaying setup from Settings.
Future<void> showOnboarding(final BuildContext context) {
  final OnboardingCubit onboarding = context.read<OnboardingCubit>()..start();
  final IdentityCubit identity = context.read<IdentityCubit>();
  return Navigator.of(context).push(
    MaterialPageRoute<void>(
      fullscreenDialog: true,
      builder: (final _) => MultiBlocProvider(
        providers: [
          BlocProvider<OnboardingCubit>.value(value: onboarding),
          BlocProvider<IdentityCubit>.value(value: identity),
        ],
        child: BlocListener<OnboardingCubit, OnboardingState>(
          listenWhen: (final prev, final curr) => prev.onboard != curr.onboard,
          listener: (final ctx, final state) {
            if (!state.onboard && !state.resumeAfterPairing) {
              Navigator.of(ctx).pop();
            }
          },
          child: const OnboardingHost(),
        ),
      ),
    ),
  );
}

/// First-run gate: shows [OnboardingHost] until onboarding has been completed
/// on this install (the persisted `completed` flag), otherwise the app [child]
/// (the shell). Stays a no-op in the demo / tests, which run without a
/// [SettingsStore] so onboarding never hydrates (`hydrated` stays false) and the
/// shell shows immediately — replay-from-Settings uses its own pushed route.
///
/// It also owns the onboarding → real-pairing bridge: when the pair step drops
/// into pairing ([OnboardingState.resumeAfterPairing]), it launches [showPairing]
/// (opening the QR/bump sub-screen the user picked) and, when that flow closes,
/// resumes onboarding at the trial or done step per the couple's plan.
class OnboardingGate extends StatelessWidget {
  const OnboardingGate({required this.child, super.key});

  /// The app shell shown once onboarding is complete (or in demo / tests).
  final Widget child;

  @override
  Widget build(
    final BuildContext context,
  ) => BlocListener<OnboardingCubit, OnboardingState>(
    listenWhen: (final prev, final curr) =>
        !prev.resumeAfterPairing && curr.resumeAfterPairing,
    listener: _resumeAfterPairing,
    child: BlocBuilder<OnboardingCubit, OnboardingState>(
      buildWhen: (final prev, final curr) =>
          prev.hydrated != curr.hydrated || prev.completed != curr.completed,
      builder: (final context, final state) =>
          state.hydrated && !state.completed ? const OnboardingHost() : child,
    ),
  );

  /// Launches the real pairing flow the onboarding pair step requested, then
  /// re-enters onboarding when it closes.
  Future<void> _resumeAfterPairing(
    final BuildContext context,
    final OnboardingState state,
  ) async {
    final OnboardingCubit onboarding = context.read<OnboardingCubit>();
    PartnershipCubit? partnership;
    try {
      partnership = context.read<PartnershipCubit>();
    } on ProviderNotFoundException {
      partnership = null;
    }
    if (partnership == null) {
      // No pairing available (demo / tests) — resume straight to the trial gate.
      onboarding.resumeFromPairing(needsTrial: true);
      return;
    }
    final Future<void> flow = showPairing(context);
    switch (state.pendingPairLaunch) {
      case PairLaunch.qr:
        partnership.showPairingQr();
      case PairLaunch.bump:
        partnership.showPairingBump();
      case null:
        break;
    }
    await flow;
    // Linked → continue to the trial/done gate; closed without linking →
    // back to the pair step so they can retry or pick "pair later".
    if (partnership.state.paired) {
      onboarding.resumeFromPairing(needsTrial: partnership.state.trialNeeded);
    } else {
      onboarding.resumeToPairStep();
    }
  }
}

/// Renders the current onboarding step (spec 06 §3). Switches on
/// [OnboardingStep] (and, inside the account step, [OnboardingAccountStep]),
/// showing the progress bar over the setup steps and the legal viewer overlay
/// when a document is open.
///
/// This widget owns no navigation — it is safe to embed directly (first-run
/// gate) or under [showOnboarding] (replay).
class OnboardingHost extends StatelessWidget {
  const OnboardingHost({super.key});

  @override
  Widget build(final BuildContext context) {
    final OnboardingCubit cubit = context.watch<OnboardingCubit>();

    // Apply the trial-gate choice to the ambient PartnershipCubit as a real
    // purchase (subscribe → startTrialAsPrimary, partner → becomeSecondary).
    // A one-shot: fires on each change of the latched choice.
    return BlocListener<OnboardingCubit, OnboardingState>(
      listenWhen: (final prev, final curr) =>
          prev.pendingTrialChoice != curr.pendingTrialChoice &&
          curr.pendingTrialChoice != null,
      listener: (final ctx, final state) =>
          _applyTrialChoice(ctx, state.pendingTrialChoice!),
      child: Scaffold(
        backgroundColor: SyColors.canvas,
        body: Stack(
          children: [
            SafeArea(
              child: Column(
                children: [
                  if (cubit.showProgress)
                    _ProgressBar(current: cubit.state.step),
                  Expanded(child: _stepFor(cubit.state.step)),
                ],
              ),
            ),
            if (cubit.state.legalDoc != LegalDoc.none)
              const Positioned.fill(child: LegalViewer()),
          ],
        ),
      ),
    );
  }

  /// Applies the user's trial-gate [choice] to the ambient PartnershipCubit.
  /// The purchase is fire-and-forget — the plan flips only if the store grants
  /// the entitlement (a cancelled/failed purchase leaves the plan untouched).
  /// A no-op when no PartnershipCubit is provided (some tests/demos).
  void _applyTrialChoice(final BuildContext context, final TrialChoice choice) {
    final PartnershipCubit? partnership = _partnershipOf(context);
    if (partnership == null) {
      return;
    }
    switch (choice) {
      case TrialChoice.subscribe:
        unawaited(partnership.startTrialAsPrimary());
      case TrialChoice.partnerCovers:
        unawaited(partnership.becomeSecondary());
      case TrialChoice.keep:
        break;
    }
  }

  /// The ambient PartnershipCubit, or null when none is provided.
  PartnershipCubit? _partnershipOf(final BuildContext context) {
    try {
      return context.read<PartnershipCubit>();
    } on ProviderNotFoundException {
      return null;
    }
  }

  Widget _stepFor(final OnboardingStep step) => switch (step) {
    OnboardingStep.welcome => const WelcomeStep(),
    OnboardingStep.account => const AccountStep(),
    OnboardingStep.how => const HowStep(),
    OnboardingStep.perms => const PermsStep(),
    OnboardingStep.lock => const LockStep(),
    OnboardingStep.words => const WordsStep(),
    OnboardingStep.voice => const VoiceStep(),
    OnboardingStep.check => const CheckStep(),
    OnboardingStep.pair => const PairStep(),
    OnboardingStep.trial => const TrialStep(),
    OnboardingStep.done => const DoneStep(),
  };
}

class _ProgressBar extends StatelessWidget {
  const _ProgressBar({required this.current});

  final OnboardingStep current;

  @override
  Widget build(final BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 24),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        for (final OnboardingStep step in _progressSteps)
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 3),
            width: 22,
            height: 4,
            decoration: BoxDecoration(
              color: current.index >= step.index
                  ? SyColors.sage
                  : ObPalette.dotIdle,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
      ],
    ),
  );
}
