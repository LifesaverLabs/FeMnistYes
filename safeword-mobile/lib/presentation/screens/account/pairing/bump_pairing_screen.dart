// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:safeword/presentation/widgets/base_scaffold.dart';
import 'package:safeword/service/bump_detector.dart';
import 'package:safeword/service/bump_pairing_coordinator.dart';
import 'package:safeword/service/pairing_connection_manager.dart';
import 'package:safeword/service/pairing_session_controller.dart';
import 'package:sensors_plus/sensors_plus.dart';

/// Bump-to-pair ceremony screen (APP-308 FR-3). Only reachable in builds
/// with the BUMP_TO_PAIR flag; pushed from the pairing screen and pops
/// with the paired device id once BOTH users confirm the SAS code — the
/// caller then runs the same registration path as a QR pairing.
class BumpPairingScreen extends StatefulWidget {
  const BumpPairingScreen({this.coordinator, super.key});

  /// Injectable ceremony coordinator for tests; production builds its own
  /// over the live accelerometer and app-wide connection manager.
  final BumpPairingCoordinator? coordinator;

  @override
  State<BumpPairingScreen> createState() => _BumpPairingScreenState();
}

class _BumpPairingScreenState extends State<BumpPairingScreen> {
  late final BumpPairingCoordinator _coordinator;
  late final bool _ownsCoordinator;

  @override
  void initState() {
    super.initState();
    final injected = widget.coordinator;
    _ownsCoordinator = injected == null;
    _coordinator =
        injected ??
        BumpPairingCoordinator(
          detector: BumpDetector(
            samples: userAccelerometerEventStream().map(
              (final e) => (x: e.x, y: e.y, z: e.z),
            ),
          ),
          manager: PairingConnectionManager.instance,
          store: const SecureStoragePairingStore(),
        );
    _coordinator.phase.addListener(_onPhase);
    _coordinator.arm();
  }

  @override
  void dispose() {
    _coordinator.phase.removeListener(_onPhase);
    if (_ownsCoordinator) {
      _coordinator.dispose();
    }
    super.dispose();
  }

  void _onPhase() {
    if (!mounted) {
      return;
    }
    if (_coordinator.phase.value == BumpPairingPhase.paired) {
      // Hand the confirmed pairing back to the pairing screen, which runs
      // the same registration path as a QR pairing.
      Navigator.of(context).pop(_coordinator.pairedDeviceId ?? '');
      return;
    }
    setState(() {});
  }

  @override
  Widget build(final BuildContext context) => BaseScaffold(
    title: 'Bump to Pair',
    canGoBack: true,
    body: Padding(
      padding: const EdgeInsets.all(24),
      child: Center(child: _body(context)),
    ),
  );

  Widget _body(final BuildContext context) {
    final theme = Theme.of(context);
    switch (_coordinator.phase.value) {
      case BumpPairingPhase.idle:
      case BumpPairingPhase.armed:
        return Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.smartphone, size: 96, color: theme.colorScheme.primary),
            const SizedBox(height: 24),
            Text(
              'Bump your phones together!',
              style: theme.textTheme.headlineSmall,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
            const Text(
              'Both of you open this screen, then gently tap your phones '
              'against each other. A little clink of intent. 💕',
              textAlign: TextAlign.center,
            ),
          ],
        );
      case BumpPairingPhase.bumped:
      case BumpPairingPhase.connecting:
        return Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const CircularProgressIndicator(),
            const SizedBox(height: 24),
            Text(
              'Felt the bump — finding your partner…',
              style: theme.textTheme.titleMedium,
              textAlign: TextAlign.center,
            ),
          ],
        );
      case BumpPairingPhase.confirming:
        return Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              'Do your codes match?',
              style: theme.textTheme.headlineSmall,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
            const Text(
              'Compare this code with the one on your partner’s '
              'screen. Matching codes mean it’s really the two of you.',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            Text(
              _coordinator.sasCode.value ?? '',
              style: theme.textTheme.displayMedium?.copyWith(
                letterSpacing: 8,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: () => _coordinator.confirmSas(),
              icon: const Icon(Icons.check_circle),
              label: const Text('They match'),
            ),
            TextButton(
              onPressed: () => _coordinator.declineSas(),
              child: const Text("They don't match"),
            ),
          ],
        );
      case BumpPairingPhase.paired:
        return const Center(child: CircularProgressIndicator());
      case BumpPairingPhase.failed:
        return Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.replay, size: 64, color: theme.colorScheme.secondary),
            const SizedBox(height: 16),
            Text(
              _coordinator.failureCode == 'sas_declined'
                  ? 'No pairing was saved.'
                  : "That bump didn't quite land.",
              style: theme.textTheme.titleMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              _coordinator.failureCode == 'sas_declined'
                  ? 'Mismatched codes mean it’s safer to start over '
                        'together.'
                  : 'Get cozy and give it another gentle tap.',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            OutlinedButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Back to pairing'),
            ),
          ],
        );
    }
  }
}
