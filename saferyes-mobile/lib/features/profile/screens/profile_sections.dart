// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:saferyes/features/profile/cubit/profile_cubit.dart';
import 'package:saferyes/features/profile/screens/profile_about_screen.dart';
import 'package:saferyes/features/profile/screens/profile_account_screen.dart';
import 'package:saferyes/features/profile/screens/profile_feedback_screen.dart';
import 'package:saferyes/features/profile/screens/profile_preferences_screen.dart';
import 'package:saferyes/features/profile/screens/profile_privacy_screen.dart';
import 'package:saferyes/features/profile/screens/profile_screen.dart';

/// Pushes the Profile sub-screen for [flow] as a full-screen route, re-providing
/// the ambient [ProfileCubit] so the destination shares the tab's state.
///
/// Handles account / preferences / feedback / about / privacy; other flows
/// (plan, security, replayOnboarding, signOut) live in their own cubits/flows
/// and are a no-op here.
Future<void> showProfileSection(
  final BuildContext context,
  final ProfileFlow flow,
) {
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
  final ProfileCubit cubit = context.read<ProfileCubit>();
  return Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (final BuildContext _) => BlocProvider<ProfileCubit>.value(
        value: cubit,
        child: screen,
      ),
    ),
  );
}
