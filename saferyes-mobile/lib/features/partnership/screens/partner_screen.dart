// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:saferyes/core/theme/sy_typography.dart';
import 'package:saferyes/domain/common.dart';
import 'package:saferyes/features/partnership/cubit/partnership_cubit.dart';

/// Partner tab (spec 01 §4). This slice renders the header; the identity /
/// checklist / bond cards are built in later slices.
class PartnerScreen extends StatelessWidget {
  const PartnerScreen({super.key});

  @override
  Widget build(final BuildContext context) {
    final bool paired = context.watch<PartnershipCubit>().state.paired;
    // Paired shows both members; a real pairing supplies the partner's name.
    final String header = paired ? 'You & ${People.partner.name}' : 'You';
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(24, 64, 24, 120),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [Text(header, style: SyType.screenTitle.copyWith(fontSize: 28))],
      ),
    );
  }
}
