// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_symbols_icons/symbols.dart';

import 'package:saferyes/core/theme/sy_colors.dart';
import 'package:saferyes/core/widgets/sy_buttons.dart';
import 'package:saferyes/features/profile/cubit/profile_copy.dart';
import 'package:saferyes/features/profile/cubit/profile_cubit.dart';
import 'package:saferyes/features/profile/cubit/profile_state.dart';
import 'package:saferyes/features/profile/screens/profile_section_scaffold.dart';
import 'package:saferyes/l10n/app_localizations.dart';

/// Send feedback — category chips + text, Send gated by category & length,
/// then a sent confirmation (spec 04 §7).
class ProfileFeedbackScreen extends StatelessWidget {
  const ProfileFeedbackScreen({super.key});

  @override
  Widget build(final BuildContext context) => BlocBuilder<ProfileCubit, ProfileState>(
      builder: (final BuildContext context, final ProfileState state) {
        if (state.feedbackSent) {
          return const _SentView();
        }
        return const _ComposeView();
      },
    );
}

class _ComposeView extends StatelessWidget {
  const _ComposeView();

  @override
  Widget build(final BuildContext context) {
    final ProfileCubit cubit = context.read<ProfileCubit>();
    final ProfileState state = context.watch<ProfileCubit>().state;
    return ProfileSectionScaffold(
      title: 'Send feedback',
      children: <Widget>[
        Row(
          children: <Widget>[
            for (final (int i, String category) in kFeedbackCategories.indexed)
              ...<Widget>[
                if (i > 0) const SizedBox(width: 9),
                Expanded(
                  child: _CategoryChip(
                    label: category,
                    selected: state.feedbackCategory == category,
                    onTap: () => cubit.feedbackCategoryTap(category),
                  ),
                ),
              ],
          ],
        ),
        TextField(
          onChanged: cubit.feedbackTextChanged,
          minLines: 3,
          maxLines: 6,
          style: const TextStyle(
            fontFamily: 'Albert Sans',
            fontSize: 14,
            color: SyColors.ink,
          ),
          decoration: InputDecoration(
            hintText: "What's on your mind?",
            hintStyle: const TextStyle(
              fontFamily: 'Albert Sans',
              fontSize: 14,
              color: SyColors.mutedLight,
            ),
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
            filled: true,
            fillColor: SyColors.card,
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: const BorderSide(color: SyColors.divider, width: 1.5),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: const BorderSide(color: SyColors.sage, width: 1.5),
            ),
          ),
        ),
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 2),
          child: Text(
            'Goes to the team with your app version and device model — never '
            'your journal, records, or partner info.',
            style: TextStyle(
              fontFamily: 'Albert Sans',
              fontSize: 11.5,
              color: SyColors.muted,
              height: 1.5,
            ),
          ),
        ),
        SyPrimaryButton(
          label: 'Send',
          onTap: cubit.feedbackSendReady ? cubit.feedbackSend : null,
          radius: 16,
          disabledBackground: SyColors.mutedLight2,
        ),
      ],
    );
  }
}

class _CategoryChip extends StatelessWidget {
  const _CategoryChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(final BuildContext context) => GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 11),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: selected ? SyColors.sage : SyColors.sageTint,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontFamily: 'Albert Sans',
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: selected ? Colors.white : SyColors.sage,
          ),
        ),
      ),
    );
}

class _SentView extends StatelessWidget {
  const _SentView();

  @override
  Widget build(final BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return ProfileSectionScaffold(
      children: <Widget>[
        const SizedBox(height: 40),
        Center(
          child: Container(
            width: 76,
            height: 76,
            decoration: const BoxDecoration(
              color: SyColors.sageTint,
              shape: BoxShape.circle,
            ),
            alignment: Alignment.center,
            child: const Icon(
              Symbols.mark_email_read,
              size: 34,
              color: SyColors.sageDeep,
              fill: 1,
            ),
          ),
        ),
        Center(
          child: Text(
            l10n.kFeedbackSentTitle,
            style: const TextStyle(
              fontFamily: 'Lora',
              fontSize: 24,
              fontWeight: FontWeight.w500,
              color: SyColors.ink,
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14),
          child: Text(
            l10n.kFeedbackSentBody,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontFamily: 'Albert Sans',
              fontSize: 13.5,
              color: SyColors.muted,
              height: 1.55,
            ),
          ),
        ),
        const SizedBox(height: 8),
        SySecondaryButton(
          label: 'Done',
          onTap: () {
            // Mirror the cubit's close contract: clear the feedback form so a
            // later visit starts fresh, then leave the pushed screen.
            context.read<ProfileCubit>().closeScreen();
            Navigator.of(context).maybePop();
          },
          radius: 16,
        ),
      ],
    );
  }
}
