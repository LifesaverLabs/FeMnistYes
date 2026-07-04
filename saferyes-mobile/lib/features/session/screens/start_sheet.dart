// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_symbols_icons/symbols.dart';

import 'package:saferyes/core/theme/sy_colors.dart';
import 'package:saferyes/core/theme/sy_typography.dart';
import 'package:saferyes/features/check_in/cubit/check_in_cubit.dart';
import 'package:saferyes/features/check_in/screens/check_in_screen.dart';
import 'package:saferyes/features/session/cubit/session_cubit.dart';
import 'package:saferyes/features/session/screens/session_screen.dart';

/// Depth chosen from the start sheet (spec 01 §11.4).
enum _Depth { quick, standard, full }

/// Opens the start sheet (spec 01 §11); on a depth choice, starts the session
/// and pushes the live [SessionScreen].
Future<void> showStartSheet(final BuildContext context) async {
  final NavigatorState navigator = Navigator.of(context);
  final SessionCubit session = context.read<SessionCubit>();
  final CheckInCubit checkIn = context.read<CheckInCubit>();

  final _Depth? depth = await showModalBottomSheet<_Depth>(
    context: context,
    isScrollControlled: true,
    backgroundColor: SyColors.sheetCanvas,
    builder: (final _) => const _StartSheet(),
  );
  if (depth == null) {
    return;
  }
  // Quick starts listening immediately; Standard/Full run the check-in flow
  // first, which starts the session at its final step (spec 02 §3–§4).
  switch (depth) {
    case _Depth.quick:
      session.startQuick();
      await navigator.push(
        MaterialPageRoute<void>(builder: (final _) => const SessionScreen()),
      );
    case _Depth.standard:
      checkIn.startStandard();
      await navigator.push(
        MaterialPageRoute<void>(
          builder: (final _) => const CheckInScreen(kind: CheckInKind.standard),
        ),
      );
    case _Depth.full:
      checkIn.startFull();
      await navigator.push(
        MaterialPageRoute<void>(
          builder: (final _) => const CheckInScreen(kind: CheckInKind.full),
        ),
      );
  }
}

class _StartSheet extends StatelessWidget {
  const _StartSheet();

  @override
  Widget build(final BuildContext context) => SafeArea(
    child: Padding(
      padding: const EdgeInsets.fromLTRB(22, 12, 22, 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(
            child: Container(
              width: 38,
              height: 4,
              decoration: BoxDecoration(
                color: const Color(0xFFD4D9CE),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 18),
          Text(
            'How much check-in tonight?',
            style: SyType.screenTitle.copyWith(fontSize: 21),
          ),
          const SizedBox(height: 4),
          const Text(
            'Every option listens for your safewords. Depth just adds conversation.',
            style: TextStyle(
              fontFamily: SyType.sans,
              fontSize: 13,
              color: SyColors.muted,
            ),
          ),
          const SizedBox(height: 18),
          _Option(
            icon: Symbols.bolt,
            title: 'Quick start',
            sub: '10 seconds — listening starts right away',
            onTap: () => Navigator.of(context).pop(_Depth.quick),
          ),
          const SizedBox(height: 10),
          _Option(
            icon: Symbols.handshake,
            title: 'Standard',
            sub: '2 minutes — signatures, ground rules, safewords',
            highlighted: true,
            onTap: () => Navigator.of(context).pop(_Depth.standard),
          ),
          const SizedBox(height: 10),
          _Option(
            icon: Symbols.spa,
            title: 'Full check-in',
            sub: '10 minutes — feelings, health recap, ground rules',
            onTap: () => Navigator.of(context).pop(_Depth.full),
          ),
          const SizedBox(height: 8),
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text(
              'Cancel',
              style: TextStyle(
                fontFamily: SyType.sans,
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: SyColors.muted,
              ),
            ),
          ),
        ],
      ),
    ),
  );
}

class _Option extends StatelessWidget {
  const _Option({
    required this.icon,
    required this.title,
    required this.sub,
    required this.onTap,
    this.highlighted = false,
  });

  final IconData icon;
  final String title;
  final String sub;
  final VoidCallback onTap;
  final bool highlighted;

  @override
  Widget build(final BuildContext context) => GestureDetector(
    onTap: onTap,
    behavior: HitTestBehavior.opaque,
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: SyColors.card,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: highlighted ? SyColors.sage : SyColors.divider,
          width: 1.5,
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: highlighted ? SyColors.sage : SyColors.sageTint,
              shape: BoxShape.circle,
            ),
            alignment: Alignment.center,
            child: Icon(
              icon,
              size: 22,
              color: highlighted ? Colors.white : SyColors.sage,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontFamily: SyType.sans,
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: SyColors.ink,
                      ),
                    ),
                    if (highlighted) ...[
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 7,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: SyColors.sage,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          'RECOMMENDED',
                          style: SyType.overline(size: 10, color: Colors.white),
                        ),
                      ),
                    ],
                  ],
                ),
                Text(sub, style: SyType.caption.copyWith(fontSize: 12.5)),
              ],
            ),
          ),
          const Icon(
            Symbols.chevron_right,
            size: 20,
            color: SyColors.mutedLight,
          ),
        ],
      ),
    ),
  );
}
