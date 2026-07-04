// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_symbols_icons/symbols.dart';

import 'package:saferyes/core/theme/sy_colors.dart';
import 'package:saferyes/features/profile/cubit/profile_cubit.dart';
import 'package:saferyes/features/profile/cubit/profile_state.dart';
import 'package:saferyes/features/security/cubit/biometric_gate_state.dart';
import 'package:saferyes/features/security/screens/biometric_gate_overlay.dart';
import 'package:saferyes/l10n/app_localizations.dart';

/// Delete account (spec 04 §15, spec 07 §4.18). Two-step arming, then the armed
/// "permanently delete" confirm routes through the biometric gate (§17); only on
/// verification does [ProfileCubit.confirmDelete] fire and the deleted
/// end-state appear.
class ProfileDeleteAccountScreen extends StatelessWidget {
  const ProfileDeleteAccountScreen({super.key});

  @override
  Widget build(final BuildContext context) =>
      BlocBuilder<ProfileCubit, ProfileState>(
        builder: (final BuildContext context, final ProfileState state) {
          if (state.deleteDone) {
            return const _DeletedView();
          }
          return _ConfirmSheet(armed: state.deleteArmed);
        },
      );
}

// ── Confirmation sheet ───────────────────────────────────────────────────────

class _ConfirmSheet extends StatelessWidget {
  const _ConfirmSheet({required this.armed});

  final bool armed;

  @override
  Widget build(final BuildContext context) {
    final ProfileCubit cubit = context.read<ProfileCubit>();
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Scaffold(
      backgroundColor: SyColors.scrim,
      body: GestureDetector(
        onTap: () {
          cubit.closeDelete();
          Navigator.of(context).maybePop();
        },
        behavior: HitTestBehavior.opaque,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.end,
          children: <Widget>[
            // Absorb taps on the sheet so only the scrim dismisses.
            GestureDetector(
              onTap: () {},
              child: Container(
                width: double.infinity,
                decoration: const BoxDecoration(
                  color: SyColors.canvas,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
                ),
                child: SafeArea(
                  top: false,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(24, 26, 24, 30),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: <Widget>[
                        Center(
                          child: Container(
                            width: 54,
                            height: 54,
                            decoration: const BoxDecoration(
                              color: SyColors.redTint,
                              shape: BoxShape.circle,
                            ),
                            alignment: Alignment.center,
                            child: const Icon(
                              Symbols.delete_forever,
                              size: 27,
                              color: SyColors.red,
                              fill: 1,
                            ),
                          ),
                        ),
                        const SizedBox(height: 13),
                        Center(
                          child: Text(
                            l10n.kDeleteTitle,
                            style: const TextStyle(
                              fontFamily: 'Lora',
                              fontSize: 22,
                              fontWeight: FontWeight.w500,
                              color: SyColors.ink,
                            ),
                          ),
                        ),
                        const SizedBox(height: 13),
                        const Padding(
                          padding: EdgeInsets.symmetric(horizontal: 4),
                          child: Text(
                            'This erases your profile, journal, voiceprint, and '
                            'signing keys from this phone and our servers. It '
                            "can't be undone. Sealed records you share with your "
                            'partner stay on their phone unless they delete them '
                            'too.',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontFamily: 'Albert Sans',
                              fontSize: 13,
                              color: Color(0xFF6C7264),
                              height: 1.6,
                            ),
                          ),
                        ),
                        const SizedBox(height: 13),
                        if (armed)
                          _DangerButton(
                            label: l10n.kDeleteConfirmButton,
                            filled: true,
                            onTap: () => armBiometricGate(
                              context,
                              BiometricAction.deleteAccount,
                              cubit.confirmDelete,
                            ),
                          )
                        else
                          _DangerButton(
                            label: l10n.kDeleteArmButton,
                            filled: false,
                            onTap: cubit.armDelete,
                          ),
                        const SizedBox(height: 4),
                        GestureDetector(
                          onTap: () {
                            cubit.closeDelete();
                            Navigator.of(context).maybePop();
                          },
                          behavior: HitTestBehavior.opaque,
                          child: Padding(
                            padding: const EdgeInsets.all(4),
                            child: Center(
                              child: Text(
                                l10n.kDeleteKeepButton,
                                style: const TextStyle(
                                  fontFamily: 'Albert Sans',
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.w600,
                                  color: SyColors.muted,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Red danger button — outline (step 1) or filled (armed step 2).
class _DangerButton extends StatelessWidget {
  const _DangerButton({
    required this.label,
    required this.filled,
    required this.onTap,
  });

  final String label;
  final bool filled;
  final VoidCallback onTap;

  @override
  Widget build(final BuildContext context) => GestureDetector(
    onTap: onTap,
    behavior: HitTestBehavior.opaque,
    child: Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 14),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: filled ? SyColors.red : Colors.transparent,
        borderRadius: BorderRadius.circular(16),
        border: filled ? null : Border.all(color: SyColors.red, width: 1.5),
      ),
      child: Text(
        label,
        textAlign: TextAlign.center,
        style: TextStyle(
          fontFamily: 'Albert Sans',
          fontSize: 14.5,
          fontWeight: FontWeight.w700,
          color: filled ? Colors.white : SyColors.red,
        ),
      ),
    ),
  );
}

// ── Deleted end-state ────────────────────────────────────────────────────────

class _DeletedView extends StatelessWidget {
  const _DeletedView();

  @override
  Widget build(final BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Scaffold(
      backgroundColor: SyColors.ink,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 40),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              const Icon(
                Symbols.waving_hand,
                size: 48,
                color: Color(0xFF9BB59E),
                fill: 1,
              ),
              const SizedBox(height: 14),
              Text(
                l10n.kDeleteDoneTitle,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontFamily: 'Lora',
                  fontSize: 24,
                  fontWeight: FontWeight.w500,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 14),
              Text(
                l10n.kDeleteDoneBody,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: 'Albert Sans',
                  fontSize: 13.5,
                  color: Colors.white.withValues(alpha: 0.8),
                  height: 1.6,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
