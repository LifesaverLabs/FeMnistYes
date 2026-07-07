// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'dart:async';

import 'package:flutter_test/flutter_test.dart';

import 'package:saferyes/core/util/clock.dart';
import 'package:saferyes/data/services/auth/auth_service.dart';
import 'package:saferyes/data/services/listening/voice_enrollment_service.dart';
import 'package:saferyes/data/services/permissions/permission_service.dart';
import 'package:saferyes/data/services/security/biometric_authenticator.dart';
import 'package:saferyes/domain/common.dart';
import 'package:saferyes/features/identity/cubit/identity_cubit.dart';
import 'package:saferyes/features/onboarding/cubit/onboarding_cubit.dart';
import 'package:saferyes/features/onboarding/cubit/onboarding_state.dart';

/// Deterministic [AuthService] for the account step: each provider returns the
/// configured user (or null to simulate a cancelled provider sheet). No real
/// Apple/Google/Firebase call is ever made.
class _FakeAuthService implements AuthService {
  _FakeAuthService({this.appleUser, this.googleUser});

  final AuthUser? appleUser;
  final AuthUser? googleUser;

  AuthUser? _current;
  int appleCalls = 0;
  int googleCalls = 0;

  @override
  AuthUser? get currentUser => _current;

  @override
  Future<AuthUser?> signInWithApple() async {
    appleCalls++;
    return _current = appleUser;
  }

  @override
  Future<AuthUser?> signInWithGoogle() async {
    googleCalls++;
    return _current = googleUser;
  }

  @override
  Future<void> deleteAccount() async {
    _current = null;
  }

  @override
  Future<AuthUser?> signInWithEmail({
    required final String email,
    required final String password,
    final String? displayName,
  }) async => _current;

  @override
  Future<void> signOut() async => _current = null;
}

/// Records requests and returns a configurable grant result, so the perms step
/// can be tested without touching the OS.
class _FakePermissionService implements PermissionService {
  _FakePermissionService({this.grant = true});

  final bool grant;
  int mic = 0;
  int bluetooth = 0;
  int notifications = 0;

  @override
  Future<bool> requestMicrophone() async {
    mic++;
    return grant;
  }

  @override
  Future<bool> requestBluetooth() async {
    bluetooth++;
    return grant;
  }

  @override
  Future<bool> requestNotifications() async {
    notifications++;
    return grant;
  }
}

/// Records capture/enrol calls without touching the mic or the CAM++ model.
class _FakeVoiceEnrollment implements VoiceEnrollmentService {
  _FakeVoiceEnrollment({this.capturePath = '/tmp/sample.wav', this.enrollOk = true});

  final String? capturePath;
  final bool enrollOk;
  int captures = 0;
  List<String>? enrolledWith;

  @override
  Future<String?> captureSample({
    final Duration duration = const Duration(seconds: 4),
  }) async {
    captures++;
    return capturePath;
  }

  @override
  Future<bool> enroll(final List<String> samplePaths) async {
    enrolledWith = samplePaths;
    return enrollOk;
  }
}

/// Returns a configurable authentication result (a real device would show the
/// OS Face ID / fingerprint prompt here).
class _FakeBiometric implements BiometricAuthenticator {
  _FakeBiometric({this.confirm = true});

  final bool confirm;
  int calls = 0;

  @override
  Future<bool> authenticate({required final String reason}) async {
    calls++;
    return confirm;
  }
}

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
    final AuthService? auth,
    final PlanSnapshot Function()? planSnapshot,
    final _FakeTimerFactory? timers,
    final PermissionService? permissions,
    final BiometricAuthenticator? biometric,
    final VoiceEnrollmentService? voiceEnrollment,
  }) => OnboardingCubit(
    identity: identity ?? buildIdentity(),
    authService: auth,
    planSnapshot: planSnapshot,
    timerFactory: timers?.call,
    permissions: permissions,
    biometric: biometric,
    voiceEnrollment: voiceEnrollment,
  );

  group('lifecycle', () {
    test('start / finish', () {
      final OnboardingCubit c = build()..start();
      expect(c.state.onboard, isTrue);
      expect(c.state.step, OnboardingStep.welcome);
      expect(c.state.welcomePage, 0);
      c.finish();
      expect(c.state.onboard, isFalse);
      expect(c.state.step, OnboardingStep.welcome);
    });

    test('progress bar spans account…trial', () {
      final OnboardingCubit c = build(
        planSnapshot: () =>
            (plan: PlanRole.none, paired: false, trialActive: false),
      )..start();
      expect(c.showProgress, isFalse); // welcome
      c.welcomeSkip();
      expect(c.showProgress, isTrue); // account
      c.toTrial();
      expect(c.showProgress, isTrue); // trial
      c.trialSubscribe();
      expect(c.showProgress, isFalse); // done
    });
  });

  group('welcome carousel (5 pages)', () {
    test('next advances, last page goes to account', () {
      final OnboardingCubit c = build()..start();
      expect(c.welcomeButtonLabel, 'Next');
      for (var i = 0; i < 4; i++) {
        c.welcomeNext();
      }
      expect(c.state.welcomePage, 4);
      expect(c.welcomeButtonLabel, 'Get started');
      c.welcomeNext();
      expect(c.state.step, OnboardingStep.account);
    });

    test('back floors at 0; skip jumps to account', () {
      final OnboardingCubit c = build()..start();
      c.welcomeBack();
      expect(c.state.welcomePage, 0);
      c.welcomeNext();
      c.welcomeBack();
      expect(c.state.welcomePage, 0);
      c.welcomeSkip();
      expect(c.state.step, OnboardingStep.account);
    });
  });

  group('account pick — proceeding IS the agreement (real AuthService seam)', () {
    _FakeAuthService fakeAuth() => _FakeAuthService(
      appleUser: const AuthUser(
        uid: 'apple-1',
        name: 'Jess Chen',
        email: 'jess@icloud.com',
      ),
      googleUser: const AuthUser(
        uid: 'google-1',
        name: 'Jess Chen',
        email: 'jess@gmail.com',
      ),
    );

    test('provider sign-in is not gated: it runs auth straight away', () async {
      final _FakeAuthService auth = fakeAuth();
      final OnboardingCubit c = build(auth: auth);
      await c.accountApple();
      expect(auth.appleCalls, 1, reason: 'no ToS gate before the Apple call');
      expect(c.state.accountStep, OnboardingAccountStep.identity);
    });

    test('email open goes straight to the form (no gate)', () {
      final OnboardingCubit c = build()..accountEmailOpen();
      expect(c.state.accountStep, OnboardingAccountStep.email);
    });

    test('Apple sign-in records agreement, adopts identity, advances', () async {
      var accepted = 0;
      final OnboardingCubit c = OnboardingCubit(
        identity: buildIdentity(),
        authService: fakeAuth(),
        onTermsAccepted: () => accepted++,
      );
      await c.accountApple();
      expect(c.state.termsAgreed, isTrue, reason: 'proceeding = agreement');
      expect(accepted, 1, reason: 'recording consent recorded once');
      expect(c.state.accountName, 'Jess Chen');
      expect(c.state.accountEmail, 'jess@icloud.com');
      expect(c.state.accountStep, OnboardingAccountStep.identity);
    });

    test('Google sign-in uses the returned gmail identity', () async {
      final OnboardingCubit c = build(auth: fakeAuth());
      await c.accountGoogle();
      expect(c.state.termsAgreed, isTrue);
      expect(c.state.accountEmail, 'jess@gmail.com');
      expect(c.state.accountStep, OnboardingAccountStep.identity);
    });

    test(
      'a cancelled provider sheet (null user) records nothing and stays put',
      () async {
        // appleUser omitted → the fake returns null (user cancelled).
        final _FakeAuthService auth = _FakeAuthService();
        var accepted = 0;
        final OnboardingCubit c = OnboardingCubit(
          identity: buildIdentity(),
          authService: auth,
          onTermsAccepted: () => accepted++,
        );
        await c.accountApple();
        expect(auth.appleCalls, 1, reason: 'auth was attempted');
        expect(c.state.accountStep, OnboardingAccountStep.pick);
        expect(c.state.accountName, isNull);
        expect(c.state.termsAgreed, isFalse, reason: 'cancel is not agreement');
        expect(accepted, 0);
      },
    );
  });

  group(r'email form validation (/.+@.+\..+/)', () {
    OnboardingCubit toEmail() => build()..accountEmailOpen();

    test('valid name + email is ready', () {
      final OnboardingCubit c = toEmail()
        ..nameChanged('Jess Chen')
        ..emailChanged('jess@example.com');
      expect(c.emailReady, isTrue);
    });

    test('rejects missing tld, missing @, missing local part', () {
      final OnboardingCubit c = toEmail()..nameChanged('Jess Chen');
      c.emailChanged('a@b');
      expect(c.emailReady, isFalse);
      c.emailChanged('ab.c');
      expect(c.emailReady, isFalse);
      c.emailChanged('@b.c');
      expect(c.emailReady, isFalse);
      c.emailChanged('a@b.c');
      expect(c.emailReady, isTrue);
    });

    test('name must be longer than 1 char after trim', () {
      final OnboardingCubit c = toEmail()..emailChanged('a@b.c');
      c.nameChanged('J');
      expect(c.emailReady, isFalse);
      c.nameChanged('  J  ');
      expect(c.emailReady, isFalse);
      c.nameChanged('Jo');
      expect(c.emailReady, isTrue);
    });

    test('done is guarded, then trims and advances', () {
      final OnboardingCubit c = toEmail()..accountEmailDone();
      expect(c.state.accountStep, OnboardingAccountStep.email);

      c
        ..nameChanged('  Jess Chen  ')
        ..emailChanged(' jess@example.com ')
        ..accountEmailDone();
      expect(c.state.accountName, 'Jess Chen');
      expect(c.state.accountEmail, 'jess@example.com');
      expect(c.state.accountStep, OnboardingAccountStep.identity);
    });

    test('back returns to pick', () {
      final OnboardingCubit c = toEmail()..accountEmailBack();
      expect(c.state.accountStep, OnboardingAccountStep.pick);
    });
  });

  group('identity step gate (identityReady incl. <14 hard block)', () {
    test('blocked until identity facts are complete', () {
      final IdentityCubit id = buildIdentity();
      final OnboardingCubit c = build(identity: id)..start();
      c.identityContinue();
      expect(
        c.state.step,
        OnboardingStep.welcome,
        reason: 'guarded — no dob/state yet',
      );

      id
        ..setDob('2000-01-01')
        ..setMyState('CA');
      c.identityContinue();
      expect(c.state.step, OnboardingStep.how);
    });

    test('too-young identity is hard-blocked with verbatim label', () {
      final IdentityCubit id = buildIdentity()
        ..setDob('2015-01-01')
        ..setMyState('CA');
      final OnboardingCubit c = build(identity: id)..start();
      expect(c.identityReady, isFalse);
      expect(c.identityButtonLabel, 'Too young for Safer Yes');
      c.identityContinue();
      expect(c.state.step, OnboardingStep.welcome);
    });

    test('minor (14–17) may continue', () {
      final IdentityCubit id = buildIdentity()
        ..setDob('2010-07-03')
        ..setMyState('CA');
      final OnboardingCubit c = build(identity: id)..start();
      expect(c.identityReady, isTrue);
      expect(c.identityButtonLabel, 'Continue');
    });
  });

  group('how step (recording acknowledgement)', () {
    test('toPerms guarded by the recording acknowledgement', () {
      final OnboardingCubit c = build()..start();
      c.toPerms();
      expect(c.state.step, OnboardingStep.welcome);
      c.toggleRecordingAck();
      expect(c.state.recordingAcknowledged, isTrue);
      c.toPerms();
      expect(c.state.step, OnboardingStep.perms);
    });

    test('completing the email form fires onTermsAccepted once (consent)', () {
      var accepted = 0;
      final c = OnboardingCubit(
        identity: IdentityCubit(),
        onTermsAccepted: () => accepted++,
      )..accountEmailOpen();
      c
        ..nameChanged('Jess Chen')
        ..emailChanged('jess@example.com')
        ..accountEmailDone();
      expect(c.state.termsAgreed, isTrue);
      expect(accepted, 1, reason: 'proceeding records consent exactly once');
      expect(c.state.accountStep, OnboardingAccountStep.identity);
    });
  });

  group('perms step (mic + bt required, notifications optional)', () {
    test('permsReady requires mic AND bluetooth', () async {
      final OnboardingCubit c = build();
      expect(c.permsReady, isFalse);
      await c.grantMic();
      expect(c.permsReady, isFalse);
      await c.grantBluetooth();
      expect(c.permsReady, isTrue);
      await c.grantNotif();
      expect(c.state.permissionNotif, isTrue);
    });

    test('a real service is asked, and its grant drives the state', () async {
      final _FakePermissionService perms = _FakePermissionService();
      final OnboardingCubit c = build(permissions: perms);
      await c.grantMic();
      await c.grantBluetooth();
      await c.grantNotif();
      expect(perms.mic, 1);
      expect(perms.bluetooth, 1);
      expect(perms.notifications, 1);
      expect(c.permsReady, isTrue);
    });

    test('a denied permission leaves its row ungranted', () async {
      final OnboardingCubit c = build(
        permissions: _FakePermissionService(grant: false),
      );
      await c.grantMic();
      await c.grantBluetooth();
      expect(c.state.permissionMic, isFalse);
      expect(c.state.permissionBluetooth, isFalse);
      expect(c.permsReady, isFalse);
    });
  });

  group('lock step (PIN pad, 4 digits + biometrics opt)', () {
    test('digits cap at 4; backspace floors at 0', () {
      final OnboardingCubit c = build();
      for (var i = 0; i < 6; i++) {
        c.pinDigit('1');
      }
      expect(c.state.pinDigits, 4);
      expect(c.pinSet, isTrue);
      for (var i = 0; i < 6; i++) {
        c.pinBackspace();
      }
      expect(c.state.pinDigits, 0);
      expect(c.pinSet, isFalse);
    });

    test('biometrics opt-in flips the sub copy', () async {
      final OnboardingCubit c = build();
      expect(c.biometricSub, 'Faster than typing your PIN');
      await c.enableBiometric();
      expect(c.state.biometricEnabled, isTrue);
      expect(c.biometricSub, 'Enabled');
    });

    test('a real confirmation enables it; a cancel leaves it off', () async {
      final _FakeBiometric ok = _FakeBiometric();
      final OnboardingCubit enabled = build(biometric: ok);
      await enabled.enableBiometric();
      expect(ok.calls, 1);
      expect(enabled.state.biometricEnabled, isTrue);

      final OnboardingCubit cancelled = build(
        biometric: _FakeBiometric(confirm: false),
      );
      await cancelled.enableBiometric();
      expect(cancelled.state.biometricEnabled, isFalse);
    });
  });

  group('words step (options verbatim)', () {
    test('defaults and selection', () {
      final OnboardingCubit c = build();
      expect(c.state.yellowWord, 'Yellow');
      expect(c.state.redWord, 'Red light');
      c.setYellowWord('Pause');
      c.setRedWord('Mayday');
      expect(c.state.yellowWord, 'Pause');
      expect(c.state.redWord, 'Mayday');
    });
  });

  group('voice step (3 recordings, phrase sequence)', () {
    test('demo path: phrases follow the chosen words; recordings cap at 3', () async {
      final OnboardingCubit c = build()
        ..setYellowWord('Slow down')
        ..setRedWord('Stop now');
      expect(c.voicePhrase, '“Safeword, safeword — this is my voice, and I want Safer Yes to know it well.”');
      expect(c.voiceButtonLabel, 'Tap to record');
      await c.recordVoice();
      expect(c.voicePhrase, '“Slow down. Slow down.”');
      expect(c.voiceButtonLabel, 'Record next phrase');
      await c.recordVoice();
      expect(c.voicePhrase, '“Stop now. Stop now.” — then once more in a whisper');
      await c.recordVoice();
      expect(c.voicePhrase, 'All three captured');
      expect(c.voiceButtonLabel, 'Voiceprint ready');
      expect(c.voiceDone, isTrue);
      await c.recordVoice();
      expect(c.state.voiceRecordings, 3);
    });

    test('real path: three captures enrol the voiceprint', () async {
      final _FakeVoiceEnrollment voice = _FakeVoiceEnrollment();
      final OnboardingCubit c = build(voiceEnrollment: voice);
      await c.recordVoice();
      expect(c.state.voiceRecordings, 1);
      expect(voice.enrolledWith, isNull); // not yet — needs three
      await c.recordVoice();
      await c.recordVoice();
      expect(voice.captures, 3);
      expect(voice.enrolledWith, hasLength(3)); // enrolled all three samples
      expect(c.voiceDone, isTrue);
      expect(c.state.voiceEnrolling, isFalse);
    });

    test('real path: a failed capture leaves the count and flags a retry', () async {
      final OnboardingCubit c = build(
        voiceEnrollment: _FakeVoiceEnrollment(capturePath: null),
      );
      await c.recordVoice();
      expect(c.state.voiceRecordings, 0);
      expect(c.state.voiceEnrollFailed, isTrue);
      expect(c.voiceButtonLabel, 'Didn’t catch that — try again');
    });

    test('real path: unusable audio resets for a clean re-record', () async {
      final OnboardingCubit c = build(
        voiceEnrollment: _FakeVoiceEnrollment(enrollOk: false),
      );
      await c.recordVoice();
      await c.recordVoice();
      await c.recordVoice();
      expect(c.state.voiceRecordings, 0); // reset
      expect(c.state.voiceEnrollFailed, isTrue);
      expect(c.voiceDone, isFalse);
    });
  });

  group('pair step (pairSubStep + handoff to real pairing)', () {
    test('toPair opens at ask; sub-steps navigate', () {
      final OnboardingCubit c = build()..toPair();
      expect(c.state.step, OnboardingStep.pair);
      expect(c.state.pairSubStep, PairSubStep.ask);
      c.pairHasPartner();
      expect(c.state.pairSubStep, PairSubStep.has);
      c.pairBack();
      expect(c.state.pairSubStep, PairSubStep.ask);
      c.pairNeedsPartner();
      expect(c.state.pairSubStep, PairSubStep.needs);
    });

    test('QR/bump drop out of onboarding with resumeAfterPairing set', () {
      final OnboardingCubit c = build()
        ..start()
        ..toPair();
      expect(c.pairQr(), PairLaunch.qr);
      expect(c.state.onboard, isFalse);
      expect(c.state.resumeAfterPairing, isTrue);

      final OnboardingCubit c2 = build()
        ..start()
        ..toPair();
      expect(c2.pairBump(), PairLaunch.bump);
      expect(c2.state.onboard, isFalse);
      expect(c2.state.resumeAfterPairing, isTrue);
    });

    test(
      'resumeFromPairing re-enters at trial or done, clearing resumeAfterPairing',
      () {
        final OnboardingCubit c = build()
          ..toPair()
          ..pairQr()
          ..resumeFromPairing(needsTrial: true);
        expect(c.state.onboard, isTrue);
        expect(c.state.step, OnboardingStep.trial);
        expect(c.state.resumeAfterPairing, isFalse);

        final OnboardingCubit c2 = build()
          ..pairBump()
          ..resumeFromPairing(needsTrial: false);
        expect(c2.state.step, OnboardingStep.done);
        expect(c2.state.resumeAfterPairing, isFalse);
      },
    );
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

    test('toTrial: none/lapsed → trial; secondary/primary → done', () {
      expect(
        (withSnap(PlanRole.none, paired: false)..toTrial()).state.step,
        OnboardingStep.trial,
      );
      expect(
        (withSnap(PlanRole.lapsed, paired: true)..toTrial()).state.step,
        OnboardingStep.trial,
      );
      expect(
        (withSnap(PlanRole.secondary, paired: true)..toTrial()).state.step,
        OnboardingStep.done,
      );
      expect(
        (withSnap(PlanRole.primary, paired: true)..toTrial()).state.step,
        OnboardingStep.done,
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
      expect(c.trialSubscribe(), TrialChoice.subscribe);
      expect(c.state.step, OnboardingStep.done);

      final OnboardingCubit c2 = withSnap(PlanRole.none, paired: true);
      expect(c2.trialPartner(), TrialChoice.partnerCovers);
      expect(c2.state.step, OnboardingStep.done);

      final OnboardingCubit c3 = withSnap(PlanRole.secondary, paired: true);
      expect(c3.trialContinue(), TrialChoice.keep);
      expect(c3.state.step, OnboardingStep.done);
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
        c.doneTrialLine,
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
        c.doneTrialLine,
        'Your 7-day free trial has started — we’ll remind you before it '
        'renews on Jul 9.',
      );
    });

    test('otherwise → plus active', () {
      final OnboardingCubit c = build();
      expect(c.doneTrialLine, 'Safer Yes Plus is active for the two of you.');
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
      expect(c.state.step, OnboardingStep.welcome);
      expect(c.state.welcomePage, 0);
    });
  });
}
