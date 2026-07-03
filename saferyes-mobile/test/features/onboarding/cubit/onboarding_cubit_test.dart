// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'dart:async';

import 'package:flutter_test/flutter_test.dart';

import 'package:saferyes/core/util/clock.dart';
import 'package:saferyes/domain/common.dart';
import 'package:saferyes/features/identity/cubit/identity_cubit.dart';
import 'package:saferyes/features/onboarding/cubit/onboarding_cubit.dart';
import 'package:saferyes/features/onboarding/cubit/onboarding_state.dart';

class _FakeTimer implements Timer {
  _FakeTimer(this.duration, this._callback);

  final Duration duration;
  final void Function() _callback;
  bool _active = true;

  @override
  void cancel() {
    _active = false;
  }

  @override
  bool get isActive => _active;

  @override
  int get tick => 0;

  void fire() {
    if (_active) {
      _active = false;
      _callback();
    }
  }
}

class _FakeTimerFactory {
  final List<_FakeTimer> timers = <_FakeTimer>[];

  Timer call(final Duration duration, final void Function() callback) {
    final _FakeTimer timer = _FakeTimer(duration, callback);
    timers.add(timer);
    return timer;
  }
}

void main() {
  final DateTime now = DateTime(2026, 7, 3);

  IdentityCubit buildIdentity() => IdentityCubit(clock: FixedClock(now));

  OnboardingCubit build({
    final IdentityCubit? identity,
    final PlanSnapshot Function()? planSnapshot,
    final _FakeTimerFactory? timers,
  }) => OnboardingCubit(
    identity: identity ?? buildIdentity(),
    planSnapshot: planSnapshot,
    timerFactory: timers?.call,
  );

  group('lifecycle', () {
    test('obStart / obFinish', () {
      final OnboardingCubit c = build()..obStart();
      expect(c.state.onboard, isTrue);
      expect(c.state.ob, ObStep.welcome);
      expect(c.state.wp, 0);
      c.obFinish();
      expect(c.state.onboard, isFalse);
      expect(c.state.ob, ObStep.welcome);
    });

    test('progress bar spans account…trial', () {
      final OnboardingCubit c = build(
        planSnapshot: () =>
            (plan: PlanRole.none, paired: false, trialActive: false),
      )..obStart();
      expect(c.obShowProg, isFalse); // welcome
      c.wpSkip();
      expect(c.obShowProg, isTrue); // account
      c.obToTrial();
      expect(c.obShowProg, isTrue); // trial
      c.obTrialSubscribe();
      expect(c.obShowProg, isFalse); // done
    });
  });

  group('welcome carousel (5 pages)', () {
    test('next advances, last page goes to account', () {
      final OnboardingCubit c = build()..obStart();
      expect(c.wpBtnLabel, 'Next');
      for (var i = 0; i < 4; i++) {
        c.wpNext();
      }
      expect(c.state.wp, 4);
      expect(c.wpBtnLabel, 'Get started');
      c.wpNext();
      expect(c.state.ob, ObStep.account);
    });

    test('back floors at 0; skip jumps to account', () {
      final OnboardingCubit c = build()..obStart();
      c.wpBack();
      expect(c.state.wp, 0);
      c.wpNext();
      c.wpBack();
      expect(c.state.wp, 0);
      c.wpSkip();
      expect(c.state.ob, ObStep.account);
    });
  });

  group('ToS gate + nudge', () {
    test('provider sign-in without agreement nudges and stays put', () {
      final OnboardingCubit c = build()..obAcctApple();
      expect(c.state.tosNudge, isTrue);
      expect(c.state.obAcct, ObAccountStep.pick);
      expect(c.state.acctName, isNull);
    });

    test('email open has the same guard', () {
      final OnboardingCubit c = build()..obAcctEmailOpen();
      expect(c.state.tosNudge, isTrue);
      expect(c.state.obAcct, ObAccountStep.pick);
    });

    test('toggling ToS clears the nudge', () {
      final OnboardingCubit c = build()
        ..obAcctApple()
        ..tosToggle();
      expect(c.state.tosAgree, isTrue);
      expect(c.state.tosNudge, isFalse);
    });

    test('Apple sign-in proceeds to identity with demo identity', () {
      final OnboardingCubit c = build()
        ..tosToggle()
        ..obAcctApple();
      expect(c.state.acctName, 'Jess Chen');
      expect(c.state.acctEmail, 'jess@icloud.com');
      expect(c.state.obAcct, ObAccountStep.identity);
    });

    test('Google sign-in uses the gmail identity', () {
      final OnboardingCubit c = build()
        ..tosToggle()
        ..obAcctGoogle();
      expect(c.state.acctEmail, 'jess@gmail.com');
    });
  });

  group(r'email form validation (/.+@.+\..+/)', () {
    OnboardingCubit toEmail() => build()
      ..tosToggle()
      ..obAcctEmailOpen();

    test('valid name + email is ready', () {
      final OnboardingCubit c = toEmail()
        ..obNameChanged('Jess Chen')
        ..obEmailChanged('jess@example.com');
      expect(c.obEmailReady, isTrue);
    });

    test('rejects missing tld, missing @, missing local part', () {
      final OnboardingCubit c = toEmail()..obNameChanged('Jess Chen');
      c.obEmailChanged('a@b');
      expect(c.obEmailReady, isFalse);
      c.obEmailChanged('ab.c');
      expect(c.obEmailReady, isFalse);
      c.obEmailChanged('@b.c');
      expect(c.obEmailReady, isFalse);
      c.obEmailChanged('a@b.c');
      expect(c.obEmailReady, isTrue);
    });

    test('name must be longer than 1 char after trim', () {
      final OnboardingCubit c = toEmail()..obEmailChanged('a@b.c');
      c.obNameChanged('J');
      expect(c.obEmailReady, isFalse);
      c.obNameChanged('  J  ');
      expect(c.obEmailReady, isFalse);
      c.obNameChanged('Jo');
      expect(c.obEmailReady, isTrue);
    });

    test('done is guarded, then trims and advances', () {
      final OnboardingCubit c = toEmail()..obAcctEmailDone();
      expect(c.state.obAcct, ObAccountStep.email);

      c
        ..obNameChanged('  Jess Chen  ')
        ..obEmailChanged(' jess@example.com ')
        ..obAcctEmailDone();
      expect(c.state.acctName, 'Jess Chen');
      expect(c.state.acctEmail, 'jess@example.com');
      expect(c.state.obAcct, ObAccountStep.identity);
    });

    test('back returns to pick', () {
      final OnboardingCubit c = toEmail()..obAcctEmailBack();
      expect(c.state.obAcct, ObAccountStep.pick);
    });
  });

  group('identity step gate (idReady incl. <14 hard block)', () {
    test('blocked until identity facts are complete', () {
      final IdentityCubit id = buildIdentity();
      final OnboardingCubit c = build(identity: id)..obStart();
      c.obIdContinue();
      expect(c.state.ob, ObStep.welcome, reason: 'guarded — no dob/state yet');

      id
        ..setDob('2000-01-01')
        ..setMyState('CA');
      c.obIdContinue();
      expect(c.state.ob, ObStep.how);
    });

    test('too-young identity is hard-blocked with verbatim label', () {
      final IdentityCubit id = buildIdentity()
        ..setDob('2015-01-01')
        ..setMyState('CA');
      final OnboardingCubit c = build(identity: id)..obStart();
      expect(c.idReady, isFalse);
      expect(c.obIdBtnLabel, 'Too young for Safer Yes');
      c.obIdContinue();
      expect(c.state.ob, ObStep.welcome);
    });

    test('minor (14–17) may continue', () {
      final IdentityCubit id = buildIdentity()
        ..setDob('2010-07-03')
        ..setMyState('CA');
      final OnboardingCubit c = build(identity: id)..obStart();
      expect(c.idReady, isTrue);
      expect(c.obIdBtnLabel, 'Continue');
    });
  });

  group('how step (recording-consent gate)', () {
    test('obToPerms guarded by recConsent', () {
      final OnboardingCubit c = build()..obStart();
      c.obToPerms();
      expect(c.state.ob, ObStep.welcome);
      c.recConsentToggle();
      expect(c.state.recConsent, isTrue);
      c.obToPerms();
      expect(c.state.ob, ObStep.perms);
    });
  });

  group('perms step (mic + bt required, notifications optional)', () {
    test('permsReady requires mic AND bluetooth', () {
      final OnboardingCubit c = build();
      expect(c.permsReady, isFalse);
      c.pmMicTap();
      expect(c.permsReady, isFalse);
      c.pmBtTap();
      expect(c.permsReady, isTrue);
      c.pmNotifTap();
      expect(c.state.pmNotif, isTrue);
    });
  });

  group('lock step (PIN pad, 4 digits + biometrics opt)', () {
    test('digits cap at 4; backspace floors at 0', () {
      final OnboardingCubit c = build();
      for (var i = 0; i < 6; i++) {
        c.obPinDigit();
      }
      expect(c.state.obPin, 4);
      expect(c.obPinSet, isTrue);
      for (var i = 0; i < 6; i++) {
        c.obPinBackspace();
      }
      expect(c.state.obPin, 0);
      expect(c.obPinSet, isFalse);
    });

    test('biometrics opt-in flips the sub copy', () {
      final OnboardingCubit c = build();
      expect(c.obBioSub, 'Faster than typing your PIN');
      c.obBioTap();
      expect(c.state.obBio, isTrue);
      expect(c.obBioSub, 'Enabled');
    });
  });

  group('words step (options verbatim)', () {
    test('defaults and selection', () {
      final OnboardingCubit c = build();
      expect(c.state.obYellow, 'Yellow');
      expect(c.state.obRed, 'Red light');
      c.setYellowWord('Pause');
      c.setRedWord('Mayday');
      expect(c.state.obYellow, 'Pause');
      expect(c.state.obRed, 'Mayday');
    });
  });

  group('voice step (3 recordings, phrase sequence)', () {
    test('phrases follow the chosen words; recordings cap at 3', () {
      final OnboardingCubit c = build()
        ..setYellowWord('Slow down')
        ..setRedWord('Stop now');
      expect(c.obVoicePhrase, '“Safeword, safeword”');
      expect(c.obVoiceBtnLabel, 'Hold to record');
      c.obVoiceRec();
      expect(c.obVoicePhrase, '“Slow down”');
      expect(c.obVoiceBtnLabel, 'Record next phrase');
      c.obVoiceRec();
      expect(c.obVoicePhrase, '“Stop now”');
      c.obVoiceRec();
      expect(c.obVoicePhrase, 'All three captured');
      expect(c.obVoiceBtnLabel, 'Voiceprint ready');
      expect(c.obVoiceDone, isTrue);
      c.obVoiceRec();
      expect(c.state.obVoice, 3);
    });
  });

  group('pair step (opq + handoff to real pairing)', () {
    test('obToPair opens at ask; sub-steps navigate', () {
      final OnboardingCubit c = build()..obToPair();
      expect(c.state.ob, ObStep.pair);
      expect(c.state.opq, PairSubStep.ask);
      c.opqSetHas();
      expect(c.state.opq, PairSubStep.has);
      c.opqBack();
      expect(c.state.opq, PairSubStep.ask);
      c.opqSetNeeds();
      expect(c.state.opq, PairSubStep.needs);
    });

    test('QR/bump drop out of onboarding with obResume set', () {
      final OnboardingCubit c = build()
        ..obStart()
        ..obToPair();
      expect(c.obPairQr(), PairLaunch.qr);
      expect(c.state.onboard, isFalse);
      expect(c.state.obResume, isTrue);

      final OnboardingCubit c2 = build()
        ..obStart()
        ..obToPair();
      expect(c2.obPairBump(), PairLaunch.bump);
      expect(c2.state.onboard, isFalse);
      expect(c2.state.obResume, isTrue);
    });

    test('resumeFromPairing re-enters at trial or done, clearing obResume', () {
      final OnboardingCubit c = build()
        ..obToPair()
        ..obPairQr()
        ..resumeFromPairing(needsTrial: true);
      expect(c.state.onboard, isTrue);
      expect(c.state.ob, ObStep.trial);
      expect(c.state.obResume, isFalse);

      final OnboardingCubit c2 = build()
        ..obPairBump()
        ..resumeFromPairing(needsTrial: false);
      expect(c2.state.ob, ObStep.done);
      expect(c2.state.obResume, isFalse);
    });
  });

  group('invite copied toast (1800 ms)', () {
    test('shows, then clears when the timer fires', () {
      final _FakeTimerFactory timers = _FakeTimerFactory();
      final OnboardingCubit c = build(timers: timers)..showInviteCopiedToast();
      expect(c.state.inviteCopied, isTrue);
      expect(timers.timers.single.duration, const Duration(milliseconds: 1800));
      timers.timers.single.fire();
      expect(c.state.inviteCopied, isFalse);
    });

    test('re-copy restarts the timer (old one is cancelled)', () {
      final _FakeTimerFactory timers = _FakeTimerFactory();
      final OnboardingCubit c = build(timers: timers)
        ..showInviteCopiedToast()
        ..showInviteCopiedToast();
      expect(timers.timers, hasLength(2));
      expect(timers.timers.first.isActive, isFalse);
      timers.timers.first.fire(); // inert
      expect(c.state.inviteCopied, isTrue);
      timers.timers.last.fire();
      expect(c.state.inviteCopied, isFalse);
    });
  });

  group('trial branching (plan × paired snapshot)', () {
    OnboardingCubit withSnap(
      final PlanRole plan, {
      required final bool paired,
      final bool trialActive = false,
    }) => build(
      planSnapshot: () =>
          (plan: plan, paired: paired, trialActive: trialActive),
    );

    test('obToTrial: none/lapsed → trial; secondary/primary → done', () {
      expect(
        (withSnap(PlanRole.none, paired: false)..obToTrial()).state.ob,
        ObStep.trial,
      );
      expect(
        (withSnap(PlanRole.lapsed, paired: true)..obToTrial()).state.ob,
        ObStep.trial,
      );
      expect(
        (withSnap(PlanRole.secondary, paired: true)..obToTrial()).state.ob,
        ObStep.done,
      );
      expect(
        (withSnap(PlanRole.primary, paired: true)..obToTrial()).state.ob,
        ObStep.done,
      );
    });

    test('trial sub-case flags', () {
      final OnboardingCubit choose = withSnap(PlanRole.none, paired: true);
      expect(choose.trialPlanChoose, isTrue);
      expect(choose.trialPlanSecondary, isFalse);
      expect(choose.trialPlanHave, isFalse);
      expect(choose.trialShowPartnerOpt, isTrue);

      final OnboardingCubit unpaired = withSnap(PlanRole.none, paired: false);
      expect(unpaired.trialShowPartnerOpt, isFalse);

      final OnboardingCubit covered = withSnap(
        PlanRole.secondary,
        paired: true,
      );
      expect(covered.trialPlanSecondary, isTrue);
      expect(covered.trialShowPartnerOpt, isFalse);

      final OnboardingCubit have = withSnap(PlanRole.primary, paired: true);
      expect(have.trialPlanHave, isTrue);
    });

    test('trial choices land on done and report the pick', () {
      final OnboardingCubit c = withSnap(PlanRole.none, paired: true);
      expect(c.obTrialSubscribe(), TrialChoice.subscribe);
      expect(c.state.ob, ObStep.done);

      final OnboardingCubit c2 = withSnap(PlanRole.none, paired: true);
      expect(c2.obTrialPartner(), TrialChoice.partnerCovers);
      expect(c2.state.ob, ObStep.done);

      final OnboardingCubit c3 = withSnap(PlanRole.secondary, paired: true);
      expect(c3.obTrialContinue(), TrialChoice.keep);
      expect(c3.state.ob, ObStep.done);
    });

    test('fine print is verbatim for the App Store', () {
      final OnboardingCubit c = build();
      expect(
        c.trialFinePrintText,
        'Billed through the App Store when your 7 days end. Cancel anytime '
        'before Jul 9 and you won’t be charged.',
      );
    });
  });

  group('done lines (verbatim)', () {
    test('secondary → covered free', () {
      final OnboardingCubit c = build(
        planSnapshot: () =>
            (plan: PlanRole.secondary, paired: true, trialActive: false),
      );
      expect(
        c.obDoneTrialLine,
        'You’re covered free under your partner’s plan — no charge while '
        'you’re linked.',
      );
    });

    test('trial active → renewal reminder', () {
      final OnboardingCubit c = build(
        planSnapshot: () =>
            (plan: PlanRole.primary, paired: true, trialActive: true),
      );
      expect(
        c.obDoneTrialLine,
        'Your 7-day free trial has started — we’ll remind you before it '
        'renews on Jul 9.',
      );
    });

    test('otherwise → plus active', () {
      final OnboardingCubit c = build();
      expect(c.obDoneTrialLine, 'Safer Yes Plus is active for the two of you.');
    });
  });

  group('legal viewer + sign out', () {
    test('open/close and titles', () {
      final OnboardingCubit c = build()..legalOpenTos();
      expect(c.state.legalDoc, LegalDoc.tos);
      expect(c.legalTitle, 'Terms of Service');
      c.legalOpenPrivacy();
      expect(c.legalTitle, 'Privacy Policy');
      c.legalClose();
      expect(c.state.legalDoc, LegalDoc.none);
    });

    test('sign out restarts onboarding at welcome', () {
      final OnboardingCubit c = build()..restartAfterSignOut();
      expect(c.state.onboard, isTrue);
      expect(c.state.ob, ObStep.welcome);
      expect(c.state.wp, 0);
    });
  });
}
