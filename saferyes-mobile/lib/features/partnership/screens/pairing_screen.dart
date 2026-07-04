// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:provider/provider.dart';
import 'package:qr_flutter/qr_flutter.dart';

import 'package:saferyes/core/feature_flags.dart';
import 'package:saferyes/core/theme/sy_colors.dart';
import 'package:saferyes/core/theme/sy_typography.dart';
import 'package:saferyes/data/repositories/paired_partner_repository.dart';
import 'package:saferyes/data/services/pairing/pairing_models.dart';
import 'package:saferyes/data/services/pairing/qr_pairing_service.dart';
import 'package:saferyes/features/identity/cubit/identity_cubit.dart';
import 'package:saferyes/features/partnership/cubit/partnership_cubit.dart';
import 'package:saferyes/features/partnership/cubit/partnership_state.dart';
import 'package:saferyes/features/partnership/screens/match_card_labels.dart';
import 'package:saferyes/features/partnership/screens/qr_scanner_screen.dart';
import 'package:saferyes/features/profile/cubit/profile_cubit.dart';
import 'package:saferyes/l10n/app_localizations.dart';

/// Opens the pairing flow (spec 06 §1). The QR / bump steps are simulated here
/// (real scanning + bump detection are the platform-impl track).
Future<void> showPairing(final BuildContext context) {
  final PartnershipCubit cubit = context.read<PartnershipCubit>();
  cubit.pairOpen();
  return Navigator.of(context).push(
    MaterialPageRoute<void>(builder: (final _) => const PairingFlowScreen()),
  );
}

/// Looks up the injected [QrPairingService], returning null when none is
/// provided (the single-device demo and widget tests), which switches the
/// pairing UI to its simulated affordance.
QrPairingService? _qrServiceOf(final BuildContext context) {
  try {
    return context.read<QrPairingService?>();
  } on ProviderNotFoundException {
    return null;
  }
}

/// Friendly message for a [QrPairingException] surfaced after a scan.
String _scanErrorText(final String code) => switch (code) {
  'stale' => 'That code has expired — ask your partner to show a fresh one.',
  'self_pair' => 'That’s this phone’s own code. Scan your partner’s instead.',
  'bad_version' => 'That code is from a different app version.',
  _ => 'That code couldn’t be read. Try scanning again.',
};

/// The pairing flow surface (named to avoid clashing with the [PairingScreen]
/// enum that drives which step is showing).
class PairingFlowScreen extends StatelessWidget {
  const PairingFlowScreen({super.key});

  @override
  Widget build(final BuildContext context) {
    final PartnershipCubit cubit = context.watch<PartnershipCubit>();
    final AppLocalizations l10n = AppLocalizations.of(context);
    final PairingScreen screen = cubit.state.pairingScreen;

    // Real pairing crypto is injected only on device; the demo/tests run
    // without it and fall back to the simulated affordance.
    final QrPairingService? qrService = _qrServiceOf(context);
    String ownName = '';
    String? ownDobIso;
    if (qrService != null) {
      ownName = context.read<ProfileCubit>().state.accountName;
      ownDobIso = context.read<IdentityCubit>().state.dob;
    }

    void close() {
      cubit.pairClose();
      Navigator.of(context).pop();
    }

    /// Opens the camera, verifies the scanned code, and shows the received
    /// card — or a friendly message if the code can't be trusted.
    Future<void> handleScan() async {
      final QrPairingService service = qrService!;
      final String? raw = await QrScannerScreen.scan(context);
      if (raw == null || !context.mounted) {
        return;
      }
      try {
        final payload = await service.parseQrPayload(raw);
        // Derive + persist the session key (self-pair guarded inside), and
        // capture the returned partner record so its identity + keys can be
        // stored DURABLY — this is what lets the couple link re-establish after
        // an app restart. The partner's Ed25519 signing key rides along from the
        // authenticated payload (the transient PairedPartner doesn't carry it).
        final PairedPartner partner = await service.derivePairing(
          payload,
          ownDeviceId: await service.deviceId(),
        );
        cubit.receiveScannedPairing(
          name: payload.displayName,
          dateOfBirthIso: payload.dateOfBirthIso,
          partnerId: payload.deviceId,
          durablePartner: DurablePairedPartner.fromPairedPartner(
            partner,
            signingPublicKeyBase64: payload.signingKey,
          ),
        );
      } on QrPairingException catch (e) {
        if (context.mounted) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text(_scanErrorText(e.code))));
        }
      }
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
                onTap: screen == PairingScreen.match
                    ? cubit.rejectMatch
                    : close,
                behavior: HitTestBehavior.opaque,
                child: const Align(
                  alignment: Alignment.centerLeft,
                  child: Icon(
                    Symbols.arrow_back,
                    size: 24,
                    color: SyColors.ink,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              switch (screen) {
                PairingScreen.qr => _Qr(
                  service: qrService,
                  displayName: ownName,
                  dateOfBirthIso: ownDobIso,
                  onScan: handleScan,
                  onSimulate: cubit.showReceivedCard,
                ),
                PairingScreen.bump => _Bump(onSimulate: cubit.showReceivedCard),
                PairingScreen.match => _Match(
                  partnerName: cubit.matchPartnerName,
                  partnerInitial: cubit.matchPartnerInitial,
                  attestLine: matchAttestLine(cubit, l10n),
                  legalNote: matchLegalNote(cubit, l10n),
                  canConfirm: cubit.matchCanConfirm,
                  onReject: cubit.rejectMatch,
                  onConfirm: () {
                    final outcome = cubit.confirmMatch(obResume: false);
                    if (outcome != MatchConfirmOutcome.blockedIllegal) {
                      Navigator.of(context).pop();
                    }
                  },
                ),
                _ => _Menu(
                  onQr: cubit.showPairingQr,
                  onBump: cubit.showPairingBump,
                ),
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
  Widget build(final BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Text('Link a phone', style: SyType.screenTitle.copyWith(fontSize: 26)),
      const SizedBox(height: 8),
      Text(
        'Pair with your partner so both phones listen and stay in sync.',
        style: SyType.body.copyWith(height: 1.5),
      ),
      const SizedBox(height: 18),
      _Option(
        icon: Symbols.qr_code_2,
        title: 'Scan a QR code',
        sub: 'Show yours or scan theirs',
        onTap: onQr,
      ),
      // Bump-to-pair is gated behind a compile-time flag (off in releases
      // unless built with --dart-define=SAFERYES_BUMP_PAIRING=true).
      if (FeatureFlags.bumpPairing) ...[
        const SizedBox(height: 10),
        _Option(
          icon: Symbols.contactless,
          title: 'Bump phones together',
          sub: 'Hold the phones back to back',
          onTap: onBump,
        ),
      ],
    ],
  );
}

class _Option extends StatelessWidget {
  const _Option({
    required this.icon,
    required this.title,
    required this.sub,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String sub;
  final VoidCallback onTap;

  @override
  Widget build(final BuildContext context) => GestureDetector(
    onTap: onTap,
    behavior: HitTestBehavior.opaque,
    child: Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: SyColors.card,
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [SyColors.cardShadow],
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: SyColors.sageTint,
              borderRadius: BorderRadius.circular(12),
            ),
            alignment: Alignment.center,
            child: Icon(icon, size: 23, color: SyColors.sage),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontFamily: SyType.sans,
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: SyColors.ink,
                  ),
                ),
                Text(sub, style: SyType.caption),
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

class _Qr extends StatelessWidget {
  const _Qr({
    required this.service,
    required this.displayName,
    required this.dateOfBirthIso,
    required this.onScan,
    required this.onSimulate,
  });

  /// Real pairing crypto, or null in the demo/tests (simulated affordance).
  final QrPairingService? service;
  final String displayName;
  final String? dateOfBirthIso;
  final VoidCallback onScan;
  final VoidCallback onSimulate;

  @override
  Widget build(final BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Text('Scan to pair', style: SyType.screenTitle.copyWith(fontSize: 24)),
      const SizedBox(height: 8),
      Text(
        'Show this to your partner, or scan theirs.',
        style: SyType.body.copyWith(height: 1.5),
      ),
      const SizedBox(height: 20),
      Center(child: _codeCard(context)),
      const SizedBox(height: 24),
      if (service == null)
        FilledButton(
          onPressed: onSimulate,
          child: const Text('Simulate: partner scanned'),
        )
      else
        FilledButton(onPressed: onScan, child: const Text('Scan their code')),
    ],
  );

  Widget _codeCard(final BuildContext context) {
    // Demo/tests: a static placeholder code.
    if (service == null) {
      return _qrBox(QrImageView(data: 'https://get.saferyes.app', size: 200));
    }
    // On device we need the user's own name + attested DOB to mint a signed
    // code. Without a birthday on file yet, they can still scan the partner's.
    final String? dob = dateOfBirthIso;
    if (dob == null) {
      return _qrBox(
        const SizedBox(
          width: 200,
          height: 200,
          child: Center(
            child: Padding(
              padding: EdgeInsets.all(16),
              child: Text(
                'Add your birthday in your profile to show your own code.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: SyType.sans,
                  fontSize: 13,
                  color: SyColors.muted,
                  height: 1.4,
                ),
              ),
            ),
          ),
        ),
      );
    }
    return FutureBuilder<String>(
      future: service!.buildMyQrText(
        displayName: displayName,
        dateOfBirth: DateTime.parse(dob),
      ),
      builder: (final ctx, final snap) {
        if (snap.connectionState != ConnectionState.done) {
          return _qrBox(
            const SizedBox(
              width: 200,
              height: 200,
              child: Center(child: CircularProgressIndicator()),
            ),
          );
        }
        if (snap.hasError || snap.data == null) {
          return _qrBox(
            const SizedBox(
              width: 200,
              height: 200,
              child: Center(
                child: Text('Couldn’t build your code.', style: SyType.caption),
              ),
            ),
          );
        }
        return _qrBox(QrImageView(data: snap.data!, size: 200));
      },
    );
  }

  Widget _qrBox(final Widget child) => Container(
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: SyColors.card,
      borderRadius: BorderRadius.circular(20),
      boxShadow: const [SyColors.cardShadow],
    ),
    child: child,
  );
}

class _Bump extends StatelessWidget {
  const _Bump({required this.onSimulate});

  final VoidCallback onSimulate;

  @override
  Widget build(final BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Text('Bump to pair', style: SyType.screenTitle.copyWith(fontSize: 24)),
      const SizedBox(height: 8),
      Text(
        'Hold the phones back to back and gently bump them together.',
        style: SyType.body.copyWith(height: 1.5),
      ),
      const SizedBox(height: 40),
      const Center(
        child: Icon(
          Symbols.contactless,
          size: 96,
          color: SyColors.sage,
          fill: 1,
        ),
      ),
      const SizedBox(height: 40),
      FilledButton(onPressed: onSimulate, child: const Text('Simulate bump')),
    ],
  );
}

class _Match extends StatelessWidget {
  const _Match({
    required this.partnerName,
    required this.partnerInitial,
    required this.attestLine,
    required this.legalNote,
    required this.canConfirm,
    required this.onReject,
    required this.onConfirm,
  });

  final String partnerName;
  final String partnerInitial;
  final String attestLine;
  final String legalNote;
  final bool canConfirm;
  final VoidCallback onReject;
  final VoidCallback onConfirm;

  @override
  Widget build(final BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'Is this your partner?',
          style: SyType.screenTitle.copyWith(fontSize: 24),
        ),
        const SizedBox(height: 18),
        Center(
          child: Container(
            width: 72,
            height: 72,
            decoration: const BoxDecoration(
              color: SyColors.gold,
              shape: BoxShape.circle,
            ),
            alignment: Alignment.center,
            child: Text(
              partnerInitial,
              style: const TextStyle(
                fontFamily: SyType.sans,
                fontSize: 28,
                fontWeight: FontWeight.w600,
                color: Colors.white,
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),
        Center(
          child: Text(
            partnerName,
            style: SyType.heading.copyWith(fontSize: 19),
          ),
        ),
        const SizedBox(height: 4),
        Center(child: Text(attestLine, style: SyType.caption)),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: SyColors.sageTint,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Text(
            legalNote,
            style: SyType.body.copyWith(fontSize: 13, height: 1.5),
          ),
        ),
        const SizedBox(height: 20),
        FilledButton(
          onPressed: canConfirm ? onConfirm : null,
          child: Text(l10n.kMatchConfirmButton),
        ),
        TextButton(
          onPressed: onReject,
          child: const Text(
            'Not them — go back',
            style: TextStyle(
              fontFamily: SyType.sans,
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: SyColors.muted,
            ),
          ),
        ),
      ],
    );
  }
}
