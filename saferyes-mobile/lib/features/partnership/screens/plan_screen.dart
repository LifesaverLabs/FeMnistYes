// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_symbols_icons/symbols.dart';

import 'package:saferyes/core/theme/sy_colors.dart';
import 'package:saferyes/core/theme/sy_typography.dart';
import 'package:saferyes/core/widgets/sy_buttons.dart';
import 'package:saferyes/core/widgets/sy_card.dart';
import 'package:saferyes/core/widgets/sy_rows.dart';
import 'package:saferyes/domain/common.dart';
import 'package:saferyes/features/partnership/cubit/partnership_cubit.dart';
import 'package:saferyes/features/partnership/cubit/partnership_state.dart';
import 'package:saferyes/features/partnership/screens/billing_history_screen.dart';
import 'package:saferyes/features/partnership/screens/bundle_screen.dart';
import 'package:saferyes/features/partnership/screens/plan_billing_labels.dart';
import 'package:saferyes/features/partnership/screens/plan_card_labels.dart';
import 'package:saferyes/l10n/app_localizations.dart';

/// Pushes the Plan & billing screen (spec 04 §9).
Future<void> showPlan(final BuildContext context) => Navigator.of(context).push(
  MaterialPageRoute<void>(builder: (final _) => const PlanScreen()),
);

// White overlays used on the sage status card (not general design tokens).
const Color _onSage85 = Color(0xD9FFFFFF);
const Color _onSage92 = Color(0xEBFFFFFF);
const Color _onSagePill = Color(0x2EFFFFFF);
const Color _onSageDivider = Color(0x33FFFFFF);
const Color _billSelectedBg = Color(0xFFEEF3EB);
const Color _lapsedCardBg = Color(0xFFF6E5E1);
const Color _lapsedCardText = Color(0xFF6A423B);

/// Plan & billing (spec 04 §9): status card, billing cadence switch and partner
/// coverage (primary), the secondary / lapsed views, and the billing links.
class PlanScreen extends StatelessWidget {
  const PlanScreen({super.key});

  @override
  Widget build(final BuildContext context) {
    final PartnershipCubit cubit = context.watch<PartnershipCubit>();
    final PartnershipState state = cubit.state;
    final AppLocalizations l10n = AppLocalizations.of(context);

    return Scaffold(
      backgroundColor: SyColors.canvas,
      body: SafeArea(
        bottom: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 24, 24, 40),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              const Align(
                alignment: Alignment.centerLeft,
                child: SyBackRow(label: 'Profile'),
              ),
              const SizedBox(height: 13),
              Text('Plan & billing', style: SyType.screenTitle.copyWith(fontSize: 26)),
              const SizedBox(height: 14),
              _StatusCard(
                title: planCardTitle(state, l10n),
                role: planCardRole(state, l10n),
                priceLine: planPriceLine(state, l10n),
                cycleLabel: planCycleLabel(state, l10n),
                showCyclePill: state.plan == PlanRole.primary,
              ),
              if (state.plan == PlanRole.primary) ...<Widget>[
                const SizedBox(height: 14),
                _BillingSwitch(
                  annual: state.billCycle == BillCycle.annual,
                  note: billSwitchNote(state, l10n),
                  onAnnual: cubit.billSetAnnual,
                  onMonthly: cubit.billSetMonthly,
                ),
                const SizedBox(height: 14),
                _CoverageSection(
                  name: planCoverName(state, l10n),
                  sub: planCoverSub(state, l10n),
                  letter: planCoverLetter(state, l10n),
                  linked: state.paired,
                ),
              ],
              if (state.plan == PlanRole.secondary) ...<Widget>[
                const SizedBox(height: 14),
                _SecondaryView(onStartOwn: cubit.planStartOwn),
              ],
              if (state.plan == PlanRole.lapsed) ...<Widget>[
                const SizedBox(height: 14),
                _LapsedView(onStartOwn: cubit.planStartOwn),
              ],
              const SizedBox(height: 14),
              const _BillingLinks(),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Plan status card (spec 04 §9.1) ────────────────────────────────────────

class _StatusCard extends StatelessWidget {
  const _StatusCard({
    required this.title,
    required this.role,
    required this.priceLine,
    required this.cycleLabel,
    required this.showCyclePill,
  });

  final String title;
  final String role;
  final String priceLine;
  final String cycleLabel;
  final bool showCyclePill;

  @override
  Widget build(final BuildContext context) => Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
      decoration: BoxDecoration(
        color: SyColors.sage,
        borderRadius: BorderRadius.circular(22),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              const Icon(Symbols.verified_user, size: 22, color: Colors.white, fill: 1),
              const SizedBox(width: 9),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontFamily: SyType.sans,
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
              ),
              if (showCyclePill) ...<Widget>[
                const SizedBox(width: 9),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: _onSagePill,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    cycleLabel,
                    style: const TextStyle(
                      fontFamily: SyType.sans,
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 6),
          Text(
            role,
            style: const TextStyle(
              fontFamily: SyType.sans,
              fontSize: 13,
              color: _onSage85,
              height: 1.5,
            ),
          ),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 13),
            child: Divider(height: 1, thickness: 1, color: _onSageDivider),
          ),
          Text(
            priceLine,
            style: const TextStyle(
              fontFamily: SyType.sans,
              fontSize: 13,
              color: _onSage92,
            ),
          ),
        ],
      ),
    );
}

// ── Billing cadence switch (spec 04 §9.2) ──────────────────────────────────

class _BillingSwitch extends StatelessWidget {
  const _BillingSwitch({
    required this.annual,
    required this.note,
    required this.onAnnual,
    required this.onMonthly,
  });

  final bool annual;
  final String note;
  final VoidCallback onAnnual;
  final VoidCallback onMonthly;

  @override
  Widget build(final BuildContext context) => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        const Padding(
          padding: EdgeInsets.only(bottom: 8, left: 2),
          child: SyOverline('Billing'),
        ),
        Row(
          children: <Widget>[
            Expanded(
              child: _CadenceCard(
                selected: annual,
                title: 'Annual Plan',
                price: r'$18',
                priceSuffix: ' / year',
                sub: r'Just $1.50 a month',
                subColor: SyColors.sage,
                badge: 'SAVE 50%',
                onTap: onAnnual,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _CadenceCard(
                selected: !annual,
                title: 'Monthly',
                price: r'$3',
                priceSuffix: ' / month',
                sub: 'Billed every month',
                subColor: SyColors.muted,
                onTap: onMonthly,
              ),
            ),
          ],
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(2, 9, 2, 0),
          child: Text(
            note,
            style: const TextStyle(
              fontFamily: SyType.sans,
              fontSize: 11.5,
              color: SyColors.muted,
              height: 1.5,
            ),
          ),
        ),
      ],
    );
}

class _CadenceCard extends StatelessWidget {
  const _CadenceCard({
    required this.selected,
    required this.title,
    required this.price,
    required this.priceSuffix,
    required this.sub,
    required this.subColor,
    required this.onTap,
    this.badge,
  });

  final bool selected;
  final String title;
  final String price;
  final String priceSuffix;
  final String sub;
  final Color subColor;
  final VoidCallback onTap;
  final String? badge;

  @override
  Widget build(final BuildContext context) => GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
        decoration: BoxDecoration(
          color: selected ? _billSelectedBg : SyColors.card,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: selected ? SyColors.sage : SyColors.divider,
            width: selected ? 2 : 1.5,
          ),
        ),
        child: Stack(
          children: <Widget>[
            if (badge != null)
              Positioned(
                top: 0,
                right: 0,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                  decoration: BoxDecoration(
                    color: SyColors.sage,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    badge!,
                    style: const TextStyle(
                      fontFamily: SyType.sans,
                      fontSize: 9.5,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.3,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Icon(
                  selected ? Symbols.radio_button_checked : Symbols.radio_button_unchecked,
                  size: 21,
                  color: selected ? SyColors.sage : SyColors.mutedLight,
                  fill: 1,
                ),
                const SizedBox(height: 6),
                Text(
                  title,
                  style: const TextStyle(
                    fontFamily: SyType.sans,
                    fontSize: 14.5,
                    fontWeight: FontWeight.w700,
                    color: SyColors.ink,
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.only(top: 2),
                  child: Text.rich(
                    TextSpan(
                      children: <TextSpan>[
                        TextSpan(
                          text: price,
                          style: const TextStyle(
                            fontFamily: SyType.serif,
                            fontSize: 20,
                            color: SyColors.ink,
                          ),
                        ),
                        TextSpan(
                          text: priceSuffix,
                          style: const TextStyle(
                            fontFamily: SyType.sans,
                            fontSize: 12,
                            color: SyColors.muted,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.only(top: 2),
                  child: Text(
                    sub,
                    style: TextStyle(
                      fontFamily: SyType.sans,
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: subColor,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
}

// ── Partner coverage (spec 04 §9.3) ────────────────────────────────────────

class _CoverageSection extends StatelessWidget {
  const _CoverageSection({
    required this.name,
    required this.sub,
    required this.letter,
    required this.linked,
  });

  final String name;
  final String sub;
  final String letter;
  final bool linked;

  @override
  Widget build(final BuildContext context) => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        const Padding(
          padding: EdgeInsets.only(bottom: 8, left: 2),
          child: SyOverline('Who’s covered'),
        ),
        SyCard(
          radius: 18,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          child: Row(
            children: <Widget>[
              SyAvatar(
                initial: letter,
                color: linked ? SyColors.gold : SyColors.mutedLight2,
                fontSize: 17,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      name,
                      style: const TextStyle(
                        fontFamily: SyType.sans,
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: SyColors.ink,
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.only(top: 1),
                      child: Text(
                        sub,
                        style: const TextStyle(
                          fontFamily: SyType.sans,
                          fontSize: 12,
                          color: SyColors.muted,
                          height: 1.45,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              if (linked) ...<Widget>[
                const SizedBox(width: 10),
                const Icon(Symbols.check_circle, size: 22, color: SyColors.sageDeep, fill: 1),
              ],
            ],
          ),
        ),
        const SizedBox(height: 10),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 12),
          decoration: BoxDecoration(
            color: SyColors.goldTint2,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Text(
            'One subscription protects both partners. If you separate, $name keeps '
            'Safer Yes free for 30 days, then can start their own plan — no one is '
            'ever locked out of their own safety.',
            style: const TextStyle(
              fontFamily: SyType.sans,
              fontSize: 12,
              color: SyColors.goldTextMuted,
              height: 1.55,
            ),
          ),
        ),
      ],
    );
}

// ── Secondary view (spec 04 §9.4) ──────────────────────────────────────────

class _SecondaryView extends StatelessWidget {
  const _SecondaryView({required this.onStartOwn});

  final VoidCallback onStartOwn;

  @override
  Widget build(final BuildContext context) => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          decoration: BoxDecoration(
            color: SyColors.sageTint,
            borderRadius: BorderRadius.circular(16),
          ),
          child: const Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Padding(
                padding: EdgeInsets.only(top: 1),
                child: Icon(Symbols.favorite, size: 21, color: SyColors.sage, fill: 1),
              ),
              SizedBox(width: 11),
              Expanded(
                child: Text(
                  'You’re covered free under your partner’s Couples plan. If you ever '
                  'separate, you can start your own subscription to keep protecting '
                  'yourself with a next partner.',
                  style: TextStyle(
                    fontFamily: SyType.sans,
                    fontSize: 13,
                    color: SyColors.ink2,
                    height: 1.55,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        SySecondaryButton(
          label: 'Start my own plan instead',
          background: SyColors.card,
          onTap: onStartOwn,
        ),
      ],
    );
}

// ── Lapsed view (spec 04 §9.5) ─────────────────────────────────────────────

class _LapsedView extends StatelessWidget {
  const _LapsedView({required this.onStartOwn});

  final VoidCallback onStartOwn;

  @override
  Widget build(final BuildContext context) => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          decoration: BoxDecoration(
            color: _lapsedCardBg,
            borderRadius: BorderRadius.circular(16),
          ),
          child: const Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Padding(
                padding: EdgeInsets.only(top: 1),
                child: Icon(Symbols.schedule, size: 21, color: SyColors.red),
              ),
              SizedBox(width: 11),
              Expanded(
                child: Text(
                  'Your free coverage from your last relationship has ended. Start '
                  'your own Couples plan to keep using Safer Yes — and to enfold a '
                  'future partner.',
                  style: TextStyle(
                    fontFamily: SyType.sans,
                    fontSize: 13,
                    color: _lapsedCardText,
                    height: 1.55,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        SyPrimaryButton(
          label: r'Start my subscription — $18/yr',
          radius: 16,
          onTap: onStartOwn,
        ),
      ],
    );
}

// ── Billing links (spec 04 §9.6, all plan states) ──────────────────────────

class _BillingLinks extends StatelessWidget {
  const _BillingLinks();

  @override
  Widget build(final BuildContext context) => SyCard(
      clip: true,
      radius: 18,
      padding: EdgeInsets.zero,
      child: Column(
        children: <Widget>[
          const SyListRow(
            title: 'Payment method',
            titleSize: 14,
            chevron: false,
            trailing: Text(
              '•••• 4821',
              style: TextStyle(
                fontFamily: SyType.sans,
                fontSize: 13,
                color: SyColors.muted,
              ),
            ),
          ),
          const SyRowDivider(insetLeft: 18),
          SyListRow(
            title: 'Billing history',
            titleSize: 14,
            onTap: () => showBillingHistory(context),
          ),
          const SyRowDivider(insetLeft: 18),
          SyListRow(
            title: 'Redeem a partner-app bundle',
            titleSize: 14,
            onTap: () => showBundle(context),
          ),
        ],
      ),
    );
}
