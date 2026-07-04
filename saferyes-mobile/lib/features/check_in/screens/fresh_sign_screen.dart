// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_symbols_icons/symbols.dart';

import 'package:saferyes/core/theme/sy_colors.dart';
import 'package:saferyes/features/check_in/cubit/check_in_cubit.dart';
import 'package:saferyes/features/security/cubit/biometric_gate_state.dart';
import 'package:saferyes/features/security/screens/biometric_gate_overlay.dart';
import 'package:saferyes/features/session/cubit/session_cubit.dart';
import 'package:saferyes/features/session/screens/session_screen.dart';
import 'package:saferyes/l10n/app_localizations.dart';

/// "Still clear?" re-sign confirmation before beginning a session from a prepped
/// consent (spec 07 §4.8 · home prepped-consent card "Begin"). A fresh biometric
/// signature confirms nobody's had alcohol/drugs since the prep, then the
/// prepped session starts.
Future<void> showFreshSign(final BuildContext context) => Navigator.of(context)
    .push(
      MaterialPageRoute<void>(builder: (final _) => const FreshSignScreen()),
    );

class FreshSignScreen extends StatelessWidget {
  const FreshSignScreen({super.key});

  void _reSign(final BuildContext context) {
    // Capture before the async biometric gap so nothing uses a stale context.
    final CheckInCubit checkIn = context.read<CheckInCubit>();
    final SessionCubit session = context.read<SessionCubit>();
    final NavigatorState navigator = Navigator.of(context);
    armBiometricGate(context, BiometricAction.freshSign, () {
      checkIn.freshSign();
      session.startPrepped();
      navigator.pushReplacement(
        MaterialPageRoute<void>(builder: (final _) => const SessionScreen()),
      );
    });
  }

  void _notTonight(final BuildContext context) {
    context.read<CheckInCubit>().notTonight();
    Navigator.of(context).maybePop();
  }

  @override
  Widget build(final BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Scaffold(
      backgroundColor: SyColors.canvas,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(26, 24, 26, 30),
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
                    Symbols.fingerprint,
                    size: 38,
                    color: SyColors.sage,
                    fill: 1,
                  ),
                ),
              ),
              const SizedBox(height: 18),
              Text(
                l10n.freshTitle,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontFamily: 'Lora',
                  fontSize: 26,
                  fontWeight: FontWeight.w500,
                  color: SyColors.ink,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                l10n.freshBody,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontFamily: 'Albert Sans',
                  fontSize: 14,
                  color: SyColors.muted,
                  height: 1.6,
                ),
              ),
              const Spacer(),
              GestureDetector(
                onTap: () => _reSign(context),
                behavior: HitTestBehavior.opaque,
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 15),
                  decoration: BoxDecoration(
                    color: SyColors.sage,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: <Widget>[
                      const Icon(
                        Symbols.fingerprint,
                        size: 20,
                        color: Colors.white,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        l10n.freshSignCta,
                        style: const TextStyle(
                          fontFamily: 'Albert Sans',
                          fontSize: 14.5,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 10),
              GestureDetector(
                onTap: () => _notTonight(context),
                behavior: HitTestBehavior.opaque,
                child: Padding(
                  padding: const EdgeInsets.all(8),
                  child: Center(
                    child: Text(
                      l10n.freshNotTonightCta,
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
    );
  }
}
