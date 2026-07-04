// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_symbols_icons/symbols.dart';

import 'package:saferyes/core/theme/sy_colors.dart';
import 'package:saferyes/core/theme/sy_typography.dart';
import 'package:saferyes/features/places/cubit/places_cubit.dart';
import 'package:saferyes/features/places/place_label.dart';
import 'package:saferyes/features/safety/cubit/safety_cubit.dart';
import 'package:saferyes/features/security/cubit/biometric_gate_state.dart';
import 'package:saferyes/features/security/screens/biometric_gate_overlay.dart';
import 'package:saferyes/l10n/app_localizations.dart';

/// Opens the SOS flow (spec 06 §2). Standing down is biometric-gated.
Future<void> showSos(final BuildContext context) {
  final SafetyCubit cubit = context.read<SafetyCubit>();
  cubit.openSos();
  return Navigator.of(context).push(
    MaterialPageRoute<void>(builder: (final _) => const SosScreen()),
  );
}

class SosScreen extends StatelessWidget {
  const SosScreen({super.key});

  @override
  Widget build(final BuildContext context) {
    final SafetyCubit cubit = context.watch<SafetyCubit>();
    final String place = activePlaceLabel(
      context.watch<PlacesCubit>().state,
      AppLocalizations.of(context),
    );

    void close() {
      cubit.closeSos();
      Navigator.of(context).pop();
    }

    void standDown() => armBiometricGate(
      context,
      BiometricAction.standDown,
      cubit.standConfirm,
    );

    return Scaffold(
      backgroundColor: const Color(0xFF3A2422),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(26, 24, 26, 28),
          child: switch (cubit.state.sos) {
            2 => _Alerted(place: place, onStandDown: standDown, onClose: close),
            5 => _StoodDown(onClose: () {
              cubit.standDone();
              Navigator.of(context).pop();
            }),
            _ => _Choice(
              place: place,
              onAlert: cubit.sosQuiet,
              onStandDown: standDown,
              onClose: close,
            ),
          },
        ),
      ),
    );
  }
}

class _Choice extends StatelessWidget {
  const _Choice({required this.place, required this.onAlert, required this.onStandDown, required this.onClose});

  final String place;
  final VoidCallback onAlert;
  final VoidCallback onStandDown;
  final VoidCallback onClose;

  @override
  Widget build(final BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 8),
        Text(l10n.sosGetHelpTitle, style: const TextStyle(fontFamily: SyType.serif, fontSize: 30, color: Colors.white)),
        const SizedBox(height: 14),
        _DispatchCard(place: place),
        const Spacer(),
        _SosButton(label: l10n.sosAlertQuietly, icon: Symbols.notifications_active, onTap: onAlert),
        const SizedBox(height: 10),
        _SosButton(label: l10n.sosCall911, icon: Symbols.call, onTap: onAlert),
        const SizedBox(height: 10),
        _SosButton(label: "I'm safe — stand down", icon: Symbols.shield, muted: true, onTap: onStandDown),
        const SizedBox(height: 6),
        TextButton(
          onPressed: onClose,
          child: Text(l10n.sosCancel, style: const TextStyle(fontFamily: SyType.sans, fontSize: 14, fontWeight: FontWeight.w600, color: Color(0xFFC99B93))),
        ),
      ],
    );
  }
}

class _Alerted extends StatelessWidget {
  const _Alerted({required this.place, required this.onStandDown, required this.onClose});

  final String place;
  final VoidCallback onStandDown;
  final VoidCallback onClose;

  @override
  Widget build(final BuildContext context) => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 8),
        Container(
          width: 76,
          height: 76,
          alignment: Alignment.center,
          decoration: const BoxDecoration(color: Color(0x33BE5747), shape: BoxShape.circle),
          child: const Icon(Symbols.notifications_active, size: 34, color: Color(0xFFE89A8B), fill: 1),
        ),
        const SizedBox(height: 16),
        const Text('Neighbor 911 alerted', style: TextStyle(fontFamily: SyType.serif, fontSize: 26, color: Colors.white)),
        const SizedBox(height: 10),
        Text(
          'Nearby neighbors and a text-to-911 are on the way. 911 has: $place.',
          style: const TextStyle(fontFamily: SyType.sans, fontSize: 13.5, color: Color(0xFFC99B93), height: 1.55),
        ),
        const Spacer(),
        _SosButton(label: "I'm safe — stand down", icon: Symbols.shield, muted: true, onTap: onStandDown),
        const SizedBox(height: 6),
        TextButton(
          onPressed: onClose,
          child: const Text('Keep it active', style: TextStyle(fontFamily: SyType.sans, fontSize: 14, fontWeight: FontWeight.w600, color: Color(0xFFC99B93))),
        ),
      ],
    );
}

class _StoodDown extends StatelessWidget {
  const _StoodDown({required this.onClose});

  final VoidCallback onClose;

  @override
  Widget build(final BuildContext context) => Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Icon(Symbols.check_circle, size: 56, color: Color(0xFF8FBE97), fill: 1),
        const SizedBox(height: 16),
        const Text('Stood down', textAlign: TextAlign.center, style: TextStyle(fontFamily: SyType.serif, fontSize: 26, color: Colors.white)),
        const SizedBox(height: 10),
        const Text(
          'The alert was cancelled — no one was contacted. Take care of yourself.',
          textAlign: TextAlign.center,
          style: TextStyle(fontFamily: SyType.sans, fontSize: 13.5, color: Color(0xFFC99B93), height: 1.55),
        ),
        const SizedBox(height: 28),
        FilledButton(
          style: FilledButton.styleFrom(backgroundColor: const Color(0xFF5E7B60)),
          onPressed: onClose,
          child: const Text('Close'),
        ),
      ],
    );
}

class _DispatchCard extends StatelessWidget {
  const _DispatchCard({required this.place});

  final String place;

  @override
  Widget build(final BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: const Color(0x14FFFFFF), borderRadius: BorderRadius.circular(16)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l10n.sosDispatchEyebrow, style: SyType.overline(size: 11, color: const Color(0xFFE89A8B))),
          const SizedBox(height: 4),
          Text(place, style: const TextStyle(fontFamily: SyType.sans, fontSize: 15, fontWeight: FontWeight.w600, color: Colors.white)),
        ],
      ),
    );
  }
}

class _SosButton extends StatelessWidget {
  const _SosButton({required this.label, required this.icon, required this.onTap, this.muted = false});

  final String label;
  final IconData icon;
  final VoidCallback onTap;
  final bool muted;

  @override
  Widget build(final BuildContext context) => GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 15),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: muted ? const Color(0x1AFFFFFF) : SyColors.red,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 20, color: Colors.white),
            const SizedBox(width: 8),
            Text(label, style: const TextStyle(fontFamily: SyType.sans, fontSize: 15, fontWeight: FontWeight.w700, color: Colors.white)),
          ],
        ),
      ),
    );
}
