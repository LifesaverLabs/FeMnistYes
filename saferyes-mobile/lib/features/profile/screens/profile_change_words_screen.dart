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

/// Change the safewords (spec 05 §7, spec 07 §4.18). Three-step: edit the
/// stop / slow words (each must be null-or-length>1 to send), then the
/// mandatory live speak-check — each NEW word must be heard by the ASR and
/// attributed to this user before it takes effect — then a "sent to partner"
/// confirmation that can jump straight into practice.
class ProfileChangeWordsScreen extends StatelessWidget {
  const ProfileChangeWordsScreen({super.key});

  @override
  Widget build(final BuildContext context) =>
      BlocBuilder<ProfileCubit, ProfileState>(
        builder: (final BuildContext context, final ProfileState state) =>
            switch (state.changeWordsStep) {
              ChangeWordsStep.saved => const _SavedView(),
              ChangeWordsStep.check => const _CheckView(),
              ChangeWordsStep.none ||
              ChangeWordsStep.edit => const _EditView(),
            },
      );
}

/// The mandatory speak-check over the NEW words: yellow first, then red;
/// a failed word goes back to editing instead of taking effect unproven.
class _CheckView extends StatelessWidget {
  const _CheckView();

  @override
  Widget build(final BuildContext context) {
    final ProfileCubit cubit = context.watch<ProfileCubit>();
    final ProfileState state = cubit.state;
    final bool failed = state.changeWordsCheckOutcome != null;
    final int passed = cubit.changeWordsCheckPassedCount;
    return ProfileSectionScaffold(
      backLabel: 'Safety',
      title: kChangeWordsCheckTitle,
      children: <Widget>[
        const Text(
          kChangeWordsCheckBody,
          style: TextStyle(
            fontFamily: 'Albert Sans',
            fontSize: 13,
            color: SyColors.muted,
            height: 1.55,
          ),
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            for (int i = 0; i < 2; i++)
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 4.5),
                width: 44,
                height: 6,
                decoration: BoxDecoration(
                  color: i < passed
                      ? SyColors.sageDeep
                      : (i == passed ? SyColors.sage : SyColors.divider),
                  borderRadius: BorderRadius.circular(3),
                ),
              ),
          ],
        ),
        Center(
          child: Text(
            '“${cubit.changeWordsCheckTargetWord}”',
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontFamily: 'Lora',
              fontSize: 24,
              fontWeight: FontWeight.w500,
              color: SyColors.ink,
            ),
          ),
        ),
        if (failed)
          Text(
            cubit.changeWordsCheckFailText,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontFamily: 'Albert Sans',
              fontSize: 12.5,
              color: SyColors.red,
              height: 1.5,
            ),
          ),
        SyPrimaryButton(
          label: state.changeWordsChecking
              ? kChangeWordsCheckBtnListening
              : (failed
                    ? kChangeWordsCheckBtnRetry
                    : kChangeWordsCheckBtnSpeak),
          onTap: state.changeWordsChecking
              ? null
              : cubit.changeWordsCheckSpeak,
          radius: 16,
          disabledBackground: SyColors.mutedLight2,
        ),
        GestureDetector(
          onTap: cubit.changeWordsCheckBack,
          behavior: HitTestBehavior.opaque,
          child: const Padding(
            padding: EdgeInsets.all(2),
            child: Center(
              child: Text(
                kChangeWordsCheckBackEdit,
                style: TextStyle(
                  fontFamily: 'Albert Sans',
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: SyColors.muted,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _EditView extends StatelessWidget {
  const _EditView();

  @override
  Widget build(final BuildContext context) {
    final ProfileCubit cubit = context.read<ProfileCubit>();
    final ProfileState state = context.watch<ProfileCubit>().state;
    return ProfileSectionScaffold(
      backLabel: 'Safety',
      title: 'Change your safewords',
      children: <Widget>[
        _WordField(
          key: const ValueKey<String>('cw-red'),
          dotColor: SyColors.red,
          label: 'Stop word — ends everything',
          initial: state.changeWordsRedEffective,
          onChanged: cubit.changeWordsRedChanged,
        ),
        _WordField(
          key: const ValueKey<String>('cw-yellow'),
          dotColor: SyColors.goldText3,
          label: 'Slow word — pause and check in',
          initial: state.changeWordsYellowEffective,
          onChanged: cubit.changeWordsYellowChanged,
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
          decoration: BoxDecoration(
            color: SyColors.goldTint2,
            borderRadius: BorderRadius.circular(18),
          ),
          child: const Text.rich(
            TextSpan(
              children: <InlineSpan>[
                TextSpan(
                  text: 'Picking good words: ',
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
                TextSpan(
                  text:
                      'two or more syllables recognize better · never '
                      "something you'd say by accident in bed · avoid each "
                      "other's names · the phones will veto words too close to "
                      'everyday speech.',
                ),
              ],
            ),
            style: TextStyle(
              fontFamily: 'Albert Sans',
              fontSize: 12.5,
              color: Color(0xFF4A4636),
              height: 1.6,
            ),
          ),
        ),
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 2),
          child: Text(
            'Changing safewords needs both of you — your partner confirms the '
            'new words on their phone before they take effect.',
            style: TextStyle(
              fontFamily: 'Albert Sans',
              fontSize: 12,
              color: SyColors.muted,
              height: 1.5,
            ),
          ),
        ),
        SyPrimaryButton(
          label: 'Send to partner to confirm',
          onTap: cubit.changeWordsReady ? cubit.changeWordsSave : null,
          radius: 16,
          disabledBackground: SyColors.mutedLight2,
        ),
      ],
    );
  }
}

/// A labelled safeword text field (serif input, colored dot label).
class _WordField extends StatefulWidget {
  const _WordField({
    required this.dotColor,
    required this.label,
    required this.initial,
    required this.onChanged,
    super.key,
  });

  final Color dotColor;
  final String label;
  final String initial;
  final ValueChanged<String> onChanged;

  @override
  State<_WordField> createState() => _WordFieldState();
}

class _WordFieldState extends State<_WordField> {
  late final TextEditingController _controller = TextEditingController(
    text: widget.initial,
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(final BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: <Widget>[
      Row(
        children: <Widget>[
          Container(
            width: 10,
            height: 10,
            decoration: BoxDecoration(
              color: widget.dotColor,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 8),
          Text(
            widget.label.toUpperCase(),
            style: const TextStyle(
              fontFamily: 'Albert Sans',
              fontSize: 13,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.78,
              color: SyColors.muted,
            ),
          ),
        ],
      ),
      const SizedBox(height: 8),
      TextField(
        controller: _controller,
        onChanged: widget.onChanged,
        style: const TextStyle(
          fontFamily: 'Lora',
          fontSize: 18,
          color: SyColors.ink,
        ),
        decoration: InputDecoration(
          isDense: true,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 15,
          ),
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
    ],
  );
}

class _SavedView extends StatelessWidget {
  const _SavedView();

  @override
  Widget build(final BuildContext context) {
    final ProfileCubit cubit = context.read<ProfileCubit>();
    final ProfileState state = context.watch<ProfileCubit>().state;
    return ProfileSectionScaffold(
      backLabel: 'Safety',
      children: <Widget>[
        const SizedBox(height: 30),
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
              Symbols.forward_to_inbox,
              size: 34,
              color: SyColors.sageDeep,
              fill: 1,
            ),
          ),
        ),
        const Center(
          child: Text(
            'Sent to partner',
            style: TextStyle(
              fontFamily: 'Lora',
              fontSize: 25,
              fontWeight: FontWeight.w500,
              color: SyColors.ink,
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8),
          child: Text(
            '“${state.changeWordsRedEffective}” and '
            '“${state.changeWordsYellowEffective}” take effect once your '
            "partner confirms — and after you've each practiced them out loud "
            'once, so the phones learn the new sounds.',
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontFamily: 'Albert Sans',
              fontSize: 13.5,
              color: SyColors.muted,
              height: 1.6,
            ),
          ),
        ),
        const SizedBox(height: 4),
        SyPrimaryButton(
          label: 'Practice them now',
          radius: 16,
          onTap: () {
            cubit.changeWordsPractice();
            Navigator.of(context).maybePop();
          },
        ),
        GestureDetector(
          onTap: () {
            cubit.changeWordsClose();
            Navigator.of(context).maybePop();
          },
          behavior: HitTestBehavior.opaque,
          child: const Padding(
            padding: EdgeInsets.all(2),
            child: Center(
              child: Text(
                'Later',
                style: TextStyle(
                  fontFamily: 'Albert Sans',
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: SyColors.muted,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
