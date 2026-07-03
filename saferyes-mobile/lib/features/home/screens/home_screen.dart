// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:provider/provider.dart';

import 'package:saferyes/core/theme/sy_colors.dart';
import 'package:saferyes/core/theme/sy_typography.dart';
import 'package:saferyes/core/util/clock.dart';
import 'package:saferyes/features/home/home_greeting.dart';
import 'package:saferyes/features/onboarding/cubit/onboarding_cubit.dart';

/// Home tab (spec 01 §3). This slice renders the greeting header; the card
/// stack (setup progress, start CTA, closeness, etc.) is built in later slices.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(final BuildContext context) {
    final DateTime now = context.read<Clock>().now();
    final String firstName = context
        .watch<OnboardingCubit>()
        .accountName
        .split(' ')
        .first;
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(26, 64, 26, 120),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            homeDateLine(now),
            style: const TextStyle(
              fontFamily: SyType.sans,
              fontSize: 13,
              fontWeight: FontWeight.w500,
              color: SyColors.muted,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            '${homeGreeting(now)},\n$firstName',
            style: const TextStyle(
              fontFamily: SyType.serif,
              fontSize: 32,
              fontWeight: FontWeight.w500,
              color: SyColors.ink,
              height: 1.15,
            ),
          ),
        ],
      ),
    );
  }
}
