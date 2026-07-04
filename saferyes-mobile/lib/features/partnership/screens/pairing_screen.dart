// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:qr_flutter/qr_flutter.dart';

import 'package:saferyes/core/feature_flags.dart';
import 'package:saferyes/core/theme/sy_colors.dart';
import 'package:saferyes/core/theme/sy_typography.dart';
import 'package:saferyes/domain/common.dart';
import 'package:saferyes/features/partnership/cubit/partnership_copy.dart';
import 'package:saferyes/features/partnership/cubit/partnership_cubit.dart';
import 'package:saferyes/features/partnership/cubit/partnership_state.dart';

/// Opens the pairing flow (spec 06 §1). The QR / bump steps are simulated here
/// (real scanning + bump detection are the platform-impl track).
Future<void> showPairing(final BuildContext context) {
  final PartnershipCubit cubit = context.read<PartnershipCubit>();
  cubit.pairOpen();
  return Navigator.of(context).push(
    MaterialPageRoute<void>(builder: (final _) => const PairingFlowScreen()),
  );
}

/// The pairing flow surface (named to avoid clashing with the [PairingScreen]
/// enum that drives which step is showing).
class PairingFlowScreen extends StatelessWidget {
  const PairingFlowScreen({super.key});

  @override
  Widget build(final BuildContext context) {
    final PartnershipCubit cubit = context.watch<PartnershipCubit>();
    final PairingScreen screen = cubit.state.pairingScreen;

    void close() {
      cubit.pairClose();
      Navigator.of(context).pop();
    }

    return Scaffold(
      backgroundColor: SyColors.canvas,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 16, 24, 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              GestureDetector(
                onTap: screen == PairingScreen.match ? cubit.rejectMatch : close,
                behavior: HitTestBehavior.opaque,
                child: const Align(
                  alignment: Alignment.centerLeft,
                  child: Icon(Symbols.arrow_back, size: 24, color: SyColors.ink),
                ),
              ),
              const SizedBox(height: 12),
              switch (screen) {
                PairingScreen.qr => _Qr(onSimulate: cubit.showReceivedCard),
                PairingScreen.bump => _Bump(onSimulate: cubit.showReceivedCard),
                PairingScreen.match => _Match(
                  attestLine: cubit.partnerAttestLineText,
                  legalNote: cubit.matchLegalNote,
                  canConfirm: cubit.matchCanConfirm,
                  onReject: cubit.rejectMatch,
                  onConfirm: () {
                    final outcome = cubit.confirmMatch(obResume: false);
                    if (outcome != MatchConfirmOutcome.blockedIllegal) {
                      Navigator.of(context).pop();
                    }
                  },
                ),
                _ => _Menu(onQr: cubit.showPairingQr, onBump: cubit.showPairingBump),
              },
            ],
          ),
        ),
      ),
    );
  }
}

class _Menu extends StatelessWidget {
  const _Menu({required this.onQr, required this.onBump});

  final VoidCallback onQr;
  final VoidCallback onBump;

  @override
  Widget build(final BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('Link a phone', style: SyType.screenTitle.copyWith(fontSize: 26)),
        const SizedBox(height: 8),
        Text(
          'Pair with your partner so both phones listen and stay in sync.',
          style: SyType.body.copyWith(height: 1.5),
        ),
        const SizedBox(height: 18),
        _Option(icon: Symbols.qr_code_2, title: 'Scan a QR code', sub: 'Show yours or scan theirs', onTap: onQr),
        // Bump-to-pair is gated behind a compile-time flag (off in releases
        // unless built with --dart-define=SAFERYES_BUMP_PAIRING=true).
        if (FeatureFlags.bumpPairing) ...[
          const SizedBox(height: 10),
          _Option(icon: Symbols.contactless, title: 'Bump phones together', sub: 'Hold the phones back to back', onTap: onBump),
        ],
      ],
    );
  }
}

class _Option extends StatelessWidget {
  const _Option({required this.icon, required this.title, required this.sub, required this.onTap});

  final IconData icon;
  final String title;
  final String sub;
  final VoidCallback onTap;

  @override
  Widget build(final BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(color: SyColors.card, borderRadius: BorderRadius.circular(16), boxShadow: const [SyColors.cardShadow]),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(color: SyColors.sageTint, borderRadius: BorderRadius.circular(12)),
              alignment: Alignment.center,
              child: Icon(icon, size: 23, color: SyColors.sage),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: const TextStyle(fontFamily: SyType.sans, fontSize: 15, fontWeight: FontWeight.w600, color: SyColors.ink)),
                  Text(sub, style: SyType.caption),
                ],
              ),
            ),
            const Icon(Symbols.chevron_right, size: 20, color: SyColors.mutedLight),
          ],
        ),
      ),
    );
  }
}

class _Qr extends StatelessWidget {
  const _Qr({required this.onSimulate});

  final VoidCallback onSimulate;

  @override
  Widget build(final BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('Scan to pair', style: SyType.screenTitle.copyWith(fontSize: 24)),
        const SizedBox(height: 8),
        Text('Show this to your partner, or scan theirs.', style: SyType.body.copyWith(height: 1.5)),
        const SizedBox(height: 20),
        Center(
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(color: SyColors.card, borderRadius: BorderRadius.circular(20), boxShadow: const [SyColors.cardShadow]),
            child: QrImageView(data: 'https://get.saferyes.app', size: 200),
          ),
        ),
        const SizedBox(height: 24),
        FilledButton(onPressed: onSimulate, child: const Text('Simulate: partner scanned')),
      ],
    );
  }
}

class _Bump extends StatelessWidget {
  const _Bump({required this.onSimulate});

  final VoidCallback onSimulate;

  @override
  Widget build(final BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('Bump to pair', style: SyType.screenTitle.copyWith(fontSize: 24)),
        const SizedBox(height: 8),
        Text('Hold the phones back to back and gently bump them together.', style: SyType.body.copyWith(height: 1.5)),
        const SizedBox(height: 40),
        const Center(child: Icon(Symbols.contactless, size: 96, color: SyColors.sage, fill: 1)),
        const SizedBox(height: 40),
        FilledButton(onPressed: onSimulate, child: const Text('Simulate bump')),
      ],
    );
  }
}

class _Match extends StatelessWidget {
  const _Match({
    required this.attestLine,
    required this.legalNote,
    required this.canConfirm,
    required this.onReject,
    required this.onConfirm,
  });

  final String attestLine;
  final String legalNote;
  final bool canConfirm;
  final VoidCallback onReject;
  final VoidCallback onConfirm;

  @override
  Widget build(final BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('Is this your partner?', style: SyType.screenTitle.copyWith(fontSize: 24)),
        const SizedBox(height: 18),
        Center(
          child: Container(
            width: 72,
            height: 72,
            decoration: const BoxDecoration(color: SyColors.gold, shape: BoxShape.circle),
            alignment: Alignment.center,
            child: Text(People.partner.initial, style: const TextStyle(fontFamily: SyType.sans, fontSize: 28, fontWeight: FontWeight.w600, color: Colors.white)),
          ),
        ),
        const SizedBox(height: 12),
        Center(child: Text(People.partner.name, style: SyType.heading.copyWith(fontSize: 19))),
        const SizedBox(height: 4),
        Center(child: Text(attestLine, style: SyType.caption)),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(color: SyColors.sageTint, borderRadius: BorderRadius.circular(14)),
          child: Text(legalNote, style: SyType.body.copyWith(fontSize: 13, height: 1.5)),
        ),
        const SizedBox(height: 20),
        FilledButton(
          onPressed: canConfirm ? onConfirm : null,
          child: const Text(kMatchConfirmButton),
        ),
        TextButton(
          onPressed: onReject,
          child: const Text(
            'Not them — go back',
            style: TextStyle(fontFamily: SyType.sans, fontSize: 13, fontWeight: FontWeight.w600, color: SyColors.muted),
          ),
        ),
      ],
    );
  }
}
