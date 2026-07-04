// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_symbols_icons/symbols.dart';

import 'package:saferyes/core/theme/sy_colors.dart';
import 'package:saferyes/core/widgets/sy_card.dart';
import 'package:saferyes/core/widgets/sy_rows.dart';
import 'package:saferyes/features/profile/cubit/profile_cubit.dart';
import 'package:saferyes/features/profile/cubit/profile_state.dart';
import 'package:saferyes/features/profile/screens/profile_section_scaffold.dart';

/// Preferences — tap a row to cycle its option (spec 04 §6).
class ProfilePreferencesScreen extends StatelessWidget {
  const ProfilePreferencesScreen({super.key});

  @override
  Widget build(final BuildContext context) {
    return BlocBuilder<ProfileCubit, ProfileState>(
      builder: (final BuildContext context, final ProfileState state) {
        final ProfileCubit cubit = context.read<ProfileCubit>();
        return ProfileSectionScaffold(
          title: 'Preferences',
          children: <Widget>[
            SyCard(
              clip: true,
              padding: EdgeInsets.zero,
              child: Column(
                children: <Widget>[
                  _PickerRow(
                    label: 'Language',
                    value: cubit.prefLanguageValue,
                    onTap: cubit.prefLanguageTap,
                  ),
                  const SyRowDivider(insetLeft: 18),
                  _PickerRow(
                    label: 'Coach voice',
                    value: cubit.prefCoachValue,
                    onTap: cubit.prefCoachTap,
                  ),
                ],
              ),
            ),
            SyCard(
              clip: true,
              padding: EdgeInsets.zero,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  const Padding(
                    padding: EdgeInsets.fromLTRB(18, 14, 18, 4),
                    child: SyOverline('Reminders'),
                  ),
                  _PickerRow(
                    label: 'Morning-after check-in',
                    value: cubit.prefMorningAfterTimeValue,
                    onTap: cubit.prefMorningAfterTimeTap,
                  ),
                  const SyRowDivider(insetLeft: 18),
                  _PickerRow(
                    label: 'Drill nudge',
                    value: cubit.prefDrillValue,
                    onTap: cubit.prefDrillTap,
                  ),
                  const SyRowDivider(insetLeft: 18),
                  _PickerRow(
                    label: 'Notification privacy',
                    value: cubit.prefNotificationsValue,
                    onTap: cubit.prefNotificationsTap,
                    valueMaxWidth: 180,
                  ),
                ],
              ),
            ),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 4),
              child: Text(
                'Every Safer Yes notification is worded so it means nothing to '
                'someone glancing at your lock screen.',
                style: TextStyle(
                  fontFamily: 'Albert Sans',
                  fontSize: 11.5,
                  color: SyColors.muted,
                  height: 1.5,
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _PickerRow extends StatelessWidget {
  const _PickerRow({
    required this.label,
    required this.value,
    required this.onTap,
    this.valueMaxWidth,
  });

  final String label;
  final String value;
  final VoidCallback onTap;
  final double? valueMaxWidth;

  @override
  Widget build(final BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
        child: Row(
          children: <Widget>[
            Text(
              label,
              style: const TextStyle(
                fontFamily: 'Albert Sans',
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: SyColors.ink,
              ),
            ),
            const Spacer(),
            Flexible(
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  maxWidth: valueMaxWidth ?? double.infinity,
                ),
                child: Text(
                  value,
                  textAlign: TextAlign.right,
                  style: const TextStyle(
                    fontFamily: 'Albert Sans',
                    fontSize: 13.5,
                    color: SyColors.muted,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 4),
            const Icon(
              Symbols.chevron_right,
              size: 18,
              color: SyColors.mutedLight,
            ),
          ],
        ),
      ),
    );
  }
}
