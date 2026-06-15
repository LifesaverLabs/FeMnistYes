// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

// Flutter imports:
import 'package:flutter/material.dart';

// Project imports:
import 'package:safeword/database/drift_database.dart' hide PartnerDevice;
import 'package:safeword/models/partner_profile.dart';
import 'package:safeword/presentation/widgets/partner_proximity_card.dart';
import 'package:safeword/presentation/widgets/proceptivity_status_sheet.dart';
import 'package:safeword/presentation/widgets/proximity_intro_card.dart';
import 'package:safeword/service/partner_device_repository.dart';
import 'package:safeword/service/proceptivity_service.dart';
import 'package:safeword/service/proximity_service.dart';

/// Account-screen wrapper that renders [PartnerProximityCard] when there is
/// a partner with a paired device and the app-level [ProximityService]
/// exists; hidden otherwise.
class PartnerProximitySection extends StatefulWidget {
  const PartnerProximitySection({
    required this.partner,
    this.service,
    this.repository,
    super.key,
  });

  /// The active partner, or null when none exists.
  final PartnerProfile? partner;

  /// Injectable for tests; defaults to [ProximityService.appInstance].
  final ProximityService? service;

  /// Injectable for tests; required when [service] is injected.
  final PartnerDeviceRepository? repository;

  @override
  State<PartnerProximitySection> createState() =>
      _PartnerProximitySectionState();
}

class _PartnerProximitySectionState extends State<PartnerProximitySection> {
  bool? _optedIn;
  bool _hasPairedDevice = false;

  ProximityService? get _service =>
      widget.service ?? ProximityService.appInstance;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void didUpdateWidget(final PartnerProximitySection oldWidget) {
    super.didUpdateWidget(oldWidget);
    // The host reloads its partner cubit after pairing-screen visits; a
    // fresh partner instance means the paired device or opt-in may have
    // changed underneath us (e.g. forget-device must hide this card).
    if (!identical(oldWidget.partner, widget.partner)) {
      _load();
    }
  }

  Future<void> _load() async {
    final partnerId = widget.partner?.partnerId;
    final repository = widget.repository ?? await _defaultRepository();
    if (partnerId == null || repository == null) {
      return;
    }
    final device = await repository.activePairedDevice(partnerId: partnerId);
    final optedIn = await repository.proximityOptIn(partnerId: partnerId);
    if (mounted) {
      setState(() {
        _hasPairedDevice = device != null;
        _optedIn = optedIn;
      });
    }
  }

  Future<PartnerDeviceRepository?> _defaultRepository() async {
    try {
      return PartnerDeviceRepository(await SafewordDatabase.instance);
    } catch (e) {
      debugPrint('Proximity section could not open the database: $e');
      return null;
    }
  }

  Future<void> _onOptInChanged(final bool enabled) async {
    final service = _service;
    if (service == null) {
      return;
    }
    setState(() => _optedIn = enabled);
    await service.setOptIn(enabled: enabled);
  }

  @override
  Widget build(final BuildContext context) {
    final service = _service;
    final optedIn = _optedIn;
    final partner = widget.partner;
    if (partner == null ||
        service == null ||
        optedIn == null ||
        !_hasPairedDevice) {
      return const SizedBox.shrink();
    }
    final proceptivity = ProceptivityService.appInstance;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Catch-up discoverability for couples who paired before the
        // proximity features existed; one-time, shared with the
        // post-pairing prompt.
        ProximityIntroCard(
          partnerName: partner.displayName,
          onSetStatus: proceptivity == null
              ? null
              : () => showProceptivityStatusSheet(
                  context,
                  service: proceptivity,
                  partnerId: partner.partnerId,
                  partnerName: partner.displayName,
                ),
        ),
        PartnerProximityCard(
          snapshot: service.snapshot,
          optedIn: optedIn,
          onOptInChanged: _onOptInChanged,
        ),
      ],
    );
  }
}
