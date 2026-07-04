// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_symbols_icons/symbols.dart';

import 'package:saferyes/core/theme/sy_colors.dart';
import 'package:saferyes/core/theme/sy_typography.dart';
import 'package:saferyes/features/safety/cubit/training_copy.dart';
import 'package:saferyes/features/safety/cubit/training_cubit.dart';
import 'package:saferyes/l10n/app_localizations.dart';

/// Opens the cooling-down training / drill (spec 02 §7, behavior spec 07
/// §4.15). Practice runs twice — a narrated walk-through, then a real drill
/// with a five-breath gate at drill step 3. Completing the drill is bond
/// verification #4 (surfaced through `TrainingCubit.onDrillComplete`, wired
/// where the cubit is created).
Future<void> showDrill(final BuildContext context) {
  context.read<TrainingCubit>().reset();
  return Navigator.of(
    context,
  ).push(MaterialPageRoute<void>(builder: (final _) => const TrainingScreen()));
}

// Screen-local palette (spec 02 §7 — not part of the shared token set).
const Color _gold = Color(0xFFE8CE9A);
const Color _goldBorder = Color(0x66E8CE9A); // rgba(232,206,154,.4)
const Color _goldGate = Color(0x80E8CE9A); // rgba(232,206,154,.5)
const Color _figureJess = Color(0xFF9CC4A3);
const Color _figureSam = Color(0xFFDFBA76);
const Color _stageFill = Color(0x0AFFFFFF); // rgba(255,255,255,.04)
const Color _stageBorder = Color(0x14FFFFFF); // rgba(255,255,255,.08)
const Color _ground = Color(0x2EFFFFFF); // rgba(255,255,255,.18)
const Color _stepText = SyColors.darkGreenText; // #CBD4C9
const Color _doneRing = Color(0x2E8FBE97); // rgba(143,190,151,.18)
const Color _doneIcon = Color(0xFF8FBE97);

class TrainingScreen extends StatelessWidget {
  const TrainingScreen({super.key});

  @override
  Widget build(final BuildContext context) {
    final TrainingState state = context.watch<TrainingCubit>().state;
    return Scaffold(
      backgroundColor: SyColors.darkGreen2,
      body: SafeArea(
        child: SingleChildScrollView(
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minHeight:
                  MediaQuery.sizeOf(context).height -
                  MediaQuery.paddingOf(context).vertical,
            ),
            child: switch (state.mode) {
              TrainingMode.intro => const _Intro(),
              TrainingMode.done => const _Done(),
              _ => _Active(state: state),
            },
          ),
        ),
      ),
    );
  }
}

// ── Intro (spec 02 §7.1) ────────────────────────────────────────────────────

class _Intro extends StatelessWidget {
  const _Intro();

  @override
  Widget build(final BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(28, 58, 28, 30),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'SAFETY · TRAINING',
          textAlign: TextAlign.center,
          style: SyType.overline(
            size: 11,
          ).copyWith(fontWeight: FontWeight.w700, letterSpacing: 1.1),
        ),
        const SizedBox(height: 15),
        const Text(
          'When a safeword lands,\nwhat do you actually do?',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontFamily: SyType.serif,
            fontSize: 27,
            fontWeight: FontWeight.w500,
            color: Colors.white,
            height: 1.25,
          ),
        ),
        const SizedBox(height: 15),
        const Text(
          "Bodies in a hot state don't think well. Four moves get you "
          'disentangled, cooled down, and able to talk carefully — practiced '
          'in daylight so it’s automatic at midnight.',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontFamily: SyType.sans,
            fontSize: 13.5,
            color: SyColors.mutedLight,
            height: 1.65,
          ),
        ),
        const SizedBox(height: 20),
        Wrap(
          alignment: WrapAlignment.center,
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final String step in trainingStepTitles) _StepChip(step),
          ],
        ),
        const SizedBox(height: 20),
        _PrimaryButton(
          label: 'Show me how it works',
          onTap: () => context.read<TrainingCubit>().start(),
        ),
        const SizedBox(height: 15),
        _ExitLink(
          label: 'Back to Safety',
          onTap: () => Navigator.of(context).pop(),
        ),
      ],
    ),
  );
}

class _StepChip extends StatelessWidget {
  const _StepChip(this.label);

  final String label;

  @override
  Widget build(final BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 6),
    decoration: BoxDecoration(
      border: Border.all(color: _goldBorder),
      borderRadius: BorderRadius.circular(12),
    ),
    child: Text(
      label,
      style: const TextStyle(
        fontFamily: SyType.sans,
        fontSize: 12.5,
        fontWeight: FontWeight.w700,
        color: _gold,
      ),
    ),
  );
}

// ── Active: walk-through or drill (spec 02 §7.2) ────────────────────────────

class _Active extends StatelessWidget {
  const _Active({required this.state});

  final TrainingState state;

  @override
  Widget build(final BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(26, 52, 26, 26),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                _modeLabel(l10n, state).toUpperCase(),
                style: const TextStyle(
                  fontFamily: SyType.sans,
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: SyColors.muted,
                  letterSpacing: 0.88,
                ),
              ),
              Text(
                state.stepLabel,
                style: const TextStyle(
                  fontFamily: SyType.sans,
                  fontSize: 12,
                  color: SyColors.muted,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            state.stepTitle,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontFamily: SyType.serif,
              fontSize: 36,
              color: _gold,
            ),
          ),
          const SizedBox(height: 12),
          _FigureStage(state: state),
          const SizedBox(height: 12),
          ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 84),
            child: Text(
              state.stepText,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontFamily: SyType.sans,
                fontSize: 14,
                color: _stepText,
                height: 1.65,
              ),
            ),
          ),
          if (state.isBreathStep) ...[
            const SizedBox(height: 4),
            _BreathButton(state: state),
          ],
          const SizedBox(height: 16),
          _ProgressDots(step: state.step),
          const SizedBox(height: 16),
          _NextButton(state: state),
          const SizedBox(height: 12),
          _ExitLink(
            label: 'Exit training',
            onTap: () => Navigator.of(context).pop(),
          ),
        ],
      ),
    );
  }
}

/// Mode label — const strings routed through localization (spec 07 §4.15).
String _modeLabel(final AppLocalizations l10n, final TrainingState state) =>
    state.isDrill ? l10n.trainingModeDrill : l10n.trainingModeWalk;

/// Breath-gate label: the completion string is localized; the running count
/// stays a direct dynamic function (spec 07 §4.15).
String _breathLabel(final AppLocalizations l10n, final TrainingState state) =>
    state.breaths >= 5
    ? l10n.trainingBreathDone
    : trainingBreathLabel(state.breaths);

/// Advance button label — all four branches are const strings, localized.
String _buttonLabel(final AppLocalizations l10n, final TrainingState state) {
  if (state.isWalk) {
    return state.step < 4 ? l10n.trainingNext : l10n.trainingNowDrill;
  }
  return state.step < 4 ? l10n.trainingDoneNext : l10n.trainingDrillComplete;
}

class _FigureStage extends StatelessWidget {
  const _FigureStage({required this.state});

  final TrainingState state;

  @override
  Widget build(final BuildContext context) {
    final bool together = state.step == 1;
    final bool seated = state.step >= 3;
    return SizedBox(
      height: 185,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: _stageFill,
          border: Border.all(color: _stageBorder),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            const Positioned(
              left: 14,
              right: 14,
              bottom: 16,
              child: SizedBox(height: 1, child: ColoredBox(color: _ground)),
            ),
            AnimatedPositioned(
              duration: const Duration(milliseconds: 900),
              curve: Curves.easeOut,
              bottom: 17,
              left: together ? 132 : 96,
              child: _Figure(color: _figureJess, seated: seated),
            ),
            AnimatedPositioned(
              duration: const Duration(milliseconds: 900),
              curve: Curves.easeOut,
              bottom: 17,
              left: together ? 178 : 214,
              child: _Figure(color: _figureSam, seated: seated),
            ),
            if (state.step == 4)
              const Positioned(
                top: 52,
                left: 0,
                right: 0,
                child: Text(
                  '“ · · · ”   “ · · · ”',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontFamily: SyType.serif,
                    fontSize: 16,
                    color: Color(0x8CFFFFFF),
                    letterSpacing: 3,
                  ),
                ),
              ),
            if (state.step == 3)
              const Positioned(
                top: 26,
                left: 0,
                right: 0,
                child: Text(
                  'breathe in · · · breathe out',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontFamily: SyType.sans,
                    fontSize: 11,
                    color: Color(0x66FFFFFF),
                    letterSpacing: 0.88,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _Figure extends StatelessWidget {
  const _Figure({required this.color, required this.seated});

  final Color color;
  final bool seated;

  @override
  Widget build(final BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      Container(
        width: 20,
        height: 20,
        decoration: BoxDecoration(color: color, shape: BoxShape.circle),
      ),
      const SizedBox(height: 3),
      AnimatedContainer(
        duration: const Duration(milliseconds: 700),
        curve: Curves.easeOut,
        width: seated ? 36 : 18,
        height: seated ? 26 : 54,
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(11),
        ),
      ),
    ],
  );
}

class _BreathButton extends StatelessWidget {
  const _BreathButton({required this.state});

  final TrainingState state;

  @override
  Widget build(final BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return GestureDetector(
      onTap: () => context.read<TrainingCubit>().breathTap(),
      behavior: HitTestBehavior.opaque,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          border: Border.all(color: _goldGate, width: 1.5),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Text(
          '${_breathLabel(l10n, state)} — tap on each exhale',
          style: const TextStyle(
            fontFamily: SyType.sans,
            fontSize: 13.5,
            fontWeight: FontWeight.w700,
            color: _gold,
          ),
        ),
      ),
    );
  }
}

class _ProgressDots extends StatelessWidget {
  const _ProgressDots({required this.step});

  final int step;

  @override
  Widget build(final BuildContext context) => Row(
    mainAxisAlignment: MainAxisAlignment.center,
    children: [
      for (int i = 1; i <= 4; i++) ...[
        if (i > 1) const SizedBox(width: 6),
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(
            color: step >= i ? _gold : const Color(0x40FFFFFF),
            shape: BoxShape.circle,
          ),
        ),
      ],
    ],
  );
}

class _NextButton extends StatelessWidget {
  const _NextButton({required this.state});

  final TrainingState state;

  @override
  Widget build(final BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final bool ready = state.ready;
    return GestureDetector(
      onTap: () => context.read<TrainingCubit>().next(),
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(vertical: 14),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: ready ? Colors.white : const Color(0x40FFFFFF),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Text(
          _buttonLabel(l10n, state),
          style: const TextStyle(
            fontFamily: SyType.sans,
            fontSize: 14.5,
            fontWeight: FontWeight.w700,
            color: SyColors.darkGreen2,
          ),
        ),
      ),
    );
  }
}

// ── Done (spec 02 §7.3) ─────────────────────────────────────────────────────

class _Done extends StatelessWidget {
  const _Done();

  @override
  Widget build(final BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(28, 58, 28, 30),
    child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Center(
          child: Container(
            width: 80,
            height: 80,
            alignment: Alignment.center,
            decoration: const BoxDecoration(
              color: _doneRing,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Symbols.check,
              size: 38,
              color: _doneIcon,
              fill: 1,
            ),
          ),
        ),
        const SizedBox(height: 15),
        const Text(
          'Drilled — it’s in your bones now',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontFamily: SyType.serif,
            fontSize: 26,
            fontWeight: FontWeight.w500,
            color: Colors.white,
          ),
        ),
        const SizedBox(height: 15),
        const Text(
          'Stop, Separate, Settle, Talk. Muscle memory takes reps — we’ll '
          'nudge you both to run it again in three months.',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontFamily: SyType.sans,
            fontSize: 13.5,
            color: SyColors.mutedLight,
            height: 1.65,
          ),
        ),
        const SizedBox(height: 20),
        _PrimaryButton(label: 'Done', onTap: () => Navigator.of(context).pop()),
      ],
    ),
  );
}

// ── Shared controls ─────────────────────────────────────────────────────────

class _PrimaryButton extends StatelessWidget {
  const _PrimaryButton({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(final BuildContext context) => GestureDetector(
    onTap: onTap,
    behavior: HitTestBehavior.opaque,
    child: Container(
      padding: const EdgeInsets.symmetric(vertical: 14),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Text(
        label,
        style: const TextStyle(
          fontFamily: SyType.sans,
          fontSize: 14.5,
          fontWeight: FontWeight.w700,
          color: SyColors.darkGreen2,
        ),
      ),
    ),
  );
}

class _ExitLink extends StatelessWidget {
  const _ExitLink({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(final BuildContext context) => TextButton(
    onPressed: onTap,
    child: Text(
      label,
      style: const TextStyle(
        fontFamily: SyType.sans,
        fontSize: 12,
        fontWeight: FontWeight.w600,
        color: SyColors.muted,
      ),
    ),
  );
}
