// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:saferyes/core/theme/sy_colors.dart';
import 'package:saferyes/core/widgets/sy_card.dart';
import 'package:saferyes/core/widgets/sy_rows.dart';
import 'package:saferyes/features/profile/cubit/profile_cubit.dart';
import 'package:saferyes/features/profile/cubit/profile_state.dart';
import 'package:saferyes/features/profile/screens/profile_section_scaffold.dart';

/// Privacy & legal — the optional-consent toggles (spec 04 §5).
class ProfilePrivacyScreen extends StatelessWidget {
  const ProfilePrivacyScreen({super.key});

  @override
  Widget build(final BuildContext context) {
    return BlocBuilder<ProfileCubit, ProfileState>(
      builder: (final BuildContext context, final ProfileState state) {
        final ProfileCubit cubit = context.read<ProfileCubit>();
        return ProfileSectionScaffold(
          title: 'Privacy & legal',
          children: <Widget>[
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              decoration: BoxDecoration(
                color: SyColors.darkGreen2,
                borderRadius: BorderRadius.circular(18),
              ),
              child: const Text.rich(
                TextSpan(
                  children: <InlineSpan>[
                    TextSpan(
                      text: 'The recording rule, in one line: ',
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF8FBE97),
                      ),
                    ),
                    TextSpan(
                      text: 'nothing is ever recorded in any mode — only a '
                          'conflict that goes yellow or red seals a short clip, '
                          'and it auto-deletes in 30 days.',
                    ),
                  ],
                ),
                style: TextStyle(
                  fontFamily: 'Albert Sans',
                  fontSize: 12.5,
                  color: SyColors.darkGreenText,
                  height: 1.6,
                ),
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
                    child: SyOverline('Optional consents'),
                  ),
                  _ToggleRow(
                    title: 'Anonymous research stats',
                    subtitle: 'Counts only — never content, never identities',
                    on: state.researchSharing,
                    onTap: cubit.researchSharingTap,
                  ),
                  const SyRowDivider(insetLeft: 18),
                  _ToggleRow(
                    title: 'Crash reports',
                    subtitle: 'Technical logs only, scrubbed of content',
                    on: state.crashOn,
                    onTap: cubit.crashReportsTap,
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}

class _ToggleRow extends StatelessWidget {
  const _ToggleRow({
    required this.title,
    required this.subtitle,
    required this.on,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final bool on;
  final VoidCallback onTap;

  @override
  Widget build(final BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
        child: Row(
          children: <Widget>[
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    title,
                    style: const TextStyle(
                      fontFamily: 'Albert Sans',
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: SyColors.ink,
                    ),
                  ),
                  const SizedBox(height: 1),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      fontFamily: 'Albert Sans',
                      fontSize: 12,
                      color: SyColors.muted,
                      height: 1.4,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            _SyToggle(on: on),
          ],
        ),
      ),
    );
  }
}

/// Custom track/knob switch matching spec 04 §5 (46×28 track, 24 knob).
class _SyToggle extends StatelessWidget {
  const _SyToggle({required this.on});

  final bool on;

  @override
  Widget build(final BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      width: 46,
      height: 28,
      decoration: BoxDecoration(
        color: on ? SyColors.sage : const Color(0xFFD5D9CF),
        borderRadius: BorderRadius.circular(14),
      ),
      child: AnimatedAlign(
        duration: const Duration(milliseconds: 200),
        alignment: on ? Alignment.centerRight : Alignment.centerLeft,
        child: Container(
          margin: const EdgeInsets.all(2),
          width: 24,
          height: 24,
          decoration: const BoxDecoration(
            color: Colors.white,
            shape: BoxShape.circle,
            boxShadow: <BoxShadow>[
              BoxShadow(
                color: Color(0x33000000),
                offset: Offset(0, 1),
                blurRadius: 3,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
