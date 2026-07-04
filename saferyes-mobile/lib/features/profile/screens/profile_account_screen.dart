// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_symbols_icons/symbols.dart';

import 'package:saferyes/core/theme/sy_colors.dart';
import 'package:saferyes/core/widgets/sy_buttons.dart';
import 'package:saferyes/core/widgets/sy_card.dart';
import 'package:saferyes/core/widgets/sy_rows.dart';
import 'package:saferyes/features/profile/cubit/profile_copy.dart';
import 'package:saferyes/features/profile/cubit/profile_cubit.dart';
import 'package:saferyes/features/profile/cubit/profile_state.dart';
import 'package:saferyes/features/profile/screens/profile_section_scaffold.dart';
import 'package:saferyes/features/profile/screens/profile_sections.dart';

/// Account — name, pronouns, avatar initial, with an inline field editor
/// (spec 04 §3).
class ProfileAccountScreen extends StatelessWidget {
  const ProfileAccountScreen({super.key});

  @override
  Widget build(final BuildContext context) => BlocBuilder<ProfileCubit, ProfileState>(
      builder: (final BuildContext context, final ProfileState state) {
        final ProfileCubit cubit = context.read<ProfileCubit>();
        final bool editing = state.editField != EditField.none;
        return ProfileSectionScaffold(
          children: <Widget>[
            _AvatarBlock(
              initial: cubit.accountInitial,
              color: Color(cubit.accountAvatarColor),
              onChangePhoto: cubit.accountPhotoNext,
            ),
            if (editing)
              _InlineEditor(
                key: ValueKey<EditField>(state.editField),
                field: state.editField,
                initial: state.editDraft ?? '',
                canSave: cubit.editSaveReady,
                onChanged: cubit.editChanged,
                onSave: cubit.editSave,
                onCancel: cubit.editClose,
              )
            else
              _IdentityCard(
                name: state.accountName,
                pronouns: state.accountPronouns,
                onEditName: cubit.editOpenName,
                onEditPronouns: cubit.editOpenPronouns,
              ),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 4),
              child: Text(
                'Your name and photo are only ever shown to a linked partner — '
                'never to anyone else, never publicly.',
                style: TextStyle(
                  fontFamily: 'Albert Sans',
                  fontSize: 11.5,
                  color: SyColors.muted,
                  height: 1.5,
                ),
              ),
            ),
            const SizedBox(height: 4),
            _DeleteAccountButton(onTap: () => showDeleteAccountFlow(context)),
          ],
        );
      },
    );
}

/// Danger row that opens the (biometric-gated) delete-account flow (04 §3).
class _DeleteAccountButton extends StatelessWidget {
  const _DeleteAccountButton({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(final BuildContext context) => GestureDetector(
    onTap: onTap,
    behavior: HitTestBehavior.opaque,
    child: Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 13),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: const Color(0xFFF9E9E5),
        borderRadius: BorderRadius.circular(16),
      ),
      child: const Text(
        'Delete my account & all data',
        style: TextStyle(
          fontFamily: 'Albert Sans',
          fontSize: 13.5,
          fontWeight: FontWeight.w700,
          color: SyColors.red,
        ),
      ),
    ),
  );
}

class _AvatarBlock extends StatelessWidget {
  const _AvatarBlock({
    required this.initial,
    required this.color,
    required this.onChangePhoto,
  });

  final String initial;
  final Color color;
  final VoidCallback onChangePhoto;

  @override
  Widget build(final BuildContext context) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Column(
        children: <Widget>[
          SyAvatar(initial: initial, color: color, size: 76, fontSize: 30),
          const SizedBox(height: 8),
          GestureDetector(
            onTap: onChangePhoto,
            behavior: HitTestBehavior.opaque,
            child: const Text(
              'Change photo',
              style: TextStyle(
                fontFamily: 'Albert Sans',
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: SyColors.sage,
              ),
            ),
          ),
        ],
      ),
    );
}

class _IdentityCard extends StatelessWidget {
  const _IdentityCard({
    required this.name,
    required this.pronouns,
    required this.onEditName,
    required this.onEditPronouns,
  });

  final String name;
  final String pronouns;
  final VoidCallback onEditName;
  final VoidCallback onEditPronouns;

  @override
  Widget build(final BuildContext context) => SyCard(
      clip: true,
      padding: EdgeInsets.zero,
      child: Column(
        children: <Widget>[
          _ValueRow(
            label: 'Name',
            value: name,
            editable: true,
            onEdit: onEditName,
          ),
          const SyRowDivider(insetLeft: 18),
          _ValueRow(
            label: 'Pronouns',
            value: pronouns,
            editable: true,
            onEdit: onEditPronouns,
          ),
          const SyRowDivider(insetLeft: 18),
          const _ValueRow(label: 'Email', value: 'jess@example.com'),
          const SyRowDivider(insetLeft: 18),
          const _ValueRow(
            label: 'Sign-in',
            value: 'Apple ID / Google · linked',
          ),
        ],
      ),
    );
}

class _ValueRow extends StatelessWidget {
  const _ValueRow({
    required this.label,
    required this.value,
    this.editable = false,
    this.onEdit,
  });

  final String label;
  final String value;
  final bool editable;
  final VoidCallback? onEdit;

  @override
  Widget build(final BuildContext context) => GestureDetector(
      onTap: editable ? onEdit : null,
      behavior: HitTestBehavior.opaque,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
        child: Row(
          children: <Widget>[
            Text(
              label,
              style: const TextStyle(
                fontFamily: 'Albert Sans',
                fontSize: 13.5,
                color: SyColors.muted,
              ),
            ),
            const Spacer(),
            Flexible(
              child: Text(
                value,
                textAlign: TextAlign.right,
                style: const TextStyle(
                  fontFamily: 'Albert Sans',
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: SyColors.ink,
                ),
              ),
            ),
            if (editable) ...<Widget>[
              const SizedBox(width: 8),
              const Icon(Symbols.edit, size: 17, color: SyColors.mutedLight),
            ],
          ],
        ),
      ),
    );
}

/// Inline editor for name / pronouns (spec 04 §14). Stateful so the text field
/// keeps its own controller; keyed by [field] so switching targets reseeds it.
class _InlineEditor extends StatefulWidget {
  const _InlineEditor({
    required this.field, required this.initial, required this.canSave, required this.onChanged, required this.onSave, required this.onCancel, super.key,
  });

  final EditField field;
  final String initial;
  final bool canSave;
  final ValueChanged<String> onChanged;
  final VoidCallback onSave;
  final VoidCallback onCancel;

  @override
  State<_InlineEditor> createState() => _InlineEditorState();
}

class _InlineEditorState extends State<_InlineEditor> {
  late final TextEditingController _controller =
      TextEditingController(text: widget.initial);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _setText(final String value) {
    _controller.value = TextEditingValue(
      text: value,
      selection: TextSelection.collapsed(offset: value.length),
    );
    widget.onChanged(value);
  }

  @override
  Widget build(final BuildContext context) {
    final bool isPronouns = widget.field == EditField.pronouns;
    return SyCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          SyOverline(isPronouns ? 'Pronouns' : 'Name', size: 11),
          const SizedBox(height: 8),
          TextField(
            controller: _controller,
            autofocus: true,
            onChanged: widget.onChanged,
            style: const TextStyle(
              fontFamily: 'Albert Sans',
              fontSize: 14,
              color: SyColors.ink,
            ),
            decoration: InputDecoration(
              isDense: true,
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 13, vertical: 11),
              filled: true,
              fillColor: SyColors.canvas,
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: SyColors.divider, width: 1.5),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: SyColors.sage, width: 1.5),
              ),
            ),
          ),
          if (isPronouns) ...<Widget>[
            const SizedBox(height: 10),
            Wrap(
              spacing: 7,
              runSpacing: 7,
              children: <Widget>[
                for (final String chip in kPronounChips)
                  GestureDetector(
                    onTap: () => _setText(chip),
                    behavior: HitTestBehavior.opaque,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 7,
                      ),
                      decoration: BoxDecoration(
                        color: SyColors.sageTint,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        chip,
                        style: const TextStyle(
                          fontFamily: 'Albert Sans',
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: SyColors.sage,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ],
          const SizedBox(height: 14),
          Row(
            children: <Widget>[
              Expanded(
                child: SySecondaryButton(
                  label: 'Cancel',
                  onTap: widget.onCancel,
                  background: SyColors.canvas,
                  foreground: SyColors.muted,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: SyPrimaryButton(
                  label: 'Save',
                  onTap: widget.canSave ? widget.onSave : null,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
