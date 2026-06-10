// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

// Flutter imports:
import 'package:flutter/material.dart';

// Project imports:
import 'package:safeword/models/partner_profile.dart';
import 'package:safeword/models/proceptivity.dart';
import 'package:safeword/presentation/widgets/proceptivity_status_sheet.dart';
import 'package:safeword/service/proceptivity_service.dart';

/// Compact relative age for a partner-status timestamp: a stale Green must
/// never read as a current one, so the age is always rendered next to it.
String proceptivityRelativeAge(final DateTime at, final DateTime now) {
  final elapsed = now.difference(at);
  if (elapsed < const Duration(minutes: 1)) {
    return 'just now';
  }
  if (elapsed < const Duration(hours: 1)) {
    return '${elapsed.inMinutes}m ago';
  }
  if (elapsed < const Duration(hours: 24)) {
    return '${elapsed.inHours}h ago';
  }
  return '${elapsed.inDays}d ago';
}

/// "Until" label for a manual expiry: time-of-day when it falls today,
/// weekday-qualified otherwise.
String proceptivityUntilLabel(final DateTime until, final DateTime now) {
  final hour12 = until.hour % 12 == 0 ? 12 : until.hour % 12;
  final minute = until.minute.toString().padLeft(2, '0');
  final period = until.hour < 12 ? 'AM' : 'PM';
  final time = '$hour12:$minute $period';
  final sameDay =
      until.year == now.year &&
      until.month == now.month &&
      until.day == now.day;
  if (sameDay) {
    return 'until $time';
  }
  const weekdays = [
    'Monday',
    'Tuesday',
    'Wednesday',
    'Thursday',
    'Friday',
    'Saturday',
    'Sunday',
  ];
  final tomorrow = DateTime(now.year, now.month, now.day + 1);
  final sameTomorrow =
      until.year == tomorrow.year &&
      until.month == tomorrow.month &&
      until.day == tomorrow.day;
  final day = sameTomorrow ? 'tomorrow' : weekdays[until.weekday - 1];
  return 'until $day $time';
}

/// Account-screen tile showing my Green-mode status (with how it is being
/// produced: manual expiry or weekly schedule) and the partner's last known
/// one with its age; tapping opens the status selector. Hidden when no
/// partner or no app-level [ProceptivityService] exists.
class ProceptivityTile extends StatelessWidget {
  const ProceptivityTile({
    required this.partner,
    this.service,
    this.clock,
    super.key,
  });

  final PartnerProfile? partner;

  /// Injectable for tests; defaults to [ProceptivityService.appInstance].
  final ProceptivityService? service;

  /// Injectable for tests; defaults to [DateTime.now].
  final DateTime Function()? clock;

  String _myContextLine(
    final ({ProceptivityMode mode, DateTime? manualUntil}) context,
    final DateTime now,
  ) {
    if (context.mode == ProceptivityMode.schedule) {
      return 'Following your weekly schedule';
    }
    final until = context.manualUntil;
    if (until == null) {
      return 'Set manually, until changed';
    }
    return 'Set manually, ${proceptivityUntilLabel(until, now)}';
  }

  String _partnerLine(
    final ProceptivityStatus? status,
    final DateTime? at,
    final DateTime now,
  ) {
    if (status == null) {
      // Never heard a status: indistinguishable between "never set one"
      // and "sharing is off on their side" — say so, with the remedy.
      final name = partner?.displayName ?? 'your partner';
      return "$name's status unknown — ask them to set one and turn on "
          'sharing';
    }
    if (at == null) {
      return 'Partner: ${status.displayName}';
    }
    return 'Partner: ${status.displayName} · '
        '${proceptivityRelativeAge(at, now)}';
  }

  @override
  Widget build(final BuildContext context) {
    final activeService = service ?? ProceptivityService.appInstance;
    final partnerId = partner?.partnerId;
    if (activeService == null || partnerId == null) {
      return const SizedBox.shrink();
    }
    final now = (clock ?? DateTime.now)();
    return ValueListenableBuilder<ProceptivityStatus>(
      valueListenable: activeService.myStatus,
      builder: (final context, final mine, _) =>
          ValueListenableBuilder<
            ({ProceptivityMode mode, DateTime? manualUntil})
          >(
            valueListenable: activeService.myStatusContext,
            builder: (final context, final myContext, _) =>
                ValueListenableBuilder<ProceptivityStatus?>(
                  valueListenable: activeService.partnerStatus,
                  builder: (final context, final theirs, _) =>
                      ValueListenableBuilder<DateTime?>(
                        valueListenable: activeService.partnerStatusAt,
                        builder: (final context, final theirsAt, _) => ListTile(
                          leading: CircleAvatar(
                            radius: 12,
                            backgroundColor: proceptivityColor(mine),
                          ),
                          title: Text('Feeling: ${mine.displayName}'),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(_myContextLine(myContext, now)),
                              Text(_partnerLine(theirs, theirsAt, now)),
                            ],
                          ),
                          isThreeLine: true,
                          trailing: const Icon(
                            Icons.arrow_forward_ios,
                            size: 16,
                          ),
                          onTap: () => showProceptivityStatusSheet(
                            context,
                            service: activeService,
                            partnerId: partnerId,
                            partnerName: partner?.displayName,
                          ),
                        ),
                      ),
                ),
          ),
    );
  }
}
