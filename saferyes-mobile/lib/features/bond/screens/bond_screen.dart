// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:saferyes/core/theme/sy_colors.dart';
import 'package:saferyes/core/theme/sy_typography.dart';
import 'package:saferyes/features/birth_control/cubit/birth_control_cubit.dart';
import 'package:saferyes/features/bond/cubit/bond_copy.dart';
import 'package:saferyes/features/bond/cubit/bond_cubit.dart';
import 'package:saferyes/features/partnership/cubit/partnership_cubit.dart';
import 'package:saferyes/features/sti/cubit/setup_progress.dart';
import 'package:saferyes/features/sti/cubit/sti_cubit.dart';

/// Opens the Bedroom Bond detail / certificate (spec 05 §1–§3).
Future<void> showBond(final BuildContext context) => Navigator.of(
  context,
).push(MaterialPageRoute<void>(builder: (final _) => const BondScreen()));

class BondScreen extends StatelessWidget {
  const BondScreen({super.key});

  BondRequirements _requirements(final BuildContext context) {
    final birthControl = context.watch<BirthControlCubit>().state;
    final bool stiDone = context.watch<StiCubit>().state.done;
    final bool bcCounts = birthControl.auto || birthControl.done;
    final progress = SetupProgress(
      birthControlCounts: bcCounts,
      stiDone: stiDone,
    );
    return context.read<BondCubit>().computeRequirements(
      BondInputs(
        birthControlAutoOrDone: bcCounts,
        stiDone: stiDone,
        doneCount: progress.doneCount,
      ),
    );
  }

  @override
  Widget build(final BuildContext context) {
    final BondCubit cubit = context.watch<BondCubit>();
    final BondState bond = cubit.state;
    final BondRequirements reqs = _requirements(context);

    return Scaffold(
      backgroundColor: SyColors.darkGreen,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 16, 24, 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              GestureDetector(
                onTap: Navigator.of(context).pop,
                behavior: HitTestBehavior.opaque,
                child: const Align(
                  alignment: Alignment.centerLeft,
                  child: Icon(
                    Symbols.arrow_back,
                    size: 24,
                    color: Colors.white,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              if (bond.certified)
                const _Certificate()
              else
                _Detail(cubit: cubit, reqs: reqs),
            ],
          ),
        ),
      ),
    );
  }
}

class _Detail extends StatelessWidget {
  const _Detail({required this.cubit, required this.reqs});

  final BondCubit cubit;
  final BondRequirements reqs;

  @override
  Widget build(final BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Text(
        reqs.allMet ? BondCopy.arcTitleMet : BondCopy.arcTitleBuilding,
        style: const TextStyle(
          fontFamily: SyType.serif,
          fontSize: 26,
          fontWeight: FontWeight.w500,
          color: Colors.white,
        ),
      ),
      const SizedBox(height: 10),
      Text(
        reqs.allMet ? BondCopy.arcSubMet : BondCopy.arcSubBuilding,
        style: const TextStyle(
          fontFamily: SyType.sans,
          fontSize: 13.5,
          color: Color(0xFFC7D3C6),
          height: 1.5,
        ),
      ),
      const SizedBox(height: 18),
      _Group(
        met: reqs.topicsMet,
        title: 'Topics covered',
        detail: reqs.topicsCount,
      ),
      const SizedBox(height: 10),
      _Group(
        met: reqs.greensMet,
        title: 'Green nights',
        detail: reqs.greensCount,
      ),
      const SizedBox(height: 16),
      Text(
        'VERIFIED TOGETHER',
        style: SyType.overline(size: 11, color: const Color(0xFFE2CB96)),
      ),
      const SizedBox(height: 10),
      for (int i = 0; i < BondCopy.verifications.length; i++)
        _VerificationRow(
          item: BondCopy.verifications[i],
          done: i < reqs.verifications.length && reqs.verifications[i],
        ),
      const SizedBox(height: 20),
      FilledButton(
        style: FilledButton.styleFrom(
          backgroundColor: const Color(0xFFC79A4B),
          foregroundColor: const Color(0xFF3A2E12),
        ),
        onPressed: reqs.allMet
            ? () {
                cubit
                  ..certify(allMet: reqs.allMet)
                  ..saveToJournal();
              }
            : null,
        child: const Text('Certify our bond'),
      ),
    ],
  );
}

class _Group extends StatelessWidget {
  const _Group({required this.met, required this.title, required this.detail});

  final bool met;
  final String title;
  final String detail;

  @override
  Widget build(final BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
    decoration: BoxDecoration(
      color: const Color(0x12FFFFFF),
      borderRadius: BorderRadius.circular(14),
    ),
    child: Row(
      children: [
        Icon(
          met ? Symbols.check_circle : Symbols.radio_button_unchecked,
          size: 22,
          color: met ? const Color(0xFF8FBE97) : const Color(0xFF6E7A6F),
          fill: met ? 1 : 0,
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            title,
            style: const TextStyle(
              fontFamily: SyType.sans,
              fontSize: 14.5,
              fontWeight: FontWeight.w600,
              color: Colors.white,
            ),
          ),
        ),
        Text(
          detail,
          style: const TextStyle(
            fontFamily: SyType.sans,
            fontSize: 12.5,
            color: Color(0xFFAEB5A8),
          ),
        ),
      ],
    ),
  );
}

class _VerificationRow extends StatelessWidget {
  const _VerificationRow({required this.item, required this.done});

  final ({String icon, String title, String sub}) item;
  final bool done;

  @override
  Widget build(final BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(
          done ? Symbols.check_circle : Symbols.radio_button_unchecked,
          size: 20,
          color: done ? const Color(0xFF8FBE97) : const Color(0xFF6E7A6F),
          fill: done ? 1 : 0,
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                item.title,
                style: const TextStyle(
                  fontFamily: SyType.sans,
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
              Text(
                item.sub,
                style: const TextStyle(
                  fontFamily: SyType.sans,
                  fontSize: 12,
                  color: Color(0xFFAEB5A8),
                  height: 1.4,
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

class _Certificate extends StatelessWidget {
  const _Certificate();

  @override
  Widget build(final BuildContext context) => Container(
    padding: const EdgeInsets.all(24),
    decoration: BoxDecoration(
      gradient: const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0xFF2E3B30), Color(0xFF26302A)],
      ),
      borderRadius: BorderRadius.circular(22),
      border: Border.all(color: const Color(0x55E2CB96)),
    ),
    child: Column(
      children: [
        Container(
          width: 72,
          height: 72,
          decoration: const BoxDecoration(
            gradient: RadialGradient(
              center: Alignment(-0.3, -0.4),
              colors: [Color(0xFFF0DCA8), Color(0xFFC79A4B)],
            ),
            shape: BoxShape.circle,
          ),
          alignment: Alignment.center,
          child: const Icon(
            Symbols.workspace_premium,
            size: 36,
            color: Color(0xFF5A4111),
            fill: 1,
          ),
        ),
        const SizedBox(height: 14),
        Text(
          'BEDROOM BOND',
          style: SyType.overline(color: const Color(0xFFE2CB96)),
        ),
        const SizedBox(height: 6),
        const Text(
          'Certified',
          style: TextStyle(
            fontFamily: SyType.serif,
            fontSize: 28,
            fontWeight: FontWeight.w500,
            color: Colors.white,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'You & ${partnerDisplayNameOf(context)}',
          style: const TextStyle(
            fontFamily: SyType.sans,
            fontSize: 13,
            color: Color(0xFFAEB5A8),
          ),
        ),
        const SizedBox(height: 16),
        const Text(
          BondCopy.arcSubMet,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontFamily: SyType.sans,
            fontSize: 13,
            color: Color(0xFFC7D3C6),
            height: 1.5,
          ),
        ),
      ],
    ),
  );
}
