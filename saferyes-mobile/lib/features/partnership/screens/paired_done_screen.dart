// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_symbols_icons/symbols.dart';

import 'package:saferyes/core/theme/sy_colors.dart';
import 'package:saferyes/core/theme/sy_typography.dart';
import 'package:saferyes/core/widgets/sy_buttons.dart';
import 'package:saferyes/features/partnership/cubit/partnership_cubit.dart';
import 'package:saferyes/features/partnership/cubit/partnership_state.dart';
import 'package:saferyes/features/partnership/screens/plan_billing_labels.dart';
import 'package:saferyes/l10n/app_localizations.dart';

/// Pushes the "Paired and ready" screen (spec 06 §1.7).
Future<void> showPairedDone(final BuildContext context) => Navigator.of(
  context,
).push(MaterialPageRoute<void>(builder: (final _) => const PairedDoneScreen()));

/// Paired-and-ready confirmation with the couples-coverage line (spec 06 §1.7).
class PairedDoneScreen extends StatelessWidget {
  const PairedDoneScreen({super.key});

  @override
  Widget build(final BuildContext context) {
    final PartnershipCubit cubit = context.read<PartnershipCubit>();
    final PartnershipState state = cubit.state;
    final AppLocalizations l10n = AppLocalizations.of(context);

    void done() {
      cubit.closePairedDone(obResume: false);
      Navigator.of(context).maybePop();
    }

    return Scaffold(
      backgroundColor: SyColors.canvas,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 24, 24, 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              const Spacer(),
              Center(
                child: Container(
                  width: 80,
                  height: 80,
                  decoration: const BoxDecoration(
                    color: SyColors.sageTint,
                    shape: BoxShape.circle,
                  ),
                  alignment: Alignment.center,
                  child: const Icon(
                    Symbols.check_circle,
                    size: 38,
                    color: SyColors.sageDeep,
                    fill: 1,
                  ),
                ),
              ),
              const SizedBox(height: 15),
              Text(
                'Paired and ready',
                textAlign: TextAlign.center,
                style: SyType.screenTitle.copyWith(fontSize: 26),
              ),
              const SizedBox(height: 15),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 8),
                child: Text(
                  'Keys exchanged and sealed in both secure enclaves. Both phones now '
                  'listen, sign, and referee together — and either of you can unlink '
                  'at any time, no questions asked.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontFamily: SyType.sans,
                    fontSize: 13.5,
                    color: SyColors.muted,
                    height: 1.6,
                  ),
                ),
              ),
              const SizedBox(height: 15),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 11,
                ),
                decoration: BoxDecoration(
                  color: SyColors.sageTint,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    const Icon(
                      Symbols.verified_user,
                      size: 19,
                      color: SyColors.sage,
                      fill: 1,
                    ),
                    const SizedBox(width: 9),
                    Expanded(
                      child: Text(
                        doneCoverageLine(state, l10n),
                        style: const TextStyle(
                          fontFamily: SyType.sans,
                          fontSize: 12.5,
                          color: SyColors.ink2,
                          height: 1.55,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const Spacer(),
              SyPrimaryButton(label: 'Done', radius: 16, onTap: done),
            ],
          ),
        ),
      ),
    );
  }
}
