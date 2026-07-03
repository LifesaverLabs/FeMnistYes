// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_symbols_icons/symbols.dart';

import 'package:saferyes/core/theme/sy_colors.dart';
import 'package:saferyes/core/theme/sy_typography.dart';
import 'package:saferyes/features/journal/cubit/journal_copy.dart';
import 'package:saferyes/features/journal/cubit/journal_cubit.dart';

/// Journal tab (spec 01 §6). Locked by default; unlocking is biometric-gated
/// in a later slice (this slice unlocks directly). The unlocked entry list is
/// built in a later slice.
class JournalScreen extends StatelessWidget {
  const JournalScreen({super.key});

  @override
  Widget build(final BuildContext context) {
    final JournalCubit cubit = context.watch<JournalCubit>();
    if (cubit.state.locked) {
      return _LockedView(onUnlock: cubit.unlockJournal);
    }
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(24, 64, 24, 120),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(journalTitle, style: SyType.screenTitle.copyWith(fontSize: 28)),
        ],
      ),
    );
  }
}

/// Locked journal state (spec 01 §6.1): centered lock, title, body, unlock.
class _LockedView extends StatelessWidget {
  const _LockedView({required this.onUnlock});

  final VoidCallback onUnlock;

  @override
  Widget build(final BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 40),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 76,
            height: 76,
            decoration: const BoxDecoration(
              color: SyColors.sageTint,
              shape: BoxShape.circle,
            ),
            alignment: Alignment.center,
            child: const Icon(
              Symbols.lock,
              size: 34,
              color: SyColors.sage,
              fill: 1,
            ),
          ),
          const SizedBox(height: 14),
          Text(
            journalLockedTitle,
            textAlign: TextAlign.center,
            style: SyType.screenTitle.copyWith(fontSize: 23),
          ),
          const SizedBox(height: 14),
          Text(
            journalLockedBody,
            textAlign: TextAlign.center,
            style: SyType.caption.copyWith(fontSize: 13.5, height: 1.55),
          ),
          const SizedBox(height: 22),
          FilledButton.icon(
            onPressed: onUnlock,
            icon: const Icon(Symbols.familiar_face_and_zone, size: 19),
            label: const Text(journalUnlockButton),
          ),
        ],
      ),
    );
  }
}
