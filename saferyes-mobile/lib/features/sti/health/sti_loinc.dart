// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'package:saferyes/features/sti/cubit/sti_models.dart';

/// Maps LOINC codes and result names to the eight [StiPanel]s the STI feature
/// tracks, so a lab result in a FHIR record can be identified as (say) an HIV or
/// syphilis test.
///
/// IMPORTANT — clinical review required: these LOINC sets are a curated starting
/// point of common codes per analyte, NOT an exhaustive or clinically-validated
/// list. LOINC has many codes per test (by method, specimen, and result type),
/// and labs vary. Before shipping, have someone with LOINC/clinical expertise
/// validate and extend [_loincByPanel] against loinc.org. The [keywordsByPanel]
/// fallback (matching the result's display name) makes identification robust to
/// codes not yet in the list, at the cost of being looser — keep both.
// A deliberate namespace for the LOINC lookup tables + their matching helpers
// (same idiom as SyColors).
// ignore: avoid_classes_with_only_static_members
abstract final class StiLoinc {
  /// Common LOINC codes per panel (see the class note — validate before ship).
  static const Map<StiPanel, Set<String>> _loincByPanel =
      <StiPanel, Set<String>>{
        StiPanel.hiv: <String>{
          '56888-1', // HIV 1+2 Ab+Ag [Presence] SerPl
          '75622-1', // HIV 1+2 Ag+Ab SerPl Ql IA
          '31201-7', // HIV 1 Ab [Presence] SerPl by IB
          '7917-8', // HIV 1 Ab [Presence] SerPl
          '5221-7', // HIV 1 Ab [Presence] SerPl by IF
          '43599-0', // HIV 1+2 Ab [Presence] SerPl Ql
          '44607-0', // HIV 1 RNA [Presence] Bld/Tis by NAA
        },
        StiPanel.ct: <String>{
          '21613-5', // Chlamydia trachomatis DNA [Presence] by NAA+probe
          '43304-5', // Ct+Ng DNA [Identifier] by NAA+probe
          '45068-4', // Ct rRNA [Presence] by NAA+probe
          '53925-4', // Ct rRNA [Presence] Urine by NAA+probe
          '4993-2', // Chlamydia sp Ab [Presence]
          '6349-5', // Chlamydia trachomatis Ag [Presence]
        },
        StiPanel.gc: <String>{
          '21414-8', // Neisseria gonorrhoeae DNA [Presence] by NAA+probe
          '24111-7', // N. gonorrhoeae rRNA [Presence] by NAA+probe
          '32198-4', // N. gonorrhoeae DNA [Presence] Urine by NAA+probe
          '5028-6', // N. gonorrhoeae [Presence] by Organism specific culture
          '43305-2', // Ct+Ng rRNA [Identifier] by NAA+probe
        },
        StiPanel.syph: <String>{
          '20507-0', // Reagin Ab [Presence] Serum by RPR
          '5292-8', // Reagin Ab [Titer] Serum by RPR
          '22461-8', // Treponema pallidum Ab [Presence] SerPl
          '24312-1', // T. pallidum Ab [Units/vol] SerPl
          '8041-6', // T. pallidum Ab [Presence] SerPl by Immobilization
          '5062-5', // Reagin Ab [Presence] Serum by VDRL
        },
        StiPanel.hepb: <String>{
          '5195-3', // Hepatitis B virus surface Ag [Presence] SerPl
          '5196-1', // Hep B virus surface Ag [Presence] SerPl by EIA
          '22322-2', // Hep B virus surface Ab [Units/vol] SerPl
          '16935-9', // Hep B virus core Ab [Presence] SerPl
        },
        StiPanel.hepc: <String>{
          '16128-1', // Hepatitis C virus Ab [Presence] SerPl
          '13955-0', // Hep C virus Ab [Presence] SerPl by Immunoassay
          '5199-5', // Hep C virus Ab [Presence] SerPl
          '11259-9', // Hep C virus RNA [Presence] SerPl by NAA
        },
        StiPanel.hsv: <String>{
          '5207-6', // Herpes simplex virus Ab [Presence] SerPl
          '41011-8', // HSV 1+2 Ab [Presence] SerPl
          '51916-5', // HSV 2 IgG [Presence] SerPl
          '9423-5', // HSV 1 IgG [Presence] SerPl
        },
        StiPanel.trich: <String>{
          '47387-6', // Trichomonas vaginalis rRNA [Presence] by NAA+probe
          '24007-7', // T. vaginalis [Presence] by Organism specific culture
          '75792-2', // T. vaginalis DNA [Presence] by NAA+probe
        },
      };

  /// Lowercase name fragments per panel — the robust fallback when a LOINC code
  /// isn't in [_loincByPanel]. Matched against the result's `code.text` /
  /// coding display.
  static const Map<StiPanel, List<String>> keywordsByPanel =
      <StiPanel, List<String>>{
        StiPanel.hiv: <String>['hiv', 'human immunodeficiency'],
        StiPanel.ct: <String>['chlamydia', 'c. trachomatis', 'trachomatis'],
        StiPanel.gc: <String>['gonorrh', 'neisseria gonor', 'n. gonorrhoeae'],
        StiPanel.syph: <String>[
          'syphilis',
          'treponema',
          't. pallidum',
          'rpr',
          'vdrl',
          'reagin',
        ],
        StiPanel.hepb: <String>['hepatitis b', 'hbsag', 'hbv', 'hep b'],
        StiPanel.hepc: <String>['hepatitis c', 'hcv', 'hep c'],
        StiPanel.hsv: <String>['herpes', 'hsv'],
        StiPanel.trich: <String>['trichomonas', 'vaginalis', 'trich'],
      };

  /// The panel a LOINC [code] belongs to, or null if none match.
  static StiPanel? panelForLoinc(final String code) {
    for (final MapEntry<StiPanel, Set<String>> e in _loincByPanel.entries) {
      if (e.value.contains(code)) {
        return e.key;
      }
    }
    return null;
  }

  /// The panel a result [name] most likely refers to (by keyword), or null.
  static StiPanel? panelForName(final String name) {
    final String lower = name.toLowerCase();
    for (final MapEntry<StiPanel, List<String>> e in keywordsByPanel.entries) {
      if (e.value.any(lower.contains)) {
        return e.key;
      }
    }
    return null;
  }
}
