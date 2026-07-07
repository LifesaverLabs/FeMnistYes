// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_symbols_icons/symbols.dart';

import 'package:saferyes/core/theme/sy_colors.dart';
import 'package:saferyes/core/theme/sy_typography.dart';
import 'package:saferyes/features/security/cubit/security_cubit.dart';
import 'package:saferyes/features/security/cubit/security_state.dart';
import 'package:saferyes/l10n/app_localizations.dart';

/// Opens the Security settings screen (spec 04 §4) with its Change-PIN (§16)
/// and Duress-PIN (§18) sub-flows, driven by the ambient [SecurityCubit].
Future<void> showSecurity(final BuildContext context) {
  final SecurityCubit cubit = context.read<SecurityCubit>();
  return Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (final _) => BlocProvider<SecurityCubit>.value(
        value: cubit,
        child: const SecurityScreen(),
      ),
    ),
  );
}

/// Security settings + the Change-PIN / Duress-PIN sub-screens. Which view is
/// shown is derived from [SecurityState] (`changePinOpen` / `duressOpen`), so
/// the base list, change-PIN keypad, and duress flow all live behind one route.
class SecurityScreen extends StatelessWidget {
  const SecurityScreen({super.key});

  @override
  Widget build(final BuildContext context) {
    final SecurityCubit cubit = context.watch<SecurityCubit>();
    final SecurityState state = cubit.state;

    return Scaffold(
      backgroundColor: SyColors.canvas,
      body: SafeArea(
        child: state.duressOpen
            ? _DuressView(cubit: cubit, state: state)
            : state.changePinOpen
            ? _ChangePinView(cubit: cubit, state: state)
            : _SettingsView(cubit: cubit, state: state),
      ),
    );
  }
}

// ── Shared bits ────────────────────────────────────────────────────────────

class _BackLink extends StatelessWidget {
  const _BackLink({required this.label, required this.onBack});

  final String label;
  final VoidCallback onBack;

  @override
  Widget build(final BuildContext context) => GestureDetector(
    onTap: onBack,
    behavior: HitTestBehavior.opaque,
    child: Align(
      alignment: Alignment.centerLeft,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Symbols.arrow_back_ios_new, size: 18, color: SyColors.ink),
          const SizedBox(width: 6),
          Text(
            label,
            style: const TextStyle(
              fontFamily: SyType.sans,
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: SyColors.ink,
            ),
          ),
        ],
      ),
    ),
  );
}

class _PinDots extends StatelessWidget {
  const _PinDots({required this.filled, required this.color});

  final int filled;
  final Color color;

  @override
  Widget build(final BuildContext context) => Row(
    mainAxisAlignment: MainAxisAlignment.center,
    children: <Widget>[
      for (int i = 0; i < 4; i++)
        Container(
          margin: const EdgeInsets.symmetric(horizontal: 7.5),
          width: 15,
          height: 15,
          decoration: BoxDecoration(
            color: i < filled ? color : Colors.transparent,
            shape: BoxShape.circle,
            border: Border.all(color: color, width: 1.5),
          ),
        ),
    ],
  );
}

class _Keypad extends StatelessWidget {
  const _Keypad({required this.onDigit, required this.onBackspace});

  final ValueChanged<String> onDigit;
  final VoidCallback onBackspace;

  @override
  Widget build(final BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: <Widget>[
      for (final List<String> row in const <List<String>>[
        <String>['1', '2', '3'],
        <String>['4', '5', '6'],
        <String>['7', '8', '9'],
        <String>['', '0', 'del'],
      ])
        Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              for (final String key in row)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 6),
                  child: _Key(
                    label: key,
                    onDigit: onDigit,
                    onBackspace: onBackspace,
                  ),
                ),
            ],
          ),
        ),
    ],
  );
}

class _Key extends StatelessWidget {
  const _Key({
    required this.label,
    required this.onDigit,
    required this.onBackspace,
  });

  final String label;
  final ValueChanged<String> onDigit;
  final VoidCallback onBackspace;

  @override
  Widget build(final BuildContext context) {
    if (label.isEmpty) {
      return const SizedBox(width: 68, height: 58);
    }
    final bool back = label == 'del';
    return SizedBox(
      width: 68,
      height: 58,
      child: Material(
        color: SyColors.card,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: back ? onBackspace : () => onDigit(label),
          child: Center(
            child: back
                ? const Icon(Symbols.backspace, size: 23, color: SyColors.ink)
                : Text(
                    label,
                    style: const TextStyle(
                      fontFamily: SyType.sans,
                      fontSize: 23,
                      fontWeight: FontWeight.w600,
                      color: SyColors.ink,
                    ),
                  ),
          ),
        ),
      ),
    );
  }
}

class _DoneButton extends StatelessWidget {
  const _DoneButton({required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(final BuildContext context) => SizedBox(
    width: double.infinity,
    child: FilledButton(onPressed: onPressed, child: const Text('Done')),
  );
}

// ── Settings list (spec 04 §4) ─────────────────────────────────────────────

class _SettingsView extends StatelessWidget {
  const _SettingsView({required this.cubit, required this.state});

  final SecurityCubit cubit;
  final SecurityState state;

  @override
  Widget build(final BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 30),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          _BackLink(
            label: 'Profile',
            onBack: () => Navigator.of(context).pop(),
          ),
          const SizedBox(height: 16),
          Text('Security', style: SyType.screenTitle.copyWith(fontSize: 26)),
          const SizedBox(height: 16),
          DecoratedBox(
            decoration: BoxDecoration(
              color: SyColors.card,
              borderRadius: BorderRadius.circular(20),
              boxShadow: const <BoxShadow>[SyColors.cardShadow],
            ),
            child: Column(
              children: <Widget>[
                _Row(
                  icon: Symbols.familiar_face_and_zone,
                  iconColor: SyColors.sage,
                  title: 'Face ID / fingerprint',
                  sub: 'Unlocks the app, signs attestations',
                  trailing: Switch(
                    value: state.biometricEnabled,
                    activeThumbColor: SyColors.card,
                    activeTrackColor: SyColors.sage,
                    onChanged: (final bool v) =>
                        cubit.setBiometricEnabled(enabled: v),
                  ),
                ),
                const _Divider(),
                _Row(
                  icon: Symbols.pin,
                  iconColor: SyColors.sage,
                  title: 'Backup PIN',
                  sub: 'For when biometrics can’t read',
                  onTap: cubit.changePinOpen,
                  trailing: _Pill(
                    label: 'Change',
                    color: SyColors.sage,
                    background: SyColors.sageTint,
                    onTap: cubit.changePinOpen,
                  ),
                ),
                const _Divider(),
                _Row(
                  icon: Symbols.lock_person,
                  iconColor: SyColors.red,
                  title: 'Duress PIN',
                  sub: state.duressSet
                      ? l10n.kDuressRowSubOn
                      : l10n.kDuressRowSubOff,
                  onTap: cubit.duressOpen,
                  trailing: _Pill(
                    label: state.duressSet
                        ? l10n.kDuressActionChange
                        : l10n.kDuressActionSetUp,
                    color: SyColors.red,
                    background: SyColors.redTint,
                    onTap: cubit.duressOpen,
                  ),
                ),
                const _Divider(),
                const _Row(
                  icon: Symbols.lock_clock,
                  iconColor: SyColors.sage,
                  title: 'Journal auto-lock',
                  sub: 'Re-locks after 2 minutes away',
                  trailing: _Status(label: 'On'),
                ),
                const _Divider(),
                const _Row(
                  icon: Symbols.key,
                  iconColor: SyColors.sage,
                  title: 'Signing keys',
                  sub: 'enclave 4F2A…9C1D · created May 1',
                  subMono: true,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Divider extends StatelessWidget {
  const _Divider();

  @override
  Widget build(final BuildContext context) => const Padding(
    padding: EdgeInsets.only(left: 50),
    child: Divider(height: 1, thickness: 1, color: SyColors.sageTint2),
  );
}

class _Row extends StatelessWidget {
  const _Row({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.sub,
    this.trailing,
    this.onTap,
    this.subMono = false,
  });

  final IconData icon;
  final Color iconColor;
  final String title;
  final String sub;
  final Widget? trailing;
  final VoidCallback? onTap;
  final bool subMono;

  @override
  Widget build(final BuildContext context) {
    final Widget content = Padding(
      padding: const EdgeInsets.fromLTRB(18, 14, 18, 14),
      child: Row(
        children: <Widget>[
          Icon(icon, size: 21, color: iconColor),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  title,
                  style: const TextStyle(
                    fontFamily: SyType.sans,
                    fontSize: 14.5,
                    fontWeight: FontWeight.w600,
                    color: SyColors.ink,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  sub,
                  style: TextStyle(
                    fontFamily: subMono ? 'monospace' : SyType.sans,
                    fontSize: 12,
                    color: SyColors.muted,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
          if (trailing != null) ...<Widget>[
            const SizedBox(width: 12),
            trailing!,
          ],
        ],
      ),
    );
    if (onTap == null) {
      return content;
    }
    return InkWell(onTap: onTap, child: content);
  }
}

class _Pill extends StatelessWidget {
  const _Pill({
    required this.label,
    required this.color,
    required this.background,
    required this.onTap,
  });

  final String label;
  final Color color;
  final Color background;
  final VoidCallback onTap;

  @override
  Widget build(final BuildContext context) => GestureDetector(
    onTap: onTap,
    behavior: HitTestBehavior.opaque,
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontFamily: SyType.sans,
          fontSize: 12,
          fontWeight: FontWeight.w700,
          color: color,
        ),
      ),
    ),
  );
}

class _Status extends StatelessWidget {
  const _Status({required this.label});

  final String label;

  @override
  Widget build(final BuildContext context) => Text(
    label,
    style: const TextStyle(
      fontFamily: SyType.sans,
      fontSize: 12.5,
      fontWeight: FontWeight.w700,
      color: SyColors.sageDeep,
    ),
  );
}

// ── Change PIN (spec 04 §16) ───────────────────────────────────────────────

class _ChangePinView extends StatelessWidget {
  const _ChangePinView({required this.cubit, required this.state});

  final SecurityCubit cubit;
  final SecurityState state;

  @override
  Widget build(final BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(26, 16, 26, 30),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          _BackLink(label: 'Security', onBack: cubit.changePinClose),
          Expanded(
            child: state.changePinDone
                ? _ChangePinDone(l10n: l10n, onDone: cubit.changePinClose)
                : _ChangePinEntry(cubit: cubit, state: state, l10n: l10n),
          ),
        ],
      ),
    );
  }
}

class _ChangePinEntry extends StatelessWidget {
  const _ChangePinEntry({
    required this.cubit,
    required this.state,
    required this.l10n,
  });

  final SecurityCubit cubit;
  final SecurityState state;
  final AppLocalizations l10n;

  @override
  Widget build(final BuildContext context) => Column(
    children: <Widget>[
      const SizedBox(height: 6),
      Text(
        l10n.kChangePinTitle,
        textAlign: TextAlign.center,
        style: SyType.screenTitle.copyWith(fontSize: 24),
      ),
      const SizedBox(height: 6),
      Text(
        l10n.kChangePinSub,
        textAlign: TextAlign.center,
        style: SyType.caption.copyWith(fontSize: 13),
      ),
      const SizedBox(height: 18),
      _PinDots(filled: state.changePinDigits, color: SyColors.sage),
      const SizedBox(height: 22),
      _Keypad(
        onDigit: cubit.changePinDigit,
        onBackspace: cubit.changePinBackspace,
      ),
    ],
  );
}

class _ChangePinDone extends StatelessWidget {
  const _ChangePinDone({required this.l10n, required this.onDone});

  final AppLocalizations l10n;
  final VoidCallback onDone;

  @override
  Widget build(final BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: <Widget>[
      const Spacer(),
      const _IconDisc(
        size: 78,
        background: SyColors.sageTint,
        icon: Symbols.check_circle,
        iconColor: SyColors.sageDeep,
      ),
      const SizedBox(height: 16),
      Text(
        l10n.kChangePinDoneTitle,
        textAlign: TextAlign.center,
        style: SyType.screenTitle.copyWith(fontSize: 23),
      ),
      const SizedBox(height: 10),
      Text(
        l10n.kChangePinDoneBody,
        textAlign: TextAlign.center,
        style: SyType.caption.copyWith(fontSize: 13, height: 1.5),
      ),
      const Spacer(),
      _DoneButton(onPressed: onDone),
    ],
  );
}

// ── Duress PIN (spec 04 §18) ───────────────────────────────────────────────

class _DuressView extends StatelessWidget {
  const _DuressView({required this.cubit, required this.state});

  final SecurityCubit cubit;
  final SecurityState state;

  @override
  Widget build(final BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(26, 16, 26, 30),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          _BackLink(label: 'Security', onBack: cubit.duressClose),
          const SizedBox(height: 8),
          Expanded(
            child: switch (state.duressStage) {
              1 => _DuressEnter(cubit: cubit, state: state, l10n: l10n),
              2 => _DuressDone(l10n: l10n, onDone: cubit.duressClose),
              _ => _DuressIntro(cubit: cubit, state: state, l10n: l10n),
            },
          ),
        ],
      ),
    );
  }
}

class _DuressIntro extends StatelessWidget {
  const _DuressIntro({
    required this.cubit,
    required this.state,
    required this.l10n,
  });

  final SecurityCubit cubit;
  final SecurityState state;
  final AppLocalizations l10n;

  @override
  Widget build(final BuildContext context) => SingleChildScrollView(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        const _IconDisc(
          size: 64,
          background: SyColors.redTint2,
          icon: Symbols.lock_person,
          iconColor: SyColors.red,
        ),
        const SizedBox(height: 14),
        Text(
          l10n.kDuressIntroTitle,
          style: SyType.screenTitle.copyWith(fontSize: 25, height: 1.2),
        ),
        const SizedBox(height: 12),
        const Text.rich(
          TextSpan(
            style: TextStyle(
              fontFamily: SyType.sans,
              fontSize: 14,
              color: SyColors.ink2Alt,
              height: 1.6,
            ),
            children: <InlineSpan>[
              TextSpan(
                text: 'If someone forces you to unlock your phone, enter your ',
              ),
              TextSpan(
                text: 'duress PIN',
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
              TextSpan(
                text:
                    ' instead of your real one. The app opens and looks '
                    'completely normal — but a silent Neighbor 911 alert goes '
                    'out with your location. No sound, no screen change, '
                    'nothing the other person can see.',
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          decoration: BoxDecoration(
            color: SyColors.card,
            borderRadius: BorderRadius.circular(16),
            boxShadow: const <BoxShadow>[SyColors.cardShadow],
          ),
          child: const Column(
            children: <Widget>[
              _Bullet(
                icon: Symbols.visibility_off,
                text: 'Opens the real app so nothing looks off',
                divider: true,
              ),
              _Bullet(
                icon: Symbols.notifications_active,
                text:
                    'Silently alerts Neighbor 911 with your safe-place location',
                divider: true,
              ),
              _Bullet(
                icon: Symbols.key_off,
                text: 'Must be different from your unlock and backup PINs',
                divider: false,
              ),
            ],
          ),
        ),
        const SizedBox(height: 22),
        SizedBox(
          width: double.infinity,
          child: FilledButton(
            style: FilledButton.styleFrom(backgroundColor: SyColors.red),
            onPressed: cubit.duressStart,
            child: Text(l10n.kDuressEnterTitle),
          ),
        ),
        if (state.duressSet)
          TextButton(
            onPressed: cubit.duressRemove,
            child: Text(
              l10n.kDuressRemove,
              style: const TextStyle(
                fontFamily: SyType.sans,
                fontSize: 13.5,
                fontWeight: FontWeight.w700,
                color: SyColors.muted,
              ),
            ),
          ),
      ],
    ),
  );
}

class _Bullet extends StatelessWidget {
  const _Bullet({
    required this.icon,
    required this.text,
    required this.divider,
  });

  final IconData icon;
  final String text;
  final bool divider;

  @override
  Widget build(final BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(vertical: 12),
    decoration: BoxDecoration(
      border: divider
          ? const Border(bottom: BorderSide(color: SyColors.sageTint2))
          : null,
    ),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Icon(icon, size: 19, color: SyColors.sage),
        const SizedBox(width: 11),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(
              fontFamily: SyType.sans,
              fontSize: 12.5,
              color: SyColors.ink2,
              height: 1.5,
            ),
          ),
        ),
      ],
    ),
  );
}

class _DuressEnter extends StatelessWidget {
  const _DuressEnter({
    required this.cubit,
    required this.state,
    required this.l10n,
  });

  final SecurityCubit cubit;
  final SecurityState state;
  final AppLocalizations l10n;

  @override
  Widget build(final BuildContext context) => Column(
    children: <Widget>[
      const SizedBox(height: 6),
      Text(
        l10n.kDuressEnterTitle,
        textAlign: TextAlign.center,
        style: SyType.screenTitle.copyWith(fontSize: 24),
      ),
      const SizedBox(height: 8),
      Text(
        l10n.kDuressEnterSub,
        textAlign: TextAlign.center,
        style: SyType.caption.copyWith(fontSize: 13, height: 1.45),
      ),
      const SizedBox(height: 18),
      _PinDots(filled: state.duressDigits, color: SyColors.red),
      const SizedBox(height: 22),
      _Keypad(onDigit: cubit.duressDigit, onBackspace: cubit.duressBackspace),
    ],
  );
}

class _DuressDone extends StatelessWidget {
  const _DuressDone({required this.l10n, required this.onDone});

  final AppLocalizations l10n;
  final VoidCallback onDone;

  @override
  Widget build(final BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: <Widget>[
      const Spacer(),
      const _IconDisc(
        size: 78,
        background: SyColors.redTint2,
        icon: Symbols.verified_user,
        iconColor: SyColors.red,
      ),
      const SizedBox(height: 16),
      Text(
        l10n.kDuressDoneTitle,
        textAlign: TextAlign.center,
        style: SyType.screenTitle.copyWith(fontSize: 23),
      ),
      const SizedBox(height: 10),
      Text(
        l10n.kDuressDoneBody,
        textAlign: TextAlign.center,
        style: SyType.caption.copyWith(fontSize: 13, height: 1.55),
      ),
      const Spacer(),
      _DoneButton(onPressed: onDone),
    ],
  );
}

class _IconDisc extends StatelessWidget {
  const _IconDisc({
    required this.size,
    required this.background,
    required this.icon,
    required this.iconColor,
  });

  final double size;
  final Color background;
  final IconData icon;
  final Color iconColor;

  @override
  Widget build(final BuildContext context) => Center(
    child: Container(
      width: size,
      height: size,
      decoration: BoxDecoration(color: background, shape: BoxShape.circle),
      alignment: Alignment.center,
      child: Icon(icon, size: size * 0.46, color: iconColor, fill: 1),
    ),
  );
}
