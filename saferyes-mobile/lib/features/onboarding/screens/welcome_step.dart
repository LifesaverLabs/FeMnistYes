// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_symbols_icons/symbols.dart';

import 'package:saferyes/core/theme/sy_colors.dart';
import 'package:saferyes/core/theme/sy_typography.dart';
import 'package:saferyes/features/onboarding/cubit/onboarding_cubit.dart';
import 'package:saferyes/features/onboarding/screens/onboarding_widgets.dart';
import 'package:saferyes/l10n/app_localizations.dart';

/// Welcome carousel (spec 06 §3.1) — five value pages with a back/skip top bar,
/// page dots, a primary Next/Get-started button, and an "I already have an
/// account" link.
class WelcomeStep extends StatelessWidget {
  const WelcomeStep({super.key});

  @override
  Widget build(final BuildContext context) {
    final OnboardingCubit cubit = context.watch<OnboardingCubit>();
    final AppLocalizations l10n = AppLocalizations.of(context);
    final int page = cubit.state.welcomePage;

    return Column(
      children: [
        // Top bar — back (visible after page 0) + skip.
        Padding(
          padding: const EdgeInsets.fromLTRB(24, 16, 24, 0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Visibility(
                visible: page > 0,
                maintainSize: true,
                maintainAnimation: true,
                maintainState: true,
                child: GestureDetector(
                  onTap: cubit.welcomeBack,
                  behavior: HitTestBehavior.opaque,
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Symbols.chevron_left,
                        size: 20,
                        color: SyColors.sage,
                      ),
                      Text(
                        'Back',
                        style: TextStyle(
                          fontFamily: SyType.sans,
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: SyColors.sage,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              GestureDetector(
                onTap: cubit.welcomeSkip,
                behavior: HitTestBehavior.opaque,
                child: const Text(
                  'Skip',
                  style: TextStyle(
                    fontFamily: SyType.sans,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: ObPalette.faint,
                  ),
                ),
              ),
            ],
          ),
        ),
        // Page content.
        Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 30),
            child: Center(child: SingleChildScrollView(child: _pageFor(page))),
          ),
        ),
        // Bottom nav: dots + primary + account link.
        Padding(
          padding: const EdgeInsets.fromLTRB(30, 0, 30, 34),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  for (int i = 0; i < OnboardingCubit.welcomePageCount; i++)
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 250),
                      margin: const EdgeInsets.symmetric(horizontal: 3.5),
                      width: i == page ? 22 : 7,
                      height: 7,
                      decoration: BoxDecoration(
                        color: i == page
                            ? SyColors.sage
                            : ObPalette.carouselDot,
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 16),
              ObContinueButton(
                label: page >= OnboardingCubit.welcomePageCount - 1
                    ? l10n.kWelcomeBtnGetStarted
                    : l10n.kWelcomeBtnNext,
                onTap: cubit.welcomeNext,
              ),
              const SizedBox(height: 16),
              GestureDetector(
                onTap: cubit.welcomeSkip,
                behavior: HitTestBehavior.opaque,
                child: Text(
                  l10n.kWelcomeHaveAccount,
                  style: const TextStyle(
                    fontFamily: SyType.sans,
                    fontSize: 13.5,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF848A7E),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _pageFor(final int page) => switch (page) {
    0 => const _WelcomePage(
      icon: Symbols.favorite,
      title: 'More closeness,\nless guessing',
      body:
          'Safer Yes helps you read each other. A shared closeness dial and '
          'green-light cues let you each signal “I’d welcome more” — so you stop '
          'guessing whether tonight’s a yes.',
      caption: 'A signal, never a demand.',
    ),
    1 => const _WelcomePage(
      icon: Symbols.health_and_safety,
      title: 'Health, handled once',
      body:
          'Have the STI conversation once — guided and private — and confirm birth '
          'control together. Then it’s done, and nothing’s nagging at the back of '
          'either mind.',
    ),
    2 => const _WelcomePage(
      icon: Symbols.record_voice_over,
      title: 'One word stops\neverything',
      body:
          'Pick a safeword together. Both phones listen for it, hands-free — say '
          'it and everything pauses instantly. No reaching for a phone, no '
          'explaining.',
    ),
    3 => const _WelcomePage(
      icon: Symbols.handshake,
      title: 'Consent that’s clear —\nand shared',
      body:
          'Green, yellow, red — you always know where you both stand. Each night '
          'becomes a record you both sign, and neither of you can change it alone.',
    ),
    _ => const _WelcomePage(
      icon: Symbols.shield,
      title: 'Private, with\na backstop',
      body:
          'It listens only for your words, on-device — green nights leave no '
          'recording at all. And if a night ever turns, a red safeword can call '
          'for help and seal what happened.',
    ),
  };
}

class _WelcomePage extends StatelessWidget {
  const _WelcomePage({
    required this.icon,
    required this.title,
    required this.body,
    this.caption,
  });

  final IconData icon;
  final String title;
  final String body;
  final String? caption;

  @override
  Widget build(final BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      Container(
        width: 78,
        height: 78,
        decoration: const BoxDecoration(
          color: SyColors.sageTint,
          shape: BoxShape.circle,
        ),
        alignment: Alignment.center,
        child: Icon(icon, size: 38, color: SyColors.sage, fill: 1),
      ),
      const SizedBox(height: 15),
      Text(
        title,
        textAlign: TextAlign.center,
        style: SyType.screenTitle.copyWith(fontSize: 31, height: 1.14),
      ),
      const SizedBox(height: 15),
      Text(
        body,
        textAlign: TextAlign.center,
        style: const TextStyle(
          fontFamily: SyType.sans,
          fontSize: 14.5,
          color: ObPalette.body,
          height: 1.55,
        ),
      ),
      if (caption != null) ...[
        const SizedBox(height: 15),
        Text(
          caption!,
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontFamily: SyType.sans,
            fontSize: 12,
            color: ObPalette.faint,
          ),
        ),
      ],
    ],
  );
}
