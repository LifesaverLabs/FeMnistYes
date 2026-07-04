// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'package:saferyes/features/sti/cubit/sti_models.dart';
import 'package:saferyes/features/sti/health/sti_loinc.dart';

/// Identifies which STI/STD panels appear in the **text of an uploaded lab
/// document** (from on-device OCR) and the date for each.
///
/// It deliberately does **not** infer a positive/negative *result* from OCR —
/// misreading a sensitive result would be harmful, and the STI feature only
/// records that a test is on file and when. So this reports `{panel → date}`
/// only, matched by the test name ([StiLoinc]) with the line's date (falling
/// back to a document-level date). A panel with no resolvable date is dropped.
class DocumentStiParser {
  const DocumentStiParser();

  Map<StiPanel, DateTime> parse(final String text) {
    final List<String> lines = text.split(RegExp(r'[\r\n]+'));
    final DateTime? documentDate = _firstDate(text);
    final Map<StiPanel, DateTime> out = <StiPanel, DateTime>{};
    for (final String line in lines) {
      final StiPanel? panel = StiLoinc.panelForName(line);
      if (panel == null || out.containsKey(panel)) {
        continue;
      }
      final DateTime? date = _firstDate(line) ?? documentDate;
      if (date != null) {
        out[panel] = date;
      }
    }
    return out;
  }

  // ISO (2026-03-01), US slash (3/1/2026, 03/01/26), and "Mar 1, 2026".
  static final RegExp _iso = RegExp(r'\b(\d{4})-(\d{1,2})-(\d{1,2})\b');
  static final RegExp _slash = RegExp(r'\b(\d{1,2})/(\d{1,2})/(\d{2,4})\b');
  static final RegExp _named = RegExp(
    r'\b(Jan|Feb|Mar|Apr|May|Jun|Jul|Aug|Sep|Oct|Nov|Dec)[a-z]*\.?\s+(\d{1,2}),?\s+(\d{4})\b',
    caseSensitive: false,
  );
  static const Map<String, int> _months = <String, int>{
    'jan': 1,
    'feb': 2,
    'mar': 3,
    'apr': 4,
    'may': 5,
    'jun': 6,
    'jul': 7,
    'aug': 8,
    'sep': 9,
    'oct': 10,
    'nov': 11,
    'dec': 12,
  };

  /// The earliest date **by position** in [s] across all recognised formats
  /// (so a "Collected: 03/14/2026" at the top wins over an inline result date).
  DateTime? _firstDate(final String s) {
    final List<MapEntry<int, DateTime>> found = <MapEntry<int, DateTime>>[];

    final RegExpMatch? iso = _iso.firstMatch(s);
    if (iso != null) {
      final DateTime? d = _utc(
        int.parse(iso[1]!),
        int.parse(iso[2]!),
        int.parse(iso[3]!),
      );
      if (d != null) {
        found.add(MapEntry<int, DateTime>(iso.start, d));
      }
    }
    final RegExpMatch? named = _named.firstMatch(s);
    if (named != null) {
      final int? m = _months[named[1]!.toLowerCase().substring(0, 3)];
      if (m != null) {
        final DateTime? d = _utc(int.parse(named[3]!), m, int.parse(named[2]!));
        if (d != null) {
          found.add(MapEntry<int, DateTime>(named.start, d));
        }
      }
    }
    final RegExpMatch? slash = _slash.firstMatch(s);
    if (slash != null) {
      int year = int.parse(slash[3]!);
      if (year < 100) {
        year += 2000;
      }
      final DateTime? d = _utc(
        year,
        int.parse(slash[1]!),
        int.parse(slash[2]!),
      );
      if (d != null) {
        found.add(MapEntry<int, DateTime>(slash.start, d));
      }
    }
    if (found.isEmpty) {
      return null;
    }
    found.sort((final a, final b) => a.key.compareTo(b.key));
    return found.first.value;
  }

  DateTime? _utc(final int y, final int m, final int d) {
    if (m < 1 || m > 12 || d < 1 || d > 31) {
      return null;
    }
    return DateTime.utc(y, m, d);
  }
}
