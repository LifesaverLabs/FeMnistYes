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

  /// No description provided for @birthControlAutoBanner.
  ///
  /// In en, this message translates to:
  /// **'Based on the sexes on your two profiles, pregnancy isn\'t a risk for this pairing — this topic completed itself. If that\'s not right, fix it in Profile → Account.'**
  String get birthControlAutoBanner;

  /// No description provided for @birthControlBackLabel.
  ///
  /// In en, this message translates to:
  /// **'Partner'**
  String get birthControlBackLabel;

  /// No description provided for @birthControlFiveNinesLabel.
  ///
  /// In en, this message translates to:
  /// **'Five nines ★'**
  String get birthControlFiveNinesLabel;

  /// No description provided for @birthControlModeDoesntApply.
  ///
  /// In en, this message translates to:
  /// **'Doesn\'t apply'**
  String get birthControlModeDoesntApply;

  /// No description provided for @birthControlModePreventing.
  ///
  /// In en, this message translates to:
  /// **'Preventing'**
  String get birthControlModePreventing;

  /// No description provided for @birthControlModeTrying.
  ///
  /// In en, this message translates to:
  /// **'Trying'**
  String get birthControlModeTrying;

  /// No description provided for @birthControlNotApplicableBody.
  ///
  /// In en, this message translates to:
  /// **'Pregnancy isn\'t a concern for your pairing. This topic completes automatically — you can change it anytime if things change.'**
  String get birthControlNotApplicableBody;

  /// No description provided for @birthControlNotApplicableTitle.
  ///
  /// In en, this message translates to:
  /// **'Doesn\'t apply to us'**
  String get birthControlNotApplicableTitle;

  /// No description provided for @birthControlRatesFootnote.
  ///
  /// In en, this message translates to:
  /// **'Rates are typical-use failures per 10,000 couples per year. Independent layers multiply: condoms alone are 87% reliable over a year — condoms + hormonal IUD are 99.997%.'**
  String get birthControlRatesFootnote;

  /// No description provided for @birthControlSaveButtonLabel.
  ///
  /// In en, this message translates to:
  /// **'Save our plan'**
  String get birthControlSaveButtonLabel;

  /// No description provided for @birthControlStatsLabel.
  ///
  /// In en, this message translates to:
  /// **'Together, over 12 years'**
  String get birthControlStatsLabel;

  /// No description provided for @birthControlSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Layers multiply. Two good layers beat one perfect one — aim for five nines of care.'**
  String get birthControlSubtitle;

  /// No description provided for @birthControlSummaryFiveNinesSuffix.
  ///
  /// In en, this message translates to:
  /// **'five nines ★'**
  String get birthControlSummaryFiveNinesSuffix;

  /// No description provided for @birthControlSummaryNotApplicable.
  ///
  /// In en, this message translates to:
  /// **'Doesn\'t apply to us'**
  String get birthControlSummaryNotApplicable;

  /// No description provided for @birthControlSummaryTryingToConceive.
  ///
  /// In en, this message translates to:
  /// **'Trying to conceive — cycle care instead of prevention'**
  String get birthControlSummaryTryingToConceive;

  /// No description provided for @birthControlTitle.
  ///
  /// In en, this message translates to:
  /// **'Birth control'**
  String get birthControlTitle;

  /// No description provided for @birthControlTryingToConceiveBody.
  ///
  /// In en, this message translates to:
  /// **'Wonderful. Safer Yes swaps prevention check-ins for cycle care — fertile-window awareness, and gentle reminders that consent matters just as much when you\'re trying.'**
  String get birthControlTryingToConceiveBody;

  /// No description provided for @birthControlTryingToConceiveTitle.
  ///
  /// In en, this message translates to:
  /// **'Trying to conceive'**
  String get birthControlTryingToConceiveTitle;

  /// No description provided for @birthControlVerdictFiveNines.
  ///
  /// In en, this message translates to:
  /// **'Five nines of care — fewer than 1 surprise per 10,000 couples over 12 years.'**
  String get birthControlVerdictFiveNines;

  /// No description provided for @birthControlVerdictLayers.
  ///
  /// In en, this message translates to:
  /// **'Layers multiply. Add another independent layer to climb toward five nines.'**
  String get birthControlVerdictLayers;

  /// No description provided for @birthControlVerdictNoLayers.
  ///
  /// In en, this message translates to:
  /// **'No layers yet. With no method, typical couples see ~8,500 pregnancies per 10,000 in a year.'**
  String get birthControlVerdictNoLayers;

  /// No description provided for @callistoUrl.
  ///
  /// In en, this message translates to:
  /// **'https://www.projectcallisto.org'**
  String get callistoUrl;

  /// No description provided for @chipGood.
  ///
  /// In en, this message translates to:
  /// **'Good'**
  String get chipGood;

  /// No description provided for @chipNone.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get chipNone;

  /// No description provided for @chipNotRight.
  ///
  /// In en, this message translates to:
  /// **'Not right'**
  String get chipNotRight;

  /// No description provided for @chipSome.
  ///
  /// In en, this message translates to:
  /// **'Some — I want to say more'**
  String get chipSome;

  /// No description provided for @chipWonderful.
  ///
  /// In en, this message translates to:
  /// **'Wonderful'**
  String get chipWonderful;

  /// No description provided for @clipBothFooter.
  ///
  /// In en, this message translates to:
  /// **'Deleting needs both of you — either can start it, the other confirms on their phone.'**
  String get clipBothFooter;

  /// No description provided for @clipCardSub.
  ///
  /// In en, this message translates to:
  /// **'Sealed & encrypted · auto-deletes Jul 22'**
  String get clipCardSub;

  /// No description provided for @clipCardTitle.
  ///
  /// In en, this message translates to:
  /// **'30-sec clip from the yellow'**
  String get clipCardTitle;

  /// No description provided for @clipCovAgreeLabel.
  ///
  /// In en, this message translates to:
  /// **'I understand and agree'**
  String get clipCovAgreeLabel;

  /// No description provided for @clipCovBody.
  ///
  /// In en, this message translates to:
  /// **'This 30-second clip is sealed evidence you both hold. Replaying it is your right — it comes with a promise about how you\'ll use it.'**
  String get clipCovBody;

  /// No description provided for @clipCovException.
  ///
  /// In en, this message translates to:
  /// **'One exception: you may copy or hand over the clip to report a crime or a code-of-conduct violation — to police, a Title IX or HR office, a lawyer, or another proper authority. Safety and accountability come first.'**
  String get clipCovException;

  /// No description provided for @clipCovLogged.
  ///
  /// In en, this message translates to:
  /// **'Each time I open it is logged to the sealed record, and your partner is notified that I replayed it.'**
  String get clipCovLogged;

  /// No description provided for @clipCovNoPost.
  ///
  /// In en, this message translates to:
  /// **'I won\'t post it, screen-record it, or copy it to embarrass, expose, or pressure anyone.'**
  String get clipCovNoPost;

  /// No description provided for @clipCovTitle.
  ///
  /// In en, this message translates to:
  /// **'Before you play it'**
  String get clipCovTitle;

  /// No description provided for @clipCovTrust.
  ///
  /// In en, this message translates to:
  /// **'I\'ll only play this for people I trust in confidence — a counselor, lawyer, doctor, or someone close in my inner circle.'**
  String get clipCovTrust;

  /// No description provided for @clipDelSentRow.
  ///
  /// In en, this message translates to:
  /// **'Delete requested — waiting for your partner to confirm.'**
  String get clipDelSentRow;

  /// No description provided for @clipDeleteBody.
  ///
  /// In en, this message translates to:
  /// **'This is evidence you both hold. To protect either of you, deleting it takes both signatures — your partner will get a request to confirm on their phone. It\'s gone from both phones only once you both agree.'**
  String get clipDeleteBody;

  /// No description provided for @clipDeleteNowButton.
  ///
  /// In en, this message translates to:
  /// **'Delete now'**
  String get clipDeleteNowButton;

  /// No description provided for @clipDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete the sealed clip?'**
  String get clipDeleteTitle;

  /// No description provided for @clipElapsedPaused.
  ///
  /// In en, this message translates to:
  /// **'0:00'**
  String get clipElapsedPaused;

  /// No description provided for @clipElapsedPlaying.
  ///
  /// In en, this message translates to:
  /// **'0:11'**
  String get clipElapsedPlaying;

  /// No description provided for @clipGoneRow.
  ///
  /// In en, this message translates to:
  /// **'Deleted on both phones — nothing remains.'**
  String get clipGoneRow;

  /// No description provided for @clipKeepButton.
  ///
  /// In en, this message translates to:
  /// **'Keep past Jul 22'**
  String get clipKeepButton;

  /// No description provided for @clipKeepIt.
  ///
  /// In en, this message translates to:
  /// **'Keep it'**
  String get clipKeepIt;

  /// No description provided for @clipKeptChip.
  ///
  /// In en, this message translates to:
  /// **'Kept — no auto-delete'**
  String get clipKeptChip;

  /// No description provided for @clipMemoryNote.
  ///
  /// In en, this message translates to:
  /// **'Decrypted in memory on this phone only — never re-recorded, streamed, or exported.'**
  String get clipMemoryNote;

  /// No description provided for @clipNotNow.
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get clipNotNow;

  /// No description provided for @clipPlayLineFresh.
  ///
  /// In en, this message translates to:
  /// **'For your eyes — or a trusted professional’s'**
  String get clipPlayLineFresh;

  /// No description provided for @clipPlayRowTitle.
  ///
  /// In en, this message translates to:
  /// **'Play the sealed clip'**
  String get clipPlayRowTitle;

  /// No description provided for @clipPlayerEyebrow.
  ///
  /// In en, this message translates to:
  /// **'Sealed clip · the yellow'**
  String get clipPlayerEyebrow;

  /// No description provided for @clipPlayerSub.
  ///
  /// In en, this message translates to:
  /// **'“Yellow” — Jess · 30 seconds'**
  String get clipPlayerSub;

  /// No description provided for @clipPlayerTitle.
  ///
  /// In en, this message translates to:
  /// **'11:12 PM · Jun 22'**
  String get clipPlayerTitle;

  /// No description provided for @clipRequestDeletion.
  ///
  /// In en, this message translates to:
  /// **'Request deletion'**
  String get clipRequestDeletion;

  /// No description provided for @clipStatusDelSent.
  ///
  /// In en, this message translates to:
  /// **'Delete requested — waiting for your partner to confirm on their phone'**
  String get clipStatusDelSent;

  /// No description provided for @clipStatusGone.
  ///
  /// In en, this message translates to:
  /// **'Deleted on both phones · nothing remains'**
  String get clipStatusGone;

  /// No description provided for @clipStatusIdle.
  ///
  /// In en, this message translates to:
  /// **'Sealed & encrypted · auto-deletes Jul 22'**
  String get clipStatusIdle;

  /// No description provided for @clipStatusKept.
  ///
  /// In en, this message translates to:
  /// **'Kept — no auto-delete. Either of you can still remove it.'**
  String get clipStatusKept;

  /// No description provided for @clipTotal.
  ///
  /// In en, this message translates to:
  /// **'0:30'**
  String get clipTotal;

  /// No description provided for @clipUnlockPlay.
  ///
  /// In en, this message translates to:
  /// **'Unlock & play'**
  String get clipUnlockPlay;

  /// No description provided for @closenessCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get closenessCancel;

  /// No description provided for @closenessCardSubIdle.
  ///
  /// In en, this message translates to:
  /// **'Tell your partner you’d welcome more — or need less — without making it a whole conversation'**
  String get closenessCardSubIdle;

  /// No description provided for @closenessCardSubLessQuiet.
  ///
  /// In en, this message translates to:
  /// **'Your partner simply knows — no reasons needed'**
  String get closenessCardSubLessQuiet;

  /// No description provided for @closenessCardSubLessTalk.
  ///
  /// In en, this message translates to:
  /// **'Your partner knows — and that you’re open to talking'**
  String get closenessCardSubLessTalk;

  /// No description provided for @closenessCardSubNoCues.
  ///
  /// In en, this message translates to:
  /// **'No cues yet'**
  String get closenessCardSubNoCues;

  /// No description provided for @closenessCardSubSame.
  ///
  /// In en, this message translates to:
  /// **'Your partner knows you’re content as-is'**
  String get closenessCardSubSame;

  /// No description provided for @closenessCardSubCuesShared.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 cue shared} other{{count} cues shared}}'**
  String closenessCardSubCuesShared(int count);

  /// No description provided for @closenessCardSubGreen.
  ///
  /// In en, this message translates to:
  /// **'{base} · green: {days}'**
  String closenessCardSubGreen(Object base, Object days);

  /// No description provided for @closenessCardTitleIdle.
  ///
  /// In en, this message translates to:
  /// **'How close, lately?'**
  String get closenessCardTitleIdle;

  /// No description provided for @closenessCardTitleLess.
  ///
  /// In en, this message translates to:
  /// **'Signal sent — less for now'**
  String get closenessCardTitleLess;

  /// No description provided for @closenessCardTitleMore.
  ///
  /// In en, this message translates to:
  /// **'Signal sent — more closeness'**
  String get closenessCardTitleMore;

  /// No description provided for @closenessCardTitleSame.
  ///
  /// In en, this message translates to:
  /// **'Signal sent — happily in sync'**
  String get closenessCardTitleSame;

  /// No description provided for @closenessChipLess.
  ///
  /// In en, this message translates to:
  /// **'Less, for now'**
  String get closenessChipLess;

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

  /// No description provided for @closenessCuesLabel.
  ///
  /// In en, this message translates to:
  /// **'Cues to share — optional'**
  String get closenessCuesLabel;

  /// No description provided for @closenessFooterNote.
  ///
  /// In en, this message translates to:
  /// **'A signal, never a demand — a “less” needs no reason, though one may ride along if you want.'**
  String get closenessFooterNote;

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

  /// No description provided for @closenessPartnerCardLabel.
  ///
  /// In en, this message translates to:
  /// **'From your partner'**
  String get closenessPartnerCardLabel;

  /// No description provided for @closenessPartnerDays.
  ///
  /// In en, this message translates to:
  /// **'Green evenings: {days}'**
  String closenessPartnerDays(String days);

  /// No description provided for @closenessPartnerTitleLess.
  ///
  /// In en, this message translates to:
  /// **'Your partner would like a little less, for now — no reasons needed'**
  String get closenessPartnerTitleLess;

  /// No description provided for @closenessPartnerTitleMore.
  ///
  /// In en, this message translates to:
  /// **'Your partner would love more closeness'**
  String get closenessPartnerTitleMore;

  /// No description provided for @closenessPartnerTitleSame.
  ///
  /// In en, this message translates to:
  /// **'Your partner is happy just as things are'**
  String get closenessPartnerTitleSame;

  /// No description provided for @closenessSendCta.
  ///
  /// In en, this message translates to:
  /// **'Send to your partner'**
  String get closenessSendCta;

  /// No description provided for @closenessSheetTitle.
  ///
  /// In en, this message translates to:
  /// **'Lately, I\'d like…'**
  String get closenessSheetTitle;

  /// No description provided for @closenessTalkToggle.
  ///
  /// In en, this message translates to:
  /// **'I\'m open to talking it through'**
  String get closenessTalkToggle;

  /// No description provided for @closenessZonesFootnote.
  ///
  /// In en, this message translates to:
  /// **'Computed from calendar free/busy blocks on this phone — no AI involved.'**
  String get closenessZonesFootnote;

  /// No description provided for @closenessZonesLabel.
  ///
  /// In en, this message translates to:
  /// **'Green evenings — optional'**
  String get closenessZonesLabel;

  /// No description provided for @doneCta.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get doneCta;

  /// No description provided for @doneSubDefault.
  ///
  /// In en, this message translates to:
  /// **'Last night\'s score blends your check-in, the session itself, and both morning answers. It\'s in your journal now.'**
  String get doneSubDefault;

  /// No description provided for @doneSubGood.
  ///
  /// In en, this message translates to:
  /// **'A solid A. Last night\'s score blends your check-in, the session cues, and both morning answers.'**
  String get doneSubGood;

  /// No description provided for @doneSubNotRight.
  ///
  /// In en, this message translates to:
  /// **'“Not right” caps last night at B− before session cues — yellows or a red pull it lower. Honest scores keep the whole system honest.'**
  String get doneSubNotRight;

  /// No description provided for @doneTitleClear.
  ///
  /// In en, this message translates to:
  /// **'Logged — all clear'**
  String get doneTitleClear;

  /// No description provided for @doneTitleHonest.
  ///
  /// In en, this message translates to:
  /// **'Logged — thanks for being honest'**
  String get doneTitleHonest;

  /// No description provided for @emergencyStyleRowSub.
  ///
  /// In en, this message translates to:
  /// **'Silent alarm · coached separation · both'**
  String get emergencyStyleRowSub;

  /// No description provided for @formCta.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get formCta;

  /// No description provided for @formNote.
  ///
  /// In en, this message translates to:
  /// **'Honest answers make the scores mean something. \"Not right\" or \"Some\" never notifies your partner.'**
  String get formNote;

  /// No description provided for @formTitle.
  ///
  /// In en, this message translates to:
  /// **'About last night'**
  String get formTitle;

  /// No description provided for @freshBody.
  ///
  /// In en, this message translates to:
  /// **'It\'s been a while since you prepped. One fresh signature confirms nobody\'s had alcohol or drugs since — then listening begins.'**
  String get freshBody;

  /// No description provided for @freshNotTonightCta.
  ///
  /// In en, this message translates to:
  /// **'Not tonight after all'**
  String get freshNotTonightCta;

  /// No description provided for @freshSignCta.
  ///
  /// In en, this message translates to:
  /// **'Re-sign — Face ID / fingerprint'**
  String get freshSignCta;

  /// No description provided for @freshTitle.
  ///
  /// In en, this message translates to:
  /// **'Still clear?'**
  String get freshTitle;

  /// No description provided for @fullFeelingComfortable.
  ///
  /// In en, this message translates to:
  /// **'Comfortable'**
  String get fullFeelingComfortable;

  /// No description provided for @fullFeelingExcited.
  ///
  /// In en, this message translates to:
  /// **'Excited'**
  String get fullFeelingExcited;

  /// No description provided for @fullFeelingNervous.
  ///
  /// In en, this message translates to:
  /// **'Nervous'**
  String get fullFeelingNervous;

  /// No description provided for @fullFeelingUnsure.
  ///
  /// In en, this message translates to:
  /// **'Unsure'**
  String get fullFeelingUnsure;

  /// No description provided for @fullStep1Body.
  ///
  /// In en, this message translates to:
  /// **'No alcohol or drugs tonight that could impair a yes — or a no? Each of you, tap your name to confirm.'**
  String get fullStep1Body;

  /// No description provided for @fullStep2Body.
  ///
  /// In en, this message translates to:
  /// **'One word each. Your partner answers on their phone — you won\'t see each other\'s answer unless you both share.'**
  String get fullStep2Body;

  /// No description provided for @fullStep2Note.
  ///
  /// In en, this message translates to:
  /// **'“Nervous” or “Unsure” gently slows the flow down — more talking, no rushing.'**
  String get fullStep2Note;

  /// No description provided for @fullStep2Title.
  ///
  /// In en, this message translates to:
  /// **'How are you feeling?'**
  String get fullStep2Title;

  /// No description provided for @fullStep3Cta.
  ///
  /// In en, this message translates to:
  /// **'Still accurate — continue'**
  String get fullStep3Cta;

  /// No description provided for @fullStep3Sub.
  ///
  /// In en, this message translates to:
  /// **'What you\'ve set up together — still accurate?'**
  String get fullStep3Sub;

  /// No description provided for @fullStep3Title.
  ///
  /// In en, this message translates to:
  /// **'Health recap'**
  String get fullStep3Title;

  /// No description provided for @fullStep5Body.
  ///
  /// In en, this message translates to:
  /// **'Take turns — the phones learn tonight\'s voices.'**
  String get fullStep5Body;

  /// No description provided for @fullStep6Body.
  ///
  /// In en, this message translates to:
  /// **'Full check-in complete — feelings shared, health confirmed, rules refreshed.'**
  String get fullStep6Body;

  /// No description provided for @groundRulesAddPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Add a rule, in your own words'**
  String get groundRulesAddPlaceholder;

  /// No description provided for @groundRulesAwaitingRowSub.
  ///
  /// In en, this message translates to:
  /// **'Change sent — waiting for your partner'**
  String get groundRulesAwaitingRowSub;

  /// No description provided for @groundRulesDefaultStamp.
  ///
  /// In en, this message translates to:
  /// **'May 12'**
  String get groundRulesDefaultStamp;

  /// No description provided for @groundRulesInfoAnalAddCta.
  ///
  /// In en, this message translates to:
  /// **'Add “No anal sex” to our rules'**
  String get groundRulesInfoAnalAddCta;

  /// No description provided for @groundRulesInfoAnalFootnote.
  ///
  /// In en, this message translates to:
  /// **'Bodies and preferences differ. If you both want it and it feels good, that\'s your call — this rule is here so no one feels pushed into it.'**
  String get groundRulesInfoAnalFootnote;

  /// No description provided for @groundRulesInfoAnalLede.
  ///
  /// In en, this message translates to:
  /// **'This one is a strong recommendation, not an absolute — the choice is yours. Here\'s the reasoning behind offering it, especially for different-sex couples.'**
  String get groundRulesInfoAnalLede;

  /// No description provided for @groundRulesInfoAnalReason1Body.
  ///
  /// In en, this message translates to:
  /// **'The area has no natural lubrication and a tight ring of muscle, so for many people — especially without a lot of preparation — it ranges from uncomfortable to genuinely painful.'**
  String get groundRulesInfoAnalReason1Body;

  /// No description provided for @groundRulesInfoAnalReason1Title.
  ///
  /// In en, this message translates to:
  /// **'It\'s frequently painful'**
  String get groundRulesInfoAnalReason1Title;

  /// No description provided for @groundRulesInfoAnalReason2Body.
  ///
  /// In en, this message translates to:
  /// **'For men the prostate can make it pleasurable. Women don\'t have a prostate, so for a woman with a male partner there\'s real potential for pain without the corresponding source of pleasure — the risk and reward don\'t balance.'**
  String get groundRulesInfoAnalReason2Body;

  /// No description provided for @groundRulesInfoAnalReason2Title.
  ///
  /// In en, this message translates to:
  /// **'The upside isn\'t symmetrical'**
  String get groundRulesInfoAnalReason2Title;

  /// No description provided for @groundRulesInfoAnalReason3Body.
  ///
  /// In en, this message translates to:
  /// **'Delicate tissue tears more easily, which raises the chance of injury and of passing STIs. If you do choose it, going slow, using plenty of lubricant, and a condom all matter.'**
  String get groundRulesInfoAnalReason3Body;

  /// No description provided for @groundRulesInfoAnalReason3Title.
  ///
  /// In en, this message translates to:
  /// **'Higher physical risk'**
  String get groundRulesInfoAnalReason3Title;

  /// No description provided for @groundRulesInfoAnalTitle.
  ///
  /// In en, this message translates to:
  /// **'Why we suggest ruling out anal'**
  String get groundRulesInfoAnalTitle;

  /// No description provided for @groundRulesInfoChokingAddCta.
  ///
  /// In en, this message translates to:
  /// **'Add “No choking” to our rules'**
  String get groundRulesInfoChokingAddCta;

  /// No description provided for @groundRulesInfoChokingFootnote.
  ///
  /// In en, this message translates to:
  /// **'If choking is something you\'re drawn to, that\'s worth talking through with a knowledgeable clinician or educator — not improvising in the moment.'**
  String get groundRulesInfoChokingFootnote;

  /// No description provided for @groundRulesInfoChokingLede.
  ///
  /// In en, this message translates to:
  /// **'Choking — any pressure on the neck — is the single most dangerous thing people do in bed, and the app treats it as a hard line, not a preference.'**
  String get groundRulesInfoChokingLede;

  /// No description provided for @groundRulesInfoChokingReason1Body.
  ///
  /// In en, this message translates to:
  /// **'Enough pressure to close the blood vessels in the neck can cause blackout in about ten seconds and death within minutes — with no reliable warning in the moment.'**
  String get groundRulesInfoChokingReason1Body;

  /// No description provided for @groundRulesInfoChokingReason1Title.
  ///
  /// In en, this message translates to:
  /// **'It can kill in seconds, not minutes'**
  String get groundRulesInfoChokingReason1Title;

  /// No description provided for @groundRulesInfoChokingReason2Body.
  ///
  /// In en, this message translates to:
  /// **'Strangulation can injure the airway, blood vessels, and brain with no marks on the skin. Harm — including a stroke — can arrive hours or days later.'**
  String get groundRulesInfoChokingReason2Body;

  /// No description provided for @groundRulesInfoChokingReason2Title.
  ///
  /// In en, this message translates to:
  /// **'The damage is often invisible'**
  String get groundRulesInfoChokingReason2Title;

  /// No description provided for @groundRulesInfoChokingReason3Body.
  ///
  /// In en, this message translates to:
  /// **'Unlike other limits, this isn\'t a matter of taste. There\'s no technique that makes pressure on the neck reliably safe, so Safer Yes recommends every couple rule it out.'**
  String get groundRulesInfoChokingReason3Body;

  /// No description provided for @groundRulesInfoChokingReason3Title.
  ///
  /// In en, this message translates to:
  /// **'Consent can\'t make it safe'**
  String get groundRulesInfoChokingReason3Title;

  /// No description provided for @groundRulesInfoChokingTitle.
  ///
  /// In en, this message translates to:
  /// **'Why choking is always a no'**
  String get groundRulesInfoChokingTitle;

  /// No description provided for @groundRulesProposalBody.
  ///
  /// In en, this message translates to:
  /// **'Nothing changes until you say so — the rules below are what they\'d like the two of you to agree on.'**
  String get groundRulesProposalBody;

  /// No description provided for @groundRulesProposalConfirmCta.
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get groundRulesProposalConfirmCta;

  /// No description provided for @groundRulesProposalLaterCta.
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get groundRulesProposalLaterCta;

  /// No description provided for @groundRulesProposalTitle.
  ///
  /// In en, this message translates to:
  /// **'Your partner proposed updated ground rules'**
  String get groundRulesProposalTitle;

  /// No description provided for @groundRulesSendCta.
  ///
  /// In en, this message translates to:
  /// **'Send changes to your partner'**
  String get groundRulesSendCta;

  /// No description provided for @groundRulesSentBody.
  ///
  /// In en, this message translates to:
  /// **'The current rules stay in force until your partner confirms on their phone. Rules are a two-signature document — neither of you can change them alone.'**
  String get groundRulesSentBody;

  /// No description provided for @groundRulesSentCloseCta.
  ///
  /// In en, this message translates to:
  /// **'Close — your partner can confirm later'**
  String get groundRulesSentCloseCta;

  /// No description provided for @groundRulesSentTitle.
  ///
  /// In en, this message translates to:
  /// **'Sent to your partner'**
  String get groundRulesSentTitle;

  /// No description provided for @groundRulesStampToday.
  ///
  /// In en, this message translates to:
  /// **'today'**
  String get groundRulesStampToday;

  /// No description provided for @groundRulesSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Yours together, not one person\'s. Any change — adding or removing — only takes effect after your partner confirms it on their phone.'**
  String get groundRulesSubtitle;

  /// No description provided for @groundRulesSuggestAnal.
  ///
  /// In en, this message translates to:
  /// **'No anal sex'**
  String get groundRulesSuggestAnal;

  /// No description provided for @groundRulesSuggestChoking.
  ///
  /// In en, this message translates to:
  /// **'No choking'**
  String get groundRulesSuggestChoking;

  /// No description provided for @groundRulesSuggestPhones.
  ///
  /// In en, this message translates to:
  /// **'Phones stay out of reach'**
  String get groundRulesSuggestPhones;

  /// No description provided for @groundRulesSuggestPhotos.
  ///
  /// In en, this message translates to:
  /// **'No photos, ever'**
  String get groundRulesSuggestPhotos;

  /// No description provided for @groundRulesSuggestSober.
  ///
  /// In en, this message translates to:
  /// **'Nothing new without a sober yes'**
  String get groundRulesSuggestSober;

  /// No description provided for @groundRulesSuggestionsLabel.
  ///
  /// In en, this message translates to:
  /// **'Rules other couples use'**
  String get groundRulesSuggestionsLabel;

  /// No description provided for @groundRulesTipLine.
  ///
  /// In en, this message translates to:
  /// **'Keep them short and sayable — a rule you can quote out loud at midnight is a rule that works.'**
  String get groundRulesTipLine;

  /// No description provided for @groundRulesTitle.
  ///
  /// In en, this message translates to:
  /// **'Ground rules'**
  String get groundRulesTitle;

  /// No description provided for @journalEntryFooter.
  ///
  /// In en, this message translates to:
  /// **'Entry sealed with cryptographic hashes · tamper-evident · on this phone only'**
  String get journalEntryFooter;

  /// No description provided for @journalLockedBody.
  ///
  /// In en, this message translates to:
  /// **'Sessions, notes and milestones stay on this phone, encrypted. Only you can open them.'**
  String get journalLockedBody;

  /// No description provided for @journalLockedTitle.
  ///
  /// In en, this message translates to:
  /// **'Your journal is private'**
  String get journalLockedTitle;

  /// No description provided for @journalManageAckLabel.
  ///
  /// In en, this message translates to:
  /// **'I understand these entries will be permanently deleted.'**
  String get journalManageAckLabel;

  /// No description provided for @journalManageCurrentPartnerInfo.
  ///
  /// In en, this message translates to:
  /// **'This is your current partner. Unlink them first to remove their history.'**
  String get journalManageCurrentPartnerInfo;

  /// No description provided for @journalManageDeletesClips.
  ///
  /// In en, this message translates to:
  /// **'Any clips those sessions sealed, and their trend in your score history'**
  String get journalManageDeletesClips;

  /// No description provided for @journalManageDeletesNotes.
  ///
  /// In en, this message translates to:
  /// **'Any private notes you wrote on those entries'**
  String get journalManageDeletesNotes;

  /// No description provided for @journalManageDeletesScores.
  ///
  /// In en, this message translates to:
  /// **'Every session\'s final score, check-in and timeline'**
  String get journalManageDeletesScores;

  /// No description provided for @journalManageEntriesLabel.
  ///
  /// In en, this message translates to:
  /// **'Manage entries'**
  String get journalManageEntriesLabel;

  /// No description provided for @journalManageKeepThem.
  ///
  /// In en, this message translates to:
  /// **'Keep them'**
  String get journalManageKeepThem;

  /// No description provided for @journalManageSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Your journal is grouped by the partner each session was with. You can permanently remove everything tied to a past partner — the entries stay only on this phone, so once deleted they\'re gone.'**
  String get journalManageSubtitle;

  /// No description provided for @journalManageTagCurrent.
  ///
  /// In en, this message translates to:
  /// **'CURRENT'**
  String get journalManageTagCurrent;

  /// No description provided for @journalManageTagPast.
  ///
  /// In en, this message translates to:
  /// **'PAST'**
  String get journalManageTagPast;

  /// No description provided for @journalManageTitle.
  ///
  /// In en, this message translates to:
  /// **'Manage entries'**
  String get journalManageTitle;

  /// No description provided for @journalManageWarning.
  ///
  /// In en, this message translates to:
  /// **'This can\'t be undone. These entries live only on this phone — there\'s no backup to restore from.'**
  String get journalManageWarning;

  /// No description provided for @journalNoteDeleteLink.
  ///
  /// In en, this message translates to:
  /// **'Delete this note'**
  String get journalNoteDeleteLink;

  /// No description provided for @journalNoteEvidenceBanner.
  ///
  /// In en, this message translates to:
  /// **'Each version you save is timestamped and kept — tamper-evident — in this entry\'s history until you delete the whole entry. That way it can stand as evidence if you ever need to report a consent problem.'**
  String get journalNoteEvidenceBanner;

  /// No description provided for @journalNoteHeader.
  ///
  /// In en, this message translates to:
  /// **'Your private note'**
  String get journalNoteHeader;

  /// No description provided for @journalNoteHistoryBanner.
  ///
  /// In en, this message translates to:
  /// **'Every saved version is kept here, timestamped and tamper-evident, until you delete the whole entry. Nobody else can see it — but it\'s here for you if you ever need to report a consent problem.'**
  String get journalNoteHistoryBanner;

  /// No description provided for @journalNoteHistoryTitle.
  ///
  /// In en, this message translates to:
  /// **'Note history'**
  String get journalNoteHistoryTitle;

  /// No description provided for @journalNotePlaceholder.
  ///
  /// In en, this message translates to:
  /// **'What do you want to remember about this night — in your own words?'**
  String get journalNotePlaceholder;

  /// No description provided for @journalNotePrivacyBanner.
  ///
  /// In en, this message translates to:
  /// **'Only you ever see this. It stays on this phone, inside the sealed entry — your partner can\'t read it.'**
  String get journalNotePrivacyBanner;

  /// No description provided for @journalNoteRowAdd.
  ///
  /// In en, this message translates to:
  /// **'Add a private note — only you ever see it'**
  String get journalNoteRowAdd;

  /// No description provided for @journalNoteRowEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit your private note'**
  String get journalNoteRowEdit;

  /// No description provided for @journalNoteTagCurrent.
  ///
  /// In en, this message translates to:
  /// **'Current'**
  String get journalNoteTagCurrent;

  /// No description provided for @journalNoteTagDeleted.
  ///
  /// In en, this message translates to:
  /// **'Deleted'**
  String get journalNoteTagDeleted;

  /// No description provided for @journalNoteTagEarlier.
  ///
  /// In en, this message translates to:
  /// **'Earlier'**
  String get journalNoteTagEarlier;

  /// No description provided for @journalNoteTitle.
  ///
  /// In en, this message translates to:
  /// **'A private note'**
  String get journalNoteTitle;

  /// No description provided for @journalOnDeviceOnly.
  ///
  /// In en, this message translates to:
  /// **'On-device only'**
  String get journalOnDeviceOnly;

  /// No description provided for @journalReflectionBody.
  ///
  /// In en, this message translates to:
  /// **'Three sessions this month, all ended green. Anything you\'d like to note for yourselves?'**
  String get journalReflectionBody;

  /// No description provided for @journalReflectionCta.
  ///
  /// In en, this message translates to:
  /// **'Add a private note →'**
  String get journalReflectionCta;

  /// No description provided for @journalReflectionHeader.
  ///
  /// In en, this message translates to:
  /// **'Reflection'**
  String get journalReflectionHeader;

  /// No description provided for @journalSyncChipLabel.
  ///
  /// In en, this message translates to:
  /// **'In sync with your partner'**
  String get journalSyncChipLabel;

  /// No description provided for @journalSyncSub.
  ///
  /// In en, this message translates to:
  /// **'Last reconciled just now'**
  String get journalSyncSub;

  /// No description provided for @journalSyncTitlePaired.
  ///
  /// In en, this message translates to:
  /// **'In sync with your partner'**
  String get journalSyncTitlePaired;

  /// No description provided for @journalSyncTitleUnpaired.
  ///
  /// In en, this message translates to:
  /// **'Your private records'**
  String get journalSyncTitleUnpaired;

  /// No description provided for @journalTitle.
  ///
  /// In en, this message translates to:
  /// **'Journal'**
  String get journalTitle;

  /// No description provided for @journalTrendHeader.
  ///
  /// In en, this message translates to:
  /// **'Score trend · with your partner'**
  String get journalTrendHeader;

  /// No description provided for @journalUnlockButton.
  ///
  /// In en, this message translates to:
  /// **'Unlock — Face ID / fingerprint'**
  String get journalUnlockButton;

  /// No description provided for @kAccountInitialFallback.
  ///
  /// In en, this message translates to:
  /// **'J'**
  String get kAccountInitialFallback;

  /// No description provided for @kAcctApple.
  ///
  /// In en, this message translates to:
  /// **'Continue with Apple'**
  String get kAcctApple;

  /// No description provided for @kAcctEmail.
  ///
  /// In en, this message translates to:
  /// **'Sign up with email'**
  String get kAcctEmail;

  /// No description provided for @kAcctEmailSubmit.
  ///
  /// In en, this message translates to:
  /// **'Create account'**
  String get kAcctEmailSubmit;

  /// No description provided for @kAcctEmailTitle.
  ///
  /// In en, this message translates to:
  /// **'Your details'**
  String get kAcctEmailTitle;

  /// No description provided for @kAcctGoogle.
  ///
  /// In en, this message translates to:
  /// **'Continue with Google'**
  String get kAcctGoogle;

  /// No description provided for @kAcctIdentityTitle.
  ///
  /// In en, this message translates to:
  /// **'A few things about you'**
  String get kAcctIdentityTitle;

  /// No description provided for @kAcctPickTitle.
  ///
  /// In en, this message translates to:
  /// **'Create your account'**
  String get kAcctPickTitle;

  /// No description provided for @kBillSwitchNoteAnnual.
  ///
  /// In en, this message translates to:
  /// **'You’re on the Annual Plan — \$18 charged once a year. You can switch to monthly; it takes effect at your next renewal.'**
  String get kBillSwitchNoteAnnual;

  /// No description provided for @kBillSwitchNoteMonthly.
  ///
  /// In en, this message translates to:
  /// **'You’re on the Monthly Subscription — \$3 charged each month. Switch to annual to save 50% (\$18/yr vs \$36).'**
  String get kBillSwitchNoteMonthly;

  /// No description provided for @kBiometricCancelLink.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get kBiometricCancelLink;

  /// No description provided for @kBiometricPinTitle.
  ///
  /// In en, this message translates to:
  /// **'Enter your PIN'**
  String get kBiometricPinTitle;

  /// No description provided for @kBiometricPromptTitle.
  ///
  /// In en, this message translates to:
  /// **'Verify it\'s you'**
  String get kBiometricPromptTitle;

  /// No description provided for @kBiometricScanningSub.
  ///
  /// In en, this message translates to:
  /// **'Hold still'**
  String get kBiometricScanningSub;

  /// No description provided for @kBiometricScanningTitle.
  ///
  /// In en, this message translates to:
  /// **'Verifying…'**
  String get kBiometricScanningTitle;

  /// No description provided for @kBiometricSubFallback.
  ///
  /// In en, this message translates to:
  /// **'Confirm it\'s you before this happens.'**
  String get kBiometricSubFallback;

  /// No description provided for @kBiometricSuccessTitle.
  ///
  /// In en, this message translates to:
  /// **'Verified'**
  String get kBiometricSuccessTitle;

  /// No description provided for @kBiometricUsePinLink.
  ///
  /// In en, this message translates to:
  /// **'Use backup PIN instead'**
  String get kBiometricUsePinLink;

  /// No description provided for @kBiometricVerifyButton.
  ///
  /// In en, this message translates to:
  /// **'Verify with Face ID'**
  String get kBiometricVerifyButton;

  /// No description provided for @kBundleNoMatch.
  ///
  /// In en, this message translates to:
  /// **'No partnered apps yet. Safer Yes hasn\'t teamed up with any dating apps so far — but we hope to. When a partner comes on board, their members\' codes will unlock Safer Yes Plus free right here.'**
  String get kBundleNoMatch;

  /// No description provided for @kBystanderRowOff.
  ///
  /// In en, this message translates to:
  /// **'Flic — press anytime for silent help · \$30 in-app'**
  String get kBystanderRowOff;

  /// No description provided for @kBystanderRowOn.
  ///
  /// In en, this message translates to:
  /// **'Safer Yes #A4F2 · under the pillow · 92% battery'**
  String get kBystanderRowOn;

  /// No description provided for @kBystanderRowOrdered.
  ///
  /// In en, this message translates to:
  /// **'On the way — arrives Mon, Jul 8 · pair it then'**
  String get kBystanderRowOrdered;

  /// No description provided for @kChangePinDoneBody.
  ///
  /// In en, this message translates to:
  /// **'Use it whenever Face ID or fingerprint can\'t read.'**
  String get kChangePinDoneBody;

  /// No description provided for @kChangePinDoneTitle.
  ///
  /// In en, this message translates to:
  /// **'New PIN set'**
  String get kChangePinDoneTitle;

  /// No description provided for @kChangePinSub.
  ///
  /// In en, this message translates to:
  /// **'Four digits'**
  String get kChangePinSub;

  /// No description provided for @kChangePinTitle.
  ///
  /// In en, this message translates to:
  /// **'Choose a new PIN'**
  String get kChangePinTitle;

  /// No description provided for @kDefaultAccountName.
  ///
  /// In en, this message translates to:
  /// **'Jess Chen'**
  String get kDefaultAccountName;

  /// No description provided for @kDefaultAccountPronouns.
  ///
  /// In en, this message translates to:
  /// **'she / her'**
  String get kDefaultAccountPronouns;

  /// No description provided for @kDefaultRedWord.
  ///
  /// In en, this message translates to:
  /// **'Red light'**
  String get kDefaultRedWord;

  /// No description provided for @kDefaultYellowWord.
  ///
  /// In en, this message translates to:
  /// **'Yellow'**
  String get kDefaultYellowWord;

  /// No description provided for @kDeleteArmButton.
  ///
  /// In en, this message translates to:
  /// **'I understand — continue'**
  String get kDeleteArmButton;

  /// No description provided for @kDeleteConfirmButton.
  ///
  /// In en, this message translates to:
  /// **'Yes, permanently delete everything'**
  String get kDeleteConfirmButton;

  /// No description provided for @kDeleteDoneBody.
  ///
  /// In en, this message translates to:
  /// **'Everything on this phone is gone. Take care of yourself — you\'re always welcome back.'**
  String get kDeleteDoneBody;

  /// No description provided for @kDeleteDoneTitle.
  ///
  /// In en, this message translates to:
  /// **'Your account is deleted'**
  String get kDeleteDoneTitle;

  /// No description provided for @kDeleteKeepButton.
  ///
  /// In en, this message translates to:
  /// **'Keep my account'**
  String get kDeleteKeepButton;

  /// No description provided for @kDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete your account?'**
  String get kDeleteTitle;

  /// No description provided for @kDemoAppleEmail.
  ///
  /// In en, this message translates to:
  /// **'jess@icloud.com'**
  String get kDemoAppleEmail;

  /// No description provided for @kDemoGoogleEmail.
  ///
  /// In en, this message translates to:
  /// **'jess@gmail.com'**
  String get kDemoGoogleEmail;

  /// No description provided for @kDemoName.
  ///
  /// In en, this message translates to:
  /// **'Jess Chen'**
  String get kDemoName;

  /// No description provided for @kDoneCoveragePrimary.
  ///
  /// In en, this message translates to:
  /// **'Your Couples plan now covers you both — your partner is protected free for as long as you’re linked.'**
  String get kDoneCoveragePrimary;

  /// No description provided for @kDoneCoverageSecondary.
  ///
  /// In en, this message translates to:
  /// **'Your partner’s Couples plan now covers you both — you won’t be charged while you’re linked.'**
  String get kDoneCoverageSecondary;

  /// No description provided for @kDoneEnter.
  ///
  /// In en, this message translates to:
  /// **'Enter Safer Yes'**
  String get kDoneEnter;

  /// No description provided for @kDoneTitle.
  ///
  /// In en, this message translates to:
  /// **'You\'re all set'**
  String get kDoneTitle;

  /// No description provided for @kDoneTrialLineActive.
  ///
  /// In en, this message translates to:
  /// **'Safer Yes Plus is active for the two of you.'**
  String get kDoneTrialLineActive;

  /// No description provided for @kDoneTrialLineSecondary.
  ///
  /// In en, this message translates to:
  /// **'You’re covered free under your partner’s plan — no charge while you’re linked.'**
  String get kDoneTrialLineSecondary;

  /// No description provided for @kDoneTrialLineTrial.
  ///
  /// In en, this message translates to:
  /// **'Your 7-day free trial has started — we’ll remind you before it renews on Jul 9.'**
  String get kDoneTrialLineTrial;

  /// No description provided for @kDuressActionChange.
  ///
  /// In en, this message translates to:
  /// **'Change'**
  String get kDuressActionChange;

  /// No description provided for @kDuressActionSetUp.
  ///
  /// In en, this message translates to:
  /// **'Set up'**
  String get kDuressActionSetUp;

  /// No description provided for @kDuressDoneBody.
  ///
  /// In en, this message translates to:
  /// **'Enter it any time you\'re forced to unlock. Help arrives quietly — the phone gives nothing away.'**
  String get kDuressDoneBody;

  /// No description provided for @kDuressDoneTitle.
  ///
  /// In en, this message translates to:
  /// **'Duress PIN set'**
  String get kDuressDoneTitle;

  /// No description provided for @kDuressEnterSub.
  ///
  /// In en, this message translates to:
  /// **'Four digits, different from your normal PIN. Pick something you\'ll remember under stress.'**
  String get kDuressEnterSub;

  /// No description provided for @kDuressEnterTitle.
  ///
  /// In en, this message translates to:
  /// **'Choose a duress PIN'**
  String get kDuressEnterTitle;

  /// No description provided for @kDuressIntroTitle.
  ///
  /// In en, this message translates to:
  /// **'A PIN that quietly gets help'**
  String get kDuressIntroTitle;

  /// No description provided for @kDuressRemove.
  ///
  /// In en, this message translates to:
  /// **'Turn off duress PIN'**
  String get kDuressRemove;

  /// No description provided for @kDuressRowSubOff.
  ///
  /// In en, this message translates to:
  /// **'Off · set a decoy code for forced unlocks'**
  String get kDuressRowSubOff;

  /// No description provided for @kDuressRowSubOn.
  ///
  /// In en, this message translates to:
  /// **'On · a decoy code that silently alerts Neighbor 911'**
  String get kDuressRowSubOn;

  /// No description provided for @kFeedbackSentBody.
  ///
  /// In en, this message translates to:
  /// **'Every note gets read — your ideas often ship.'**
  String get kFeedbackSentBody;

  /// No description provided for @kFeedbackSentTitle.
  ///
  /// In en, this message translates to:
  /// **'Sent — thank you'**
  String get kFeedbackSentTitle;

  /// No description provided for @kHowTitle.
  ///
  /// In en, this message translates to:
  /// **'How Safer Yes works'**
  String get kHowTitle;

  /// No description provided for @kIdentityContinueLabel.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get kIdentityContinueLabel;

  /// No description provided for @kIdentityTooYoungLabel.
  ///
  /// In en, this message translates to:
  /// **'Too young for Safer Yes'**
  String get kIdentityTooYoungLabel;

  /// No description provided for @kInviteCopiedToast.
  ///
  /// In en, this message translates to:
  /// **'Invite link copied to clipboard'**
  String get kInviteCopiedToast;

  /// No description provided for @kInviteLink.
  ///
  /// In en, this message translates to:
  /// **'get.safeword.app/j/JESS-7K2P'**
  String get kInviteLink;

  /// No description provided for @kInviteShareText.
  ///
  /// In en, this message translates to:
  /// **'I’m setting up Safer Yes so we can look out for each other. Install it and run setup to the pairing step, then we’ll link up: https://get.safeword.app/j/JESS-7K2P'**
  String get kInviteShareText;

  /// No description provided for @kInviteShareTitle.
  ///
  /// In en, this message translates to:
  /// **'Join me on Safer Yes'**
  String get kInviteShareTitle;

  /// No description provided for @kInviteUrl.
  ///
  /// In en, this message translates to:
  /// **'https://get.safeword.app/j/JESS-7K2P'**
  String get kInviteUrl;

  /// No description provided for @kLegalTitlePrivacy.
  ///
  /// In en, this message translates to:
  /// **'Privacy Policy'**
  String get kLegalTitlePrivacy;

  /// No description provided for @kLegalTitleTos.
  ///
  /// In en, this message translates to:
  /// **'Terms of Service'**
  String get kLegalTitleTos;

  /// No description provided for @kLinkMenuStatusConnected.
  ///
  /// In en, this message translates to:
  /// **'Connected · keys exchanged May 3'**
  String get kLinkMenuStatusConnected;

  /// No description provided for @kLinkMenuStatusWaiting.
  ///
  /// In en, this message translates to:
  /// **'Waiting to pair'**
  String get kLinkMenuStatusWaiting;

  /// No description provided for @kLinkSubLinked.
  ///
  /// In en, this message translates to:
  /// **'Linked · phone paired'**
  String get kLinkSubLinked;

  /// No description provided for @kLinkSubUnlinked.
  ///
  /// In en, this message translates to:
  /// **'Not linked — tap to pair'**
  String get kLinkSubUnlinked;

  /// No description provided for @kLockBioSubOff.
  ///
  /// In en, this message translates to:
  /// **'Faster than typing your PIN'**
  String get kLockBioSubOff;

  /// No description provided for @kLockBioSubOn.
  ///
  /// In en, this message translates to:
  /// **'Enabled'**
  String get kLockBioSubOn;

  /// No description provided for @kLockBioTitle.
  ///
  /// In en, this message translates to:
  /// **'Also unlock with Face ID / fingerprint'**
  String get kLockBioTitle;

  /// No description provided for @kLockTitle.
  ///
  /// In en, this message translates to:
  /// **'Set a PIN'**
  String get kLockTitle;

  /// No description provided for @kMatchBlockedButton.
  ///
  /// In en, this message translates to:
  /// **'Can’t link — outside legal range'**
  String get kMatchBlockedButton;

  /// No description provided for @kMatchConfirmButton.
  ///
  /// In en, this message translates to:
  /// **'Yes — this is my partner'**
  String get kMatchConfirmButton;

  /// No description provided for @kMatchLegalNoteUnknown.
  ///
  /// In en, this message translates to:
  /// **'Add your date of birth in Preferences so Safer Yes can confirm this link is legal where you live.'**
  String get kMatchLegalNoteUnknown;

  /// No description provided for @partnerAttestLine.
  ///
  /// In en, this message translates to:
  /// **'Born Sep 14, 1998 · attested age {attestedAge}'**
  String partnerAttestLine(Object attestedAge);

  /// No description provided for @matchLegalNoteLegal.
  ///
  /// In en, this message translates to:
  /// **'This pairing is within the legal range for {state}.'**
  String matchLegalNoteLegal(Object state);

  /// No description provided for @matchLegalNoteIllegal.
  ///
  /// In en, this message translates to:
  /// **'This pairing isn’t legal under {state} law (their attested age of {age} is outside your legal peer range). Safer Yes can’t link you.'**
  String matchLegalNoteIllegal(Object state, Object age);

  /// No description provided for @kOnboardingIdentityGuardianNote.
  ///
  /// In en, this message translates to:
  /// **'Because you’re under 18, we strongly encourage you to only be intimate when a parent or legal guardian knows about and supports your choices — and to use Safer Yes with their permission.'**
  String get kOnboardingIdentityGuardianNote;

  /// No description provided for @kPairSkip.
  ///
  /// In en, this message translates to:
  /// **'Skip for now — I\'ll pair later'**
  String get kPairSkip;

  /// No description provided for @kPairTheyReady.
  ///
  /// In en, this message translates to:
  /// **'They\'re ready — pair now'**
  String get kPairTheyReady;

  /// No description provided for @kPairTitle.
  ///
  /// In en, this message translates to:
  /// **'Connect your partner'**
  String get kPairTitle;

  /// No description provided for @kPairWaiting.
  ///
  /// In en, this message translates to:
  /// **'Waiting for your partner to reach this step…'**
  String get kPairWaiting;

  /// No description provided for @kPairingDeviceLetterPaired.
  ///
  /// In en, this message translates to:
  /// **'P'**
  String get kPairingDeviceLetterPaired;

  /// No description provided for @kPairingDeviceLetterUnpaired.
  ///
  /// In en, this message translates to:
  /// **'+'**
  String get kPairingDeviceLetterUnpaired;

  /// No description provided for @kPairingDeviceNamePaired.
  ///
  /// In en, this message translates to:
  /// **'Partner\'s phone'**
  String get kPairingDeviceNamePaired;

  /// No description provided for @kPairingDeviceNameUnpaired.
  ///
  /// In en, this message translates to:
  /// **'Your next partner’s phone'**
  String get kPairingDeviceNameUnpaired;

  /// No description provided for @kPermsTitle.
  ///
  /// In en, this message translates to:
  /// **'A few permissions'**
  String get kPermsTitle;

  /// No description provided for @kPlanCoverLetterLinked.
  ///
  /// In en, this message translates to:
  /// **'P'**
  String get kPlanCoverLetterLinked;

  /// No description provided for @kPlanCoverLetterUnlinked.
  ///
  /// In en, this message translates to:
  /// **'+'**
  String get kPlanCoverLetterUnlinked;

  /// No description provided for @kPlanCoverNameLinked.
  ///
  /// In en, this message translates to:
  /// **'Partner'**
  String get kPlanCoverNameLinked;

  /// No description provided for @kPlanCoverNameUnlinked.
  ///
  /// In en, this message translates to:
  /// **'No partner linked'**
  String get kPlanCoverNameUnlinked;

  /// No description provided for @kPlanCoverSubLinked.
  ///
  /// In en, this message translates to:
  /// **'Covered under your plan — free while you’re linked'**
  String get kPlanCoverSubLinked;

  /// No description provided for @kPlanCoverSubUnlinked.
  ///
  /// In en, this message translates to:
  /// **'Your next partner joins free the moment you link'**
  String get kPlanCoverSubUnlinked;

  /// No description provided for @kPlanCycleAnnual.
  ///
  /// In en, this message translates to:
  /// **'Annual Plan'**
  String get kPlanCycleAnnual;

  /// No description provided for @kPlanCycleMonthly.
  ///
  /// In en, this message translates to:
  /// **'Monthly Subscription'**
  String get kPlanCycleMonthly;

  /// No description provided for @kPlanRoleLapsed.
  ///
  /// In en, this message translates to:
  /// **'Your relationship coverage has ended'**
  String get kPlanRoleLapsed;

  /// No description provided for @kPlanRoleNone.
  ///
  /// In en, this message translates to:
  /// **'Start a plan to use Safer Yes'**
  String get kPlanRoleNone;

  /// No description provided for @kPlanRoleSecondary.
  ///
  /// In en, this message translates to:
  /// **'Covered under {partnerName}’s plan — free'**
  String kPlanRoleSecondary(Object partnerName);

  /// No description provided for @kPlanRolePrimary.
  ///
  /// In en, this message translates to:
  /// **'You’re the primary subscriber'**
  String get kPlanRolePrimary;

  /// No description provided for @kPlanRolePrimaryTrial.
  ///
  /// In en, this message translates to:
  /// **'Free trial — 6 days left'**
  String get kPlanRolePrimaryTrial;

  /// No description provided for @kPlanTitleCouples.
  ///
  /// In en, this message translates to:
  /// **'Safer Yes Plus · Couples'**
  String get kPlanTitleCouples;

  /// No description provided for @kPlanTitleLapsed.
  ///
  /// In en, this message translates to:
  /// **'Free coverage ended'**
  String get kPlanTitleLapsed;

  /// No description provided for @kPlanTitleNone.
  ///
  /// In en, this message translates to:
  /// **'No active plan'**
  String get kPlanTitleNone;

  /// No description provided for @kPriceLineNoneOrLapsed.
  ///
  /// In en, this message translates to:
  /// **'\$18 / year, or \$3 / month'**
  String get kPriceLineNoneOrLapsed;

  /// No description provided for @kPriceLinePrimaryAnnual.
  ///
  /// In en, this message translates to:
  /// **'\$18 / year · renews Jul 2027'**
  String get kPriceLinePrimaryAnnual;

  /// No description provided for @kPriceLinePrimaryMonthly.
  ///
  /// In en, this message translates to:
  /// **'\$3 / month · renews Aug 2'**
  String get kPriceLinePrimaryMonthly;

  /// No description provided for @kPriceLineSecondary.
  ///
  /// In en, this message translates to:
  /// **'\$0 — your partner covers the couple'**
  String get kPriceLineSecondary;

  /// No description provided for @kPriceLineTrialAnnual.
  ///
  /// In en, this message translates to:
  /// **'Free until Jul 9, then \$18 / year'**
  String get kPriceLineTrialAnnual;

  /// No description provided for @kPriceLineTrialMonthly.
  ///
  /// In en, this message translates to:
  /// **'Free until Jul 9, then \$3 / month'**
  String get kPriceLineTrialMonthly;

  /// No description provided for @kReRecordButtonHold.
  ///
  /// In en, this message translates to:
  /// **'Hold to record'**
  String get kReRecordButtonHold;

  /// No description provided for @kReRecordButtonNext.
  ///
  /// In en, this message translates to:
  /// **'Record next phrase'**
  String get kReRecordButtonNext;

  /// No description provided for @kReRecordDoneButton.
  ///
  /// In en, this message translates to:
  /// **'Voiceprint replaced — done'**
  String get kReRecordDoneButton;

  /// No description provided for @kReRecordPhraseDone.
  ///
  /// In en, this message translates to:
  /// **'All three re-captured'**
  String get kReRecordPhraseDone;

  /// No description provided for @kReRecordPhraseFirst.
  ///
  /// In en, this message translates to:
  /// **'“Safeword, safeword — this is my voice, and I want Safer Yes to know it well.”'**
  String get kReRecordPhraseFirst;

  /// No description provided for @kTooYoungBody.
  ///
  /// In en, this message translates to:
  /// **'Safer Yes is only for people 14 and older. Please come back when you’re old enough.'**
  String get kTooYoungBody;

  /// No description provided for @kTooYoungTitle.
  ///
  /// In en, this message translates to:
  /// **'You’re too young for Safer Yes'**
  String get kTooYoungTitle;

  /// No description provided for @kTrialHaveCard.
  ///
  /// In en, this message translates to:
  /// **'Safer Yes Plus is already active for the two of you — nothing to set up here.'**
  String get kTrialHaveCard;

  /// No description provided for @kTrialPartnerLink.
  ///
  /// In en, this message translates to:
  /// **'Your partner is subscribing instead'**
  String get kTrialPartnerLink;

  /// No description provided for @kTrialSecondaryCard.
  ///
  /// In en, this message translates to:
  /// **'Your partner is starting the plan. You’re covered free while you’re linked — nothing to pay.'**
  String get kTrialSecondaryCard;

  /// No description provided for @kTrialSubscribe.
  ///
  /// In en, this message translates to:
  /// **'Start 7-day free trial'**
  String get kTrialSubscribe;

  /// No description provided for @kTrialTitle.
  ///
  /// In en, this message translates to:
  /// **'7 days free'**
  String get kTrialTitle;

  /// No description provided for @kUnlinkLicensePrimary.
  ///
  /// In en, this message translates to:
  /// **'Your partner keeps Safer Yes free for 30 days, then can start their own plan'**
  String get kUnlinkLicensePrimary;

  /// No description provided for @kUnlinkLicenseSecondary.
  ///
  /// In en, this message translates to:
  /// **'Your free coverage continues 30 days — then you can start your own plan'**
  String get kUnlinkLicenseSecondary;

  /// No description provided for @kVoiceBtnHold.
  ///
  /// In en, this message translates to:
  /// **'Hold to record'**
  String get kVoiceBtnHold;

  /// No description provided for @kVoiceBtnNext.
  ///
  /// In en, this message translates to:
  /// **'Record next phrase'**
  String get kVoiceBtnNext;

  /// No description provided for @kVoiceBtnReady.
  ///
  /// In en, this message translates to:
  /// **'Voiceprint ready'**
  String get kVoiceBtnReady;

  /// No description provided for @kVoiceCheckRowFresh.
  ///
  /// In en, this message translates to:
  /// **'Your voice, verified just now'**
  String get kVoiceCheckRowFresh;

  /// No description provided for @kVoiceCheckRowStale.
  ///
  /// In en, this message translates to:
  /// **'Your voice, verified 3 days ago'**
  String get kVoiceCheckRowStale;

  /// No description provided for @kVoiceCheckStatusFresh.
  ///
  /// In en, this message translates to:
  /// **'Verified just now · strong match'**
  String get kVoiceCheckStatusFresh;

  /// No description provided for @kVoiceCheckStatusStale.
  ///
  /// In en, this message translates to:
  /// **'Verified 3 days ago · strong match'**
  String get kVoiceCheckStatusStale;

  /// No description provided for @kVoiceContinue.
  ///
  /// In en, this message translates to:
  /// **'Voiceprint ready — continue'**
  String get kVoiceContinue;

  /// No description provided for @kVoicePhraseDone.
  ///
  /// In en, this message translates to:
  /// **'All three captured'**
  String get kVoicePhraseDone;

  /// No description provided for @kVoicePhraseFirst.
  ///
  /// In en, this message translates to:
  /// **'“Safeword, safeword — this is my voice, and I want Safer Yes to know it well.”'**
  String get kVoicePhraseFirst;

  /// No description provided for @kVoiceTitle.
  ///
  /// In en, this message translates to:
  /// **'Teach it your voice'**
  String get kVoiceTitle;

  /// No description provided for @kWelcomeBtnGetStarted.
  ///
  /// In en, this message translates to:
  /// **'Get started'**
  String get kWelcomeBtnGetStarted;

  /// No description provided for @kWelcomeBtnNext.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get kWelcomeBtnNext;

  /// No description provided for @kWelcomeHaveAccount.
  ///
  /// In en, this message translates to:
  /// **'I already have an account'**
  String get kWelcomeHaveAccount;

  /// No description provided for @kWordsTitle.
  ///
  /// In en, this message translates to:
  /// **'Choose your safewords'**
  String get kWordsTitle;

  /// No description provided for @overrideLabel.
  ///
  /// In en, this message translates to:
  /// **'Your score — the one that counts'**
  String get overrideLabel;

  /// No description provided for @overrideLink.
  ///
  /// In en, this message translates to:
  /// **'Doesn\'t feel right? Set the grade yourself'**
  String get overrideLink;

  /// No description provided for @overrideLogged.
  ///
  /// In en, this message translates to:
  /// **'Override logged — your score stands, the computed one stays in the sealed record'**
  String get overrideLogged;

  /// No description provided for @placesActiveEyebrow.
  ///
  /// In en, this message translates to:
  /// **'Active tonight · auto-detected'**
  String get placesActiveEyebrow;

  /// No description provided for @placesAddTitle.
  ///
  /// In en, this message translates to:
  /// **'Add a safe place'**
  String get placesAddTitle;

  /// No description provided for @placesApproximate.
  ///
  /// In en, this message translates to:
  /// **'Approximate — no on-site capture yet'**
  String get placesApproximate;

  /// No description provided for @placesCaptureAgain.
  ///
  /// In en, this message translates to:
  /// **'Capture again to sharpen it'**
  String get placesCaptureAgain;

  /// No description provided for @placesCaptureFirst.
  ///
  /// In en, this message translates to:
  /// **'I\'m here now — capture location'**
  String get placesCaptureFirst;

  /// No description provided for @placesCaptureInfo.
  ///
  /// In en, this message translates to:
  /// **'Tap only while you\'re standing in this exact spot. Each on-site capture is averaged with the last to tighten the fix — a dropped map pin can\'t do that.'**
  String get placesCaptureInfo;

  /// No description provided for @placesChipCaptureNeeded.
  ///
  /// In en, this message translates to:
  /// **'Capture needed'**
  String get placesChipCaptureNeeded;

  /// No description provided for @placesChipCaptured.
  ///
  /// In en, this message translates to:
  /// **'Captured'**
  String get placesChipCaptured;

  /// No description provided for @placesChipPrecise.
  ///
  /// In en, this message translates to:
  /// **'Precise'**
  String get placesChipPrecise;

  /// No description provided for @placesDeleteThisPlace.
  ///
  /// In en, this message translates to:
  /// **'Delete this place'**
  String get placesDeleteThisPlace;

  /// No description provided for @placesEditTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit safe place'**
  String get placesEditTitle;

  /// No description provided for @placesFloorNote.
  ///
  /// In en, this message translates to:
  /// **'Floor number gives responders your vertical location — vital in tall buildings, where GPS can\'t tell which floor you\'re on.'**
  String get placesFloorNote;

  /// No description provided for @placesNoPlaceSet.
  ///
  /// In en, this message translates to:
  /// **'No place set'**
  String get placesNoPlaceSet;

  /// No description provided for @placesNotCaptured.
  ///
  /// In en, this message translates to:
  /// **'Location not captured yet'**
  String get placesNotCaptured;

  /// No description provided for @placesPartnerViewOnly.
  ///
  /// In en, this message translates to:
  /// **'Shared by your partner — view only. Ask them to update it on their phone.'**
  String get placesPartnerViewOnly;

  /// No description provided for @placesPickTonight.
  ///
  /// In en, this message translates to:
  /// **'Pick where tonight is happening'**
  String get placesPickTonight;

  /// No description provided for @placesPrivacyNote.
  ///
  /// In en, this message translates to:
  /// **'Addresses and codes are encrypted on your device and only decrypted for 911 during an active alarm. A linked partner sees your places so either of you can be found.'**
  String get placesPrivacyNote;

  /// No description provided for @placesSavePlace.
  ///
  /// In en, this message translates to:
  /// **'Save place'**
  String get placesSavePlace;

  /// No description provided for @placesYourPlace.
  ///
  /// In en, this message translates to:
  /// **'Your place'**
  String get placesYourPlace;

  /// No description provided for @policeBody.
  ///
  /// In en, this message translates to:
  /// **'If a line was crossed into assault, police can triage it. You stay in control the whole way — nothing sends until you press it.'**
  String get policeBody;

  /// No description provided for @policeDraftBody.
  ///
  /// In en, this message translates to:
  /// **'I\'m reporting a sexual assault that happened tonight, Jun 22, at [your location]. I\'m safe now and can respond by text.'**
  String get policeDraftBody;

  /// No description provided for @policeDraftHeader.
  ///
  /// In en, this message translates to:
  /// **'Draft ready · to 911'**
  String get policeDraftHeader;

  /// No description provided for @policePrecomposeCta.
  ///
  /// In en, this message translates to:
  /// **'Precompose a 911 text'**
  String get policePrecomposeCta;

  /// No description provided for @policeSendCta.
  ///
  /// In en, this message translates to:
  /// **'You send it — press to open Messages'**
  String get policeSendCta;

  /// No description provided for @profile_kDefaultRedWord.
  ///
  /// In en, this message translates to:
  /// **'Red light'**
  String get profile_kDefaultRedWord;

  /// No description provided for @profile_kDefaultYellowWord.
  ///
  /// In en, this message translates to:
  /// **'Yellow'**
  String get profile_kDefaultYellowWord;

  /// No description provided for @question1Label.
  ///
  /// In en, this message translates to:
  /// **'How was it, for you?'**
  String get question1Label;

  /// No description provided for @question2Label.
  ///
  /// In en, this message translates to:
  /// **'Any pressure, or a boundary crossed?'**
  String get question2Label;

  /// No description provided for @recordSavedCallout.
  ///
  /// In en, this message translates to:
  /// **'Recorded and sealed to your Jun 22 entry. You can find it in your journal.'**
  String get recordSavedCallout;

  /// No description provided for @recordSavedSub.
  ///
  /// In en, this message translates to:
  /// **'Kept in your record · Jun 22 · yours to use later'**
  String get recordSavedSub;

  /// No description provided for @recordSavedTitle.
  ///
  /// In en, this message translates to:
  /// **'Recorded and sealed'**
  String get recordSavedTitle;

  /// No description provided for @recordSealCta.
  ///
  /// In en, this message translates to:
  /// **'Seal it to my record'**
  String get recordSealCta;

  /// No description provided for @recordUnsavedSub.
  ///
  /// In en, this message translates to:
  /// **'Sealed, timestamped, yours to use later — or never'**
  String get recordUnsavedSub;

  /// No description provided for @recordUnsavedTitle.
  ///
  /// In en, this message translates to:
  /// **'Just record it for now'**
  String get recordUnsavedTitle;

  /// No description provided for @sessionKindFull.
  ///
  /// In en, this message translates to:
  /// **'Full check-in · everything green'**
  String get sessionKindFull;

  /// No description provided for @sessionKindPrepped.
  ///
  /// In en, this message translates to:
  /// **'Prepped earlier · re-signed just now'**
  String get sessionKindPrepped;

  /// No description provided for @sessionKindStandard.
  ///
  /// In en, this message translates to:
  /// **'Standard · check-in done in 1m 40s'**
  String get sessionKindStandard;

  /// No description provided for @sos.
  ///
  /// In en, this message translates to:
  /// **'SOS'**
  String get sos;

  /// No description provided for @sosAlertQuietly.
  ///
  /// In en, this message translates to:
  /// **'Alert Neighbor 911 quietly'**
  String get sosAlertQuietly;

  /// No description provided for @sosCall911.
  ///
  /// In en, this message translates to:
  /// **'Call 911'**
  String get sosCall911;

  /// No description provided for @sosCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get sosCancel;

  /// No description provided for @sosDispatchEyebrow.
  ///
  /// In en, this message translates to:
  /// **'Dispatch will get'**
  String get sosDispatchEyebrow;

  /// No description provided for @sosGetHelpTitle.
  ///
  /// In en, this message translates to:
  /// **'Get help now'**
  String get sosGetHelpTitle;

  /// No description provided for @sosNoPlaceFallback.
  ///
  /// In en, this message translates to:
  /// **'Sharing your GPS location. Add a safe place for exact indoor directions.'**
  String get sosNoPlaceFallback;

  /// No description provided for @standardBeginCta.
  ///
  /// In en, this message translates to:
  /// **'Begin listening now'**
  String get standardBeginCta;

  /// No description provided for @standardSaveForLaterCta.
  ///
  /// In en, this message translates to:
  /// **'Save for later tonight'**
  String get standardSaveForLaterCta;

  /// No description provided for @standardSignCta.
  ///
  /// In en, this message translates to:
  /// **'Sign for both — Face ID / fingerprint'**
  String get standardSignCta;

  /// No description provided for @standardStep1Body.
  ///
  /// In en, this message translates to:
  /// **'Consent isn\'t real if either of you is impaired. Confirm you\'ve had no alcohol or drugs tonight that could cloud a yes — or a no. Tap your name when that\'s true.'**
  String get standardStep1Body;

  /// No description provided for @standardStep1Footnote.
  ///
  /// In en, this message translates to:
  /// **'Your partner\'s phone nearby? You\'d each sign on your own — Safer Yes switches to duo automatically.'**
  String get standardStep1Footnote;

  /// No description provided for @standardStep1Note.
  ///
  /// In en, this message translates to:
  /// **'Had a few? No judgment — Safer Yes will suggest waiting and can set a check-back reminder.'**
  String get standardStep1Note;

  /// No description provided for @standardStep1Title.
  ///
  /// In en, this message translates to:
  /// **'Clear of alcohol & drugs?'**
  String get standardStep1Title;

  /// No description provided for @standardStep2Cta.
  ///
  /// In en, this message translates to:
  /// **'Still good — continue'**
  String get standardStep2Cta;

  /// No description provided for @standardStep2Title.
  ///
  /// In en, this message translates to:
  /// **'Your ground rules'**
  String get standardStep2Title;

  /// No description provided for @standardStep3Body.
  ///
  /// In en, this message translates to:
  /// **'Take turns. Your phones learn tonight\'s voices — and hearing the words makes them easy to reach for later.'**
  String get standardStep3Body;

  /// No description provided for @standardStep3Cta.
  ///
  /// In en, this message translates to:
  /// **'We said them'**
  String get standardStep3Cta;

  /// No description provided for @standardStep3Title.
  ///
  /// In en, this message translates to:
  /// **'Say them out loud'**
  String get standardStep3Title;

  /// No description provided for @standardStep4Body.
  ///
  /// In en, this message translates to:
  /// **'Check-in done in 1 minute 40 seconds.\nHave a lovely evening.'**
  String get standardStep4Body;

  /// No description provided for @standardStep4Title.
  ///
  /// In en, this message translates to:
  /// **'You\'re both green'**
  String get standardStep4Title;

  /// No description provided for @stiApptBookedTitle.
  ///
  /// In en, this message translates to:
  /// **'Appointment booked'**
  String get stiApptBookedTitle;

  /// No description provided for @stiApptChangeCancel.
  ///
  /// In en, this message translates to:
  /// **'Change or cancel'**
  String get stiApptChangeCancel;

  /// No description provided for @stiApptEntrySub.
  ///
  /// In en, this message translates to:
  /// **'Enter the clinic and date so you can tell your partner it\'s on the way'**
  String get stiApptEntrySub;

  /// No description provided for @stiApptEntryTitle.
  ///
  /// In en, this message translates to:
  /// **'I\'ve made an appointment'**
  String get stiApptEntryTitle;

  /// No description provided for @stiApptFormTitle.
  ///
  /// In en, this message translates to:
  /// **'Log your appointment'**
  String get stiApptFormTitle;

  /// No description provided for @stiApptNotified.
  ///
  /// In en, this message translates to:
  /// **'Your partner has been notified'**
  String get stiApptNotified;

  /// No description provided for @stiApptSaveCta.
  ///
  /// In en, this message translates to:
  /// **'Save appointment'**
  String get stiApptSaveCta;

  /// No description provided for @stiApptTapToTell.
  ///
  /// In en, this message translates to:
  /// **'Tap to let your partner know'**
  String get stiApptTapToTell;

  /// No description provided for @stiApptTellCta.
  ///
  /// In en, this message translates to:
  /// **'Let your partner know I\'ve booked a test'**
  String get stiApptTellCta;

  /// No description provided for @stiApptToldLine.
  ///
  /// In en, this message translates to:
  /// **'Your partner\'s been told a test is on the way'**
  String get stiApptToldLine;

  /// No description provided for @stiConnectProviderAndroid.
  ///
  /// In en, this message translates to:
  /// **'Health Connect reads lab results the health apps and providers on your Android phone share with it.'**
  String get stiConnectProviderAndroid;

  /// No description provided for @stiConnectProviderIos.
  ///
  /// In en, this message translates to:
  /// **'Health Records works with most US hospitals, labs, and patient portals.'**
  String get stiConnectProviderIos;

  /// No description provided for @stiFinishBody.
  ///
  /// In en, this message translates to:
  /// **'You both said you\'re satisfied with what you saw. Sealed to your consent record at your chosen sharing levels — it only reopens if either of you updates your status or asks for fresh testing.'**
  String get stiFinishBody;

  /// No description provided for @stiFinishCta.
  ///
  /// In en, this message translates to:
  /// **'Complete the topic'**
  String get stiFinishCta;

  /// No description provided for @stiFinishDisclaimer.
  ///
  /// In en, this message translates to:
  /// **'This records that dated lab results were attested — not a guarantee that either of you is free of every STI. Keep testing on your provider\'s schedule.'**
  String get stiFinishDisclaimer;

  /// No description provided for @stiFinishTitle.
  ///
  /// In en, this message translates to:
  /// **'The talk everyone dreads —\ndone, once, forever'**
  String get stiFinishTitle;

  /// No description provided for @stiHealthAppAndroid.
  ///
  /// In en, this message translates to:
  /// **'Health Connect'**
  String get stiHealthAppAndroid;

  /// No description provided for @stiHealthAppIos.
  ///
  /// In en, this message translates to:
  /// **'Apple Health'**
  String get stiHealthAppIos;

  /// No description provided for @stiHsCelOkLine.
  ///
  /// In en, this message translates to:
  /// **'No new partners reported since your last test'**
  String get stiHsCelOkLine;

  /// No description provided for @stiHsCelWarnLine.
  ///
  /// In en, this message translates to:
  /// **'You reported partners since your last test — retest pending'**
  String get stiHsCelWarnLine;

  /// No description provided for @stiHsLevelDate.
  ///
  /// In en, this message translates to:
  /// **'Tested-date only'**
  String get stiHsLevelDate;

  /// No description provided for @stiHsLevelFull.
  ///
  /// In en, this message translates to:
  /// **'Full results'**
  String get stiHsLevelFull;

  /// No description provided for @stiHsLevelVerbal.
  ///
  /// In en, this message translates to:
  /// **'Conversation only'**
  String get stiHsLevelVerbal;

  /// No description provided for @stiIntroBackLabel.
  ///
  /// In en, this message translates to:
  /// **'Partner'**
  String get stiIntroBackLabel;

  /// No description provided for @stiIntroBody.
  ///
  /// In en, this message translates to:
  /// **'The talk everyone dreads, made ten minutes long and once ever. You each answer privately, share only what you choose, then talk it through with a little help.'**
  String get stiIntroBody;

  /// No description provided for @stiIntroCta.
  ///
  /// In en, this message translates to:
  /// **'Start — about 10 minutes'**
  String get stiIntroCta;

  /// No description provided for @stiIntroLegal.
  ///
  /// In en, this message translates to:
  /// **'Safer Yes can\'t certify anyone is STI-free. What we can attest is that dated lab results exist for each major panel. Kept-up, negative testing lets you place reasonable confidence in the provider, the testing process, and each other\'s word — it is not a medical clearance.'**
  String get stiIntroLegal;

  /// No description provided for @stiIntroPrivacy.
  ///
  /// In en, this message translates to:
  /// **'Answers are encrypted on your phone. Your partner never sees more than the sharing level you pick — and neither does anyone else, ever.'**
  String get stiIntroPrivacy;

  /// No description provided for @stiIntroStep1.
  ///
  /// In en, this message translates to:
  /// **'Your status, answered privately — your partner does the same on their phone'**
  String get stiIntroStep1;

  /// No description provided for @stiIntroStep2.
  ///
  /// In en, this message translates to:
  /// **'Choose how much to share — full results, dates only, or just talk'**
  String get stiIntroStep2;

  /// No description provided for @stiIntroStep3.
  ///
  /// In en, this message translates to:
  /// **'Talk, with three gentle prompts to carry you through it'**
  String get stiIntroStep3;

  /// No description provided for @stiIntroTitle.
  ///
  /// In en, this message translates to:
  /// **'The STI conversation'**
  String get stiIntroTitle;

  /// No description provided for @stiMineCelNoWarning.
  ///
  /// In en, this message translates to:
  /// **'Then that panel may not reflect today. Please get tested again and update this before your first Safer Yes session — it\'s the honest thing, and it protects you both.'**
  String get stiMineCelNoWarning;

  /// No description provided for @stiMineChipCelibate.
  ///
  /// In en, this message translates to:
  /// **'Celibate since'**
  String get stiMineChipCelibate;

  /// No description provided for @stiMineChipLonger.
  ///
  /// In en, this message translates to:
  /// **'Longer ago'**
  String get stiMineChipLonger;

  /// No description provided for @stiMineChipNever.
  ///
  /// In en, this message translates to:
  /// **'Never tested'**
  String get stiMineChipNever;

  /// No description provided for @stiMineChipPartners.
  ///
  /// In en, this message translates to:
  /// **'I\'ve had partners'**
  String get stiMineChipPartners;

  /// No description provided for @stiMineChipRecent.
  ///
  /// In en, this message translates to:
  /// **'Within 3 months'**
  String get stiMineChipRecent;

  /// No description provided for @stiMineChipYear.
  ///
  /// In en, this message translates to:
  /// **'Within a year'**
  String get stiMineChipYear;

  /// No description provided for @stiMineContinue.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get stiMineContinue;

  /// No description provided for @stiMineLastPanelLabel.
  ///
  /// In en, this message translates to:
  /// **'Last full STI panel'**
  String get stiMineLastPanelLabel;

  /// No description provided for @stiMineSeeTestingOptions.
  ///
  /// In en, this message translates to:
  /// **'See testing options'**
  String get stiMineSeeTestingOptions;

  /// No description provided for @stiMineSinceLabel.
  ///
  /// In en, this message translates to:
  /// **'Since that test'**
  String get stiMineSinceLabel;

  /// No description provided for @stiMineTestingNote.
  ///
  /// In en, this message translates to:
  /// **'Never tested? No shame — we\'ll point you to clinics and at-home options, and you can finish this after.'**
  String get stiMineTestingNote;

  /// No description provided for @stiMineTitle.
  ///
  /// In en, this message translates to:
  /// **'Your status — private for now'**
  String get stiMineTitle;

  /// No description provided for @stiMineVerifyTitle.
  ///
  /// In en, this message translates to:
  /// **'Verify from my medical records'**
  String get stiMineVerifyTitle;

  /// No description provided for @stiMissingAre.
  ///
  /// In en, this message translates to:
  /// **'aren\'t'**
  String get stiMissingAre;

  /// No description provided for @stiMissingIs.
  ///
  /// In en, this message translates to:
  /// **'isn\'t'**
  String get stiMissingIs;

  /// No description provided for @stiPanelFromRecordsPrefix.
  ///
  /// In en, this message translates to:
  /// **'From records · '**
  String get stiPanelFromRecordsPrefix;

  /// No description provided for @stiPanelFromUpload.
  ///
  /// In en, this message translates to:
  /// **'From uploaded report'**
  String get stiPanelFromUpload;

  /// No description provided for @stiPanelNegative.
  ///
  /// In en, this message translates to:
  /// **'Negative'**
  String get stiPanelNegative;

  /// No description provided for @stiPanelNoResult.
  ///
  /// In en, this message translates to:
  /// **'No result on file'**
  String get stiPanelNoResult;

  /// No description provided for @stiPanelNotOnFile.
  ///
  /// In en, this message translates to:
  /// **'Not on file'**
  String get stiPanelNotOnFile;

  /// No description provided for @stiProvBadgeDocument.
  ///
  /// In en, this message translates to:
  /// **'From a document you uploaded'**
  String get stiProvBadgeDocument;

  /// No description provided for @stiProvBadgeMixed.
  ///
  /// In en, this message translates to:
  /// **'Records + uploaded report'**
  String get stiProvBadgeMixed;

  /// No description provided for @stiProvBadgeRecords.
  ///
  /// In en, this message translates to:
  /// **'Verified from records'**
  String get stiProvBadgeRecords;

  /// No description provided for @stiProvNoteDocument.
  ///
  /// In en, this message translates to:
  /// **'Read from a report you uploaded. Your partner sees it came from a document, not a verified feed.'**
  String get stiProvNoteDocument;

  /// No description provided for @stiProvNoteRecords.
  ///
  /// In en, this message translates to:
  /// **'Pulled directly from your health records — signed by the lab, not typed in.'**
  String get stiProvNoteRecords;

  /// No description provided for @stiResultDate.
  ///
  /// In en, this message translates to:
  /// **'Apr 18'**
  String get stiResultDate;

  /// No description provided for @stiSatMoreVerbWant.
  ///
  /// In en, this message translates to:
  /// **'want'**
  String get stiSatMoreVerbWant;

  /// No description provided for @stiSatMoreVerbWants.
  ///
  /// In en, this message translates to:
  /// **'wants'**
  String get stiSatMoreVerbWants;

  /// No description provided for @stiSatMoreWhoBoth.
  ///
  /// In en, this message translates to:
  /// **'You both'**
  String get stiSatMoreWhoBoth;

  /// No description provided for @stiSatMoreWhoPartner.
  ///
  /// In en, this message translates to:
  /// **'Your partner'**
  String get stiSatMoreWhoPartner;

  /// No description provided for @stiSatMoreWhoYou.
  ///
  /// In en, this message translates to:
  /// **'You'**
  String get stiSatMoreWhoYou;

  /// No description provided for @stiSatisfyCta.
  ///
  /// In en, this message translates to:
  /// **'You\'re both satisfied — continue'**
  String get stiSatisfyCta;

  /// No description provided for @stiSatisfyPartnerChipMore.
  ///
  /// In en, this message translates to:
  /// **'More testing first'**
  String get stiSatisfyPartnerChipMore;

  /// No description provided for @stiSatisfyPartnerChipYes.
  ///
  /// In en, this message translates to:
  /// **'Satisfied'**
  String get stiSatisfyPartnerChipYes;

  /// No description provided for @stiSatisfySaveCta.
  ///
  /// In en, this message translates to:
  /// **'Save & come back after testing'**
  String get stiSatisfySaveCta;

  /// No description provided for @stiSatisfySub.
  ///
  /// In en, this message translates to:
  /// **'Now that you\'ve each seen what the other shared, you both say so — in your own words, on your own phone. Either of you can ask for more testing first; the topic waits until you\'re both comfortable.'**
  String get stiSatisfySub;

  /// No description provided for @stiSatisfyTitle.
  ///
  /// In en, this message translates to:
  /// **'Are you each satisfied?'**
  String get stiSatisfyTitle;

  /// No description provided for @stiSatisfyWaiting.
  ///
  /// In en, this message translates to:
  /// **'Waiting on both of you to answer'**
  String get stiSatisfyWaiting;

  /// No description provided for @stiSatisfyYouChipMore.
  ///
  /// In en, this message translates to:
  /// **'More testing first'**
  String get stiSatisfyYouChipMore;

  /// No description provided for @stiSatisfyYouChipYes.
  ///
  /// In en, this message translates to:
  /// **'I\'m satisfied'**
  String get stiSatisfyYouChipYes;

  /// No description provided for @stiShareDateSub.
  ///
  /// In en, this message translates to:
  /// **'Your partner sees when and whether it was verified — not the details'**
  String get stiShareDateSub;

  /// No description provided for @stiShareDateTitle.
  ///
  /// In en, this message translates to:
  /// **'Tested-date only'**
  String get stiShareDateTitle;

  /// No description provided for @stiShareFullSub.
  ///
  /// In en, this message translates to:
  /// **'Your partner sees the panel — dates, results, verification'**
  String get stiShareFullSub;

  /// No description provided for @stiShareFullTitle.
  ///
  /// In en, this message translates to:
  /// **'Full results'**
  String get stiShareFullTitle;

  /// No description provided for @stiShareSub.
  ///
  /// In en, this message translates to:
  /// **'Your partner picks their own level — you might choose differently, and that\'s fine.'**
  String get stiShareSub;

  /// No description provided for @stiShareTitle.
  ///
  /// In en, this message translates to:
  /// **'How much to share?'**
  String get stiShareTitle;

  /// No description provided for @stiShareVerbalSub.
  ///
  /// In en, this message translates to:
  /// **'Nothing shared in-app — the conversation is the disclosure'**
  String get stiShareVerbalSub;

  /// No description provided for @stiShareVerbalTitle.
  ///
  /// In en, this message translates to:
  /// **'We\'ll just talk'**
  String get stiShareVerbalTitle;

  /// No description provided for @stiTalkCta.
  ///
  /// In en, this message translates to:
  /// **'We talked it through'**
  String get stiTalkCta;

  /// No description provided for @stiTalkPrompt1.
  ///
  /// In en, this message translates to:
  /// **'“When were we each last tested — and how did that panel go?”'**
  String get stiTalkPrompt1;

  /// No description provided for @stiTalkPrompt2.
  ///
  /// In en, this message translates to:
  /// **'“What does protection mean for us, given what we just shared?”'**
  String get stiTalkPrompt2;

  /// No description provided for @stiTalkPrompt3.
  ///
  /// In en, this message translates to:
  /// **'“If anything ever changes for either of us, how do we want to tell each other?”'**
  String get stiTalkPrompt3;

  /// No description provided for @stiTalkSub.
  ///
  /// In en, this message translates to:
  /// **'Three prompts, in order. Take turns, no interrupting, and let the awkward parts be awkward — they pass.'**
  String get stiTalkSub;

  /// No description provided for @stiTalkTitle.
  ///
  /// In en, this message translates to:
  /// **'Now talk — phones down'**
  String get stiTalkTitle;

  /// No description provided for @stiUploadFileFallback.
  ///
  /// In en, this message translates to:
  /// **'lab_report.pdf'**
  String get stiUploadFileFallback;

  /// No description provided for @stiUploadFileFiles.
  ///
  /// In en, this message translates to:
  /// **'LabCorp_STI_Panel_Apr18.pdf'**
  String get stiUploadFileFiles;

  /// No description provided for @stiUploadFilePhotos.
  ///
  /// In en, this message translates to:
  /// **'IMG_4821_lab.jpg'**
  String get stiUploadFilePhotos;

  /// No description provided for @stiUploadFilePortal.
  ///
  /// In en, this message translates to:
  /// **'MyChart_Results_Apr18.pdf'**
  String get stiUploadFilePortal;

  /// No description provided for @stiVerTitleClean.
  ///
  /// In en, this message translates to:
  /// **'Verified status'**
  String get stiVerTitleClean;

  /// No description provided for @stiVerTitleGaps.
  ///
  /// In en, this message translates to:
  /// **'Verified — with gaps'**
  String get stiVerTitleGaps;

  /// No description provided for @stiVerifyAddMissingCta.
  ///
  /// In en, this message translates to:
  /// **'Add missing from a report'**
  String get stiVerifyAddMissingCta;

  /// No description provided for @stiVerifyConnectCta.
  ///
  /// In en, this message translates to:
  /// **'I\'ve connected it — search again'**
  String get stiVerifyConnectCta;

  /// No description provided for @stiVerifyConnectUploadLink.
  ///
  /// In en, this message translates to:
  /// **'Upload a report instead'**
  String get stiVerifyConnectUploadLink;

  /// No description provided for @stiVerifyParsingTitle.
  ///
  /// In en, this message translates to:
  /// **'Reading your report'**
  String get stiVerifyParsingTitle;

  /// No description provided for @stiVerifyPickFilesSub.
  ///
  /// In en, this message translates to:
  /// **'iCloud Drive, Google Drive, Downloads'**
  String get stiVerifyPickFilesSub;

  /// No description provided for @stiVerifyPickFilesTitle.
  ///
  /// In en, this message translates to:
  /// **'Browse Files'**
  String get stiVerifyPickFilesTitle;

  /// No description provided for @stiVerifyPickPdfSub.
  ///
  /// In en, this message translates to:
  /// **'From Files, MyChart, or your patient portal'**
  String get stiVerifyPickPdfSub;

  /// No description provided for @stiVerifyPickPdfTitle.
  ///
  /// In en, this message translates to:
  /// **'Choose a PDF'**
  String get stiVerifyPickPdfTitle;

  /// No description provided for @stiVerifyPickPhotoSub.
  ///
  /// In en, this message translates to:
  /// **'A picture of your printed or on-screen results'**
  String get stiVerifyPickPhotoSub;

  /// No description provided for @stiVerifyPickPhotoTitle.
  ///
  /// In en, this message translates to:
  /// **'Choose a photo'**
  String get stiVerifyPickPhotoTitle;

  /// No description provided for @stiVerifySearchCta.
  ///
  /// In en, this message translates to:
  /// **'Search '**
  String get stiVerifySearchCta;

  /// No description provided for @stiVerifyTitle.
  ///
  /// In en, this message translates to:
  /// **'Pull from your health records'**
  String get stiVerifyTitle;

  /// No description provided for @stiVerifyUploadLink.
  ///
  /// In en, this message translates to:
  /// **'Or upload a lab report instead'**
  String get stiVerifyUploadLink;

  /// No description provided for @stiVerifyUsePanelCta.
  ///
  /// In en, this message translates to:
  /// **'Use these results'**
  String get stiVerifyUsePanelCta;

  /// No description provided for @supportBody.
  ///
  /// In en, this message translates to:
  /// **'Your answer is sealed to your record. Nothing happens without you choosing it.'**
  String get supportBody;

  /// No description provided for @supportCounselorSub.
  ///
  /// In en, this message translates to:
  /// **'Referral to BetterHelp or another telehealth service.'**
  String get supportCounselorSub;

  /// No description provided for @supportCounselorTitle.
  ///
  /// In en, this message translates to:
  /// **'Talk with a counselor'**
  String get supportCounselorTitle;

  /// No description provided for @supportDoneCta.
  ///
  /// In en, this message translates to:
  /// **'Done for now'**
  String get supportDoneCta;

  /// No description provided for @supportPoliceSub.
  ///
  /// In en, this message translates to:
  /// **'If a line was crossed into assault, police should triage it. We\'ll precompose the 911 text or dial with you — you press send. Your sealed record can go with you.'**
  String get supportPoliceSub;

  /// No description provided for @supportPoliceTitle.
  ///
  /// In en, this message translates to:
  /// **'Report a crime to police'**
  String get supportPoliceTitle;

  /// No description provided for @supportSurvivorSub.
  ///
  /// In en, this message translates to:
  /// **'If others reported the same person, connect anonymously in a moderated space'**
  String get supportSurvivorSub;

  /// No description provided for @supportSurvivorTitle.
  ///
  /// In en, this message translates to:
  /// **'You may not be alone'**
  String get supportSurvivorTitle;

  /// No description provided for @supportTitle.
  ///
  /// In en, this message translates to:
  /// **'We hear you.\nYou set the pace now.'**
  String get supportTitle;

  /// No description provided for @survivorAddedBody.
  ///
  /// In en, this message translates to:
  /// **'Held encrypted. If another person independently names the same individual, you’ll both be offered a moderated space — never before. Withdraw anytime to erase it.'**
  String get survivorAddedBody;

  /// No description provided for @survivorAddedTitle.
  ///
  /// In en, this message translates to:
  /// **'Added privately'**
  String get survivorAddedTitle;

  /// No description provided for @survivorBody.
  ///
  /// In en, this message translates to:
  /// **'Some people find strength in knowing others reported the same person. This is opt-in, anonymous, and built to protect you — not to accuse anyone publicly.'**
  String get survivorBody;

  /// No description provided for @survivorOptInCta.
  ///
  /// In en, this message translates to:
  /// **'Add my report privately'**
  String get survivorOptInCta;

  /// No description provided for @tabHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get tabHome;

  /// No description provided for @tabJournal.
  ///
  /// In en, this message translates to:
  /// **'Journal'**
  String get tabJournal;

  /// No description provided for @tabPartner.
  ///
  /// In en, this message translates to:
  /// **'Partner'**
  String get tabPartner;

  /// No description provided for @tabProfile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get tabProfile;

  /// No description provided for @tabSafety.
  ///
  /// In en, this message translates to:
  /// **'Safety'**
  String get tabSafety;

  /// No description provided for @trainingBreathDone.
  ///
  /// In en, this message translates to:
  /// **'Five slow breaths — done'**
  String get trainingBreathDone;

  /// No description provided for @trainingDoneNext.
  ///
  /// In en, this message translates to:
  /// **'Done — next'**
  String get trainingDoneNext;

  /// No description provided for @trainingDrillComplete.
  ///
  /// In en, this message translates to:
  /// **'We talked — drill complete'**
  String get trainingDrillComplete;

  /// No description provided for @trainingModeDrill.
  ///
  /// In en, this message translates to:
  /// **'Drill — do it for real'**
  String get trainingModeDrill;

  /// No description provided for @trainingModeWalk.
  ///
  /// In en, this message translates to:
  /// **'Watch how it works'**
  String get trainingModeWalk;

  /// No description provided for @trainingNext.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get trainingNext;

  /// No description provided for @trainingNowDrill.
  ///
  /// In en, this message translates to:
  /// **'Now drill it — for real'**
  String get trainingNowDrill;

  /// No description provided for @trainingRowSub.
  ///
  /// In en, this message translates to:
  /// **'Stop · Separate · Settle · Talk — drilled every few months'**
  String get trainingRowSub;

  /// No description provided for @trustedContactActionAdd.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get trustedContactActionAdd;

  /// No description provided for @trustedContactActionEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get trustedContactActionEdit;

  /// No description provided for @trustedContactActionLinking.
  ///
  /// In en, this message translates to:
  /// **'Linking'**
  String get trustedContactActionLinking;

  /// No description provided for @trustedContactName.
  ///
  /// In en, this message translates to:
  /// **'Maya Chen'**
  String get trustedContactName;

  /// No description provided for @trustedContactPhoneMasked.
  ///
  /// In en, this message translates to:
  /// **'(•••) •••-4471'**
  String get trustedContactPhoneMasked;

  /// No description provided for @trustedContactRelation.
  ///
  /// In en, this message translates to:
  /// **'sister'**
  String get trustedContactRelation;

  /// No description provided for @trustedContactRowInvited.
  ///
  /// In en, this message translates to:
  /// **'Maya Chen · waiting to link on Neighbor 911'**
  String get trustedContactRowInvited;

  /// No description provided for @trustedContactRowLinked.
  ///
  /// In en, this message translates to:
  /// **'Maya Chen · sister · linked on Neighbor 911'**
  String get trustedContactRowLinked;

  /// No description provided for @trustedContactRowOff.
  ///
  /// In en, this message translates to:
  /// **'Off — add someone alerted if you raise an alarm'**
  String get trustedContactRowOff;

  /// No description provided for @trustedContactSosAlertLine.
  ///
  /// In en, this message translates to:
  /// **'Maya (sister) also gets a critical alert with your location.'**
  String get trustedContactSosAlertLine;

  /// No description provided for @sessionAlertRedTitle.
  ///
  /// In en, this message translates to:
  /// **'Red — everything stops'**
  String get sessionAlertRedTitle;

  /// No description provided for @sessionAlertYellowTitle.
  ///
  /// In en, this message translates to:
  /// **'Yellow — time to pause'**
  String get sessionAlertYellowTitle;

  /// No description provided for @sessionAlertBody.
  ///
  /// In en, this message translates to:
  /// **'Tap to open Safer Yes'**
  String get sessionAlertBody;

  /// No description provided for @sessionListeningTitle.
  ///
  /// In en, this message translates to:
  /// **'Safer Yes is listening'**
  String get sessionListeningTitle;

  /// No description provided for @sessionListeningBody.
  ///
  /// In en, this message translates to:
  /// **'Listening for your safewords · audio stays on this phone'**
  String get sessionListeningBody;

  /// No description provided for @sessionListeningChannelName.
  ///
  /// In en, this message translates to:
  /// **'Session listening'**
  String get sessionListeningChannelName;

  /// No description provided for @sessionListeningChannelDescription.
  ///
  /// In en, this message translates to:
  /// **'Shown while Safer Yes listens for your safewords.'**
  String get sessionListeningChannelDescription;

  /// No description provided for @kCheckTitle.
  ///
  /// In en, this message translates to:
  /// **'Prove they land'**
  String get kCheckTitle;

  /// No description provided for @kCheckBody.
  ///
  /// In en, this message translates to:
  /// **'Now say each safeword like you mean it. Your phone has to catch the word and know it\'s you — then they\'re locked in.'**
  String get kCheckBody;

  /// No description provided for @kCheckPhraseDone.
  ///
  /// In en, this message translates to:
  /// **'Both safewords land'**
  String get kCheckPhraseDone;

  /// No description provided for @kCheckBtnSpeak.
  ///
  /// In en, this message translates to:
  /// **'Tap, then say it'**
  String get kCheckBtnSpeak;

  /// No description provided for @kCheckBtnListening.
  ///
  /// In en, this message translates to:
  /// **'Listening…'**
  String get kCheckBtnListening;

  /// No description provided for @kCheckBtnRetry.
  ///
  /// In en, this message translates to:
  /// **'Try it again'**
  String get kCheckBtnRetry;

  /// No description provided for @kCheckBtnConfirmed.
  ///
  /// In en, this message translates to:
  /// **'Safewords confirmed'**
  String get kCheckBtnConfirmed;

  /// No description provided for @kCheckContinue.
  ///
  /// In en, this message translates to:
  /// **'Safewords confirmed — continue'**
  String get kCheckContinue;

  /// No description provided for @kCheckFailNotHeard.
  ///
  /// In en, this message translates to:
  /// **'We didn\'t catch it. Give it one more go — a touch louder — or pick words that are easier to hear.'**
  String get kCheckFailNotHeard;

  /// No description provided for @kCheckFailNotYou.
  ///
  /// In en, this message translates to:
  /// **'We heard the word, but it didn\'t sound like you. Try again, or re-record your voice.'**
  String get kCheckFailNotYou;

  /// No description provided for @kCheckFailUnavailable.
  ///
  /// In en, this message translates to:
  /// **'The microphone isn\'t available right now. Check the mic permission, then try again.'**
  String get kCheckFailUnavailable;

  /// No description provided for @kCheckLinkNewWords.
  ///
  /// In en, this message translates to:
  /// **'Pick different words'**
  String get kCheckLinkNewWords;

  /// No description provided for @kCheckLinkReRecord.
  ///
  /// In en, this message translates to:
  /// **'Re-record my voice'**
  String get kCheckLinkReRecord;

  /// No description provided for @kChangeWordsCheckTitle.
  ///
  /// In en, this message translates to:
  /// **'Prove they land'**
  String get kChangeWordsCheckTitle;

  /// No description provided for @kChangeWordsCheckBody.
  ///
  /// In en, this message translates to:
  /// **'Before the new words take effect, say each one like you mean it — your phone has to catch the word and know it\'s you.'**
  String get kChangeWordsCheckBody;

  /// No description provided for @kChangeWordsCheckBtnSpeak.
  ///
  /// In en, this message translates to:
  /// **'Tap, then say it'**
  String get kChangeWordsCheckBtnSpeak;

  /// No description provided for @kChangeWordsCheckBtnListening.
  ///
  /// In en, this message translates to:
  /// **'Listening…'**
  String get kChangeWordsCheckBtnListening;

  /// No description provided for @kChangeWordsCheckBtnRetry.
  ///
  /// In en, this message translates to:
  /// **'Try it again'**
  String get kChangeWordsCheckBtnRetry;

  /// No description provided for @kChangeWordsCheckFailNotHeard.
  ///
  /// In en, this message translates to:
  /// **'We didn\'t catch it. Give it one more go — a touch louder — or pick words that are easier to hear.'**
  String get kChangeWordsCheckFailNotHeard;

  /// No description provided for @kChangeWordsCheckFailNotYou.
  ///
  /// In en, this message translates to:
  /// **'We heard the word, but it didn\'t sound like you. Try again, or re-record your voiceprint first.'**
  String get kChangeWordsCheckFailNotYou;

  /// No description provided for @kChangeWordsCheckFailUnavailable.
  ///
  /// In en, this message translates to:
  /// **'The microphone isn\'t available right now. Check the mic permission, then try again.'**
  String get kChangeWordsCheckFailUnavailable;

  /// No description provided for @kChangeWordsCheckBackEdit.
  ///
  /// In en, this message translates to:
  /// **'Pick different words'**
  String get kChangeWordsCheckBackEdit;

  /// No description provided for @kReRecordButtonBusy.
  ///
  /// In en, this message translates to:
  /// **'Listening…'**
  String get kReRecordButtonBusy;

  /// No description provided for @kReRecordButtonRetry.
  ///
  /// In en, this message translates to:
  /// **'Didn\'t catch that — try again'**
  String get kReRecordButtonRetry;

  /// No description provided for @kVoiceCheckStartButton.
  ///
  /// In en, this message translates to:
  /// **'Start the check'**
  String get kVoiceCheckStartButton;

  /// No description provided for @kVoiceCheckListeningButton.
  ///
  /// In en, this message translates to:
  /// **'Listening — say it now'**
  String get kVoiceCheckListeningButton;

  /// No description provided for @kVoiceCheckPassedTitle.
  ///
  /// In en, this message translates to:
  /// **'Matched — that\'s you'**
  String get kVoiceCheckPassedTitle;

  /// No description provided for @kVoiceCheckPassedBody.
  ///
  /// In en, this message translates to:
  /// **'Heard and matched, live on this phone. Your safewords will land, and your yeses get credited to you. Your partner should run one on their phone too.'**
  String get kVoiceCheckPassedBody;

  /// No description provided for @kVoiceCheckFailedTitle.
  ///
  /// In en, this message translates to:
  /// **'Not quite — let\'s tune it'**
  String get kVoiceCheckFailedTitle;

  /// No description provided for @kVoiceCheckFailNotHeard.
  ///
  /// In en, this message translates to:
  /// **'We didn\'t hear a safeword. Somewhere quieter, a little louder — and give it another go.'**
  String get kVoiceCheckFailNotHeard;

  /// No description provided for @kVoiceCheckFailNotYou.
  ///
  /// In en, this message translates to:
  /// **'We heard the word, but the match wasn\'t confident enough to be sure it\'s you. A fresh voiceprint usually fixes that.'**
  String get kVoiceCheckFailNotYou;

  /// No description provided for @kVoiceCheckFailUnavailable.
  ///
  /// In en, this message translates to:
  /// **'The microphone isn\'t available right now. Check the mic permission, then try again.'**
  String get kVoiceCheckFailUnavailable;

  /// No description provided for @kVoiceCheckTryAgainButton.
  ///
  /// In en, this message translates to:
  /// **'Run it again'**
  String get kVoiceCheckTryAgainButton;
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
