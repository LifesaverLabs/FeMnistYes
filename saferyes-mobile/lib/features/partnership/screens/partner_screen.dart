// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_symbols_icons/symbols.dart';

import 'package:saferyes/core/theme/sy_colors.dart';
import 'package:saferyes/core/theme/sy_typography.dart';
import 'package:saferyes/domain/common.dart';
import 'package:saferyes/features/birth_control/cubit/birth_control_cubit.dart';
import 'package:saferyes/features/bond/cubit/bond_cubit.dart';
import 'package:saferyes/features/ground_rules/cubit/ground_rules_cubit.dart';
import 'package:saferyes/features/partnership/cubit/partnership_cubit.dart';
import 'package:saferyes/features/sti/cubit/setup_progress.dart';
import 'package:saferyes/features/sti/cubit/sti_cubit.dart';

/// The flows a Partner card can open (wired to real screens in later slices).
enum PartnerFlow { pairing, sharedHealth, groundRules, birthControl, sti, bond }

/// Partner tab (spec 01 §4): identity, set-up-together checklist, and the
/// Bedroom Bond card — or the unpaired fresh-start view.
class PartnerScreen extends StatelessWidget {
  const PartnerScreen({super.key, this.onOpenFlow});

  final ValueChanged<PartnerFlow>? onOpenFlow;

  void _open(final PartnerFlow flow) => onOpenFlow?.call(flow);

  @override
  Widget build(final BuildContext context) {
    final bool paired = context.watch<PartnershipCubit>().state.paired;
    final bool stiDone = context.watch<StiCubit>().state.done;
    final birthControl = context.watch<BirthControlCubit>().state;
    final groundRules = context.watch<GroundRulesCubit>().state;
    final bool bcCounts = birthControl.auto || birthControl.done;
    final progress = SetupProgress(
      birthControlCounts: bcCounts,
      stiDone: stiDone,
    );

    final List<Widget> children = [
      Text(
        paired ? 'You & ${People.partner.name}' : 'You',
        style: SyType.screenTitle.copyWith(fontSize: 28),
      ),
      const SizedBox(height: 16),
    ];

    if (paired) {
      children.addAll([
        _IdentityCard(onTap: () => _open(PartnerFlow.pairing)),
        if (stiDone) ...[
          const SizedBox(height: 16),
          _SharedHealthCard(onTap: () => _open(PartnerFlow.sharedHealth)),
        ],
        const SizedBox(height: 16),
        _ChecklistSection(
          progress: progress,
          birthControlDone: birthControl.done,
          birthControlAuto: birthControl.auto,
          stiDone: stiDone,
          groundRulesSub: groundRules.awaitingPartner
              ? 'Change sent — waiting for your partner'
              : '${groundRules.rules.length} rules · confirmed ${groundRules.confirmStamp}',
          onGroundRules: () => _open(PartnerFlow.groundRules),
          onBirthControl: () => _open(PartnerFlow.birthControl),
          onSti: () => _open(PartnerFlow.sti),
          onPairing: () => _open(PartnerFlow.pairing),
        ),
        const SizedBox(height: 16),
        const _AnniversaryBanner(),
        const SizedBox(height: 16),
        _BondCard(
          requirements: context.read<BondCubit>().computeRequirements(
            BondInputs(
              birthControlAutoOrDone: bcCounts,
              stiDone: stiDone,
              doneCount: progress.doneCount,
            ),
          ),
          bond: context.watch<BondCubit>().state,
          onTap: () => _open(PartnerFlow.bond),
        ),
      ]);
    } else {
      children.addAll([
        _NoPartnerCard(onTap: () => _open(PartnerFlow.pairing)),
        const SizedBox(height: 16),
        const _FreshStartNotice(),
      ]);
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(24, 64, 24, 120),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: children,
      ),
    );
  }
}

// ── Shared bits ────────────────────────────────────────────────────────────

const Icon _chevron = Icon(
  Symbols.chevron_right,
  size: 20,
  color: SyColors.mutedLight,
);

class _Card extends StatelessWidget {
  const _Card({required this.child, this.onTap});

  final Widget child;
  final VoidCallback? onTap;

  @override
  Widget build(final BuildContext context) => GestureDetector(
    onTap: onTap,
    behavior: HitTestBehavior.opaque,
    child: Container(
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
      decoration: BoxDecoration(
        color: SyColors.card,
        borderRadius: BorderRadius.circular(20),
        boxShadow: const [SyColors.cardShadow],
      ),
      child: child,
    ),
  );
}

TextStyle _title(final double size) => TextStyle(
  fontFamily: SyType.sans,
  fontSize: size,
  fontWeight: FontWeight.w600,
  color: SyColors.ink,
);

// ── Identity card (spec 01 §4.2) ───────────────────────────────────────────

class _IdentityCard extends StatelessWidget {
  const _IdentityCard({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(final BuildContext context) => _Card(
    onTap: onTap,
    child: Row(
      children: [
        _Avatar(initial: People.partner.initial, color: SyColors.gold),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(People.partner.name, style: _title(16)),
              const Text('Linked · phone paired', style: SyType.caption),
            ],
          ),
        ),
        const Icon(
          Symbols.check_circle,
          size: 22,
          color: SyColors.sageDeep,
          fill: 1,
        ),
      ],
    ),
  );
}

class _Avatar extends StatelessWidget {
  const _Avatar({required this.initial, required this.color});

  final String initial;
  final Color color;

  @override
  Widget build(final BuildContext context) => Container(
    width: 48,
    height: 48,
    decoration: BoxDecoration(color: color, shape: BoxShape.circle),
    alignment: Alignment.center,
    child: Text(
      initial,
      style: const TextStyle(
        fontFamily: SyType.sans,
        fontSize: 19,
        fontWeight: FontWeight.w600,
        color: Colors.white,
      ),
    ),
  );
}

// ── Shared health status (spec 01 §4.3) ────────────────────────────────────

class _SharedHealthCard extends StatelessWidget {
  const _SharedHealthCard({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(final BuildContext context) => _Card(
    onTap: onTap,
    child: Row(
      children: [
        Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: SyColors.sageTint,
            borderRadius: BorderRadius.circular(12),
          ),
          alignment: Alignment.center,
          child: const Icon(
            Symbols.health_and_safety,
            size: 23,
            color: SyColors.sage,
            fill: 1,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Shared health status', style: _title(15)),
              const Text(
                'See what you and your partner disclosed',
                style: SyType.caption,
              ),
            ],
          ),
        ),
        _chevron,
      ],
    ),
  );
}

// ── No partner + fresh start (spec 01 §4.4–§4.5) ───────────────────────────

class _NoPartnerCard extends StatelessWidget {
  const _NoPartnerCard({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(final BuildContext context) => _Card(
    onTap: onTap,
    child: Row(
      children: [
        Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: SyColors.sageTint2,
            shape: BoxShape.circle,
            border: Border.all(color: SyColors.mutedLight2, width: 1.5),
          ),
          alignment: Alignment.center,
          child: const Icon(
            Symbols.person_add,
            size: 22,
            color: SyColors.muted,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('No partner linked', style: _title(16)),
              const Text(
                'Pair a phone to set up together',
                style: SyType.caption,
              ),
            ],
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
          decoration: BoxDecoration(
            color: SyColors.sage,
            borderRadius: BorderRadius.circular(12),
          ),
          child: const Text(
            'Pair',
            style: TextStyle(
              fontFamily: SyType.sans,
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: Colors.white,
            ),
          ),
        ),
      ],
    ),
  );
}

class _FreshStartNotice extends StatelessWidget {
  const _FreshStartNotice();

  @override
  Widget build(final BuildContext context) => Container(
    padding: const EdgeInsets.all(18),
    decoration: BoxDecoration(
      color: SyColors.sageTint2,
      borderRadius: BorderRadius.circular(20),
      border: Border.all(color: SyColors.mutedLight2, width: 1.5),
    ),
    child: const Text(
      'Nothing carries over from before. When you pair with a new partner, '
      'setup starts completely fresh — new signatures, new ground rules, new '
      'conversations.',
      textAlign: TextAlign.center,
      style: TextStyle(
        fontFamily: SyType.sans,
        fontSize: 13.5,
        color: SyColors.muted,
        height: 1.6,
      ),
    ),
  );
}

// ── Set up together checklist (spec 01 §4.6) ───────────────────────────────

class _ChecklistSection extends StatelessWidget {
  const _ChecklistSection({
    required this.progress,
    required this.birthControlDone,
    required this.birthControlAuto,
    required this.stiDone,
    required this.groundRulesSub,
    required this.onGroundRules,
    required this.onBirthControl,
    required this.onSti,
    required this.onPairing,
  });

  final SetupProgress progress;
  final bool birthControlDone;
  final bool birthControlAuto;
  final bool stiDone;
  final String groundRulesSub;
  final VoidCallback onGroundRules;
  final VoidCallback onBirthControl;
  final VoidCallback onSti;
  final VoidCallback onPairing;

  @override
  Widget build(final BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Padding(
        padding: const EdgeInsets.fromLTRB(2, 4, 2, 10),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('SET UP TOGETHER', style: SyType.overline(size: 13)),
            Text(progress.text, style: SyType.caption.copyWith(fontSize: 12.5)),
          ],
        ),
      ),
      Container(
        decoration: BoxDecoration(
          color: SyColors.card,
          borderRadius: BorderRadius.circular(20),
          boxShadow: const [SyColors.cardShadow],
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          children: [
            _ChecklistRow(
              done: true,
              title: 'Link partner',
              sub: 'Done May 3 · QR or phone bump',
              onTap: onPairing,
            ),
            const _RowDivider(),
            _ChecklistRow(
              done: true,
              title: "Pair partner's phone",
              sub: 'Both phones listen during sessions',
              onTap: onPairing,
            ),
            const _RowDivider(),
            _ChecklistRow(
              done: true,
              title: 'Ground rules',
              sub: groundRulesSub,
              onTap: onGroundRules,
            ),
            const _RowDivider(),
            const _ChecklistRow(
              done: true,
              title: 'Recording permissions',
              sub:
                  'Only if a conflict goes yellow or red · auto-deletes in 30 days',
              onTap: null,
              showChevron: false,
            ),
            const _RowDivider(),
            _ChecklistRow(
              done: birthControlDone || birthControlAuto,
              title: 'Birth control',
              sub: birthControlAuto && !birthControlDone
                  ? 'Not a pregnancy risk for your pairing — auto-completed'
                  : birthControlDone
                  ? 'Layered toward five nines of care'
                  : 'Layer methods toward five nines of care',
              onTap: onBirthControl,
              pill: birthControlDone || birthControlAuto ? null : 'Continue',
              pillFilled: true,
            ),
            const _RowDivider(),
            _ChecklistRow(
              done: stiDone,
              title: 'STI conversation',
              sub: stiDone
                  ? 'Done · both tested this year, shared privately'
                  : 'Guided, private, once — 10 minutes',
              onTap: onSti,
              pill: stiDone ? null : 'Start',
            ),
          ],
        ),
      ),
    ],
  );
}

class _RowDivider extends StatelessWidget {
  const _RowDivider();

  @override
  Widget build(final BuildContext context) => const Padding(
    padding: EdgeInsets.only(left: 50),
    child: Divider(height: 1),
  );
}

class _ChecklistRow extends StatelessWidget {
  const _ChecklistRow({
    required this.done,
    required this.title,
    required this.sub,
    required this.onTap,
    this.showChevron = true,
    this.pill,
    this.pillFilled = false,
  });

  final bool done;
  final String title;
  final String sub;
  final VoidCallback? onTap;
  final bool showChevron;
  final String? pill;
  final bool pillFilled;

  @override
  Widget build(final BuildContext context) => GestureDetector(
    onTap: onTap,
    behavior: HitTestBehavior.opaque,
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
      child: Row(
        children: [
          Icon(
            done ? Symbols.check_circle : Symbols.radio_button_unchecked,
            size: 21,
            color: done ? SyColors.sageDeep : SyColors.mutedLight2,
            fill: done ? 1 : 0,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: _title(14.5)),
                Text(sub, style: SyType.caption),
              ],
            ),
          ),
          if (pill != null)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
              decoration: BoxDecoration(
                color: pillFilled ? SyColors.sage : SyColors.sageTint,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                pill!,
                style: TextStyle(
                  fontFamily: SyType.sans,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: pillFilled ? Colors.white : SyColors.sage,
                ),
              ),
            )
          else if (showChevron)
            _chevron,
        ],
      ),
    ),
  );
}

// ── Anniversary banner (spec 01 §4.7) ──────────────────────────────────────

class _AnniversaryBanner extends StatelessWidget {
  const _AnniversaryBanner();

  @override
  Widget build(final BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
    decoration: BoxDecoration(
      color: SyColors.goldTint2,
      borderRadius: BorderRadius.circular(18),
    ),
    child: const Row(
      children: [
        Icon(Symbols.celebration, size: 22, color: SyColors.goldText),
        SizedBox(width: 12),
        Expanded(
          child: Text.rich(
            TextSpan(
              style: TextStyle(
                fontFamily: SyType.sans,
                fontSize: 13,
                color: Color(0xFF4A4636),
                height: 1.45,
              ),
              children: [
                TextSpan(text: 'Six months together on '),
                TextSpan(
                  text: 'Aug 14',
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
                TextSpan(text: ' — a good day to revisit your ground rules.'),
              ],
            ),
          ),
        ),
      ],
    ),
  );
}

// ── Bedroom Bond card (spec 01 §4.8) ───────────────────────────────────────

class _BondCard extends StatelessWidget {
  const _BondCard({
    required this.requirements,
    required this.bond,
    required this.onTap,
  });

  final BondRequirements requirements;
  final BondState bond;
  final VoidCallback onTap;

  @override
  Widget build(final BuildContext context) {
    if (bond.certified) {
      return _BondCertifiedCard(onTap: onTap);
    }
    if (requirements.allMet) {
      return _BondReadyCard(onTap: onTap);
    }
    return _BondLockedCard(
      groupsCount: requirements.groupsCount,
      bond: bond,
      onTap: onTap,
    );
  }
}

class _BondLockedCard extends StatelessWidget {
  const _BondLockedCard({
    required this.groupsCount,
    required this.bond,
    required this.onTap,
  });

  final String groupsCount;
  final BondState bond;
  final VoidCallback onTap;

  @override
  Widget build(final BuildContext context) => GestureDetector(
    onTap: onTap,
    behavior: HitTestBehavior.opaque,
    child: Container(
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
      decoration: BoxDecoration(
        color: SyColors.card,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: SyColors.divider, width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: const BoxDecoration(
                  color: SyColors.sageTint2,
                  shape: BoxShape.circle,
                ),
                alignment: Alignment.center,
                child: const Icon(
                  Symbols.workspace_premium,
                  size: 23,
                  color: Color(0xFF9BA295),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'BEDROOM BOND · IN PROGRESS',
                      style: SyType.overline(
                        size: 11,
                        color: const Color(0xFF9BA295),
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Earn it together',
                      style: _title(15).copyWith(fontWeight: FontWeight.w700),
                    ),
                    Text(
                      "$groupsCount · tap to see what's left",
                      style: SyType.caption,
                    ),
                  ],
                ),
              ),
              _chevron,
            ],
          ),
          if (bond.severed) ...[
            const SizedBox(height: 11),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
              decoration: BoxDecoration(
                color: SyColors.goldTint,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                bond.severedMessage,
                style: const TextStyle(
                  fontFamily: SyType.sans,
                  fontSize: 12,
                  color: SyColors.goldText,
                  height: 1.45,
                ),
              ),
            ),
          ],
        ],
      ),
    ),
  );
}

class _BondReadyCard extends StatelessWidget {
  const _BondReadyCard({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(final BuildContext context) => GestureDetector(
    onTap: onTap,
    behavior: HitTestBehavior.opaque,
    child: Container(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 18),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF2E3B30), Color(0xFF3F5340)],
        ),
        borderRadius: BorderRadius.circular(22),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Symbols.workspace_premium,
                size: 19,
                color: Color(0xFFE2CB96),
                fill: 1,
              ),
              const SizedBox(width: 8),
              Text(
                'FIVE NIGHTS IN',
                style: SyType.overline(
                  size: 11,
                  color: const Color(0xFFE2CB96),
                ),
              ),
            ],
          ),
          const SizedBox(height: 9),
          const Text(
            'Your bond is ready\nto certify',
            style: TextStyle(
              fontFamily: SyType.serif,
              fontSize: 22,
              fontWeight: FontWeight.w500,
              color: Colors.white,
              height: 1.2,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            "You've found your rhythm together. Mark it — once, privately, just "
            'the two of you.',
            style: TextStyle(
              fontFamily: SyType.sans,
              fontSize: 12.5,
              color: Color(0xFFC7D3C6),
              height: 1.5,
            ),
          ),
          const SizedBox(height: 13),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            decoration: BoxDecoration(
              color: const Color(0x24FFFFFF),
              borderRadius: BorderRadius.circular(13),
            ),
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  "See what you've built",
                  style: TextStyle(
                    fontFamily: SyType.sans,
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
                SizedBox(width: 6),
                Icon(Symbols.arrow_forward, size: 17, color: Colors.white),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}

class _BondCertifiedCard extends StatelessWidget {
  const _BondCertifiedCard({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(final BuildContext context) => GestureDetector(
    onTap: onTap,
    behavior: HitTestBehavior.opaque,
    child: Container(
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
      decoration: BoxDecoration(
        color: SyColors.darkGreen2,
        borderRadius: BorderRadius.circular(22),
      ),
      child: Row(
        children: [
          Container(
            width: 46,
            height: 46,
            decoration: const BoxDecoration(
              gradient: RadialGradient(
                center: Alignment(-0.3, -0.4),
                colors: [Color(0xFFF0DCA8), SyColors.gold],
              ),
              shape: BoxShape.circle,
            ),
            alignment: Alignment.center,
            child: const Icon(
              Symbols.workspace_premium,
              size: 24,
              color: Color(0xFF5A4111),
              fill: 1,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'BEDROOM BOND',
                  style: SyType.overline(
                    size: 11,
                    color: const Color(0xFFE2CB96),
                  ),
                ),
                const SizedBox(height: 2),
                const Text(
                  'Certified',
                  style: TextStyle(
                    fontFamily: SyType.sans,
                    fontSize: 15.5,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
                Text(
                  'You & ${People.partner.name} · July 2, 2026',
                  style: const TextStyle(
                    fontFamily: SyType.sans,
                    fontSize: 12,
                    color: SyColors.mutedLight,
                  ),
                ),
              ],
            ),
          ),
          const Icon(Symbols.chevron_right, size: 20, color: Color(0xFF8B948A)),
        ],
      ),
    ),
  );
}
