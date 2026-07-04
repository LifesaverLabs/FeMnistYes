// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_symbols_icons/symbols.dart';

import 'package:saferyes/core/theme/sy_colors.dart';
import 'package:saferyes/core/theme/sy_typography.dart';
import 'package:saferyes/features/onboarding/cubit/onboarding_cubit.dart';
import 'package:saferyes/features/onboarding/cubit/onboarding_state.dart';
import 'package:saferyes/features/onboarding/screens/onboarding_widgets.dart';
import 'package:saferyes/l10n/app_localizations.dart';

/// Terms of Service / Privacy Policy viewer (spec 06 §4). Shown as a full-bleed
/// overlay above onboarding when [OnboardingState.legalDoc] is set. The consent
/// language here is legally load-bearing and reproduced verbatim from the spec.
class LegalViewer extends StatelessWidget {
  const LegalViewer({super.key});

  static const List<(String, String)> _tos = <(String, String)>[
    (
      '1. Accepting these terms',
      'By creating an account or using Safer Yes, you agree to these Terms of '
          'Service and to our Privacy Policy. If you do not agree, do not use the '
          'app.',
    ),
    (
      '2. Who can use it',
      'You must be at least 14 years old. If you are under 18, you may use Safer '
          'Yes only within a legal peer age range for your jurisdiction, and we '
          'strongly encourage you to do so with a parent or legal guardian who is '
          'aware of and supports your choices. You are responsible for confirming '
          'that any intimacy is lawful where you are physically located.',
    ),
    (
      '3. What Safer Yes does',
      'The app listens on-device for spoken safewords, lets partners share a '
          'closeness signal and ground rules, and can seal a short signed record '
          'if a moment turns to caution (yellow) or stop (red). It is a '
          'communication aid — it does not make decisions for you and does not '
          'replace real consent between people.',
    ),
    (
      '4. The recording rule',
      'Nothing is recorded in any mode unless a safeword drops a session to '
          'yellow or red. Only then is a short conflict clip sealed, signed by '
          'both phones, and auto-deleted after 30 days unless you preserve it. By '
          'linking, both partners consent to this narrow, event-triggered '
          'recording as a condition of use.',
    ),
    (
      '5. Emergencies & 911',
      'Safer Yes can pre-compose a 911 text or dial and, where available, alert '
          'nearby responders through Neighbor 911 — but it never contacts anyone '
          'on its own. You must press send or place the call yourself. Do not rely '
          'on the app as your only means of getting help.',
    ),
    (
      '6. Subscriptions & billing',
      'Safer Yes Plus is billed through your Apple or Google account at the price '
          r'shown at purchase ($18/year or $3/month). A free trial requires at '
          'least one partner to hold an active subscription. Subscriptions renew '
          'automatically until cancelled in your app-store account; manage or '
          'cancel there.',
    ),
    (
      '7. Acceptable use',
      'Do not use Safer Yes to coerce, surveil, or harm anyone, to fabricate '
          'records, or to circumvent another person’s choices. Records are meant '
          'to reflect genuine, mutual consent. Misuse may result in termination.',
    ),
    (
      '8. Intellectual property',
      'Safer Yes and its underlying methods are proprietary and protected by '
          'patent and other rights. All rights reserved. These terms grant you a '
          'personal, non-transferable licence to use the app — not to copy, '
          'reverse-engineer, or resell it.',
    ),
    (
      '9. Disclaimers & liability',
      'The app is provided "as is," without warranty of any kind. To the fullest '
          'extent permitted by law, we are not liable for outcomes arising from '
          'your use of, or inability to use, the app. Nothing here limits rights '
          'that cannot be waived under applicable law.',
    ),
    (
      '10. Changes & termination',
      'We may update these terms; we will ask you to re-accept material changes. '
          'You may stop using Safer Yes and delete your data at any time from '
          'Privacy & legal.',
    ),
  ];

  static const List<(String, String)> _privacy = <(String, String)>[
    (
      'What we collect',
      'Your name and email (to identify your account and sign records), your '
          'birthdate, sex, orientation, and home state (used only for '
          'pregnancy-risk and legality logic), and the consent records you and a '
          'partner create together. That’s it.',
    ),
    (
      'Processing happens on-device',
      'Safeword listening and voice matching run entirely on your phone. Your '
          'microphone audio is never streamed to us or stored, and green sessions '
          'leave no recording of any kind.',
    ),
    (
      'What a linked partner sees',
      'Only a partner you choose to link with can see your name, your sex and '
          'orientation, your ground rules and closeness signal, your birth-control '
          'and STI-conversation status, and records the two of you make. Your '
          'email, exact birthdate, and precise data are never shown to them or to '
          'anyone else, and nothing is ever public.',
    ),
    (
      'The recording rule',
      'A short audio clip is sealed only when a safeword drops a session to '
          'yellow or red. It is end-to-end encrypted, signed by both phones, held '
          'for 30 days, and then auto-deleted unless you preserve it to report a '
          'crime or code violation.',
    ),
    (
      'Encryption & sync',
      'Your database is encrypted on your device (SQLCipher). Records shared with '
          'a partner sync end-to-end encrypted; we cannot read their contents. '
          'Signing keys live in your phone’s secure enclave and never leave it.',
    ),
    (
      'Optional consents',
      'Anonymous research stats and crash reports are off unless you turn them '
          'on, and even then carry counts and technical logs only — never content, '
          'never identities. You can change these any time in Privacy & legal.',
    ),
    (
      'Third parties',
      'Billing is handled by Apple or Google under their own privacy terms. If '
          'you choose to send a 911 text or trigger Neighbor 911, that information '
          'goes to emergency responders at your direction. We do not sell your '
          'data — ever.',
    ),
    (
      'Your control & retention',
      'You can export everything, delete entries from a past partner, or delete '
          'your entire account and keys at any time from Privacy & legal. Deletion '
          'is permanent.',
    ),
    (
      'Minors',
      'Safer Yes is not for anyone under 14. For users aged 14–17 we apply extra '
          'protections and encourage guardian involvement, and we do not knowingly '
          'collect more than the minimum described above.',
    ),
  ];

  @override
  Widget build(final BuildContext context) {
    final OnboardingCubit cubit = context.watch<OnboardingCubit>();
    final AppLocalizations l10n = AppLocalizations.of(context);
    final bool isPrivacy = cubit.state.legalDoc == LegalDoc.privacy;

    return ColoredBox(
      color: SyColors.canvas,
      child: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 16, 24, 34),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ObBackRow(onTap: cubit.legalClose),
              const SizedBox(height: 14),
              Text(
                cubit.legalTitle,
                style: SyType.screenTitle.copyWith(fontSize: 27, height: 1.15),
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  _badge('Version 2.0', SyColors.sage, SyColors.sageTint),
                  _badge(
                    'Effective May 1, 2026',
                    SyColors.muted,
                    SyColors.sageTint2,
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 14,
                ),
                decoration: BoxDecoration(
                  color: SyColors.darkGreen2,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Text(
                  isPrivacy
                      ? 'Your intimate life is yours. Safer Yes is built to know as '
                            'little as possible: processing happens on your phone, and '
                            'there is no recording at all unless a safeword drops a '
                            'session to yellow or red.'
                      : 'Safer Yes is a consent and safety tool for intimate partners. '
                            'It is not legal advice, not medical advice, and not an '
                            'emergency service. In a crisis, contact your local emergency '
                            'number directly.',
                  style: const TextStyle(
                    fontFamily: SyType.sans,
                    fontSize: 12.5,
                    color: SyColors.darkGreenText,
                    height: 1.6,
                  ),
                ),
              ),
              const SizedBox(height: 15),
              for (final (String heading, String body)
                  in isPrivacy ? _privacy : _tos) ...[
                Text(
                  heading,
                  style: const TextStyle(
                    fontFamily: SyType.sans,
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: SyColors.ink,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  body,
                  style: const TextStyle(
                    fontFamily: SyType.sans,
                    fontSize: 13.5,
                    color: Color(0xFF5A6152),
                    height: 1.6,
                  ),
                ),
                const SizedBox(height: 15),
              ],
              _CrossLink(
                icon: isPrivacy ? Symbols.description : Symbols.policy,
                label: isPrivacy
                    ? l10n.kLegalTitleTos
                    : l10n.kLegalTitlePrivacy,
                onTap: isPrivacy ? cubit.legalOpenTos : cubit.legalOpenPrivacy,
              ),
              const SizedBox(height: 14),
              const Text(
                'Guidance built into the app — not legal advice. Questions? '
                'Contact privacy@saferyes.app',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: SyType.sans,
                  fontSize: 11.5,
                  color: ObPalette.faint,
                  height: 1.5,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _badge(final String text, final Color fg, final Color bg) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
    decoration: BoxDecoration(
      color: bg,
      borderRadius: BorderRadius.circular(20),
    ),
    child: Text(
      text,
      style: TextStyle(
        fontFamily: SyType.sans,
        fontSize: 11.5,
        fontWeight: FontWeight.w600,
        color: fg,
      ),
    ),
  );
}

class _CrossLink extends StatelessWidget {
  const _CrossLink({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(final BuildContext context) => GestureDetector(
    onTap: onTap,
    behavior: HitTestBehavior.opaque,
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 13),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: ObPalette.fieldBorder, width: 1.5),
      ),
      child: Row(
        children: [
          Icon(icon, size: 20, color: SyColors.sage),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              'Read the $label',
              style: const TextStyle(
                fontFamily: SyType.sans,
                fontSize: 13.5,
                fontWeight: FontWeight.w600,
                color: SyColors.ink,
              ),
            ),
          ),
          const Icon(
            Symbols.chevron_right,
            size: 20,
            color: SyColors.mutedLight,
          ),
        ],
      ),
    ),
  );
}
