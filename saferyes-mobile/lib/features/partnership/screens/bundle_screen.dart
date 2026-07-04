// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_symbols_icons/symbols.dart';

import 'package:saferyes/core/theme/sy_colors.dart';
import 'package:saferyes/core/theme/sy_typography.dart';
import 'package:saferyes/core/widgets/sy_buttons.dart';
import 'package:saferyes/core/widgets/sy_card.dart';
import 'package:saferyes/core/widgets/sy_rows.dart';
import 'package:saferyes/features/partnership/cubit/partnership_cubit.dart';
import 'package:saferyes/l10n/app_localizations.dart';

/// Pushes the partner-app bundle redemption screen (spec 04 §12). Resets the
/// bundle input via `openBundle` before showing it.
Future<void> showBundle(final BuildContext context) {
  context.read<PartnershipCubit>().openBundle();
  return Navigator.of(
    context,
  ).push(MaterialPageRoute<void>(builder: (final _) => const BundleScreen()));
}

/// Redeem a membership code from a partnered dating app (spec 04 §12). The
/// prototype always yields the "no partnerships yet" result (`kBundleNoMatch`).
class BundleScreen extends StatefulWidget {
  const BundleScreen({super.key});

  @override
  State<BundleScreen> createState() => _BundleScreenState();
}

class _BundleScreenState extends State<BundleScreen> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(
      text: context.read<PartnershipCubit>().state.bundleCode,
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(final BuildContext context) {
    final PartnershipCubit cubit = context.watch<PartnershipCubit>();
    final AppLocalizations l10n = AppLocalizations.of(context);
    final bool canRedeem = cubit.state.bundleCode.trim().isNotEmpty;

    return Scaffold(
      backgroundColor: SyColors.canvas,
      body: SafeArea(
        bottom: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 24, 24, 40),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Align(
                alignment: Alignment.centerLeft,
                child: SyBackRow(
                  label: 'Plan & billing',
                  onTap: () {
                    cubit.closeBundle();
                    Navigator.of(context).maybePop();
                  },
                ),
              ),
              const SizedBox(height: 14),
              const SyIconWell(
                icon: Symbols.redeem,
                size: 52,
                radius: 14,
                iconSize: 26,
                fill: true,
              ),
              const SizedBox(height: 14),
              Text(
                'Partner-app bundle',
                style: SyType.screenTitle.copyWith(fontSize: 25, height: 1.2),
              ),
              const SizedBox(height: 8),
              const Text(
                'Some dating apps include Safer Yes Plus free with membership. If '
                'yours does, enter the code from your membership to unlock it — no '
                'charge, for as long as your membership is active.',
                style: TextStyle(
                  fontFamily: SyType.sans,
                  fontSize: 14,
                  color: SyColors.ink2Alt,
                  height: 1.6,
                ),
              ),
              const SizedBox(height: 14),
              DecoratedBox(
                decoration: BoxDecoration(
                  color: SyColors.card,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: SyColors.divider, width: 1.5),
                ),
                child: TextField(
                  controller: _controller,
                  onChanged: cubit.bundleCodeChanged,
                  textCapitalization: TextCapitalization.characters,
                  inputFormatters: <TextInputFormatter>[UpperCaseFormatter()],
                  style: const TextStyle(
                    fontFamily: 'ui-monospace',
                    fontSize: 15,
                    letterSpacing: 0.9,
                    color: SyColors.ink,
                  ),
                  decoration: const InputDecoration(
                    border: InputBorder.none,
                    contentPadding: EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 15,
                    ),
                    hintText: 'Enter your membership code',
                    hintStyle: TextStyle(
                      fontFamily: SyType.sans,
                      fontSize: 15,
                      color: SyColors.mutedLight,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              SyPrimaryButton(
                label: 'Redeem',
                radius: 16,
                onTap: canRedeem ? cubit.checkBundle : null,
              ),
              if (cubit.state.bundleTried) ...<Widget>[
                const SizedBox(height: 14),
                SyCard(
                  radius: 16,
                  color: SyColors.goldTint2,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 14,
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      const Padding(
                        padding: EdgeInsets.only(top: 1),
                        child: Icon(
                          Symbols.hourglass_empty,
                          size: 21,
                          color: SyColors.goldText,
                        ),
                      ),
                      const SizedBox(width: 11),
                      Expanded(
                        child: Text(
                          l10n.kBundleNoMatch,
                          style: const TextStyle(
                            fontFamily: SyType.sans,
                            fontSize: 13,
                            color: SyColors.goldTextMuted,
                            height: 1.55,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 20),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 8),
                child: Text(
                  'A bundle covers you the same as a paid plan — including enfolding '
                  'a partner in your couples license.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontFamily: SyType.sans,
                    fontSize: 11.5,
                    color: SyColors.muted,
                    height: 1.55,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Uppercases membership-code input as it is typed (spec 04 §12
/// `text-transform:uppercase`).
class UpperCaseFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    final TextEditingValue oldValue,
    final TextEditingValue newValue,
  ) => newValue.copyWith(text: newValue.text.toUpperCase());
}
