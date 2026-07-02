// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

// Dart imports:
import 'dart:async';

// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:intl/intl.dart';

// Project imports:
import 'package:safeword/database/drift_database.dart' hide PartnerDevice;
import 'package:safeword/models/consent_topic_config.dart';
import 'package:safeword/models/partner_device.dart';
import 'package:safeword/presentation/screens/account/pairing/bump_pairing_screen.dart';
import 'package:safeword/presentation/widgets/base_scaffold.dart';
import 'package:safeword/presentation/widgets/bluetooth_pairing.dart';
import 'package:safeword/presentation/widgets/division_disclosure_dialog.dart';
import 'package:safeword/presentation/widgets/proceptivity_status_sheet.dart';
import 'package:safeword/presentation/widgets/proximity_intro_card.dart';
import 'package:safeword/service/division_sync_service.dart';
import 'package:safeword/service/pairing_connection_manager.dart';
import 'package:safeword/service/pairing_session_controller.dart';
import 'package:safeword/service/partner_device_repository.dart';
import 'package:safeword/service/proceptivity_service.dart';
import 'package:safeword/service/secure_config.dart';
import 'package:safeword/service/unpair_notice_service.dart';

/// Full-screen Bluetooth partner pairing, reachable from the Set-up Consent
/// topic card and the Partner & Account screen (route `/pairPartnerDevice`).
///
/// Pairing requires an existing partner profile. The screen resolves the
/// active partner itself when launched without [partnerId] — and re-checks
/// after the Add Partner flow returns — so a freshly created partner is
/// picked up without re-entering the screen.
///
/// On a successful handshake the paired device is registered in the
/// encrypted `partner_devices` table and the partner's verification is
/// raised to standard; forgetting the device deactivates the registration
/// and reverts pairing-derived verification.
class PartnerDevicePairingScreen extends StatefulWidget {
  const PartnerDevicePairingScreen({
    this.partnerId,
    this.currentConfig,
    this.fromConsentSetup = false,
    this.controller,
    this.repository,
    this.bluetoothReadyOverride,
    this.divisionSync,
    this.unpairNotice,
    super.key,
  });

  /// Consent topic id this screen completes when launched from Set-up
  /// Consent (FR-2.1).
  static const String topicIdentifier = 'partner_device_pairing';

  /// Score contribution of an active verified pairing (FR-2.2).
  static const int topicScoreContribution = 10;

  /// A pairing older than this surfaces in topics needing refresh (FR-2.3).
  static const int topicRefreshIntervalDays = 90;

  /// Builds the screen from `/pairPartnerDevice` route arguments
  /// (`partnerId`, optional `currentConfig`/`fromConsentSetup`).
  static Widget fromRoute(final BuildContext context) {
    final args =
        ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
    return PartnerDevicePairingScreen(
      partnerId: args?['partnerId'] as int?,
      currentConfig: args?['currentConfig'] as ConsentTopicConfig?,
      fromConsentSetup: args?['fromConsentSetup'] as bool? ?? false,
    );
  }

  /// The partner this device pairing belongs to; when null the screen
  /// looks up the current partner itself.
  final int? partnerId;

  /// Existing consent topic configuration when opened from Set-up Consent
  /// (used by the scoring integration phase).
  final ConsentTopicConfig? currentConfig;

  /// When true (Set-up Consent launch) the screen pops a
  /// [ConsentTopicConfig] once pairing completes (FR-1.2); the Account
  /// flow leaves the screen up for messaging and forget actions.
  final bool fromConsentSetup;

  /// Injectable session controller for tests.
  final PairingSessionController? controller;

  /// Injectable repository for tests; defaults to one backed by the
  /// encrypted app database.
  final PartnerDeviceRepository? repository;

  /// Test seam passed through to [BluetoothPairingWidget].
  final Future<bool> Function()? bluetoothReadyOverride;

  /// Injectable division-sync service for tests; defaults to the
  /// app-wide instance.
  final DivisionSyncService? divisionSync;

  /// Injectable cheating-aware unpair service for tests (APP-308);
  /// defaults to the app-wide instance (null in un-flagged builds).
  final UnpairNoticeService? unpairNotice;

  @override
  State<PartnerDevicePairingScreen> createState() =>
      _PartnerDevicePairingScreenState();
}

class _PartnerDevicePairingScreenState
    extends State<PartnerDevicePairingScreen> {
  int? _partnerId;

  /// Topic result built on a successful consent-setup pairing; rendered as
  /// an explicit return button when the auto-pop could not run (e.g. a
  /// dialog was on top of this screen at completion).
  ConsentTopicConfig? _completedConfig;

  /// Set on a successful pairing so the one-time feature intro renders
  /// right at the moment the features became available.
  bool _justPaired = false;

  /// The partner's disclosed recent unpair (APP-308 FR-5), when within
  /// the 7-day window; renders the "Something to know" card.
  DateTime? _partnerRecentUnpair;

  DivisionSyncService? get _divisionSync =>
      widget.divisionSync ?? DivisionSyncService.appInstance;

  UnpairNoticeService? get _unpairNotice =>
      widget.unpairNotice ?? UnpairNoticeService.appInstance;

  @override
  void initState() {
    super.initState();
    _divisionSync?.disclosure.addListener(_onDisclosure);
    _unpairNotice?.partnerRecentUnpair.addListener(_onRecentUnpair);
    _partnerId = widget.partnerId;
    if (_partnerId == null) {
      _resolveCurrentPartner();
    }
  }

  @override
  void dispose() {
    _divisionSync?.disclosure.removeListener(_onDisclosure);
    _unpairNotice?.partnerRecentUnpair.removeListener(_onRecentUnpair);
    super.dispose();
  }

  void _onRecentUnpair() {
    final at = _unpairNotice?.partnerRecentUnpair.value;
    if (mounted && at != null) {
      setState(() => _partnerRecentUnpair = at);
    }
  }

  /// Pops the disclosure moment when the partner's division arrives over
  /// the sealed channel (PRD FR-2.2).
  void _onDisclosure() {
    final disclosure = _divisionSync?.disclosure.value;
    if (disclosure == null || !mounted) {
      return;
    }
    DivisionDisclosureDialog.show(context, disclosure);
    _divisionSync?.acknowledgeDisclosure();
  }

  Future<PartnerDeviceRepository> _resolveRepository() async =>
      widget.repository ??
      PartnerDeviceRepository(await SafewordDatabase.instance);

  /// Looks up the active partner when none was passed in; called again
  /// after the Add Partner flow returns.
  Future<void> _resolveCurrentPartner() async {
    try {
      final repo = await _resolveRepository();
      final resolved = await repo.currentPartnerId();
      if (mounted && resolved != null) {
        setState(() => _partnerId = resolved);
      }
    } catch (e) {
      debugPrint('Could not resolve current partner: $e');
    }
  }

  Future<void> _handlePaired(final String? pairedDeviceId) async {
    final activePartnerId = _partnerId;
    if (activePartnerId == null) {
      return;
    }
    final PartnerDevice device;
    try {
      final repo = await _resolveRepository();
      device = await repo.registerPairedDevice(
        partnerId: activePartnerId,
        deviceIdentifier: pairedDeviceId ?? '',
      );
      await repo.upgradeVerificationForPairing(partnerId: activePartnerId);
      // Proximity calibration: during the QR ceremony the phones are
      // inches apart, so the discovery RSSI anchors the closeness zones.
      final controller =
          widget.controller ?? PairingConnectionManager.instance.controller;
      final calibrationRssi = controller.lastDiscoveryRssi;
      if (calibrationRssi != null) {
        await repo.setReferenceRssi(
          partnerId: activePartnerId,
          rssi: calibrationRssi,
        );
      }
    } catch (e) {
      debugPrint('Failed to register paired device: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Could not save the pairing: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
      return;
    }
    if (mounted) {
      setState(() => _justPaired = true);
    }
    // Share my experience division over the now-sealed channel; the
    // partner's reply raises the disclosure moment (APP-307 FR-2.2).
    unawaited(_divisionSync?.shareMyDivision() ?? Future<void>.value());
    // Cheating-aware honesty exchange (APP-308 FR-5): listen for their
    // disclosure and send mine — my raw last-unpair timestamp or an
    // honest null. No-ops in un-flagged builds (appInstance is null).
    final unpairNotice = _unpairNotice;
    if (unpairNotice != null) {
      unawaited(() async {
        await unpairNotice.start(partnerId: activePartnerId);
        await unpairNotice.shareDisclosure();
      }());
    }
    if (!widget.fromConsentSetup || !mounted) {
      return;
    }
    final config = _buildTopicConfig(device);
    final route = ModalRoute.of(context);
    if (route != null && route.isCurrent) {
      Navigator.of(context).pop(config);
    } else {
      // Something else is on top right now; offer an explicit way back.
      setState(() => _completedConfig = config);
    }
  }

  /// Builds the Set-up Consent topic result for a completed pairing
  /// (data flow 5.2: +10 score, 90-day refresh, device summary).
  ConsentTopicConfig _buildTopicConfig(final PartnerDevice device) {
    final now = DateTime.now();
    final label =
        device.deviceName ??
        (device.deviceIdentifier.isEmpty
            ? "your partner's phone"
            : device.deviceIdentifier);
    return ConsentTopicConfig(
      topicId: PartnerDevicePairingScreen.topicIdentifier,
      partnerId: device.partnerId,
      configData: {
        'deviceIdentifier': device.deviceIdentifier,
        'pairedAt': now.toIso8601String(),
      },
      summary: 'Paired with $label on ${DateFormat('MMM d, yyyy').format(now)}',
      completedAt: now,
      scoreContribution: PartnerDevicePairingScreen.topicScoreContribution,
      refreshIntervalDays: PartnerDevicePairingScreen.topicRefreshIntervalDays,
      version: widget.currentConfig?.version ?? 1,
      createdAt: widget.currentConfig?.createdAt ?? now,
      updatedAt: now,
    );
  }

  Future<void> _handleForgotten() async {
    final activePartnerId = _partnerId;
    if (activePartnerId == null) {
      return;
    }
    try {
      final repo = await _resolveRepository();
      await repo.deactivatePairedDevice(partnerId: activePartnerId);
      await repo.revertPairingVerification(partnerId: activePartnerId);
    } catch (e) {
      debugPrint('Failed to deactivate paired device: $e');
    }
  }

  /// Pushes the bump ceremony (APP-308); a popped device id means both
  /// users confirmed the SAS code, so it registers exactly like a QR
  /// pairing.
  Future<void> _openBumpPairing() async {
    final pairedDeviceId = await Navigator.of(context).push<String>(
      MaterialPageRoute<String>(
        builder: (final _) => const BumpPairingScreen(),
      ),
    );
    if (pairedDeviceId != null) {
      await _handlePaired(pairedDeviceId);
    }
  }

  Future<void> _openAddPartner() async {
    await Navigator.pushNamed(context, '/partnerProfile');
    // Pick up a partner created while we were away.
    await _resolveCurrentPartner();
  }

  /// "Set my status" action for the post-pairing intro; null (button
  /// hidden) when the Green-mode service is unavailable (tests,
  /// onboarding).
  VoidCallback? _openStatusSheet() {
    final proceptivity = ProceptivityService.appInstance;
    final activePartnerId = _partnerId;
    if (proceptivity == null || activePartnerId == null) {
      return null;
    }
    return () => showProceptivityStatusSheet(
      context,
      service: proceptivity,
      partnerId: activePartnerId,
    );
  }

  @override
  Widget build(final BuildContext context) => BaseScaffold(
    title: 'Pair Partner Device',
    canGoBack: true,
    body: _partnerId == null
        ? _buildPartnerRequired(context)
        : SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (_completedConfig != null) ...[
                  ElevatedButton.icon(
                    onPressed: () =>
                        Navigator.of(context).pop(_completedConfig),
                    icon: const Icon(Icons.check_circle),
                    label: const Text('Return to Consent Set-up'),
                  ),
                  const SizedBox(height: 16),
                ],
                if (_partnerRecentUnpair != null) ...[
                  _RecentUnpairCard(unpairAt: _partnerRecentUnpair!),
                  const SizedBox(height: 16),
                ],
                if (_justPaired) ...[
                  ProximityIntroCard(onSetStatus: _openStatusSheet()),
                  const SizedBox(height: 16),
                ],
                BluetoothPairingWidget(
                  controller: widget.controller,
                  bluetoothReadyOverride: widget.bluetoothReadyOverride,
                  onPaired: _handlePaired,
                  onForgotten: _handleForgotten,
                ),
                // Bump-to-pair entry (APP-308): compiled out of builds
                // without the BUMP_TO_PAIR define.
                if (SecureConfig.bumpToPairEnabled) ...[
                  const SizedBox(height: 16),
                  OutlinedButton.icon(
                    onPressed: _openBumpPairing,
                    icon: const Icon(Icons.smartphone),
                    label: const Text('Or bump phones to pair ✨'),
                  ),
                ],
              ],
            ),
          ),
  );

  Widget _buildPartnerRequired(final BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.person_add, size: 64, color: Colors.grey),
          const SizedBox(height: 16),
          Text(
            'Add a partner first',
            style: Theme.of(context).textTheme.titleLarge,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          const Text(
            'Device pairing links your partner’s phone to their profile. '
            'Add a partner before pairing.',
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 24),
          ElevatedButton.icon(
            onPressed: _openAddPartner,
            icon: const Icon(Icons.person_add),
            label: const Text('Add Partner'),
          ),
        ],
      ),
    ),
  );
}

/// "Something to know" card (APP-308 FR-5): shown when the partner's
/// pairing-time disclosure says a previous pairing ended within the last
/// week. Honest and warm, never shaming — every fresh start deserves an
/// honest one.
class _RecentUnpairCard extends StatelessWidget {
  const _RecentUnpairCard({required this.unpairAt});

  final DateTime unpairAt;

  String get _when {
    final days = DateTime.now().difference(unpairAt).inDays;
    if (days <= 0) {
      return 'earlier today';
    }
    return days == 1 ? 'yesterday' : '$days days ago';
  }

  @override
  Widget build(final BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      color: theme.colorScheme.tertiaryContainer.withValues(alpha: 0.35),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.favorite_border, color: theme.colorScheme.tertiary),
                const SizedBox(width: 8),
                Text('Something to know', style: theme.textTheme.titleMedium),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              'Your partner ended a previous Safeword pairing $_when. '
              "They're being open with you about it — every fresh start "
              'deserves an honest one.',
            ),
          ],
        ),
      ),
    );
  }
}
