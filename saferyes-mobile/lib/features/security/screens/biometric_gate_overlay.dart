// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_symbols_icons/symbols.dart';

import 'package:saferyes/core/theme/sy_colors.dart';
import 'package:saferyes/core/theme/sy_typography.dart';
import 'package:saferyes/features/security/cubit/biometric_gate_cubit.dart';
import 'package:saferyes/features/security/cubit/biometric_gate_state.dart';
import 'package:saferyes/l10n/app_localizations.dart';

/// Arms the biometric gate for [action]; [onSuccess] runs only after
/// verification (spec 07 §4.24). The gate UI is [BiometricGateOverlay], mounted
/// above the app Navigator so it covers pushed routes too.
void armBiometricGate(
  final BuildContext context,
  final BiometricAction action,
  final VoidCallback onSuccess,
) => context.read<BiometricGateCubit>().arm(action, onSuccess);

/// Full-app biometric confirmation gate. Renders nothing until armed.
class BiometricGateOverlay extends StatelessWidget {
  const BiometricGateOverlay({super.key});

  @override
  Widget build(final BuildContext context) {
    final BiometricGateCubit cubit = context.watch<BiometricGateCubit>();
    final BiometricGateState state = cubit.state;
    if (!state.isOpen) {
      return const SizedBox.shrink();
    }
    return Positioned.fill(
      child: ColoredBox(
        color: SyColors.scrim,
        child: Center(
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 32),
            padding: const EdgeInsets.fromLTRB(24, 26, 24, 20),
            decoration: BoxDecoration(
              color: SyColors.sheetCanvas,
              borderRadius: BorderRadius.circular(26),
            ),
            child: switch (state.phase) {
              BiometricPhase.prompt => _Prompt(cubit: cubit),
              BiometricPhase.scanning => const _Scanning(),
              BiometricPhase.success => const _Success(),
              BiometricPhase.pin => _Pin(
                cubit: cubit,
                digits: state.pinDigits,
                error: state.pinError,
              ),
            },
          ),
        ),
      ),
    );
  }
}

class _Prompt extends StatelessWidget {
  const _Prompt({required this.cubit});

  final BiometricGateCubit cubit;

  @override
  Widget build(final BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 60,
          height: 60,
          decoration: const BoxDecoration(
            color: SyColors.sageTint,
            shape: BoxShape.circle,
          ),
          alignment: Alignment.center,
          child: const Icon(
            Symbols.fingerprint,
            size: 30,
            color: SyColors.sage,
          ),
        ),
        const SizedBox(height: 14),
        Text(
          cubit.biometricLabel,
          textAlign: TextAlign.center,
          style: SyType.heading.copyWith(fontSize: 20),
        ),
        const SizedBox(height: 8),
        Text(
          cubit.biometricSub,
          textAlign: TextAlign.center,
          style: SyType.body.copyWith(height: 1.5),
        ),
        const SizedBox(height: 20),
        SizedBox(
          width: double.infinity,
          child: FilledButton(
            onPressed: cubit.scan,
            child: const Text('Verify — Face ID / fingerprint'),
          ),
        ),
        TextButton(
          onPressed: cubit.usePin,
          child: const Text(
            'Use PIN instead',
            style: TextStyle(
              fontFamily: SyType.sans,
              fontSize: 13.5,
              fontWeight: FontWeight.w600,
              color: SyColors.sage,
            ),
          ),
        ),
        TextButton(
          onPressed: cubit.cancel,
          child: Text(
            l10n.kBiometricCancelLink,
            style: const TextStyle(
              fontFamily: SyType.sans,
              fontSize: 13.5,
              fontWeight: FontWeight.w600,
              color: SyColors.muted,
            ),
          ),
        ),
      ],
    );
  }
}

class _Scanning extends StatelessWidget {
  const _Scanning();

  @override
  Widget build(final BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const SizedBox(height: 8),
        const SizedBox(
          width: 44,
          height: 44,
          child: CircularProgressIndicator(color: SyColors.sage),
        ),
        const SizedBox(height: 16),
        Text(l10n.kBiometricScanningTitle, style: SyType.heading),
        const SizedBox(height: 8),
      ],
    );
  }
}

class _Success extends StatelessWidget {
  const _Success();

  @override
  Widget build(final BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const SizedBox(height: 8),
        const Icon(
          Symbols.check_circle,
          size: 48,
          color: SyColors.sageDeep,
          fill: 1,
        ),
        const SizedBox(height: 12),
        Text(l10n.kBiometricSuccessTitle, style: SyType.heading),
        const SizedBox(height: 8),
      ],
    );
  }
}

class _Pin extends StatelessWidget {
  const _Pin({required this.cubit, required this.digits, required this.error});

  final BiometricGateCubit cubit;
  final int digits;
  final bool error;

  @override
  Widget build(final BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          l10n.kBiometricPinTitle,
          style: SyType.heading.copyWith(fontSize: 19),
        ),
        const SizedBox(height: 16),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            for (int i = 0; i < 4; i++)
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 7),
                width: 14,
                height: 14,
                decoration: BoxDecoration(
                  color: i < digits ? SyColors.sage : Colors.transparent,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: error ? SyColors.red : SyColors.mutedLight2,
                    width: 1.5,
                  ),
                ),
              ),
          ],
        ),
        if (error) ...[
          const SizedBox(height: 10),
          const Text(
            "That's not it — try again",
            style: TextStyle(
              fontFamily: SyType.sans,
              fontSize: 12.5,
              fontWeight: FontWeight.w600,
              color: SyColors.red,
            ),
          ),
        ],
        const SizedBox(height: 20),
        for (final row in const [
          ['1', '2', '3'],
          ['4', '5', '6'],
          ['7', '8', '9'],
          ['', '0', '<'],
        ])
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [for (final key in row) _Key(label: key, cubit: cubit)],
          ),
        const SizedBox(height: 8),
        TextButton(
          onPressed: cubit.cancel,
          child: Text(
            l10n.kBiometricCancelLink,
            style: const TextStyle(
              fontFamily: SyType.sans,
              fontSize: 13.5,
              fontWeight: FontWeight.w600,
              color: SyColors.muted,
            ),
          ),
        ),
      ],
    );
  }
}

class _Key extends StatelessWidget {
  const _Key({required this.label, required this.cubit});

  final String label;
  final BiometricGateCubit cubit;

  @override
  Widget build(final BuildContext context) {
    if (label.isEmpty) {
      return const SizedBox(width: 72, height: 56);
    }
    final bool back = label == '<';
    return SizedBox(
      width: 72,
      height: 56,
      child: TextButton(
        onPressed: back ? cubit.pinBackspace : () => cubit.pinDigit(label),
        child: back
            ? const Icon(Symbols.backspace, size: 22, color: SyColors.ink)
            : Text(
                label,
                style: const TextStyle(
                  fontFamily: SyType.sans,
                  fontSize: 24,
                  color: SyColors.ink,
                ),
              ),
      ),
    );
  }
}
