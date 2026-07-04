// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_symbols_icons/symbols.dart';

import 'package:saferyes/core/theme/sy_colors.dart';
import 'package:saferyes/core/theme/sy_typography.dart';
import 'package:saferyes/features/consent_pulse/cubit/consent_pulse_cubit.dart';
import 'package:saferyes/features/places/cubit/places_cubit.dart';
import 'package:saferyes/features/places/models/place_logic.dart';
import 'package:saferyes/features/places/place_label.dart';
import 'package:saferyes/features/safety/cubit/safety_cubit.dart';
import 'package:saferyes/l10n/app_localizations.dart';

/// The flows a Safety card can open (wired to real screens in later slices).
enum SafetyFlow {
  practiceSafewords,
  changeWords,
  places,
  emergencyStyle,
  trustedContact,
  drill,
  bystander,
  voiceCheck,
  consentPulse,
}

/// Safety tab (spec 01 §5): safewords, safe places, emergency rows, drill promo.
class SafetyScreen extends StatelessWidget {
  const SafetyScreen({super.key, this.onOpenFlow});

  final ValueChanged<SafetyFlow>? onOpenFlow;

  void _open(final SafetyFlow flow) => onOpenFlow?.call(flow);

  @override
  Widget build(final BuildContext context) => SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(24, 64, 24, 120),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('Safety', style: SyType.screenTitle.copyWith(fontSize: 28)),
          const SizedBox(height: 16),
          _SafewordsCard(
            onPractice: () => _open(SafetyFlow.practiceSafewords),
            onChange: () => _open(SafetyFlow.changeWords),
          ),
          const SizedBox(height: 16),
          _SafePlacesCard(onManage: () => _open(SafetyFlow.places)),
          const SizedBox(height: 16),
          _EmergencyCard(
            onEmergencyStyle: () => _open(SafetyFlow.emergencyStyle),
            onTrustedContact: () => _open(SafetyFlow.trustedContact),
            onTraining: () => _open(SafetyFlow.drill),
            onBystander: () => _open(SafetyFlow.bystander),
            onVoiceCheck: () => _open(SafetyFlow.voiceCheck),
            onConsentPulse: () => _open(SafetyFlow.consentPulse),
          ),
          const SizedBox(height: 16),
          _DrillPromo(onTap: () => _open(SafetyFlow.drill)),
        ],
      ),
    );
}

// ── Shared ─────────────────────────────────────────────────────────────────

class _Card extends StatelessWidget {
  const _Card({required this.child, this.clip = false});

  final Widget child;
  final bool clip;

  @override
  Widget build(final BuildContext context) => Container(
      clipBehavior: clip ? Clip.antiAlias : Clip.none,
      decoration: BoxDecoration(
        color: SyColors.card,
        borderRadius: BorderRadius.circular(20),
        boxShadow: const [SyColors.cardShadow],
      ),
      child: child,
    );
}

TextStyle _title(final double size) => TextStyle(
  fontFamily: SyType.sans,
  fontSize: size,
  fontWeight: FontWeight.w600,
  color: SyColors.ink,
);

const Icon _chevron = Icon(Symbols.chevron_right, size: 20, color: SyColors.mutedLight);

// ── Safewords (spec 01 §5.1) ───────────────────────────────────────────────

class _SafewordsCard extends StatelessWidget {
  const _SafewordsCard({required this.onPractice, required this.onChange});

  final VoidCallback onPractice;
  final VoidCallback onChange;

  @override
  Widget build(final BuildContext context) => _Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('YOUR SAFEWORDS', style: SyType.overline(size: 13)),
            const SizedBox(height: 10),
            const _SafewordRow(color: SyColors.red, word: '“Red light”', sub: 'Stops everything, both phones alert'),
            const _SafewordRow(color: SyColors.goldText3, word: '“Yellow”', sub: 'Slow down and check in'),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(child: _SecondaryButton(label: 'Practice saying them', onTap: onPractice)),
                const SizedBox(width: 10),
                Expanded(child: _SecondaryButton(label: 'Change words', onTap: onChange)),
              ],
            ),
          ],
        ),
      ),
    );
}

class _SafewordRow extends StatelessWidget {
  const _SafewordRow({required this.color, required this.word, required this.sub});

  final Color color;
  final String word;
  final String sub;

  @override
  Widget build(final BuildContext context) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Container(width: 10, height: 10, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(word, style: _title(15)),
                Text(sub, style: SyType.caption),
              ],
            ),
          ),
        ],
      ),
    );
}

class _SecondaryButton extends StatelessWidget {
  const _SecondaryButton({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(final BuildContext context) => GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10),
        alignment: Alignment.center,
        decoration: BoxDecoration(color: SyColors.sageTint, borderRadius: BorderRadius.circular(14)),
        child: Text(
          label,
          style: const TextStyle(fontFamily: SyType.sans, fontSize: 13, fontWeight: FontWeight.w700, color: SyColors.sage),
        ),
      ),
    );
}

// ── Safe places (spec 01 §5.2) ─────────────────────────────────────────────

IconData _placeIcon(final String? name) => switch (name) {
  'bed' => Symbols.bed,
  'cabin' => Symbols.cabin,
  'apartment' => Symbols.apartment,
  _ => Symbols.place,
};

class _SafePlacesCard extends StatelessWidget {
  const _SafePlacesCard({required this.onManage});

  final VoidCallback onManage;

  @override
  Widget build(final BuildContext context) {
    final places = context.watch<PlacesCubit>().state;
    final l10n = AppLocalizations.of(context);
    final active = places.activePlace;
    final String sub = active == null ? 'Pick where tonight is happening' : formatPlace(active);
    return _Card(
      clip: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 14, 18, 12),
            child: Row(
              children: [
                const Icon(Symbols.location_on, size: 21, color: SyColors.sage),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Safe places', style: _title(14.5)),
                      const Text('Exact indoor directions for 911 — floor, unit, entry codes', style: SyType.caption),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Container(
            margin: const EdgeInsets.fromLTRB(16, 0, 16, 13),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(color: const Color(0xFFF4F7F1), borderRadius: BorderRadius.circular(14)),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(_placeIcon(active?.icon), size: 20, color: SyColors.sage, fill: 1),
                const SizedBox(width: 11),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('ACTIVE TONIGHT · AUTO-DETECTED', style: SyType.overline(size: 10, color: SyColors.sage)),
                      const SizedBox(height: 2),
                      Text(activePlaceLabel(places, l10n), style: _title(14).copyWith(fontWeight: FontWeight.w700)),
                      Text(sub, style: const TextStyle(fontFamily: SyType.sans, fontSize: 12, color: Color(0xFF6C7264))),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const Padding(padding: EdgeInsets.only(left: 50), child: Divider(height: 1)),
          _Row(
            icon: Symbols.tune,
            title: 'Manage safe places',
            sub: "Your places + your partner's, shared both ways",
            onTap: onManage,
          ),
        ],
      ),
    );
  }
}

// ── Emergency grouped rows (spec 01 §5.3) ──────────────────────────────────

class _EmergencyCard extends StatelessWidget {
  const _EmergencyCard({
    required this.onEmergencyStyle,
    required this.onTrustedContact,
    required this.onTraining,
    required this.onBystander,
    required this.onVoiceCheck,
    required this.onConsentPulse,
  });

  final VoidCallback onEmergencyStyle;
  final VoidCallback onTrustedContact;
  final VoidCallback onTraining;
  final VoidCallback onBystander;
  final VoidCallback onVoiceCheck;
  final VoidCallback onConsentPulse;

  @override
  Widget build(final BuildContext context) {
    final safety = context.watch<SafetyCubit>().state;
    final pulse = context.watch<ConsentPulseCubit>().state;
    final l10n = AppLocalizations.of(context);
    return _Card(
      clip: true,
      child: Column(
        children: [
          const _Row(
            icon: Symbols.health_and_safety,
            title: 'Emergency dispatch',
            sub: 'Neighbor 911 — nearby neighbors + text-to-911 you send',
            trailing: _StatusDot(label: 'Connected'),
          ),
          const _Divider(),
          _Row(
            icon: Symbols.contact_emergency,
            title: 'Trusted contact',
            sub: safety.trustedContactSet
                ? '${l10n.trustedContactName} · alerted on wake/alarm/red'
                : 'Choose someone to alert in an emergency',
            trailing: safety.trustedContactSet
                ? const _StatusDot(label: 'Linked')
                : null,
            onTap: onTrustedContact,
          ),
          const _Divider(),
          _Row(
            icon: Symbols.vpn_lock,
            iconColor: Color(safety.vpnStatusColor),
            title: 'VPN & location',
            sub: safety.vpnOn ? l10n.vpnOnStatus : l10n.vpnOffStatus,
            subColor: Color(safety.vpnStatusColor),
            trailing: _MiniToggle(
              key: const ValueKey('vpnToggle'),
              on: safety.vpnOn,
              onTap: () => context.read<SafetyCubit>().vpnToggle(),
            ),
          ),
          const _Divider(),
          _Row(
            icon: Symbols.tune,
            title: 'Emergency style',
            sub: 'Silent alarm · coached separation · both',
            onTap: onEmergencyStyle,
          ),
          const _Divider(),
          _Row(
            icon: Symbols.self_improvement,
            title: 'Cooling-down training',
            sub: 'Stop · Separate · Settle · Talk — drilled every few months',
            onTap: onTraining,
          ),
          const _Divider(),
          _Row(
            icon: Symbols.bluetooth,
            title: 'Bystander button',
            sub: r'Flic — press anytime for silent help · $30 in-app',
            onTap: onBystander,
          ),
          const _Divider(),
          _Row(
            icon: Symbols.graphic_eq,
            title: 'Voice check',
            sub: 'Your voice, verified 3 days ago',
            onTap: onVoiceCheck,
          ),
          const _Divider(),
          _Row(
            icon: Symbols.favorite,
            iconFill: true,
            title: 'Consent pulse',
            sub: pulse.on
                ? 'On · gentle “Yes, yes” nudge every ${pulse.intervalMin} min'
                : 'Off · optional enthusiasm nudge',
            trailing: pulse.on ? const _StatusDot(label: 'On') : null,
            onTap: onConsentPulse,
          ),
        ],
      ),
    );
  }
}

class _StatusDot extends StatelessWidget {
  const _StatusDot({required this.label});

  final String label;

  @override
  Widget build(final BuildContext context) => Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(width: 8, height: 8, decoration: const BoxDecoration(color: SyColors.sageDeep, shape: BoxShape.circle)),
        const SizedBox(width: 6),
        Text(label, style: const TextStyle(fontFamily: SyType.sans, fontSize: 12.5, fontWeight: FontWeight.w600, color: SyColors.sageDeep)),
      ],
    );
}

class _MiniToggle extends StatelessWidget {
  const _MiniToggle({required this.on, required this.onTap, super.key});

  final bool on;
  final VoidCallback onTap;

  @override
  Widget build(final BuildContext context) => GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        width: 44,
        height: 26,
        padding: const EdgeInsets.all(2),
        decoration: BoxDecoration(
          color: on ? SyColors.red : const Color(0xFFD4D9CE),
          borderRadius: BorderRadius.circular(14),
        ),
        alignment: on ? Alignment.centerRight : Alignment.centerLeft,
        child: Container(
          width: 22,
          height: 22,
          decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
        ),
      ),
    );
}

// ── Drill promo (spec 01 §5.4) ─────────────────────────────────────────────

class _DrillPromo extends StatelessWidget {
  const _DrillPromo({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(final BuildContext context) => GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(color: SyColors.darkGreen2, borderRadius: BorderRadius.circular(20)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Run the 30-second drill', style: TextStyle(fontFamily: SyType.serif, fontSize: 17, color: Colors.white)),
            const SizedBox(height: 4),
            const Text(
              "Stop, Separate, Settle, Talk — practiced in daylight so it's muscle "
              'memory at midnight.',
              style: TextStyle(fontFamily: SyType.sans, fontSize: 12.5, color: SyColors.mutedLight, height: 1.5),
            ),
            const SizedBox(height: 12),
            Align(
              alignment: Alignment.centerLeft,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 9),
                decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14)),
                child: const Text('Start drill', style: TextStyle(fontFamily: SyType.sans, fontSize: 13, fontWeight: FontWeight.w700, color: SyColors.darkGreen2)),
              ),
            ),
          ],
        ),
      ),
    );
}

// ── Grouped-row primitives ─────────────────────────────────────────────────

class _Divider extends StatelessWidget {
  const _Divider();

  @override
  Widget build(final BuildContext context) =>
      const Padding(padding: EdgeInsets.only(left: 50), child: Divider(height: 1));
}

class _Row extends StatelessWidget {
  const _Row({
    required this.icon,
    required this.title,
    required this.sub,
    this.onTap,
    this.trailing,
    this.iconColor = SyColors.sage,
    this.iconFill = false,
    this.subColor,
  });

  final IconData icon;
  final String title;
  final String sub;
  final VoidCallback? onTap;
  final Widget? trailing;
  final Color iconColor;
  final bool iconFill;
  final Color? subColor;

  @override
  Widget build(final BuildContext context) => GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
        child: Row(
          children: [
            Icon(icon, size: 21, color: iconColor, fill: iconFill ? 1 : 0),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: _title(14.5)),
                  Text(sub, style: SyType.caption.copyWith(color: subColor ?? SyColors.muted)),
                ],
              ),
            ),
            if (trailing != null) trailing! else if (onTap != null) _chevron,
          ],
        ),
      ),
    );
}
