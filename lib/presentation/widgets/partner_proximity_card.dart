// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

// Flutter imports:
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

// Project imports:
import 'package:safeword/service/proximity_estimator.dart';
import 'package:safeword/service/proximity_service.dart';

/// Account-screen card showing live partner closeness with the proximity
/// opt-in switch.
///
/// Pure presentation: state arrives via [snapshot] and [optedIn]; the
/// switch reports through [onOptInChanged]. Copy is deliberately honest —
/// zones not meters, and "not nearby" is indistinguishable from "their app
/// is closed", so it says exactly that.
class PartnerProximityCard extends StatelessWidget {
  const PartnerProximityCard({
    required this.snapshot,
    required this.optedIn,
    required this.onOptInChanged,
    super.key,
  });

  final ValueListenable<ProximitySnapshot> snapshot;
  final bool optedIn;
  final ValueChanged<bool> onOptInChanged;

  @override
  Widget build(final BuildContext context) => Card(
    elevation: 2,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SwitchListTile(
          secondary: const Icon(Icons.radar),
          title: const Text('Partner proximity'),
          subtitle: const Text(
            'Senses when your phones are near each other. Works while both '
            'of you have Safeword open or running; both partners must turn '
            'this on.',
          ),
          value: optedIn,
          onChanged: onOptInChanged,
        ),
        if (optedIn)
          ValueListenableBuilder<ProximitySnapshot>(
            valueListenable: snapshot,
            builder: (final context, final value, _) => Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              child: Row(
                children: [
                  _SignalBars(bars: value.bars),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      _statusText(value),
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    ),
  );

  static String _statusText(final ProximitySnapshot value) {
    if (value.partnerOptIn == false) {
      return "Partner hasn't enabled proximity yet";
    }
    if (!value.connected) {
      return 'Not nearby — or their app is closed';
    }
    switch (value.zone) {
      case ProximityZone.touching:
        return 'Very close';
      case ProximityZone.sameRoom:
        return 'In the same room';
      case ProximityZone.far:
        return 'Far apart';
      case ProximityZone.outOfRange:
        return 'Connected, signal lost';
    }
  }
}

class _SignalBars extends StatelessWidget {
  const _SignalBars({required this.bars});

  final int bars;

  @override
  Widget build(final BuildContext context) => Semantics(
    label: 'Signal strength $bars of 4',
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 0; i < 4; i++)
          Container(
            width: 5,
            height: 8.0 + i * 5,
            margin: const EdgeInsets.only(right: 2),
            decoration: BoxDecoration(
              color: i < bars
                  ? Theme.of(context).colorScheme.primary
                  : Theme.of(context).colorScheme.outlineVariant,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
      ],
    ),
  );
}
