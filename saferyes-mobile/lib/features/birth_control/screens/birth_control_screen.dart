// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_symbols_icons/symbols.dart';

import 'package:saferyes/core/theme/sy_colors.dart';
import 'package:saferyes/core/theme/sy_typography.dart';
import 'package:saferyes/features/birth_control/cubit/birth_control_copy.dart';
import 'package:saferyes/features/birth_control/cubit/birth_control_cubit.dart';
import 'package:saferyes/features/birth_control/cubit/birth_control_state.dart';
import 'package:saferyes/features/birth_control/cubit/five_nines.dart';
import 'package:saferyes/l10n/app_localizations.dart';

/// Opens the birth-control (Five Nines) topic (spec 03 §3 / spec 07 §4.4).
Future<void> showBirthControl(final BuildContext context) {
  final BirthControlCubit cubit = context.read<BirthControlCubit>();
  cubit.open();
  return Navigator.of(context).push(
    MaterialPageRoute<void>(builder: (final _) => const BirthControlScreen()),
  );
}

class BirthControlScreen extends StatelessWidget {
  const BirthControlScreen({super.key});

  @override
  Widget build(final BuildContext context) {
    final BirthControlCubit cubit = context.watch<BirthControlCubit>();
    final BirthControlState state = cubit.state;
    final AppLocalizations l10n = AppLocalizations.of(context);

    final List<(BirthControlMode, String)> modes = [
      (BirthControlMode.prevent, l10n.birthControlModePreventing),
      (BirthControlMode.tryingToConceive, l10n.birthControlModeTrying),
      (BirthControlMode.notApplicable, l10n.birthControlModeDoesntApply),
    ];

    return Scaffold(
      backgroundColor: SyColors.canvas,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 16, 24, 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              GestureDetector(
                onTap: () {
                  cubit.dismiss();
                  Navigator.of(context).pop();
                },
                behavior: HitTestBehavior.opaque,
                child: const Align(
                  alignment: Alignment.centerLeft,
                  child: Icon(
                    Symbols.arrow_back,
                    size: 24,
                    color: SyColors.ink,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Text(
                l10n.birthControlTitle,
                style: SyType.screenTitle.copyWith(fontSize: 26),
              ),
              const SizedBox(height: 8),
              Text(
                l10n.birthControlSubtitle,
                style: SyType.body.copyWith(height: 1.5),
              ),
              const SizedBox(height: 16),
              _ModeSegments(
                modes: modes,
                selected: state.mode,
                onTap: cubit.modeTap,
              ),
              const SizedBox(height: 18),
              switch (state.mode) {
                BirthControlMode.prevent => _Prevent(
                  cubit: cubit,
                  state: state,
                ),
                BirthControlMode.tryingToConceive => _Info(
                  title: l10n.birthControlTryingToConceiveTitle,
                  body: l10n.birthControlTryingToConceiveBody,
                ),
                BirthControlMode.notApplicable => _Info(
                  title: l10n.birthControlNotApplicableTitle,
                  body: l10n.birthControlNotApplicableBody,
                ),
              },
              const SizedBox(height: 22),
              FilledButton(
                onPressed: state.saveEnabled
                    ? () {
                        cubit.save();
                        Navigator.of(context).pop();
                      }
                    : null,
                child: Text(l10n.birthControlSaveButtonLabel),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ModeSegments extends StatelessWidget {
  const _ModeSegments({
    required this.modes,
    required this.selected,
    required this.onTap,
  });

  final List<(BirthControlMode, String)> modes;
  final BirthControlMode selected;
  final ValueChanged<BirthControlMode> onTap;

  @override
  Widget build(final BuildContext context) => Container(
    padding: const EdgeInsets.all(4),
    decoration: BoxDecoration(
      color: SyColors.sageTint2,
      borderRadius: BorderRadius.circular(14),
    ),
    child: Row(
      children: [
        for (final (mode, label) in modes)
          Expanded(
            child: GestureDetector(
              onTap: () => onTap(mode),
              behavior: HitTestBehavior.opaque,
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 10),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: selected == mode ? SyColors.card : Colors.transparent,
                  borderRadius: BorderRadius.circular(11),
                ),
                child: Text(
                  label,
                  style: TextStyle(
                    fontFamily: SyType.sans,
                    fontSize: 13.5,
                    fontWeight: FontWeight.w600,
                    color: selected == mode ? SyColors.ink : SyColors.muted,
                  ),
                ),
              ),
            ),
          ),
      ],
    ),
  );
}

class _Prevent extends StatelessWidget {
  const _Prevent({required this.cubit, required this.state});

  final BirthControlCubit cubit;
  final BirthControlState state;

  @override
  Widget build(final BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final method in methods)
              _MethodChip(
                label: method.label,
                rate: method.rateText,
                selected: state.selectedIds.contains(method.id),
                onTap: () => cubit.methodTap(method.id),
              ),
          ],
        ),
        const SizedBox(height: 18),
        _StatsCard(fiveNines: state.fiveNines),
        const SizedBox(height: 12),
        Text(
          l10n.birthControlRatesFootnote,
          style: SyType.caption.copyWith(fontSize: 11.5, height: 1.5),
        ),
      ],
    );
  }
}

class _MethodChip extends StatelessWidget {
  const _MethodChip({
    required this.label,
    required this.rate,
    required this.selected,
    required this.onTap,
  });

  final String label;

  /// The method's own accident rate, e.g. `'1,300 per 10k / yr'` (spec 07 §4.4).
  final String rate;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(final BuildContext context) => GestureDetector(
    onTap: onTap,
    behavior: HitTestBehavior.opaque,
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
      decoration: BoxDecoration(
        color: selected ? SyColors.sage : SyColors.card,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: selected ? SyColors.sage : SyColors.divider,
          width: 1.5,
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            label,
            style: TextStyle(
              fontFamily: SyType.sans,
              fontSize: 13.5,
              fontWeight: FontWeight.w600,
              color: selected ? Colors.white : SyColors.ink,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            rate,
            style: TextStyle(
              fontFamily: SyType.sans,
              fontSize: 11,
              color: selected ? Colors.white70 : SyColors.muted,
            ),
          ),
        ],
      ),
    ),
  );
}

class _StatsCard extends StatelessWidget {
  const _StatsCard({required this.fiveNines});

  final FiveNines fiveNines;

  @override
  Widget build(final BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final bool five = fiveNines.nines >= 5;
    final Color accent = five ? SyColors.sageDeep : SyColors.sage;
    final String ninesLabel = five
        ? l10n.birthControlFiveNinesLabel
        : birthControlNineNames[math.min(fiveNines.nines, 4)];
    final String verdict = !fiveNines.hasSelection
        ? l10n.birthControlVerdictNoLayers
        : five
        ? l10n.birthControlVerdictFiveNines
        : l10n.birthControlVerdictLayers;
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: SyColors.card,
        borderRadius: BorderRadius.circular(18),
        boxShadow: const [SyColors.cardShadow],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l10n.birthControlStatsLabel, style: SyType.overline(size: 11)),
          const SizedBox(height: 6),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                fiveNines.reliability,
                style: TextStyle(
                  fontFamily: SyType.serif,
                  fontSize: 34,
                  color: accent,
                ),
              ),
              const SizedBox(width: 10),
              Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Text(
                  ninesLabel,
                  style: TextStyle(
                    fontFamily: SyType.sans,
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: accent,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(3),
            child: LinearProgressIndicator(
              value: fiveNines.meterFraction,
              minHeight: 6,
              backgroundColor: SyColors.sageTint,
              valueColor: AlwaysStoppedAnimation(accent),
            ),
          ),
          const SizedBox(height: 10),
          Text(
            verdict,
            style: SyType.body.copyWith(fontSize: 13, height: 1.45),
          ),
        ],
      ),
    );
  }
}

class _Info extends StatelessWidget {
  const _Info({required this.title, required this.body});

  final String title;
  final String body;

  @override
  Widget build(final BuildContext context) => Container(
    padding: const EdgeInsets.all(18),
    decoration: BoxDecoration(
      color: SyColors.sageTint,
      borderRadius: BorderRadius.circular(18),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: SyType.heading.copyWith(fontSize: 18)),
        const SizedBox(height: 8),
        Text(body, style: SyType.body.copyWith(height: 1.5)),
      ],
    ),
  );
}
