// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_symbols_icons/symbols.dart';

import 'package:saferyes/core/theme/sy_colors.dart';
import 'package:saferyes/core/theme/sy_typography.dart';
import 'package:saferyes/features/ground_rules/cubit/ground_rules_copy.dart';
import 'package:saferyes/features/ground_rules/cubit/ground_rules_cubit.dart';
import 'package:saferyes/features/ground_rules/cubit/ground_rules_state.dart';
import 'package:saferyes/l10n/app_localizations.dart';

/// Opens the two-signature ground-rules editor (spec 03 §1 / spec 07 §4.19).
Future<void> showGroundRules(final BuildContext context) {
  final GroundRulesCubit cubit = context.read<GroundRulesCubit>();
  cubit.open();
  return Navigator.of(context).push(
    MaterialPageRoute<void>(builder: (final _) => const GroundRulesScreen()),
  );
}

class GroundRulesScreen extends StatelessWidget {
  const GroundRulesScreen({super.key});

  @override
  Widget build(final BuildContext context) {
    final GroundRulesCubit cubit = context.watch<GroundRulesCubit>();
    final GroundRulesState state = cubit.state;
    final AppLocalizations l10n = AppLocalizations.of(context);

    void close() {
      cubit.dismiss();
      Navigator.of(context).pop();
    }

    return Scaffold(
      backgroundColor: SyColors.canvas,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 16, 24, 28),
          child: switch (state.view) {
            GroundRulesView.edit => _Edit(
              cubit: cubit,
              state: state,
              onClose: close,
            ),
            GroundRulesView.sent => _Sent(onClose: close),
            GroundRulesView.infoChoking => _Info(
              onBack: cubit.infoBack,
              onAdd: cubit.addChoking,
              title: l10n.groundRulesInfoChokingTitle,
              lede: l10n.groundRulesInfoChokingLede,
              reasons: [
                (
                  l10n.groundRulesInfoChokingReason1Title,
                  l10n.groundRulesInfoChokingReason1Body,
                ),
                (
                  l10n.groundRulesInfoChokingReason2Title,
                  l10n.groundRulesInfoChokingReason2Body,
                ),
                (
                  l10n.groundRulesInfoChokingReason3Title,
                  l10n.groundRulesInfoChokingReason3Body,
                ),
              ],
              footnote: l10n.groundRulesInfoChokingFootnote,
              addCta: l10n.groundRulesInfoChokingAddCta,
            ),
            GroundRulesView.infoAnal => _Info(
              onBack: cubit.infoBack,
              onAdd: cubit.addAnal,
              title: l10n.groundRulesInfoAnalTitle,
              lede: l10n.groundRulesInfoAnalLede,
              reasons: [
                (
                  l10n.groundRulesInfoAnalReason1Title,
                  l10n.groundRulesInfoAnalReason1Body,
                ),
                (
                  l10n.groundRulesInfoAnalReason2Title,
                  l10n.groundRulesInfoAnalReason2Body,
                ),
                (
                  l10n.groundRulesInfoAnalReason3Title,
                  l10n.groundRulesInfoAnalReason3Body,
                ),
              ],
              footnote: l10n.groundRulesInfoAnalFootnote,
              addCta: l10n.groundRulesInfoAnalAddCta,
            ),
          },
        ),
      ),
    );
  }
}

class _TopBar extends StatelessWidget {
  const _TopBar({required this.onBack});

  final VoidCallback onBack;

  @override
  Widget build(final BuildContext context) => GestureDetector(
    onTap: onBack,
    behavior: HitTestBehavior.opaque,
    child: const Align(
      alignment: Alignment.centerLeft,
      child: Icon(Symbols.arrow_back, size: 24, color: SyColors.ink),
    ),
  );
}

// ── Edit view (spec 03 §1.1) ───────────────────────────────────────────────

class _Edit extends StatefulWidget {
  const _Edit({
    required this.cubit,
    required this.state,
    required this.onClose,
  });

  final GroundRulesCubit cubit;
  final GroundRulesState state;
  final VoidCallback onClose;

  @override
  State<_Edit> createState() => _EditState();
}

class _EditState extends State<_Edit> {
  final TextEditingController _newRule = TextEditingController();

  @override
  void dispose() {
    _newRule.dispose();
    super.dispose();
  }

  @override
  Widget build(final BuildContext context) {
    final cubit = widget.cubit;
    final state = widget.state;
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _TopBar(onBack: widget.onClose),
        const SizedBox(height: 12),
        Text(
          l10n.groundRulesTitle,
          style: SyType.screenTitle.copyWith(fontSize: 26),
        ),
        const SizedBox(height: 8),
        Text(
          l10n.groundRulesSubtitle,
          style: SyType.body.copyWith(height: 1.5),
        ),
        if (state.incomingProposal != null) ...[
          const SizedBox(height: 18),
          _ProposalCard(
            proposal: state.incomingProposal!,
            onConfirm: cubit.confirmIncomingProposal,
            onNotNow: cubit.declineIncomingProposal,
          ),
        ],
        const SizedBox(height: 18),
        for (int i = 0; i < state.rules.length; i++)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: _RuleRow(
              text: state.rules[i],
              onDelete: () => cubit.deleteRule(i),
            ),
          ),
        const SizedBox(height: 6),
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: _newRule,
                onChanged: cubit.newRuleChanged,
                decoration: InputDecoration(
                  hintText: l10n.groundRulesAddPlaceholder,
                  filled: true,
                  fillColor: SyColors.card,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: SyColors.divider),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: SyColors.divider),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 8),
            GestureDetector(
              onTap: () {
                cubit.addRule();
                _newRule.clear();
              },
              behavior: HitTestBehavior.opaque,
              child: Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: SyColors.sage,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Symbols.add, color: Colors.white),
              ),
            ),
          ],
        ),
        const SizedBox(height: 18),
        Text(l10n.groundRulesSuggestionsLabel, style: SyType.overline()),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            _SuggestionChip(
              label: l10n.groundRulesSuggestChoking,
              onTap: cubit.openChokingInfo,
            ),
            _SuggestionChip(
              label: l10n.groundRulesSuggestAnal,
              onTap: cubit.openAnalInfo,
            ),
            _SuggestionChip(
              label: l10n.groundRulesSuggestPhones,
              onTap: () => cubit.tapSuggestion(groundRulesSuggestPhones),
            ),
            _SuggestionChip(
              label: l10n.groundRulesSuggestPhotos,
              onTap: () => cubit.tapSuggestion(groundRulesSuggestPhotos),
            ),
            _SuggestionChip(
              label: l10n.groundRulesSuggestSober,
              onTap: () => cubit.tapSuggestion(groundRulesSuggestSober),
            ),
          ],
        ),
        const SizedBox(height: 14),
        Text(
          l10n.groundRulesTipLine,
          style: SyType.caption.copyWith(fontSize: 12, height: 1.45),
        ),
        const SizedBox(height: 22),
        FilledButton(
          onPressed: state.hasUnsentChanges ? cubit.send : null,
          child: Text(l10n.groundRulesSendCta),
        ),
      ],
    );
  }
}

/// The partner's pending proposal (spec 07 §4.19): the rules they sent from
/// their phone, surfaced for THIS user to confirm — the agreed document is
/// untouched until they do.
class _ProposalCard extends StatelessWidget {
  const _ProposalCard({
    required this.proposal,
    required this.onConfirm,
    required this.onNotNow,
  });

  final List<String> proposal;
  final VoidCallback onConfirm;
  final VoidCallback onNotNow;

  @override
  Widget build(final BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
      decoration: BoxDecoration(
        color: SyColors.sageTint,
        borderRadius: BorderRadius.circular(12),
        boxShadow: const [SyColors.cardShadow],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l10n.groundRulesProposalTitle,
            style: const TextStyle(
              fontFamily: SyType.sans,
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: SyColors.ink,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            l10n.groundRulesProposalBody,
            style: SyType.body.copyWith(fontSize: 13, height: 1.45),
          ),
          const SizedBox(height: 12),
          for (final rule in proposal)
            Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: SyColors.card,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  rule,
                  style: SyType.body.copyWith(
                    fontSize: 14,
                    color: SyColors.ink,
                  ),
                ),
              ),
            ),
          const SizedBox(height: 10),
          FilledButton(
            onPressed: onConfirm,
            child: Text(l10n.groundRulesProposalConfirmCta),
          ),
          TextButton(
            onPressed: onNotNow,
            child: Text(
              l10n.groundRulesProposalLaterCta,
              style: const TextStyle(
                fontFamily: SyType.sans,
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: SyColors.muted,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _RuleRow extends StatelessWidget {
  const _RuleRow({required this.text, required this.onDelete});

  final String text;
  final VoidCallback onDelete;

  @override
  Widget build(final BuildContext context) => Container(
    padding: const EdgeInsets.fromLTRB(16, 12, 10, 12),
    decoration: BoxDecoration(
      color: SyColors.card,
      borderRadius: BorderRadius.circular(12),
      boxShadow: const [SyColors.cardShadow],
    ),
    child: Row(
      children: [
        Expanded(
          child: Text(
            text,
            style: SyType.body.copyWith(fontSize: 14, color: SyColors.ink),
          ),
        ),
        GestureDetector(
          onTap: onDelete,
          behavior: HitTestBehavior.opaque,
          child: const Padding(
            padding: EdgeInsets.all(6),
            child: Icon(Symbols.close, size: 20, color: SyColors.mutedLight),
          ),
        ),
      ],
    ),
  );
}

class _SuggestionChip extends StatelessWidget {
  const _SuggestionChip({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(final BuildContext context) => GestureDetector(
    onTap: onTap,
    behavior: HitTestBehavior.opaque,
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
      decoration: BoxDecoration(
        color: SyColors.sageTint,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        '+ $label',
        style: const TextStyle(
          fontFamily: SyType.sans,
          fontSize: 13,
          fontWeight: FontWeight.w600,
          color: SyColors.sage,
        ),
      ),
    ),
  );
}

// ── Sent view (spec 03 §1.2) ───────────────────────────────────────────────

class _Sent extends StatelessWidget {
  const _Sent({required this.onClose});

  final VoidCallback onClose;

  @override
  Widget build(final BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 40),
        Center(
          child: Container(
            width: 72,
            height: 72,
            decoration: const BoxDecoration(
              color: SyColors.sageTint,
              shape: BoxShape.circle,
            ),
            alignment: Alignment.center,
            child: const Icon(
              Symbols.mark_email_read,
              size: 34,
              color: SyColors.sage,
              fill: 1,
            ),
          ),
        ),
        const SizedBox(height: 16),
        Text(
          l10n.groundRulesSentTitle,
          textAlign: TextAlign.center,
          style: SyType.screenTitle.copyWith(fontSize: 24),
        ),
        const SizedBox(height: 10),
        Text(
          l10n.groundRulesSentBody,
          textAlign: TextAlign.center,
          style: SyType.body.copyWith(height: 1.5),
        ),
        const SizedBox(height: 24),
        // The partner confirms on their own phone; that acceptance arrives over
        // the couple-sync channel and drives GroundRulesCubit.partnerConfirm —
        // there is no self-serve "confirm" affordance on this device.
        TextButton(
          onPressed: onClose,
          child: Text(
            l10n.groundRulesSentCloseCta,
            style: const TextStyle(
              fontFamily: SyType.sans,
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: SyColors.muted,
            ),
          ),
        ),
      ],
    );
  }
}

// ── Info views (spec 03 §1.3–§1.4) ─────────────────────────────────────────

class _Info extends StatelessWidget {
  const _Info({
    required this.onBack,
    required this.onAdd,
    required this.title,
    required this.lede,
    required this.reasons,
    required this.footnote,
    required this.addCta,
  });

  final VoidCallback onBack;
  final VoidCallback onAdd;
  final String title;
  final String lede;
  final List<(String, String)> reasons;
  final String footnote;
  final String addCta;

  @override
  Widget build(final BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      _TopBar(onBack: onBack),
      const SizedBox(height: 12),
      Text(title, style: SyType.screenTitle.copyWith(fontSize: 24)),
      const SizedBox(height: 10),
      Text(lede, style: SyType.body.copyWith(height: 1.5)),
      const SizedBox(height: 16),
      for (final (rTitle, rBody) in reasons)
        Padding(
          padding: const EdgeInsets.only(bottom: 14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                rTitle,
                style: const TextStyle(
                  fontFamily: SyType.sans,
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: SyColors.ink,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                rBody,
                style: SyType.body.copyWith(fontSize: 13.5, height: 1.5),
              ),
            ],
          ),
        ),
      Text(
        footnote,
        style: SyType.caption.copyWith(fontSize: 12.5, height: 1.5),
      ),
      const SizedBox(height: 20),
      FilledButton(onPressed: onAdd, child: Text(addCta)),
    ],
  );
}
