// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

// Flutter imports:
import 'package:flutter/material.dart';

// Project imports:
import 'package:safeword/database/drift_database.dart' hide PartnerDevice;
import 'package:safeword/service/partner_device_repository.dart';

/// Pairing state probed before showing the suggestion: whether any active
/// paired device exists, and the current partner (if one is set) to pass to
/// the pairing screen.
class PairingSuggestionStatus {
  const PairingSuggestionStatus({
    required this.hasActivePairing,
    this.partnerId,
  });

  final bool hasActivePairing;
  final int? partnerId;
}

/// Post-session prompt suggesting Bluetooth pairing after a Blitz Start
/// session (FR-2.6).
///
/// Blitz Start excludes the pairing consent topic, so this card is the
/// mode's path into pairing: shown once at session end when no active
/// pairing exists, dismissible, and never shown when a device is already
/// paired. Other modes render nothing.
class PairingSuggestionCard extends StatefulWidget {
  const PairingSuggestionCard({
    required this.consentMode,
    this.statusProbe,
    super.key,
  });

  /// The mode of the session that just ended; only Blitz Start shows the
  /// suggestion.
  final String consentMode;

  /// Injectable pairing-state probe for tests; defaults to querying the
  /// encrypted database.
  final Future<PairingSuggestionStatus> Function()? statusProbe;

  @override
  State<PairingSuggestionCard> createState() => _PairingSuggestionCardState();
}

class _PairingSuggestionCardState extends State<PairingSuggestionCard> {
  PairingSuggestionStatus? _status;
  bool _dismissed = false;

  @override
  void initState() {
    super.initState();
    if (widget.consentMode == 'Blitz Start') {
      _probeStatus();
    }
  }

  Future<void> _probeStatus() async {
    final status = await (widget.statusProbe ?? _defaultProbe)();
    if (mounted) {
      setState(() => _status = status);
    }
  }

  /// Suppresses the suggestion on any failure: a nag backed by unknown
  /// state is worse than no nag.
  static Future<PairingSuggestionStatus> _defaultProbe() async {
    try {
      final database = await SafewordDatabase.instance;
      final hasPairing = await PartnerDeviceRepository(
        database,
      ).hasAnyActivePairedDevice();
      if (hasPairing) {
        return const PairingSuggestionStatus(hasActivePairing: true);
      }
      final partnerRow = await database
          .customSelect(
            'SELECT partner_id FROM partners '
            'WHERE is_current_partner = 1 LIMIT 1',
          )
          .getSingleOrNull();
      return PairingSuggestionStatus(
        hasActivePairing: false,
        partnerId: partnerRow?.data['partner_id'] as int?,
      );
    } catch (e) {
      debugPrint('Pairing suggestion probe failed: $e');
      return const PairingSuggestionStatus(hasActivePairing: true);
    }
  }

  @override
  Widget build(final BuildContext context) {
    final status = _status;
    if (widget.consentMode != 'Blitz Start' ||
        _dismissed ||
        status == null ||
        status.hasActivePairing) {
      return const SizedBox.shrink();
    }

    return Card(
      elevation: 4,
      color: Theme.of(context).colorScheme.primaryContainer,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Icon(
              Icons.bluetooth,
              size: 32,
              color: Theme.of(context).colorScheme.primary,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    "Make next time safer — pair with your partner's phone",
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  ElevatedButton(
                    onPressed: () => Navigator.of(context).pushNamed(
                      '/pairPartnerDevice',
                      arguments: {'partnerId': status.partnerId},
                    ),
                    child: const Text('Pair Now'),
                  ),
                ],
              ),
            ),
            IconButton(
              icon: const Icon(Icons.close),
              tooltip: 'Dismiss',
              onPressed: () => setState(() => _dismissed = true),
            ),
          ],
        ),
      ),
    );
  }
}
