// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Safer Yes';

  @override
  String get tabHome => 'Home';

  @override
  String get tabPartner => 'Partner';

  @override
  String get tabSafety => 'Safety';

  @override
  String get tabJournal => 'Journal';

  @override
  String get tabProfile => 'Profile';

  @override
  String get sos => 'SOS';

  @override
  String get closenessSheetTitle => 'Lately, I\'d like…';

  @override
  String get closenessChipMore => 'More';

  @override
  String get closenessChipSame => 'The same';

  @override
  String get closenessChipLess => 'Less, for now';

  @override
  String get closenessCuesLabel => 'Cues to share — optional';

  @override
  String get closenessCue1 => 'A hand on your shoulder = “try me”';

  @override
  String get closenessCue2 => 'Candle lit on the nightstand';

  @override
  String get closenessCue3 => 'Our playlist on = green light';

  @override
  String get closenessZonesLabel => 'Green evenings — optional';

  @override
  String get closenessZonesFootnote =>
      'Computed from calendar free/busy blocks on this phone — no AI involved.';

  @override
  String get closenessNoteLabel => 'Say more — optional';

  @override
  String get closenessNotePlaceholder => 'A sentence, or nothing at all';

  @override
  String get closenessTalkToggle => 'I\'m open to talking it through';

  @override
  String get closenessFooterNote =>
      'A signal, never a demand — a “less” needs no reason, though one may ride along if you want.';

  @override
  String get closenessSendCta => 'Send to your partner';

  @override
  String get closenessCancel => 'Cancel';
}
