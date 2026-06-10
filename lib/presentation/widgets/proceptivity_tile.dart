// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

// Flutter imports:
import 'package:flutter/material.dart';

// Project imports:
import 'package:safeword/models/partner_profile.dart';
import 'package:safeword/models/proceptivity.dart';
import 'package:safeword/presentation/widgets/proceptivity_status_sheet.dart';
import 'package:safeword/service/proceptivity_service.dart';

/// Account-screen tile showing my Green-mode status and the partner's last
/// known one; tapping opens the status selector. Hidden when no partner or
/// no app-level [ProceptivityService] exists.
class ProceptivityTile extends StatelessWidget {
  const ProceptivityTile({required this.partner, this.service, super.key});

  final PartnerProfile? partner;

  /// Injectable for tests; defaults to [ProceptivityService.appInstance].
  final ProceptivityService? service;

  @override
  Widget build(final BuildContext context) {
    final activeService = service ?? ProceptivityService.appInstance;
    final partnerId = partner?.partnerId;
    if (activeService == null || partnerId == null) {
      return const SizedBox.shrink();
    }
    return ValueListenableBuilder<ProceptivityStatus>(
      valueListenable: activeService.myStatus,
      builder: (final context, final mine, _) =>
          ValueListenableBuilder<ProceptivityStatus?>(
            valueListenable: activeService.partnerStatus,
            builder: (final context, final theirs, _) => ListTile(
              leading: CircleAvatar(
                radius: 12,
                backgroundColor: proceptivityColor(mine),
              ),
              title: Text('Feeling: ${mine.displayName}'),
              subtitle: Text(
                theirs == null
                    ? "Partner's status unknown"
                    : 'Partner: ${theirs.displayName}',
              ),
              trailing: const Icon(Icons.arrow_forward_ios, size: 16),
              onTap: () => showProceptivityStatusSheet(
                context,
                service: activeService,
                partnerId: partnerId,
              ),
            ),
          ),
    );
  }
}
