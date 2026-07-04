// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_symbols_icons/symbols.dart';

import 'package:saferyes/core/theme/sy_colors.dart';
import 'package:saferyes/features/profile/cubit/profile_cubit.dart';
import 'package:saferyes/features/profile/cubit/profile_state.dart';
import 'package:saferyes/l10n/app_localizations.dart';

/// Voice re-record — full re-enrollment overlay (spec 04 §13, spec 07 §4.18).
/// Dark screen; hold-to-record captures three phrases, then replaces the
/// voiceprint. Reached from the Voice check flow.
class ProfileReRecordScreen extends StatelessWidget {
  const ProfileReRecordScreen({super.key});

  @override
  Widget build(final BuildContext context) =>
      BlocBuilder<ProfileCubit, ProfileState>(
        builder: (final BuildContext context, final ProfileState state) {
          final ProfileCubit cubit = context.read<ProfileCubit>();
          final AppLocalizations l10n = AppLocalizations.of(context);
          final bool done = cubit.reRecordDone;
          return Scaffold(
            backgroundColor: SyColors.darkGreen,
            body: SafeArea(
              bottom: false,
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(26, 24, 26, 32),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    Align(
                      alignment: Alignment.centerLeft,
                      child: _DarkBackRow(
                        label: 'Voice check',
                        onTap: () {
                          cubit.closeReRecord();
                          Navigator.of(context).maybePop();
                        },
                      ),
                    ),
                    const SizedBox(height: 24),
                    Column(
                      children: <Widget>[
                        const Text(
                          'Re-record your voiceprint',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontFamily: 'Lora',
                            fontSize: 25,
                            fontWeight: FontWeight.w500,
                            color: Colors.white,
                            height: 1.18,
                          ),
                        ),
                        const SizedBox(height: 14),
                        const Padding(
                          padding: EdgeInsets.symmetric(horizontal: 4),
                          child: Text(
                            'Start fresh — this replaces your old voiceprint '
                            'entirely. Record all three phrases in the room you '
                            'usually use.',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontFamily: 'Albert Sans',
                              fontSize: 13.5,
                              color: Color(0xFFAEB5A8),
                              height: 1.55,
                            ),
                          ),
                        ),
                        const SizedBox(height: 18),
                        _ProgressBars(count: state.reRecordCount),
                        const SizedBox(height: 18),
                        _MicCircle(done: done),
                        const SizedBox(height: 16),
                        Text(
                          cubit.reRecordPhrase,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontFamily: 'Albert Sans',
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 28),
                        if (done)
                          _WidePill(
                            label: l10n.kReRecordDoneButton,
                            background: const Color(0xFF8FBE97),
                            onTap: () {
                              cubit.closeReRecord();
                              Navigator.of(context).maybePop();
                            },
                          )
                        else
                          _WidePill(
                            label: cubit.reRecordButtonLabel,
                            background: Colors.white,
                            onTap: cubit.reRecordCapture,
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      );
}

/// Three progress bars: completed / current / upcoming (spec 04 §13).
class _ProgressBars extends StatelessWidget {
  const _ProgressBars({required this.count});

  final int count;

  @override
  Widget build(final BuildContext context) => Row(
    mainAxisAlignment: MainAxisAlignment.center,
    children: <Widget>[
      for (int i = 0; i < 3; i++) ...<Widget>[
        if (i > 0) const SizedBox(width: 9),
        Container(
          width: 44,
          height: 6,
          decoration: BoxDecoration(
            color: i < count
                ? const Color(0xFF55875D)
                : (i == count
                      ? const Color(0xFF5E7B60)
                      : const Color(0xFFD4D9CE)),
            borderRadius: BorderRadius.circular(3),
          ),
        ),
      ],
    ],
  );
}

class _MicCircle extends StatelessWidget {
  const _MicCircle({required this.done});

  final bool done;

  @override
  Widget build(final BuildContext context) => Container(
    width: 150,
    height: 150,
    decoration: BoxDecoration(
      color: Colors.white.withValues(alpha: 0.08),
      shape: BoxShape.circle,
    ),
    alignment: Alignment.center,
    child: Icon(
      done ? Symbols.verified : Symbols.mic,
      size: 64,
      color: const Color(0xFF8FBE97),
      fill: 1,
    ),
  );
}

/// Full-width record / done pill (ink text on white / green, radius 16).
class _WidePill extends StatelessWidget {
  const _WidePill({
    required this.label,
    required this.background,
    required this.onTap,
  });

  final String label;
  final Color background;
  final VoidCallback onTap;

  @override
  Widget build(final BuildContext context) => GestureDetector(
    onTap: onTap,
    behavior: HitTestBehavior.opaque,
    child: Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 15),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Text(
        label,
        style: const TextStyle(
          fontFamily: 'Albert Sans',
          fontSize: 15,
          fontWeight: FontWeight.w700,
          color: SyColors.darkGreen2,
        ),
      ),
    ),
  );
}

/// Back row tinted for dark screens (spec 04 §13 `#9BB59E`).
class _DarkBackRow extends StatelessWidget {
  const _DarkBackRow({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(final BuildContext context) => GestureDetector(
    onTap: onTap,
    behavior: HitTestBehavior.opaque,
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        const Icon(
          Symbols.arrow_back_ios_new,
          size: 18,
          color: Color(0xFF9BB59E),
        ),
        const SizedBox(width: 7),
        Text(
          label,
          style: const TextStyle(
            fontFamily: 'Albert Sans',
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: Color(0xFF9BB59E),
          ),
        ),
      ],
    ),
  );
}
