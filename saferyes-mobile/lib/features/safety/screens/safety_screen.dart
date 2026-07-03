// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'package:flutter/material.dart';

import 'package:saferyes/core/theme/sy_typography.dart';

/// Safety tab (spec 01 §5). This slice renders the header; the safewords /
/// safe-places / emergency cards are built in later slices.
class SafetyScreen extends StatelessWidget {
  const SafetyScreen({super.key});

  @override
  Widget build(final BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(24, 64, 24, 120),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Safety', style: SyType.screenTitle.copyWith(fontSize: 28)),
        ],
      ),
    );
  }
}
