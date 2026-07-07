// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:saferyes/core/theme/sy_colors.dart';
import 'package:saferyes/core/theme/sy_typography.dart';
import 'package:saferyes/features/check_in/cubit/check_in_cubit.dart';
import 'package:saferyes/features/check_in/cubit/check_in_state.dart';
import 'package:saferyes/features/partnership/cubit/partnership_cubit.dart';
import 'package:saferyes/features/session/cubit/session_cubit.dart';
import 'package:saferyes/features/session/screens/session_screen.dart';
import 'package:saferyes/l10n/app_localizations.dart';

/// Which check-in depth this screen runs.
enum CheckInKind { standard, full }

/// Opens the standard check-in flow (spec 02 §3, home "Prep Consent for later").
/// The flow ends by starting the session or saving consent for later
/// ([CheckInCubit.savePreppedConsent], which surfaces the prepped-consent card
/// back on the home screen).
Future<void> showCheckIn(final BuildContext context) {
  context.read<CheckInCubit>().startStandard();
  return Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (final _) => const CheckInScreen(kind: CheckInKind.standard),
    ),
  );
}

/// Standard (4-step) / Full (6-step) check-in flow (spec 02 §3–§4). Ends by
/// starting the session (→ live [SessionScreen]) or saving prepped consent.
class CheckInScreen extends StatelessWidget {
  const CheckInScreen({required this.kind, super.key});

  final CheckInKind kind;

  bool get _isStandard => kind == CheckInKind.standard;

  void _begin(final BuildContext context) {
    final session = context.read<SessionCubit>();
    if (_isStandard) {
      context.read<CheckInCubit>().beginStandard();
      session.startStandard();
    } else {
      context.read<CheckInCubit>().beginFull();
      session.startFull();
    }
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(builder: (final _) => const SessionScreen()),
    );
  }

  void _saveForLater(final BuildContext context) {
    context.read<CheckInCubit>().savePreppedConsent();
    Navigator.of(context).pop();
  }

  @override
  Widget build(final BuildContext context) {
    final CheckInCubit cubit = context.watch<CheckInCubit>();
    final CheckInState state = cubit.state;
    final int step = _isStandard ? state.standardStep : state.fullStep;
    final int total = _isStandard ? 4 : 6;

    return Scaffold(
      backgroundColor: SyColors.canvas,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _Progress(
                step: step,
                total: total,
                onBack: () {
                  if (step <= 1) {
                    Navigator.of(context).pop();
                  } else if (_isStandard) {
                    cubit.standardBack();
                  } else {
                    cubit.fullBack();
                  }
                },
              ),
              const SizedBox(height: 20),
              Expanded(
                child: SingleChildScrollView(
                  child: _isStandard
                      ? _StandardStep(step: step, cubit: cubit, state: state)
                      : _FullStep(step: step, cubit: cubit, state: state),
                ),
              ),
              _StepButtons(
                kind: kind,
                step: step,
                state: state,
                cubit: cubit,
                onBegin: () => _begin(context),
                onSaveForLater: () => _saveForLater(context),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Progress extends StatelessWidget {
  const _Progress({
    required this.step,
    required this.total,
    required this.onBack,
  });

  final int step;
  final int total;
  final VoidCallback onBack;

  @override
  Widget build(final BuildContext context) => Row(
    children: [
      GestureDetector(
        onTap: onBack,
        behavior: HitTestBehavior.opaque,
        child: const Icon(Symbols.arrow_back, size: 24, color: SyColors.ink),
      ),
      const SizedBox(width: 12),
      Expanded(
        child: ClipRRect(
          borderRadius: BorderRadius.circular(3),
          child: LinearProgressIndicator(
            value: (step.clamp(1, total)) / total,
            minHeight: 6,
            backgroundColor: SyColors.sageTint,
            valueColor: const AlwaysStoppedAnimation(SyColors.sage),
          ),
        ),
      ),
      const SizedBox(width: 12),
      Text('Step ${step.clamp(1, total)} of $total', style: SyType.caption),
    ],
  );
}

// ── Standard steps (spec 02 §3) ────────────────────────────────────────────

class _StandardStep extends StatelessWidget {
  const _StandardStep({
    required this.step,
    required this.cubit,
    required this.state,
  });

  final int step;
  final CheckInCubit cubit;
  final CheckInState state;

  @override
  Widget build(final BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    switch (step) {
      case 1:
        return _SobrietyStep(
          title: l10n.standardStep1Title,
          body: l10n.standardStep1Body,
          note: l10n.standardStep1Note,
          footnote: l10n.standardStep1Footnote,
          youSober: state.soberYou,
          partnerSober: state.soberPartner,
          onYou: cubit.soberYouTap,
          onPartner: cubit.soberPartnerTap,
        );
      case 2:
        return _SimpleStep(title: l10n.standardStep2Title);
      case 3:
        return _SimpleStep(
          title: l10n.standardStep3Title,
          body: l10n.standardStep3Body,
        );
      default:
        return _GreenStep(
          title: l10n.standardStep4Title,
          body: l10n.standardStep4Body,
        );
    }
  }
}

// ── Full steps (spec 02 §4) ────────────────────────────────────────────────

class _FullStep extends StatelessWidget {
  const _FullStep({
    required this.step,
    required this.cubit,
    required this.state,
  });

  final int step;
  final CheckInCubit cubit;
  final CheckInState state;

  @override
  Widget build(final BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    switch (step) {
      case 1:
        return _SobrietyStep(
          title: l10n.standardStep1Title,
          body: l10n.fullStep1Body,
          youSober: state.fullSoberYou,
          partnerSober: state.fullSoberPartner,
          onYou: cubit.fullSoberYouTap,
          onPartner: cubit.fullSoberPartnerTap,
        );
      case 2:
        return _FeelingStep(selected: state.feeling, onTap: cubit.feelingTap);
      case 3:
        return _SimpleStep(title: l10n.fullStep3Title, body: l10n.fullStep3Sub);
      case 4:
        return _SimpleStep(title: l10n.standardStep2Title);
      case 5:
        return _SimpleStep(
          title: l10n.standardStep3Title,
          body: l10n.fullStep5Body,
        );
      default:
        return _GreenStep(
          title: l10n.standardStep4Title,
          body: l10n.fullStep6Body,
        );
    }
  }
}

// ── Step bodies ────────────────────────────────────────────────────────────

class _SobrietyStep extends StatelessWidget {
  const _SobrietyStep({
    required this.title,
    required this.body,
    required this.youSober,
    required this.partnerSober,
    required this.onYou,
    required this.onPartner,
    this.note,
    this.footnote,
  });

  final String title;
  final String body;
  final bool youSober;
  final bool partnerSober;
  final VoidCallback onYou;
  final VoidCallback onPartner;
  final String? note;
  final String? footnote;

  @override
  Widget build(final BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Text(title, style: SyType.screenTitle.copyWith(fontSize: 24)),
      const SizedBox(height: 10),
      Text(
        body,
        style: SyType.body.copyWith(color: SyColors.ink2, height: 1.5),
      ),
      const SizedBox(height: 18),
      _NameToggle(label: 'You', on: youSober, onTap: onYou),
      const SizedBox(height: 10),
      _NameToggle(
        label: partnerDisplayNameOf(context),
        on: partnerSober,
        onTap: onPartner,
      ),
      if (note != null) ...[
        const SizedBox(height: 16),
        Text(note!, style: SyType.caption.copyWith(fontSize: 12, height: 1.5)),
      ],
      if (footnote != null) ...[
        const SizedBox(height: 8),
        Text(
          footnote!,
          style: SyType.caption.copyWith(fontSize: 11.5, height: 1.5),
        ),
      ],
    ],
  );
}

class _NameToggle extends StatelessWidget {
  const _NameToggle({
    required this.label,
    required this.on,
    required this.onTap,
  });

  final String label;
  final bool on;
  final VoidCallback onTap;

  @override
  Widget build(final BuildContext context) => GestureDetector(
    key: ValueKey('sober_$label'),
    onTap: onTap,
    behavior: HitTestBehavior.opaque,
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: on ? SyColors.sageTint : SyColors.card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: on ? SyColors.sage : SyColors.divider,
          width: 1.5,
        ),
      ),
      child: Row(
        children: [
          Icon(
            on ? Symbols.check_circle : Symbols.radio_button_unchecked,
            size: 24,
            color: on ? SyColors.sageDeep : SyColors.mutedLight2,
            fill: on ? 1 : 0,
          ),
          const SizedBox(width: 12),
          Text(
            label,
            style: const TextStyle(
              fontFamily: SyType.sans,
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: SyColors.ink,
            ),
          ),
        ],
      ),
    ),
  );
}

class _FeelingStep extends StatelessWidget {
  const _FeelingStep({required this.selected, required this.onTap});

  final Feeling selected;
  final ValueChanged<Feeling> onTap;

  @override
  Widget build(final BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final List<(Feeling, String)> options = [
      (Feeling.excited, l10n.fullFeelingExcited),
      (Feeling.comfortable, l10n.fullFeelingComfortable),
      (Feeling.nervous, l10n.fullFeelingNervous),
      (Feeling.unsure, l10n.fullFeelingUnsure),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          l10n.fullStep2Title,
          style: SyType.screenTitle.copyWith(fontSize: 24),
        ),
        const SizedBox(height: 10),
        Text(l10n.fullStep2Body, style: SyType.body.copyWith(height: 1.5)),
        const SizedBox(height: 18),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [
            for (final (feeling, label) in options)
              GestureDetector(
                onTap: () => onTap(feeling),
                behavior: HitTestBehavior.opaque,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 18,
                    vertical: 12,
                  ),
                  decoration: BoxDecoration(
                    color: selected == feeling ? SyColors.sage : SyColors.card,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: selected == feeling
                          ? SyColors.sage
                          : SyColors.divider,
                      width: 1.5,
                    ),
                  ),
                  child: Text(
                    label,
                    style: TextStyle(
                      fontFamily: SyType.sans,
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: selected == feeling ? Colors.white : SyColors.ink,
                    ),
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 16),
        Text(
          l10n.fullStep2Note,
          style: SyType.caption.copyWith(fontSize: 12, height: 1.5),
        ),
      ],
    );
  }
}

class _SimpleStep extends StatelessWidget {
  const _SimpleStep({required this.title, this.body});

  final String title;
  final String? body;

  @override
  Widget build(final BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Text(title, style: SyType.screenTitle.copyWith(fontSize: 24)),
      if (body != null) ...[
        const SizedBox(height: 10),
        Text(body!, style: SyType.body.copyWith(height: 1.5)),
      ],
    ],
  );
}

class _GreenStep extends StatelessWidget {
  const _GreenStep({required this.title, required this.body});

  final String title;
  final String body;

  @override
  Widget build(final BuildContext context) => Column(
    children: [
      const SizedBox(height: 12),
      Container(
        width: 76,
        height: 76,
        decoration: const BoxDecoration(
          color: SyColors.sageTint,
          shape: BoxShape.circle,
        ),
        alignment: Alignment.center,
        child: const Icon(
          Symbols.check_circle,
          size: 36,
          color: SyColors.sageDeep,
          fill: 1,
        ),
      ),
      const SizedBox(height: 16),
      Text(
        title,
        textAlign: TextAlign.center,
        style: SyType.screenTitle.copyWith(fontSize: 24),
      ),
      const SizedBox(height: 10),
      Text(
        body,
        textAlign: TextAlign.center,
        style: SyType.body.copyWith(height: 1.5),
      ),
    ],
  );
}

// ── Buttons ────────────────────────────────────────────────────────────────

class _StepButtons extends StatelessWidget {
  const _StepButtons({
    required this.kind,
    required this.step,
    required this.state,
    required this.cubit,
    required this.onBegin,
    required this.onSaveForLater,
  });

  final CheckInKind kind;
  final int step;
  final CheckInState state;
  final CheckInCubit cubit;
  final VoidCallback onBegin;
  final VoidCallback onSaveForLater;

  bool get _isStandard => kind == CheckInKind.standard;
  int get _total => _isStandard ? 4 : 6;

  bool get _gateReady {
    if (step == 1) {
      return _isStandard ? state.standardStep1Ready : state.fullStep1Ready;
    }
    if (!_isStandard && step == 2) {
      return state.fullStep2Ready;
    }
    return true;
  }

  String _label(final AppLocalizations l10n) {
    if (step == 1) {
      return l10n.standardSignCta;
    }
    if (step == _total) {
      return l10n.standardBeginCta;
    }
    if (_isStandard && step == 2) {
      return l10n.standardStep2Cta;
    }
    if (_isStandard && step == 3) {
      return l10n.standardStep3Cta;
    }
    if (!_isStandard && step == 3) {
      return l10n.fullStep3Cta;
    }
    if (!_isStandard && step == 5) {
      return l10n.standardStep3Cta;
    }
    return 'Continue';
  }

  void _next() {
    if (_isStandard) {
      switch (step) {
        case 1:
          cubit.standardStep1Continue();
        case 2:
          cubit.standardStep2Next();
        case 3:
          cubit.standardStep3Next();
      }
    } else {
      switch (step) {
        case 1:
          cubit.fullStep1Continue();
        case 2:
          cubit.fullStep2Continue();
        case 3:
          cubit.fullStep3Next();
        case 4:
          cubit.fullStep4Next();
        case 5:
          cubit.fullStep5Next();
      }
    }
  }

  @override
  Widget build(final BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final bool isLast = step == _total;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          width: double.infinity,
          child: FilledButton(
            onPressed: _gateReady ? (isLast ? onBegin : _next) : null,
            child: Text(_label(l10n)),
          ),
        ),
        if (isLast)
          TextButton(
            onPressed: onSaveForLater,
            child: Text(
              l10n.standardSaveForLaterCta,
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
