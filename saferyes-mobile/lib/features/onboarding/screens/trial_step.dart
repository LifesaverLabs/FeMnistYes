// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_symbols_icons/symbols.dart';

import 'package:saferyes/core/theme/sy_colors.dart';
import 'package:saferyes/core/theme/sy_typography.dart';
import 'package:saferyes/features/onboarding/cubit/onboarding_cubit.dart';
import 'package:saferyes/features/onboarding/screens/onboarding_widgets.dart';
import 'package:saferyes/l10n/app_localizations.dart';

/// 7-days-free subscription gate (spec 06 §3.9).
class TrialStep extends StatelessWidget {
  const TrialStep({super.key});

  @override
  Widget build(final BuildContext context) {
    final OnboardingCubit cubit = context.watch<OnboardingCubit>();
    final AppLocalizations l10n = AppLocalizations.of(context);

    return ObStepBody(
      padding: const EdgeInsets.fromLTRB(26, 26, 26, 30),
      children: [
        Center(
          child: Column(
            children: [
              Container(
                width: 64,
                height: 64,
                decoration: const BoxDecoration(
                  color: SyColors.sageTint,
                  shape: BoxShape.circle,
                ),
                alignment: Alignment.center,
                child: const Icon(
                  Symbols.verified_user,
                  size: 32,
                  color: SyColors.sage,
                  fill: 1,
                ),
              ),
              const SizedBox(height: 9),
              ObTitle(l10n.kTrialTitle, size: 27, align: TextAlign.center),
            ],
          ),
        ),
        const SizedBox(height: 9),
        const ObBody(
          'Try all of Safer Yes — the closeness dial, hands-free listening, shared '
          'consent, and your locked journal. One subscription covers you both.',
          align: TextAlign.center,
        ),
        const SizedBox(height: 14),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
            boxShadow: const [SyColors.cardShadow],
          ),
          child: const Column(
            children: [
              _BenefitRow(text: 'Full Safer Yes for both of you'),
              SizedBox(height: 12),
              _BenefitRow(text: r'Free for 7 days, then $18 / year ($3 / mo)'),
              SizedBox(height: 12),
              _BenefitRow(text: 'Cancel anytime before Jul 9 — no charge'),
            ],
          ),
        ),
        const Spacer(),
        const SizedBox(height: 12),
        ..._branch(cubit, l10n),
      ],
    );
  }

  List<Widget> _branch(
    final OnboardingCubit cubit,
    final AppLocalizations l10n,
  ) {
    if (cubit.trialPlanSecondary) {
      return [
        _PlanCard(icon: Symbols.favorite, text: l10n.kTrialSecondaryCard),
        const SizedBox(height: 12),
        ObContinueButton(label: 'Continue', onTap: cubit.trialContinue),
      ];
    }
    if (cubit.trialPlanHave) {
      return [
        _PlanCard(icon: Symbols.verified_user, text: l10n.kTrialHaveCard),
        const SizedBox(height: 12),
        ObContinueButton(label: 'Continue', onTap: cubit.trialContinue),
      ];
    }
    // trialPlanChoose (plan none / lapsed).
    return [
      GestureDetector(
        onTap: cubit.trialSubscribe,
        behavior: HitTestBehavior.opaque,
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: ObPalette.storeButton,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Symbols.phone_iphone, size: 18, color: Colors.white),
              const SizedBox(width: 10),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    l10n.kTrialSubscribe,
                    style: const TextStyle(
                      fontFamily: SyType.sans,
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Subscribe with the App Store',
                    style: TextStyle(
                      fontFamily: SyType.sans,
                      fontSize: 11,
                      color: Colors.white.withValues(alpha: 0.6),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
      const SizedBox(height: 10),
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4),
        child: Text(
          cubit.trialFinePrintText,
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontFamily: SyType.sans,
            fontSize: 11.5,
            color: ObPalette.faint,
            height: 1.5,
          ),
        ),
      ),
      if (cubit.trialShowPartnerOpt) ...[
        const SizedBox(height: 8),
        GestureDetector(
          onTap: cubit.trialPartner,
          behavior: HitTestBehavior.opaque,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 2),
            child: Text(
              l10n.kTrialPartnerLink,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontFamily: SyType.sans,
                fontSize: 13.5,
                fontWeight: FontWeight.w600,
                color: SyColors.sage,
              ),
            ),
          ),
        ),
      ],
    ];
  }
}

class _BenefitRow extends StatelessWidget {
  const _BenefitRow({required this.text});

  final String text;

  @override
  Widget build(final BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      const Icon(
        Symbols.check_circle,
        size: 20,
        color: SyColors.sageDeep,
        fill: 1,
      ),
      const SizedBox(width: 11),
      Expanded(
        child: Text(
          text,
          style: const TextStyle(
            fontFamily: SyType.sans,
            fontSize: 13.5,
            color: SyColors.ink,
            height: 1.45,
          ),
        ),
      ),
    ],
  );
}

class _PlanCard extends StatelessWidget {
  const _PlanCard({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(final BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 13),
    decoration: BoxDecoration(
      color: SyColors.sageTint,
      borderRadius: BorderRadius.circular(16),
    ),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 21, color: SyColors.sage, fill: 1),
        const SizedBox(width: 11),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(
              fontFamily: SyType.sans,
              fontSize: 13,
              color: SyColors.ink2,
              height: 1.55,
            ),
          ),
        ),
      ],
    ),
  );
}

/// You're all set (spec 06 §3.10).
class DoneStep extends StatelessWidget {
  const DoneStep({super.key});

  @override
  Widget build(final BuildContext context) {
    final OnboardingCubit cubit = context.watch<OnboardingCubit>();
    final AppLocalizations l10n = AppLocalizations.of(context);

    return ObStepBody(
      padding: const EdgeInsets.fromLTRB(30, 0, 30, 34),
      crossAxisAlignment: CrossAxisAlignment.center,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Container(
          width: 84,
          height: 84,
          decoration: const BoxDecoration(
            color: SyColors.sageTint,
            shape: BoxShape.circle,
          ),
          alignment: Alignment.center,
          child: const Icon(
            Symbols.check_circle,
            size: 42,
            color: SyColors.sageDeep,
            fill: 1,
          ),
        ),
        const SizedBox(height: 16),
        ObTitle(l10n.kDoneTitle, size: 30, align: TextAlign.center),
        const SizedBox(height: 16),
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 4),
          child: ObBody(
            'Your words are set, your voice is enrolled, and your journal is '
            'locked. Start a Safer Yes whenever you’re ready.',
            size: 15,
            align: TextAlign.center,
            height: 1.6,
          ),
        ),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 11),
          decoration: BoxDecoration(
            color: SyColors.sageTint,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Row(
            children: [
              const Icon(
                Symbols.verified_user,
                size: 20,
                color: SyColors.sage,
                fill: 1,
              ),
              const SizedBox(width: 9),
              Expanded(
                child: Text(
                  cubit.doneTrialLine,
                  style: const TextStyle(
                    fontFamily: SyType.sans,
                    fontSize: 12.5,
                    color: SyColors.ink2,
                    height: 1.5,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        ObContinueButton(label: l10n.kDoneEnter, onTap: cubit.finish),
      ],
    );
  }
}
