// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_symbols_icons/symbols.dart';

import 'package:saferyes/core/theme/sy_colors.dart';
import 'package:saferyes/core/theme/sy_typography.dart';
import 'package:saferyes/features/safety/cubit/safety_cubit.dart';
import 'package:saferyes/l10n/app_localizations.dart';

/// Opens the trusted-contact screen (spec 04 §19, behavior spec 07 §4.22).
/// A trusted contact rides on Neighbor 911: invite → they install & accept the
/// link → linked, then a critical alert can cut through silent mode. Three
/// sub-states are driven by [SafetyCubit]: unset (default) / pending / linked.
Future<void> showTrustedContact(final BuildContext context) =>
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (final _) => const TrustedContactScreen(),
      ),
    );

// Screen-local palette (spec 04 §19 — not part of the shared token set).
const Color _amber = Color(0xFFD8C08A);
const Color _amberPill = Color(0xFFFBEFD8);
const Color _amberText = Color(0xFFB07D25);
const Color _amberText2 = Color(0xFFC1902F);
const Color _amberText3 = Color(0xFF6B531A);
const Color _bodyInk = Color(0xFF3C4237);
const Color _cardInk = Color(0xFF3E4A3F);
const Color _avatarSage = Color(0xFF8FA891);
const Color _toggleOn = SyColors.sageDeep; // #55875D
const Color _toggleOff = Color(0xFFC2C8BC);

class TrustedContactScreen extends StatelessWidget {
  const TrustedContactScreen({super.key});

  @override
  Widget build(final BuildContext context) {
    final SafetyCubit cubit = context.watch<SafetyCubit>();
    final SafetyState state = cubit.state;
    final AppLocalizations l10n = AppLocalizations.of(context);
    final String first = l10n.trustedContactName.split(' ').first;

    return Scaffold(
      backgroundColor: SyColors.canvas,
      body: SafeArea(
        child: SingleChildScrollView(
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minHeight:
                  MediaQuery.sizeOf(context).height -
                  MediaQuery.paddingOf(context).vertical,
            ),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(26, 52, 26, 30),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _BackLink(
                    label: 'Security',
                    onTap: () => Navigator.of(context).pop(),
                  ),
                  const SizedBox(height: 14),
                  const _Header(),
                  const SizedBox(height: 14),
                  if (state.trustedContactSet)
                    _Linked(state: state, first: first)
                  else if (state.trustedContactPending)
                    _Pending(state: state, first: first)
                  else
                    const _Unset(),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header();

  @override
  Widget build(final BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Center(
        child: Container(
          width: 64,
          height: 64,
          margin: const EdgeInsets.only(top: 4),
          alignment: Alignment.center,
          decoration: const BoxDecoration(
            color: Color(0xFFF4DED8),
            shape: BoxShape.circle,
          ),
          child: const Icon(
            Symbols.contact_emergency,
            size: 30,
            color: SyColors.red,
          ),
        ),
      ),
      const SizedBox(height: 14),
      const Text(
        'Someone in your corner',
        style: TextStyle(
          fontFamily: SyType.serif,
          fontSize: 25,
          fontWeight: FontWeight.w500,
          color: SyColors.ink,
          height: 1.2,
        ),
      ),
      const SizedBox(height: 8),
      const Text(
        "Your partner and nearby neighbors aren't always enough — sometimes "
        'the person you need help from is the one in the room. Your trusted '
        'contact links to you through Neighbor 911, so the moment you raise an '
        'alarm they get a critical alert that cuts through silent mode and Do '
        'Not Disturb — loud enough to wake them at 2am — with your live '
        'location.',
        style: TextStyle(
          fontFamily: SyType.sans,
          fontSize: 14,
          color: _bodyInk,
          height: 1.6,
        ),
      ),
    ],
  );
}

// ── Linked (spec 04 §19.1) ──────────────────────────────────────────────────

class _Linked extends StatelessWidget {
  const _Linked({required this.state, required this.first});

  final SafetyState state;
  final String first;

  @override
  Widget build(final BuildContext context) {
    final SafetyCubit cubit = context.read<SafetyCubit>();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const _ContactCard(
          avatarColor: _avatarSage,
          pill: _Pill(
            icon: Symbols.hub,
            label: 'Linked on Neighbor 911',
            bg: SyColors.sageTint,
            fg: SyColors.sageSuccess,
            fill: true,
          ),
          trailing: Icon(
            Symbols.verified,
            size: 20,
            color: SyColors.sageDeep,
            fill: 1,
          ),
        ),
        const SizedBox(height: 14),
        _TogglesCard(state: state, first: first),
        const SizedBox(height: 14),
        _PrivacyNote(first: first),
        const SizedBox(height: 24),
        _PrimaryButton(
          label: 'Done',
          color: SyColors.sage,
          onTap: () => Navigator.of(context).pop(),
        ),
        const SizedBox(height: 6),
        _TextLink(
          label: 'Unlink trusted contact',
          color: SyColors.muted,
          onTap: cubit.trustedContactRemove,
        ),
      ],
    );
  }
}

class _TogglesCard extends StatelessWidget {
  const _TogglesCard({required this.state, required this.first});

  final SafetyState state;
  final String first;

  @override
  Widget build(final BuildContext context) {
    final SafetyCubit cubit = context.read<SafetyCubit>();
    return _Card(
      clip: true,
      child: Column(
        children: [
          _ToggleRow(
            on: state.wakeOn,
            title: 'Wake them with a critical alert',
            sub:
                'Breaks through silent & Do Not Disturb on $first’s phone — '
                'even at 2am',
            onTap: cubit.trustedContactToggleWake,
          ),
          const _ToggleDivider(),
          _ToggleRow(
            on: state.alarmOn,
            title: 'Alert them when I raise an alarm',
            sub:
                'Sends your live location and “I’ve raised an alarm on Safer '
                'Yes”',
            onTap: cubit.trustedContactToggleAlarm,
          ),
          const _ToggleDivider(),
          _ToggleRow(
            on: state.redOn,
            title: 'Alert them if a session ends on red',
            sub: 'Only if you don’t tap “I’m safe” within a few minutes',
            onTap: cubit.trustedContactToggleRed,
          ),
        ],
      ),
    );
  }
}

class _ToggleRow extends StatelessWidget {
  const _ToggleRow({
    required this.on,
    required this.title,
    required this.sub,
    required this.onTap,
  });

  final bool on;
  final String title;
  final String sub;
  final VoidCallback onTap;

  @override
  Widget build(final BuildContext context) => GestureDetector(
    onTap: onTap,
    behavior: HitTestBehavior.opaque,
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontFamily: SyType.sans,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: SyColors.ink,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  sub,
                  style: const TextStyle(
                    fontFamily: SyType.sans,
                    fontSize: 12,
                    color: SyColors.muted,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Icon(
            on ? Symbols.toggle_on : Symbols.toggle_off,
            size: 30,
            color: on ? _toggleOn : _toggleOff,
            fill: on ? 1 : 0,
          ),
        ],
      ),
    ),
  );
}

class _PrivacyNote extends StatelessWidget {
  const _PrivacyNote({required this.first});

  final String first;

  @override
  Widget build(final BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 12),
    decoration: BoxDecoration(
      color: SyColors.sageTint,
      borderRadius: BorderRadius.circular(14),
    ),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.only(top: 1),
          child: Icon(Symbols.lock, size: 19, color: SyColors.sage, fill: 1),
        ),
        const SizedBox(width: 9),
        Expanded(
          child: Text(
            'Alerts route through Neighbor 911. $first only ever receives an '
            'alarm and your location — never your journal, your clips, your '
            'partner’s name, or anything about consent.',
            style: const TextStyle(
              fontFamily: SyType.sans,
              fontSize: 12,
              color: _cardInk,
              height: 1.5,
            ),
          ),
        ),
      ],
    ),
  );
}

// ── Pending: invited, not yet linked (spec 04 §19.2) ────────────────────────

class _Pending extends StatelessWidget {
  const _Pending({required this.state, required this.first});

  final SafetyState state;
  final String first;

  @override
  Widget build(final BuildContext context) {
    final SafetyCubit cubit = context.read<SafetyCubit>();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const _ContactCard(
          avatarColor: _amber,
          pill: _Pill(
            icon: Symbols.hourglass_top,
            label: 'Waiting to link',
            bg: _amberPill,
            fg: _amberText,
          ),
        ),
        const SizedBox(height: 14),
        _ChecklistCard(first: first),
        const SizedBox(height: 14),
        _SmsNotice(first: first),
        if (state.trustedContactResent) ...[
          const SizedBox(height: 12),
          _ResentConfirmation(first: first),
        ],
        const SizedBox(height: 24),
        _PrimaryButton(
          label: 'Check link status',
          color: SyColors.sage,
          onTap: cubit.trustedContactLinkAccepted,
        ),
        const SizedBox(height: 9),
        Row(
          children: [
            Expanded(
              child: _MinorButton(
                label: 'Resend invite',
                bg: SyColors.sageTint,
                fg: SyColors.sage,
                onTap: cubit.trustedContactResend,
              ),
            ),
            const SizedBox(width: 9),
            Expanded(
              child: _MinorButton(
                label: 'Choose someone else',
                bg: SyColors.sageTint2,
                fg: SyColors.muted,
                onTap: cubit.trustedContactRemove,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _ChecklistCard extends StatelessWidget {
  const _ChecklistCard({required this.first});

  final String first;

  @override
  Widget build(final BuildContext context) => _Card(
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(0, 12, 0, 4),
            child: Text(
              'FOR $first TO FINISH LINKING'.toUpperCase(),
              style: const TextStyle(
                fontFamily: SyType.sans,
                fontSize: 11,
                fontWeight: FontWeight.w800,
                color: _amberText,
                letterSpacing: 0.55,
              ),
            ),
          ),
          const _ChecklistRow(
            icon: Symbols.download,
            text:
                'Install Neighbor 911 (free) — the invite you sent has the '
                'link.',
          ),
          const _ChecklistRow(
            icon: Symbols.settings_suggest,
            text:
                'Finish Neighbor 911 setup and allow critical alerts — '
                "that's what lets a wakeup reach them in silent mode.",
          ),
          const _ChecklistRow(
            icon: Symbols.link,
            text:
                'Accept your link request in Neighbor 911 to connect to your '
                'account.',
            last: true,
          ),
        ],
      ),
    ),
  );
}

class _ChecklistRow extends StatelessWidget {
  const _ChecklistRow({
    required this.icon,
    required this.text,
    this.last = false,
  });

  final IconData icon;
  final String text;
  final bool last;

  @override
  Widget build(final BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(vertical: 11),
    decoration: BoxDecoration(
      border: last
          ? null
          : const Border(bottom: BorderSide(color: SyColors.sageTint2)),
    ),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 1),
          child: Icon(icon, size: 19, color: _amberText2),
        ),
        const SizedBox(width: 11),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(
              fontFamily: SyType.sans,
              fontSize: 13,
              color: _bodyInk,
              height: 1.5,
            ),
          ),
        ),
      ],
    ),
  );
}

class _SmsNotice extends StatelessWidget {
  const _SmsNotice({required this.first});

  final String first;

  @override
  Widget build(final BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 12),
    decoration: BoxDecoration(
      color: _amberPill,
      borderRadius: BorderRadius.circular(14),
    ),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Icon(Symbols.sms, size: 19, color: _amberText),
        const SizedBox(width: 9),
        Expanded(
          child: Text(
            'We texted $first a link to install Neighbor 911 and connect to '
            "you. Until they accept, they can't receive your alerts.",
            style: const TextStyle(
              fontFamily: SyType.sans,
              fontSize: 12,
              color: _amberText3,
              height: 1.5,
            ),
          ),
        ),
      ],
    ),
  );
}

class _ResentConfirmation extends StatelessWidget {
  const _ResentConfirmation({required this.first});

  final String first;

  @override
  Widget build(final BuildContext context) => Row(
    mainAxisAlignment: MainAxisAlignment.center,
    children: [
      const Icon(Symbols.check_circle, size: 17, color: SyColors.sageDeep),
      const SizedBox(width: 7),
      Text(
        'Invite re-sent to $first',
        style: const TextStyle(
          fontFamily: SyType.sans,
          fontSize: 12.5,
          fontWeight: FontWeight.w600,
          color: SyColors.sageSuccess,
        ),
      ),
    ],
  );
}

// ── Unset: default (spec 04 §19.3) ──────────────────────────────────────────

class _Unset extends StatelessWidget {
  const _Unset();

  @override
  Widget build(final BuildContext context) {
    final SafetyCubit cubit = context.read<SafetyCubit>();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const _Card(
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 16),
            child: Column(
              children: [
                _ChecklistRow(
                  icon: Symbols.person_check,
                  text:
                      "Pick someone who'd pick up at 2am — a sibling, a "
                      'close friend, a parent.',
                ),
                _ChecklistRow(
                  icon: Symbols.system_update,
                  text:
                      'They install Neighbor 911 (free) and set it up — '
                      "that's what lets an alert wake them.",
                ),
                _ChecklistRow(
                  icon: Symbols.link,
                  text:
                      'You send a link invite from here; once they accept, '
                      'your accounts are connected.',
                ),
                _ChecklistRow(
                  icon: Symbols.visibility_off,
                  text:
                      'They see nothing unless you raise an alarm — then a '
                      'critical alert and your location.',
                  last: true,
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 24),
        _PrimaryButton(
          label: 'Choose a trusted contact',
          color: SyColors.red,
          onTap: cubit.trustedContactInvite,
        ),
        const SizedBox(height: 6),
        _TextLink(
          label: 'Not now',
          color: SyColors.muted,
          onTap: () => Navigator.of(context).pop(),
        ),
      ],
    );
  }
}

// ── Shared ──────────────────────────────────────────────────────────────────

class _ContactCard extends StatelessWidget {
  const _ContactCard({
    required this.avatarColor,
    required this.pill,
    this.trailing,
  });

  final Color avatarColor;
  final Widget pill;
  final Widget? trailing;

  @override
  Widget build(final BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final String initial = l10n.trustedContactName.isEmpty
        ? ''
        : l10n.trustedContactName[0];
    return _Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: avatarColor,
                shape: BoxShape.circle,
              ),
              child: Text(
                initial,
                style: const TextStyle(
                  fontFamily: SyType.sans,
                  fontSize: 19,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
            ),
            const SizedBox(width: 13),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.trustedContactName,
                    style: const TextStyle(
                      fontFamily: SyType.serif,
                      fontSize: 18,
                      fontWeight: FontWeight.w500,
                      color: SyColors.ink,
                    ),
                  ),
                  Text(
                    '${l10n.trustedContactRelation} · '
                    '${l10n.trustedContactPhoneMasked}',
                    style: const TextStyle(
                      fontFamily: SyType.sans,
                      fontSize: 12.5,
                      color: SyColors.muted,
                    ),
                  ),
                  const SizedBox(height: 4),
                  pill,
                ],
              ),
            ),
            if (trailing != null) ...[const SizedBox(width: 12), trailing!],
          ],
        ),
      ),
    );
  }
}

class _Pill extends StatelessWidget {
  const _Pill({
    required this.icon,
    required this.label,
    required this.bg,
    required this.fg,
    this.fill = false,
  });

  final IconData icon;
  final String label;
  final Color bg;
  final Color fg;
  final bool fill;

  @override
  Widget build(final BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 2),
    decoration: BoxDecoration(
      color: bg,
      borderRadius: BorderRadius.circular(20),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 13, color: fg, fill: fill ? 1 : 0),
        const SizedBox(width: 4),
        Text(
          label,
          style: TextStyle(
            fontFamily: SyType.sans,
            fontSize: 10.5,
            fontWeight: FontWeight.w700,
            color: fg,
          ),
        ),
      ],
    ),
  );
}

class _Card extends StatelessWidget {
  const _Card({required this.child, this.clip = false});

  final Widget child;
  final bool clip;

  @override
  Widget build(final BuildContext context) => Container(
    clipBehavior: clip ? Clip.antiAlias : Clip.none,
    decoration: BoxDecoration(
      color: SyColors.card,
      borderRadius: BorderRadius.circular(18),
      boxShadow: const [SyColors.cardShadow],
    ),
    child: child,
  );
}

class _ToggleDivider extends StatelessWidget {
  const _ToggleDivider();

  @override
  Widget build(final BuildContext context) => const Padding(
    padding: EdgeInsets.only(left: 16),
    child: Divider(height: 1),
  );
}

class _BackLink extends StatelessWidget {
  const _BackLink({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(final BuildContext context) => GestureDetector(
    onTap: onTap,
    behavior: HitTestBehavior.opaque,
    child: Row(
      children: [
        const Icon(Symbols.arrow_back_ios_new, size: 18, color: SyColors.sage),
        const SizedBox(width: 4),
        Text(
          label,
          style: const TextStyle(
            fontFamily: SyType.sans,
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: SyColors.sage,
          ),
        ),
      ],
    ),
  );
}

class _PrimaryButton extends StatelessWidget {
  const _PrimaryButton({
    required this.label,
    required this.color,
    required this.onTap,
  });

  final String label;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(final BuildContext context) => GestureDetector(
    onTap: onTap,
    behavior: HitTestBehavior.opaque,
    child: Container(
      padding: const EdgeInsets.symmetric(vertical: 15),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Text(
        label,
        style: const TextStyle(
          fontFamily: SyType.sans,
          fontSize: 15,
          fontWeight: FontWeight.w700,
          color: Colors.white,
        ),
      ),
    ),
  );
}

class _MinorButton extends StatelessWidget {
  const _MinorButton({
    required this.label,
    required this.bg,
    required this.fg,
    required this.onTap,
  });

  final String label;
  final Color bg;
  final Color fg;
  final VoidCallback onTap;

  @override
  Widget build(final BuildContext context) => GestureDetector(
    onTap: onTap,
    behavior: HitTestBehavior.opaque,
    child: Container(
      padding: const EdgeInsets.symmetric(vertical: 12),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(13),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontFamily: SyType.sans,
          fontSize: 13,
          fontWeight: FontWeight.w700,
          color: fg,
        ),
      ),
    ),
  );
}

class _TextLink extends StatelessWidget {
  const _TextLink({
    required this.label,
    required this.color,
    required this.onTap,
  });

  final String label;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(final BuildContext context) => TextButton(
    onPressed: onTap,
    child: Text(
      label,
      style: TextStyle(
        fontFamily: SyType.sans,
        fontSize: 13.5,
        fontWeight: FontWeight.w700,
        color: color,
      ),
    ),
  );
}
