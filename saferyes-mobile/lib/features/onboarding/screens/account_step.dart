// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_symbols_icons/symbols.dart';

import 'package:saferyes/core/theme/sy_colors.dart';
import 'package:saferyes/core/theme/sy_typography.dart';
import 'package:saferyes/features/identity/screens/identity_step.dart';
import 'package:saferyes/features/onboarding/cubit/onboarding_cubit.dart';
import 'package:saferyes/features/onboarding/cubit/onboarding_state.dart';
import 'package:saferyes/features/onboarding/screens/onboarding_widgets.dart';
import 'package:saferyes/l10n/app_localizations.dart';

/// Account creation (spec 06 §3.2) — sign-in pick, email sub-form, then the
/// identity capture sub-step.
class AccountStep extends StatelessWidget {
  const AccountStep({super.key});

  @override
  Widget build(final BuildContext context) {
    final OnboardingCubit cubit = context.watch<OnboardingCubit>();
    return switch (cubit.state.accountStep) {
      OnboardingAccountStep.pick => const _Pick(),
      OnboardingAccountStep.email => const _Email(),
      OnboardingAccountStep.identity => const IdentityStep(),
    };
  }
}

// ── PICK (spec 06 §3.2.1) ──────────────────────────────────────────────────

class _Pick extends StatelessWidget {
  const _Pick();

  @override
  Widget build(final BuildContext context) {
    final OnboardingCubit cubit = context.watch<OnboardingCubit>();
    final AppLocalizations l10n = AppLocalizations.of(context);
    final bool nudge = cubit.state.termsNudge && !cubit.state.termsAgreed;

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
            Symbols.account_circle,
            size: 28,
            color: SyColors.sage,
            fill: 1,
          ),
        ),
        const SizedBox(height: 14),
        ObTitle(l10n.kAcctPickTitle),
        const SizedBox(height: 8),
        const ObBody(
          'This is how Safer Yes knows who you are — your name signs every consent '
          'record. A linked partner sees your name and what the two of you share '
          'in-session; nothing here is public.',
        ),
        const SizedBox(height: 14),
        _ProviderButton(
          label: l10n.kAcctApple,
          icon: Symbols.phone_iphone,
          iconColor: Colors.white,
          background: Colors.black,
          foreground: Colors.white,
          onTap: cubit.accountApple,
        ),
        const SizedBox(height: 10),
        _ProviderButton(
          label: l10n.kAcctGoogle,
          icon: Symbols.g_translate,
          iconColor: const Color(0xFF4285F4),
          background: Colors.white,
          foreground: SyColors.ink,
          border: true,
          onTap: cubit.accountGoogle,
        ),
        const SizedBox(height: 10),
        _ProviderButton(
          label: l10n.kAcctEmail,
          icon: Symbols.mail,
          iconColor: SyColors.sage,
          background: Colors.white,
          foreground: SyColors.ink,
          border: true,
          onTap: cubit.accountEmailOpen,
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
          decoration: BoxDecoration(
            color: SyColors.sageTint,
            borderRadius: BorderRadius.circular(14),
          ),
          child: const Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Symbols.key, size: 19, color: SyColors.sage),
              SizedBox(width: 9),
              Expanded(
                child: Text(
                  'Signing in creates a private key inside this phone’s secure '
                  'enclave — that’s what makes a record provably yours and '
                  'unforgeable.',
                  style: TextStyle(
                    fontFamily: SyType.sans,
                    fontSize: 12,
                    color: SyColors.ink2,
                    height: 1.5,
                  ),
                ),
              ),
            ],
          ),
        ),
        const Spacer(),
        const SizedBox(height: 12),
        _TermsRow(
          agreed: cubit.state.termsAgreed,
          nudge: nudge,
          onToggle: cubit.toggleTerms,
          onOpenTos: cubit.legalOpenTos,
          onOpenPrivacy: cubit.legalOpenPrivacy,
        ),
        const SizedBox(height: 10),
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 6),
          child: Text(
            'Your name and email are never shown to anyone but a partner you '
            'choose to link.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: SyType.sans,
              fontSize: 11,
              color: ObPalette.faint,
              height: 1.5,
            ),
          ),
        ),
      ],
    );
  }
}

class _ProviderButton extends StatelessWidget {
  const _ProviderButton({
    required this.label,
    required this.icon,
    required this.iconColor,
    required this.background,
    required this.foreground,
    required this.onTap,
    this.border = false,
  });

  final String label;
  final IconData icon;
  final Color iconColor;
  final Color background;
  final Color foreground;
  final VoidCallback onTap;
  final bool border;

  @override
  Widget build(final BuildContext context) => GestureDetector(
    onTap: onTap,
    behavior: HitTestBehavior.opaque,
    child: Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(16),
        border: border
            ? Border.all(color: const Color(0xFFE1E5DB), width: 1.5)
            : null,
        boxShadow: border ? const [SyColors.cardShadow] : null,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 22, color: iconColor),
          const SizedBox(width: 10),
          Text(
            label,
            style: TextStyle(
              fontFamily: SyType.sans,
              fontSize: 15,
              fontWeight: FontWeight.w600,
              color: foreground,
            ),
          ),
        ],
      ),
    ),
  );
}

class _TermsRow extends StatelessWidget {
  const _TermsRow({
    required this.agreed,
    required this.nudge,
    required this.onToggle,
    required this.onOpenTos,
    required this.onOpenPrivacy,
  });

  final bool agreed;
  final bool nudge;
  final VoidCallback onToggle;
  final VoidCallback onOpenTos;
  final VoidCallback onOpenPrivacy;

  @override
  Widget build(final BuildContext context) {
    final Color checkColor = agreed
        ? SyColors.sage
        : (nudge ? SyColors.red : ObPalette.checkboxIdle);
    const TextStyle linkStyle = TextStyle(
      fontFamily: SyType.sans,
      fontSize: 12.5,
      fontWeight: FontWeight.w700,
      color: SyColors.sage,
      height: 1.55,
      decoration: TextDecoration.underline,
    );
    return GestureDetector(
      onTap: onToggle,
      behavior: HitTestBehavior.opaque,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: nudge ? ObPalette.nudgeBg : Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: nudge ? ObPalette.nudgeBorder : ObPalette.fieldBorder,
            width: 1.5,
          ),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              agreed ? Symbols.check_box : Symbols.check_box_outline_blank,
              size: 22,
              color: checkColor,
              fill: agreed ? 1 : 0,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text.rich(
                TextSpan(
                  style: const TextStyle(
                    fontFamily: SyType.sans,
                    fontSize: 12.5,
                    color: SyColors.ink2,
                    height: 1.55,
                  ),
                  children: [
                    const TextSpan(text: 'I have read and agree to the '),
                    TextSpan(
                      text: 'Terms of Service',
                      style: linkStyle,
                      recognizer: (TapGestureRecognizer()..onTap = onOpenTos),
                    ),
                    const TextSpan(text: ' and '),
                    TextSpan(
                      text: 'Privacy Policy',
                      style: linkStyle,
                      recognizer: (TapGestureRecognizer()
                        ..onTap = onOpenPrivacy),
                    ),
                    const TextSpan(text: '.'),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── EMAIL (spec 06 §3.2.2) ─────────────────────────────────────────────────

class _Email extends StatefulWidget {
  const _Email();

  @override
  State<_Email> createState() => _EmailState();
}

class _EmailState extends State<_Email> {
  late final TextEditingController _name;
  late final TextEditingController _email;

  @override
  void initState() {
    super.initState();
    final OnboardingCubit cubit = context.read<OnboardingCubit>();
    _name = TextEditingController(text: cubit.state.nameInput);
    _email = TextEditingController(text: cubit.state.emailInput);
  }

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    super.dispose();
  }

  @override
  Widget build(final BuildContext context) {
    final OnboardingCubit cubit = context.watch<OnboardingCubit>();
    final AppLocalizations l10n = AppLocalizations.of(context);

    return ObStepBody(
      padding: const EdgeInsets.fromLTRB(26, 30, 26, 34),
      children: [
        ObBackRow(onTap: cubit.accountEmailBack),
        const SizedBox(height: 12),
        ObTitle(l10n.kAcctEmailTitle),
        const SizedBox(height: 8),
        const ObBody(
          'Just a name and email. The name is what a linked partner sees and what '
          'signs your records.',
        ),
        const SizedBox(height: 16),
        const _FieldLabel('Name'),
        _TextField(
          controller: _name,
          onChanged: cubit.nameChanged,
          hint: 'First and last',
          serif: true,
        ),
        const SizedBox(height: 14),
        const _FieldLabel('Email'),
        _TextField(
          controller: _email,
          onChanged: cubit.emailChanged,
          hint: 'you@example.com',
          keyboardType: TextInputType.emailAddress,
        ),
        const Spacer(),
        const SizedBox(height: 12),
        ObContinueButton(
          label: l10n.kAcctEmailSubmit,
          enabled: cubit.emailReady,
          onTap: cubit.accountEmailDone,
        ),
      ],
    );
  }
}

class _FieldLabel extends StatelessWidget {
  const _FieldLabel(this.text);

  final String text;

  @override
  Widget build(final BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 7),
    child: Text(text.toUpperCase(), style: SyType.overline()),
  );
}

class _TextField extends StatelessWidget {
  const _TextField({
    required this.controller,
    required this.onChanged,
    required this.hint,
    this.serif = false,
    this.keyboardType,
  });

  final TextEditingController controller;
  final ValueChanged<String> onChanged;
  final String hint;
  final bool serif;
  final TextInputType? keyboardType;

  @override
  Widget build(final BuildContext context) => TextField(
    controller: controller,
    onChanged: onChanged,
    keyboardType: keyboardType,
    style: TextStyle(
      fontFamily: serif ? SyType.serif : SyType.sans,
      fontSize: serif ? 17 : 16,
      color: SyColors.ink,
    ),
    decoration: InputDecoration(
      hintText: hint,
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
      border: _border(ObPalette.fieldBorder),
      enabledBorder: _border(ObPalette.fieldBorder),
      focusedBorder: _border(SyColors.sage),
    ),
  );

  OutlineInputBorder _border(final Color color) => OutlineInputBorder(
    borderRadius: BorderRadius.circular(16),
    borderSide: BorderSide(color: color, width: 1.5),
  );
}
