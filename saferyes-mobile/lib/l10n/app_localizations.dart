import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[Locale('en')];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'Safer Yes'**
  String get appTitle;

  /// No description provided for @tabHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get tabHome;

  /// No description provided for @tabPartner.
  ///
  /// In en, this message translates to:
  /// **'Partner'**
  String get tabPartner;

  /// No description provided for @tabSafety.
  ///
  /// In en, this message translates to:
  /// **'Safety'**
  String get tabSafety;

  /// No description provided for @tabJournal.
  ///
  /// In en, this message translates to:
  /// **'Journal'**
  String get tabJournal;

  /// No description provided for @tabProfile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get tabProfile;

  /// No description provided for @sos.
  ///
  /// In en, this message translates to:
  /// **'SOS'**
  String get sos;

  /// No description provided for @closenessSheetTitle.
  ///
  /// In en, this message translates to:
  /// **'Lately, I\'d like…'**
  String get closenessSheetTitle;

  /// No description provided for @closenessChipMore.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get closenessChipMore;

  /// No description provided for @closenessChipSame.
  ///
  /// In en, this message translates to:
  /// **'The same'**
  String get closenessChipSame;

  /// No description provided for @closenessChipLess.
  ///
  /// In en, this message translates to:
  /// **'Less, for now'**
  String get closenessChipLess;

  /// No description provided for @closenessCuesLabel.
  ///
  /// In en, this message translates to:
  /// **'Cues to share — optional'**
  String get closenessCuesLabel;

  /// No description provided for @closenessCue1.
  ///
  /// In en, this message translates to:
  /// **'A hand on your shoulder = “try me”'**
  String get closenessCue1;

  /// No description provided for @closenessCue2.
  ///
  /// In en, this message translates to:
  /// **'Candle lit on the nightstand'**
  String get closenessCue2;

  /// No description provided for @closenessCue3.
  ///
  /// In en, this message translates to:
  /// **'Our playlist on = green light'**
  String get closenessCue3;

  /// No description provided for @closenessZonesLabel.
  ///
  /// In en, this message translates to:
  /// **'Green evenings — optional'**
  String get closenessZonesLabel;

  /// No description provided for @closenessZonesFootnote.
  ///
  /// In en, this message translates to:
  /// **'Computed from calendar free/busy blocks on this phone — no AI involved.'**
  String get closenessZonesFootnote;

  /// No description provided for @closenessNoteLabel.
  ///
  /// In en, this message translates to:
  /// **'Say more — optional'**
  String get closenessNoteLabel;

  /// No description provided for @closenessNotePlaceholder.
  ///
  /// In en, this message translates to:
  /// **'A sentence, or nothing at all'**
  String get closenessNotePlaceholder;

  /// No description provided for @closenessTalkToggle.
  ///
  /// In en, this message translates to:
  /// **'I\'m open to talking it through'**
  String get closenessTalkToggle;

  /// No description provided for @closenessFooterNote.
  ///
  /// In en, this message translates to:
  /// **'A signal, never a demand — a “less” needs no reason, though one may ride along if you want.'**
  String get closenessFooterNote;

  /// No description provided for @closenessSendCta.
  ///
  /// In en, this message translates to:
  /// **'Send to your partner'**
  String get closenessSendCta;

  /// No description provided for @closenessCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get closenessCancel;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
