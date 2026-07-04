// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'dart:convert';

import 'package:crypto/crypto.dart';

import 'package:saferyes/features/sti/cubit/sti_models.dart';

/// The single source of truth for the consumer-health-data COLLECT consent — the
/// data categories disclosed and the material disclosure text — plus a [version]
/// **derived** from them.
///
/// Because [version] is a hash of the substantive inputs, any change that
/// matters to consent (adding/removing a data category, or editing the
/// disclosure) changes the version automatically and invalidates prior consent,
/// forcing a fresh opt-in (Washington My Health My Data Act — see COMPLIANCE.md).
/// There is nothing to remember to bump by hand, and the version can't drift out
/// of sync with what the consumer is actually shown.
// A deliberate namespace for the consent disclosure/categories + derived
// version (same idiom as SyColors).
// ignore: avoid_classes_with_only_static_members
abstract final class ConsumerHealthConsentTerms {
  /// The disclosed data categories — derived from the panels the app reads, so
  /// adding or removing a panel changes [version].
  static List<String> get categories =>
      StiPanel.values.map((final StiPanel p) => p.label).toList();

  /// The material consent disclosure shown at the consent step. This text is
  /// what's hashed into [version] — editing it forces re-consent.
  ///
  // TODO(legal): counsel owns the final wording (categories, purposes, sources,
  /// recipients, rights, and that it is separate from the Terms).
  static const String disclosure =
      'With your consent, Safer Yes reads only your STI/STD test results — the '
      'categories listed above — to confirm your testing. They stay on this '
      'phone, are never sold or uploaded, and this is separate from the app’s '
      'Terms. You can withdraw consent and delete this data at any time.';

  /// A stable version derived from [categories] + [disclosure] via SHA-256, so a
  /// substantive change auto-invalidates prior consent (no manual bump).
  static String get version {
    final String canonical = jsonEncode(<String, Object?>{
      'categories': categories,
      'disclosure': disclosure,
    });
    final String digest = sha256
        .convert(utf8.encode(canonical))
        .toString()
        .substring(0, 16);
    return 'chc-$digest';
  }
}
