// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_symbols_icons/symbols.dart';

import 'package:saferyes/core/theme/sy_colors.dart';
import 'package:saferyes/core/theme/sy_typography.dart';
import 'package:saferyes/features/identity/cubit/identity_cubit.dart';
import 'package:saferyes/features/identity/cubit/legality.dart';
import 'package:saferyes/features/onboarding/cubit/onboarding_cubit.dart';
import 'package:saferyes/features/onboarding/screens/onboarding_widgets.dart';
import 'package:saferyes/l10n/app_localizations.dart';

/// Identity capture (spec 06 §3.2.3) — birthdate, home state, sex, orientation,
/// with the minor / too-young legality cards. Rendered inside onboarding's
/// account step; the Continue button is driven by [OnboardingCubit] so the age
/// gate matches [OnboardingCubit.identityReady].
class IdentityStep extends StatelessWidget {
  const IdentityStep({super.key});

  @override
  Widget build(final BuildContext context) {
    // Watch both cubits — identity facts change the cards, the onboarding
    // cubit exposes the shared continue gate + label.
    final IdentityCubit identity = context.watch<IdentityCubit>();
    final OnboardingCubit onboarding = context.watch<OnboardingCubit>();
    final AppLocalizations l10n = AppLocalizations.of(context);
    final String dob = identity.state.dob ?? '';

    return ObStepBody(
      padding: const EdgeInsets.fromLTRB(26, 30, 26, 34),
      children: [
        Container(
          width: 56,
          height: 56,
          decoration: BoxDecoration(
            color: SyColors.sageTint,
            borderRadius: BorderRadius.circular(16),
          ),
          alignment: Alignment.center,
          child: const Icon(
            Symbols.badge,
            size: 28,
            color: SyColors.sage,
            fill: 1,
          ),
        ),
        const SizedBox(height: 14),
        ObTitle(l10n.kAcctIdentityTitle, size: 25),
        const SizedBox(height: 8),
        const ObBody(
          'These decide two things only: whether pregnancy is a risk for a '
          'pairing, and whether a link is legal where you are. Never shown to '
          'anyone but a partner you link.',
          size: 13,
        ),
        const SizedBox(height: 14),
        const _Label('Date of birth'),
        _DobField(value: dob, onPick: identity.setDob),
        const SizedBox(height: 14),
        const _Label('Home state'),
        _StateField(
          value: identity.state.myState,
          onChanged: identity.setMyState,
        ),
        const SizedBox(height: 14),
        const _Label('Your sex'),
        Row(
          children: [
            Expanded(
              child: _ChoiceButton(
                label: 'Female',
                selected: identity.state.mySex == 'female',
                onTap: () => identity.setMySex('female'),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _ChoiceButton(
                label: 'Male',
                selected: identity.state.mySex == 'male',
                onTap: () => identity.setMySex('male'),
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        const _Label('Orientation'),
        Row(
          children: [
            for (final (String value, String label) in const <(String, String)>[
              ('straight', 'Straight'),
              ('gay', 'Gay'),
              ('lesbian', 'Lesbian'),
              ('bi', 'Bi / other'),
            ]) ...[
              Expanded(
                child: _ChoiceButton(
                  label: label,
                  fontSize: 12,
                  radius: 12,
                  selected: identity.state.orientation == value,
                  onTap: () => identity.setOrientation(value),
                ),
              ),
              if (value != 'bi') const SizedBox(width: 7),
            ],
          ],
        ),
        if (identity.myTooYoung) ...[
          const SizedBox(height: 14),
          _TooYoungCard(title: l10n.kTooYoungTitle, body: l10n.kTooYoungBody),
        ] else if (identity.myIsMinor) ...[
          const SizedBox(height: 14),
          _NoteCard(
            background: ObPalette.amberNote,
            icon: Symbols.shield_person,
            iconColor: ObPalette.amberText,
            text: identity.identityMinorNote,
            textColor: const Color(0xFF6C6249),
          ),
          const SizedBox(height: 10),
          _NoteCard(
            background: SyColors.sageTint,
            icon: Symbols.family_restroom,
            iconColor: SyColors.sage,
            fill: true,
            text: l10n.kOnboardingIdentityGuardianNote,
            textColor: SyColors.ink2,
          ),
        ],
        const SizedBox(height: 14),
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 2),
          child: Text(
            'Your home state is a starting point — the law that actually applies '
            'is the state you’re physically in when you become intimate. Ranges '
            'use each state’s age-of-consent and close-in-age rules. Guidance '
            'built into the app — not legal advice.',
            style: TextStyle(
              fontFamily: SyType.sans,
              fontSize: 11,
              color: ObPalette.faint,
              height: 1.5,
            ),
          ),
        ),
        const Spacer(),
        const SizedBox(height: 12),
        ObContinueButton(
          label: onboarding.identityButtonLabel,
          enabled: onboarding.identityReady,
          onTap: onboarding.identityContinue,
        ),
      ],
    );
  }
}

class _Label extends StatelessWidget {
  const _Label(this.text);

  final String text;

  @override
  Widget build(final BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 7),
    child: Text(text.toUpperCase(), style: SyType.overline()),
  );
}

class _DobField extends StatelessWidget {
  const _DobField({required this.value, required this.onPick});

  final String value;
  final ValueChanged<String> onPick;

  @override
  Widget build(final BuildContext context) => GestureDetector(
    behavior: HitTestBehavior.opaque,
    onTap: () async {
      final DateTime now = DateTime.now();
      final DateTime initial =
          DateTime.tryParse(value) ?? DateTime(now.year - 20);
      final DateTime? picked = await showDatePicker(
        context: context,
        initialDate: initial,
        firstDate: DateTime(1920),
        lastDate: now,
      );
      if (picked != null) {
        final String iso =
            '${picked.year.toString().padLeft(4, '0')}-'
            '${picked.month.toString().padLeft(2, '0')}-'
            '${picked.day.toString().padLeft(2, '0')}';
        onPick(iso);
      }
    },
    child: _boxed(
      child: Text(
        value.isEmpty ? 'Choose your birthdate' : value,
        style: TextStyle(
          fontFamily: SyType.sans,
          fontSize: 16,
          color: value.isEmpty ? SyColors.muted : SyColors.ink,
        ),
      ),
    ),
  );
}

class _StateField extends StatelessWidget {
  const _StateField({required this.value, required this.onChanged});

  final String value;
  final ValueChanged<String> onChanged;

  @override
  Widget build(final BuildContext context) => _boxed(
    child: DropdownButtonHideUnderline(
      child: DropdownButton<String>(
        isExpanded: true,
        value: value.isEmpty ? null : value,
        hint: const Text(
          'Choose your state…',
          style: TextStyle(
            fontFamily: SyType.sans,
            fontSize: 16,
            color: SyColors.muted,
          ),
        ),
        icon: const Icon(Symbols.expand_more, color: SyColors.muted),
        style: const TextStyle(
          fontFamily: SyType.sans,
          fontSize: 16,
          color: SyColors.ink,
        ),
        items: [
          for (final MapEntry<String, String> e in kStateNames.entries)
            DropdownMenuItem<String>(value: e.key, child: Text(e.value)),
        ],
        onChanged: (final String? v) {
          if (v != null) {
            onChanged(v);
          }
        },
      ),
    ),
  );
}

/// Shared white rounded field shell.
Widget _boxed({required final Widget child}) => Container(
  width: double.infinity,
  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
  decoration: BoxDecoration(
    color: Colors.white,
    borderRadius: BorderRadius.circular(16),
    border: Border.all(color: ObPalette.fieldBorder, width: 1.5),
  ),
  child: child,
);

class _ChoiceButton extends StatelessWidget {
  const _ChoiceButton({
    required this.label,
    required this.selected,
    required this.onTap,
    this.fontSize = 13,
    this.radius = 14,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final double fontSize;
  final double radius;

  @override
  Widget build(final BuildContext context) => GestureDetector(
    onTap: onTap,
    behavior: HitTestBehavior.opaque,
    child: Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 2),
      decoration: BoxDecoration(
        color: selected ? SyColors.sage : SyColors.sageTint,
        borderRadius: BorderRadius.circular(radius),
      ),
      alignment: Alignment.center,
      child: Text(
        label,
        style: TextStyle(
          fontFamily: SyType.sans,
          fontSize: fontSize,
          fontWeight: FontWeight.w700,
          color: selected ? Colors.white : SyColors.sage,
        ),
      ),
    ),
  );
}

class _NoteCard extends StatelessWidget {
  const _NoteCard({
    required this.background,
    required this.icon,
    required this.iconColor,
    required this.text,
    required this.textColor,
    this.fill = false,
  });

  final Color background;
  final IconData icon;
  final Color iconColor;
  final String text;
  final Color textColor;
  final bool fill;

  @override
  Widget build(final BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
    decoration: BoxDecoration(
      color: background,
      borderRadius: BorderRadius.circular(14),
    ),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 19, color: iconColor, fill: fill ? 1 : 0),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            text,
            style: TextStyle(
              fontFamily: SyType.sans,
              fontSize: 12,
              color: textColor,
              height: 1.5,
            ),
          ),
        ),
      ],
    ),
  );
}

class _TooYoungCard extends StatelessWidget {
  const _TooYoungCard({required this.title, required this.body});

  final String title;
  final String body;

  @override
  Widget build(final BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 14),
    decoration: BoxDecoration(
      color: ObPalette.redChipBg,
      borderRadius: BorderRadius.circular(14),
    ),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Icon(Symbols.block, size: 21, color: SyColors.red),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontFamily: SyType.sans,
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: ObPalette.blockHeading,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                body,
                style: const TextStyle(
                  fontFamily: SyType.sans,
                  fontSize: 12.5,
                  color: ObPalette.blockBody,
                  height: 1.5,
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}
