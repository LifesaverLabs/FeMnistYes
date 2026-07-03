// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'package:flutter/material.dart';

import 'package:saferyes/core/theme/sy_typography.dart';

/// Profile tab (spec 01 §7). This slice renders the header; the account /
/// plan / settings rows are built in later slices.
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(final BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(24, 64, 24, 120),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Profile', style: SyType.screenTitle.copyWith(fontSize: 28)),
        ],
      ),
    );
  }
}
