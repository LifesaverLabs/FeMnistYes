// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:saferyes/features/onboarding/cubit/onboarding_cubit.dart';
import 'package:saferyes/features/profile/cubit/profile_cubit.dart';
import 'package:saferyes/features/profile/screens/profile_about_screen.dart';
import 'package:saferyes/features/profile/screens/profile_account_screen.dart';
import 'package:saferyes/features/profile/screens/profile_bystander_screen.dart';
import 'package:saferyes/features/profile/screens/profile_change_words_screen.dart';
import 'package:saferyes/features/profile/screens/profile_delete_account_screen.dart';
import 'package:saferyes/features/profile/screens/profile_feedback_screen.dart';
import 'package:saferyes/features/profile/screens/profile_preferences_screen.dart';
import 'package:saferyes/features/profile/screens/profile_privacy_screen.dart';
import 'package:saferyes/features/profile/screens/profile_rerecord_screen.dart';
import 'package:saferyes/features/profile/screens/profile_screen.dart';
import 'package:saferyes/features/profile/screens/profile_voice_check_screen.dart';
import 'package:saferyes/features/security/cubit/biometric_gate_state.dart';
import 'package:saferyes/features/security/screens/biometric_gate_overlay.dart';

/// Pushes the Profile sub-screen for [flow] as a full-screen route, re-providing
/// the ambient [ProfileCubit] so the destination shares the tab's state.
///
/// Handles account / preferences / feedback / about / privacy, and arms the
/// biometric gate for sign-out (spec 07 `soConfirm` — signing out is gated,
/// then revokes the auth session and restarts onboarding). Other flows
/// (plan, security, replayOnboarding) live in their own cubits/flows and
/// are a no-op here.
Future<void> showProfileSection(
  final BuildContext context,
  final ProfileFlow flow,
) {
  if (flow == ProfileFlow.signOut) {
    final OnboardingCubit onboarding = context.read<OnboardingCubit>();
    armBiometricGate(
      context,
      BiometricAction.signout,
      onboarding.restartAfterSignOut,
    );
    return Future<void>.value();
  }
  final Widget? screen = switch (flow) {
    ProfileFlow.account => const ProfileAccountScreen(),
    ProfileFlow.preferences => const ProfilePreferencesScreen(),
    ProfileFlow.feedback => const ProfileFeedbackScreen(),
    ProfileFlow.about => const ProfileAboutScreen(),
    ProfileFlow.privacy => const ProfilePrivacyScreen(),
    ProfileFlow.plan ||
    ProfileFlow.security ||
    ProfileFlow.replayOnboarding ||
    ProfileFlow.signOut => null,
  };
  if (screen == null) {
    return Future<void>.value();
  }
  return _pushProfileScreen(context, screen);
}

/// Pushes [screen] as a full-screen route, re-providing the ambient
/// [ProfileCubit] so the destination shares the tab's state.
Future<void> _pushProfileScreen(
  final BuildContext context,
  final Widget screen,
) {
  final ProfileCubit cubit = context.read<ProfileCubit>();
  return Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (final BuildContext _) =>
          BlocProvider<ProfileCubit>.value(value: cubit, child: screen),
    ),
  );
}

// ── State-driven sub-flow launchers ─────────────────────────────────────────
//
// These flows are cubit-state driven (not [ProfileFlow]-routed): each launcher
// primes the opening state, then pushes the screen that renders it.

/// Change the safewords (spec 05 §7).
Future<void> showChangeSafewordsFlow(final BuildContext context) {
  context.read<ProfileCubit>().changeWordsOpen();
  return _pushProfileScreen(context, const ProfileChangeWordsScreen());
}

/// Bystander button (Flic) pairing (spec 05 §8).
Future<void> showBystanderButtonFlow(final BuildContext context) {
  context.read<ProfileCubit>().bystanderOpen();
  return _pushProfileScreen(context, const ProfileBystanderScreen());
}

/// Voice check — review / run a 20-second check (spec 05 §12).
Future<void> showVoiceCheckFlow(final BuildContext context) {
  context.read<ProfileCubit>().voiceCheckOpen();
  return _pushProfileScreen(context, const ProfileVoiceCheckScreen());
}

/// Voice re-record — full re-enrollment (spec 04 §13). Also reached from the
/// Voice check flow's "re-record from scratch" link.
Future<void> showReRecordVoiceprintFlow(final BuildContext context) {
  context.read<ProfileCubit>().openReRecord();
  return _pushProfileScreen(context, const ProfileReRecordScreen());
}

/// Delete account — biometric-gated two-step confirm (spec 04 §15).
Future<void> showDeleteAccountFlow(final BuildContext context) {
  context.read<ProfileCubit>().openDelete();
  return _pushProfileScreen(context, const ProfileDeleteAccountScreen());
}
