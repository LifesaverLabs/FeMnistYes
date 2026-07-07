// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:saferyes/core/theme/sy_colors.dart';
import 'package:saferyes/core/widgets/sy_card.dart';
import 'package:saferyes/core/widgets/sy_rows.dart';
import 'package:saferyes/features/profile/cubit/profile_copy.dart';
import 'package:saferyes/features/profile/screens/profile_section_scaffold.dart';

/// About & open-source licenses — static app identity and facts (spec 04 §8).
class ProfileAboutScreen extends StatelessWidget {
  const ProfileAboutScreen({super.key});

  @override
  Widget build(final BuildContext context) => ProfileSectionScaffold(
    children: <Widget>[
      const _IdentityBlock(),
      const SyCard(
        clip: true,
        padding: EdgeInsets.zero,
        child: Column(
          children: <Widget>[
            _FactRow(label: 'Made by', value: 'Lifesaver Labs PBC'),
            SyRowDivider(insetLeft: 18),
            _FactRow(label: 'Protected by', value: 'US Patent 12,347,301'),
            SyRowDivider(insetLeft: 18),
            _FactRow(
              label: 'License',
              value: 'Proprietary · all rights reserved',
            ),
          ],
        ),
      ),
      SyCard(
        clip: true,
        padding: EdgeInsets.zero,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            const Padding(
              padding: EdgeInsets.fromLTRB(18, 14, 18, 2),
              child: SyOverline('Open-source licenses'),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 0, 18, 8),
              child: Text(
                'Safer Yes is built on ${kPackagesList.length} open-source '
                'packages. Thank you to everyone who made them.',
                style: const TextStyle(
                  fontFamily: 'Albert Sans',
                  fontSize: 12,
                  color: SyColors.muted,
                  height: 1.5,
                ),
              ),
            ),
            // The real, complete list — one row per shipped package.
            for (final (int i, PackageRow p)
                in kPackagesList.indexed) ...<Widget>[
              if (i > 0) const SyRowDivider(insetLeft: 18),
              _LicenseRow(name: p.name, license: p.license),
            ],
            const SyRowDivider(insetLeft: 18),
            // Full, verbatim license texts (Flutter's auto-generated page).
            _FullLicensesRow(
              onTap: () => showLicensePage(
                context: context,
                applicationName: 'Safer Yes',
                applicationVersion: 'Safer Yes',
                applicationLegalese: '© 2026 Lifesaver Labs PBC',
              ),
            ),
          ],
        ),
      ),
      const Padding(
        padding: EdgeInsets.symmetric(horizontal: 4),
        child: Text(
          'Building the consent infrastructure that should have existed '
          'decades ago.',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontFamily: 'Albert Sans',
            fontSize: 11.5,
            color: SyColors.muted,
            height: 1.6,
          ),
        ),
      ),
    ],
  );
}

class _IdentityBlock extends StatelessWidget {
  const _IdentityBlock();

  @override
  Widget build(final BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 8),
    child: Column(
      children: <Widget>[
        Container(
          width: 70,
          height: 70,
          decoration: BoxDecoration(
            color: SyColors.sage,
            borderRadius: BorderRadius.circular(20),
          ),
          alignment: Alignment.center,
          child: const Icon(
            Symbols.favorite,
            size: 36,
            color: Colors.white,
            fill: 1,
          ),
        ),
        const SizedBox(height: 10),
        const Text(
          'Safer Yes',
          style: TextStyle(
            fontFamily: 'Lora',
            fontSize: 22,
            color: SyColors.ink,
          ),
        ),
        const SizedBox(height: 2),
        // The REAL installed version (the prototype hardcoded '2.0 (128)').
        FutureBuilder<PackageInfo>(
          future: PackageInfo.fromPlatform(),
          builder: (final ctx, final snap) => Text(
            snap.hasData
                ? 'Version ${snap.data!.version} (${snap.data!.buildNumber})'
                      ' · © 2026 Lifesaver Labs PBC'
                : '© 2026 Lifesaver Labs PBC',
            style: const TextStyle(
              fontFamily: 'Albert Sans',
              fontSize: 12.5,
              color: SyColors.muted,
            ),
          ),
        ),
      ],
    ),
  );
}

class _FactRow extends StatelessWidget {
  const _FactRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(final BuildContext context) => Padding(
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
              fontSize: 13.5,
              fontWeight: FontWeight.w600,
              color: SyColors.ink,
            ),
          ),
        ),
      ],
    ),
  );
}

/// One informational package → license row (not individually tappable).
class _LicenseRow extends StatelessWidget {
  const _LicenseRow({required this.name, required this.license});

  final String name;
  final String license;

  @override
  Widget build(final BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
    child: Row(
      children: <Widget>[
        Expanded(
          child: Text(
            name,
            style: const TextStyle(
              fontFamily: 'Albert Sans',
              fontSize: 13.5,
              color: SyColors.ink,
            ),
          ),
        ),
        const SizedBox(width: 12),
        Text(
          license,
          style: const TextStyle(
            fontFamily: 'Albert Sans',
            fontSize: 12,
            color: SyColors.muted,
          ),
        ),
      ],
    ),
  );
}

/// Opens Flutter's auto-generated page with the full, verbatim license texts.
class _FullLicensesRow extends StatelessWidget {
  const _FullLicensesRow({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(final BuildContext context) => InkWell(
    onTap: onTap,
    child: const Padding(
      padding: EdgeInsets.symmetric(horizontal: 18, vertical: 13),
      child: Row(
        children: <Widget>[
          Text(
            'Read the full license texts',
            style: TextStyle(
              fontFamily: 'Albert Sans',
              fontSize: 13.5,
              fontWeight: FontWeight.w600,
              color: SyColors.sage,
            ),
          ),
          Spacer(),
          Icon(Symbols.chevron_right, size: 18, color: SyColors.mutedLight),
        ],
      ),
    ),
  );
}
