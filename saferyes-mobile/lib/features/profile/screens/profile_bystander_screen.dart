// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_symbols_icons/symbols.dart';

import 'package:saferyes/core/theme/sy_colors.dart';
import 'package:saferyes/core/widgets/sy_card.dart';
import 'package:saferyes/core/widgets/sy_rows.dart';
import 'package:saferyes/features/profile/cubit/profile_cubit.dart';
import 'package:saferyes/features/profile/cubit/profile_state.dart';

/// Bystander button (Flic) pairing (spec 05 §8, spec 07 §4.18): intro → scan →
/// found → connected, plus an order sub-flow (order → ordered).
class ProfileBystanderScreen extends StatelessWidget {
  const ProfileBystanderScreen({super.key});

  @override
  Widget build(final BuildContext context) =>
      BlocBuilder<ProfileCubit, ProfileState>(
        builder: (final BuildContext context, final ProfileState state) {
          final ProfileCubit cubit = context.read<ProfileCubit>();
          return switch (state.bystanderStep) {
            BystanderStep.order => _OrderView(cubit: cubit),
            BystanderStep.ordered => _OrderedView(cubit: cubit),
            BystanderStep.scanning => _ScanningView(cubit: cubit),
            BystanderStep.found => _FoundView(cubit: cubit, state: state),
            BystanderStep.done => _DoneView(cubit: cubit, state: state),
            BystanderStep.intro ||
            BystanderStep.none => _IntroView(cubit: cubit),
          };
        },
      );
}

// ── Step: intro ────────────────────────────────────────────────────────────

class _IntroView extends StatelessWidget {
  const _IntroView({required this.cubit});

  final ProfileCubit cubit;

  @override
  Widget build(final BuildContext context) => _FlowScaffold(
    backLabel: 'Safety',
    onBack: () {
      cubit.bystanderClose();
      Navigator.of(context).maybePop();
    },
    title: 'Bystander button',
    children: <Widget>[
      const Center(child: _ButtonGlyph(outer: 88, inner: 56)),
      const Padding(
        padding: EdgeInsets.symmetric(horizontal: 8),
        child: Text(
          "A physical button for when speaking isn't possible — under the "
          'pillow, on the nightstand, anywhere in reach. It works even if your '
          'phone is across the room.',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontFamily: 'Albert Sans',
            fontSize: 13.5,
            color: SyColors.muted,
            height: 1.6,
          ),
        ),
      ),
      const SyCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            SyOverline('What each press means'),
            SizedBox(height: 9),
            _PressRow(
              dotColor: SyColors.goldText3,
              boldText: 'Single press',
              text: ' — yellow: pause and check in',
            ),
            _PressRow(
              dotColor: SyColors.red,
              boldText: 'Double press',
              text: ' — red: everything stops',
            ),
            _PressRow(
              icon: Symbols.sos,
              boldText: 'Press & hold',
              text: ' — silent SOS, exactly like the red button',
            ),
          ],
        ),
      ),
      _GreenPill(
        label: 'Scan for buttons',
        icon: Symbols.bluetooth_searching,
        onTap: cubit.bystanderScan,
      ),
      _TextLink(
        label: r"Don't have one? Order a button — $30, shipped",
        color: SyColors.sage,
        onTap: cubit.bystanderOrder,
      ),
    ],
  );
}

// ── Step: scanning (live BLE scan for a real button) ─────────────────────────

class _ScanningView extends StatelessWidget {
  const _ScanningView({required this.cubit});

  final ProfileCubit cubit;

  @override
  Widget build(final BuildContext context) => _FlowScaffold(
    backLabel: 'Cancel',
    onBack: cubit.bystanderOpen,
    title: 'Looking…',
    children: const <Widget>[
      SizedBox(height: 8),
      Center(
        child: SizedBox(
          width: 44,
          height: 44,
          child: CircularProgressIndicator(
            strokeWidth: 3,
            color: SyColors.sage,
          ),
        ),
      ),
      Padding(
        padding: EdgeInsets.symmetric(horizontal: 8),
        child: Text(
          'Searching over Bluetooth for a button nearby. Give it a press to help '
          'us find it — that press is just for pairing and triggers nothing.',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontFamily: 'Albert Sans',
            fontSize: 13.5,
            color: SyColors.muted,
            height: 1.6,
          ),
        ),
      ),
    ],
  );
}

// ── Step: found ────────────────────────────────────────────────────────────

class _FoundView extends StatelessWidget {
  const _FoundView({required this.cubit, required this.state});

  final ProfileCubit cubit;
  final ProfileState state;

  @override
  Widget build(final BuildContext context) {
    // A real scan supplies the button's id; the demo path leaves it null and
    // we fall back to a placeholder (and the "simulate" phrasing).
    final String? realId = state.bystanderButtonId;
    return _FlowScaffold(
      backLabel: 'Back',
      onBack: cubit.bystanderOpen,
      title: 'Found one',
      children: <Widget>[
        SyCard(
          border: Border.all(color: SyColors.sage, width: 1.5),
          child: Row(
            children: <Widget>[
              const _ButtonGlyph(outer: 44, inner: 26),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      'Safer Yes button ${realId ?? '#A4F2'}',
                      style: const TextStyle(
                        fontFamily: 'Albert Sans',
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: SyColors.ink,
                      ),
                    ),
                    const SizedBox(height: 2),
                    const Text(
                      'Flic 2 · paired · very close',
                      style: TextStyle(
                        fontFamily: 'Albert Sans',
                        fontSize: 12,
                        color: SyColors.muted,
                      ),
                    ),
                  ],
                ),
              ),
              Row(
                children: <Widget>[
                  Container(
                    width: 8,
                    height: 8,
                    decoration: const BoxDecoration(
                      color: SyColors.sageDeep,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 6),
                  const Text(
                    'In range',
                    style: TextStyle(
                      fontFamily: 'Albert Sans',
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: SyColors.sageDeep,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 2),
          child: Text(
            realId == null
                ? "Press the button once now to prove it's yours — that press "
                      "won't trigger anything during setup."
                : 'This button is paired and armed. Place it where a hand '
                      'naturally falls, then finish up.',
            style: const TextStyle(
              fontFamily: 'Albert Sans',
              fontSize: 12.5,
              color: SyColors.muted,
              height: 1.55,
            ),
          ),
        ),
        _GreenPill(
          label: realId == null ? 'Simulate press — connect' : 'Connect',
          onTap: cubit.bystanderConnect,
        ),
      ],
    );
  }
}

// ── Step: order ────────────────────────────────────────────────────────────

class _OrderView extends StatelessWidget {
  const _OrderView({required this.cubit});

  final ProfileCubit cubit;

  @override
  Widget build(final BuildContext context) => _FlowScaffold(
    backLabel: 'Back',
    onBack: cubit.bystanderOpen,
    title: 'Order a button',
    children: <Widget>[
      const SyCard(
        child: Row(
          children: <Widget>[
            _ButtonGlyph(outer: 64, inner: 40),
            SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    'Safer Yes Bystander Button',
                    style: TextStyle(
                      fontFamily: 'Albert Sans',
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: SyColors.ink,
                    ),
                  ),
                  SizedBox(height: 3),
                  Text(
                    'Works offline over Bluetooth · 2-year battery · sweat- '
                    'and splash-resistant (IP44 — not for underwater)',
                    style: TextStyle(
                      fontFamily: 'Albert Sans',
                      fontSize: 12,
                      color: SyColors.muted,
                      height: 1.45,
                    ),
                  ),
                  SizedBox(height: 6),
                  Text.rich(
                    TextSpan(
                      children: <InlineSpan>[
                        TextSpan(
                          text: r'$30',
                          style: TextStyle(
                            fontFamily: 'Lora',
                            fontSize: 20,
                            color: SyColors.ink,
                          ),
                        ),
                        TextSpan(
                          text: ' · free shipping',
                          style: TextStyle(
                            fontFamily: 'Albert Sans',
                            fontSize: 12,
                            color: SyColors.muted,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      const SyCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: <Widget>[
                SyOverline('Ship to'),
                Text(
                  'Edit',
                  style: TextStyle(
                    fontFamily: 'Albert Sans',
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                    color: SyColors.sage,
                  ),
                ),
              ],
            ),
            SizedBox(height: 8),
            Text(
              'Jess Chen',
              style: TextStyle(
                fontFamily: 'Albert Sans',
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: SyColors.ink,
              ),
            ),
            SizedBox(height: 2),
            Text(
              '123 Alder Street, Apt 4B\nBoca Raton, FL 33432',
              style: TextStyle(
                fontFamily: 'Albert Sans',
                fontSize: 13,
                color: SyColors.muted,
                height: 1.5,
              ),
            ),
          ],
        ),
      ),
      const Padding(
        padding: EdgeInsets.symmetric(horizontal: 4),
        child: Text(
          "Ships in plain packaging — nothing on the box says what's inside. "
          'The charge appears as "LL Hardware."',
          style: TextStyle(
            fontFamily: 'Albert Sans',
            fontSize: 11.5,
            color: SyColors.muted,
            height: 1.5,
          ),
        ),
      ),
      _GreenPill(
        label: r'Pay $30 — Apple Pay / Google Pay',
        icon: Symbols.wallet,
        background: const Color(0xFF1A1A1A),
        onTap: cubit.bystanderPay,
      ),
    ],
  );
}

// ── Step: ordered (success) ──────────────────────────────────────────────────

class _OrderedView extends StatelessWidget {
  const _OrderedView({required this.cubit});

  final ProfileCubit cubit;

  @override
  Widget build(final BuildContext context) => _SuccessView(
    icon: Symbols.local_shipping,
    title: 'On its way',
    body: const Text.rich(
      TextSpan(
        children: <InlineSpan>[
          TextSpan(text: 'Arrives '),
          TextSpan(
            text: 'Monday, Jul 8',
            style: TextStyle(fontWeight: FontWeight.w700),
          ),
          TextSpan(
            text:
                ' in plain packaging. When it lands, come back here and tap '
                'Scan — pairing takes ten seconds. Receipt sent to '
                'jess@example.com.',
          ),
        ],
      ),
      textAlign: TextAlign.center,
      style: TextStyle(
        fontFamily: 'Albert Sans',
        fontSize: 13.5,
        color: SyColors.muted,
        height: 1.6,
      ),
    ),
    onDone: () {
      cubit.bystanderClose();
      Navigator.of(context).maybePop();
    },
  );
}

// ── Step: done (connected success) ───────────────────────────────────────────

class _DoneView extends StatelessWidget {
  const _DoneView({required this.cubit, required this.state});

  final ProfileCubit cubit;
  final ProfileState state;

  @override
  Widget build(final BuildContext context) => _SuccessView(
    icon: Symbols.check_circle,
    title: 'Button connected',
    body: Text(
      'Safer Yes ${state.bystanderButtonId ?? '#A4F2'} is armed whenever a '
      'session is listening. Put it where a hand would naturally fall — under '
      'the pillow beats the nightstand. Test it during your next drill.',
      textAlign: TextAlign.center,
      style: const TextStyle(
        fontFamily: 'Albert Sans',
        fontSize: 13.5,
        color: SyColors.muted,
        height: 1.6,
      ),
    ),
    onDone: () {
      cubit.bystanderClose();
      Navigator.of(context).maybePop();
    },
  );
}

// ── Shared pieces ────────────────────────────────────────────────────────────

/// Nested-circle glyph standing in for the physical button.
class _ButtonGlyph extends StatelessWidget {
  const _ButtonGlyph({required this.outer, required this.inner});

  final double outer;
  final double inner;

  @override
  Widget build(final BuildContext context) => Container(
    width: outer,
    height: outer,
    decoration: const BoxDecoration(
      color: SyColors.darkGreen2,
      shape: BoxShape.circle,
      boxShadow: <BoxShadow>[
        BoxShadow(
          color: Color(0x4D26302A),
          offset: Offset(0, 8),
          blurRadius: 20,
        ),
      ],
    ),
    alignment: Alignment.center,
    child: Container(
      width: inner,
      height: inner,
      decoration: BoxDecoration(
        color: const Color(0xFF3A463C),
        shape: BoxShape.circle,
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.15),
          width: 2,
        ),
      ),
    ),
  );
}

class _PressRow extends StatelessWidget {
  const _PressRow({
    required this.boldText,
    required this.text,
    this.dotColor,
    this.icon,
  });

  final String boldText;
  final String text;
  final Color? dotColor;
  final IconData? icon;

  @override
  Widget build(final BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 5),
    child: Row(
      children: <Widget>[
        if (icon != null)
          Icon(icon, size: 16, color: SyColors.red, fill: 1)
        else
          Container(
            width: 10,
            height: 10,
            decoration: BoxDecoration(color: dotColor, shape: BoxShape.circle),
          ),
        const SizedBox(width: 10),
        Expanded(
          child: Text.rich(
            TextSpan(
              children: <InlineSpan>[
                TextSpan(
                  text: boldText,
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                TextSpan(text: text),
              ],
            ),
            style: const TextStyle(
              fontFamily: 'Albert Sans',
              fontSize: 13.5,
              color: SyColors.ink,
            ),
          ),
        ),
      ],
    ),
  );
}

/// Full-width pill CTA, optional leading icon; sage by default.
class _GreenPill extends StatelessWidget {
  const _GreenPill({
    required this.label,
    required this.onTap,
    this.icon,
    this.background = SyColors.sage,
  });

  final String label;
  final VoidCallback onTap;
  final IconData? icon;
  final Color background;

  @override
  Widget build(final BuildContext context) => GestureDetector(
    onTap: onTap,
    behavior: HitTestBehavior.opaque,
    child: Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 15),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: <Widget>[
          if (icon != null) ...<Widget>[
            Icon(icon, size: 20, color: Colors.white),
            const SizedBox(width: 8),
          ],
          Text(
            label,
            style: const TextStyle(
              fontFamily: 'Albert Sans',
              fontSize: 14.5,
              fontWeight: FontWeight.w700,
              color: Colors.white,
            ),
          ),
        ],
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
  Widget build(final BuildContext context) => GestureDetector(
    onTap: onTap,
    behavior: HitTestBehavior.opaque,
    child: Padding(
      padding: const EdgeInsets.all(2),
      child: Center(
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontFamily: 'Albert Sans',
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: color,
          ),
        ),
      ),
    ),
  );
}

/// Light scaffold for the intro / found / order steps with a configurable back.
class _FlowScaffold extends StatelessWidget {
  const _FlowScaffold({
    required this.backLabel,
    required this.onBack,
    required this.title,
    required this.children,
  });

  final String backLabel;
  final VoidCallback onBack;
  final String title;
  final List<Widget> children;

  @override
  Widget build(final BuildContext context) => Scaffold(
    backgroundColor: SyColors.canvas,
    body: SafeArea(
      bottom: false,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 24, 24, 30),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Align(
              alignment: Alignment.centerLeft,
              child: SyBackRow(label: backLabel, onTap: onBack),
            ),
            const SizedBox(height: 13),
            Text(
              title,
              style: const TextStyle(
                fontFamily: 'Lora',
                fontSize: 26,
                fontWeight: FontWeight.w500,
                color: SyColors.ink,
              ),
            ),
            const SizedBox(height: 13),
            for (final (int i, Widget child) in children.indexed) ...<Widget>[
              if (i > 0) const SizedBox(height: 13),
              child,
            ],
          ],
        ),
      ),
    ),
  );
}

/// Centered success end-state shared by the ordered / connected steps.
class _SuccessView extends StatelessWidget {
  const _SuccessView({
    required this.icon,
    required this.title,
    required this.body,
    required this.onDone,
  });

  final IconData icon;
  final String title;
  final Widget body;
  final VoidCallback onDone;

  @override
  Widget build(final BuildContext context) => Scaffold(
    backgroundColor: SyColors.canvas,
    body: SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(26, 24, 26, 30),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Center(
              child: Container(
                width: 80,
                height: 80,
                decoration: const BoxDecoration(
                  color: SyColors.sageTint,
                  shape: BoxShape.circle,
                ),
                alignment: Alignment.center,
                child: Icon(icon, size: 38, color: SyColors.sageDeep, fill: 1),
              ),
            ),
            const SizedBox(height: 15),
            Center(
              child: Text(
                title,
                style: const TextStyle(
                  fontFamily: 'Lora',
                  fontSize: 25,
                  fontWeight: FontWeight.w500,
                  color: SyColors.ink,
                ),
              ),
            ),
            const SizedBox(height: 15),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: body,
            ),
            const SizedBox(height: 22),
            _GreenPill(label: 'Done', onTap: onDone),
          ],
        ),
      ),
    ),
  );
}
