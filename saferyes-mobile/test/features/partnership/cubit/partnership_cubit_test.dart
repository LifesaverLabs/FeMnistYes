// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'package:flutter_test/flutter_test.dart';

import 'package:saferyes/core/util/clock.dart';
import 'package:saferyes/domain/common.dart';
import 'package:saferyes/features/partnership/cubit/partnership_cubit.dart';
import 'package:saferyes/features/partnership/cubit/partnership_state.dart';

void main() {
  // The prototype's pinned "now" (spec 07 §4.5).
  final DateTime now = DateTime(2026, 7, 3);

  PartnershipCubit build({
    final Scenario scenario = Scenario.subscriber,
    final double? Function()? myAge,
    final String? Function()? myStateCode,
  }) => PartnershipCubit(
    scenario: scenario,
    clock: FixedClock(now),
    myAge: myAge,
    myStateCode: myStateCode,
  );

  group('scenario defaults (spec 07 §0)', () {
    test('new → plan none, unpaired', () {
      final PartnershipCubit c = build(scenario: Scenario.newUser);
      expect(c.state.plan, PlanRole.none);
      expect(c.state.paired, isFalse);
      expect(c.state.trialNeeded, isTrue);
    });

    test('subscriber (default) → plan primary, paired', () {
      final PartnershipCubit c = build();
      expect(c.state.plan, PlanRole.primary);
      expect(c.state.paired, isTrue);
      expect(c.state.trialNeeded, isFalse);
    });

    test('covered → plan secondary, paired', () {
      final PartnershipCubit c = build(scenario: Scenario.covered);
      expect(c.state.plan, PlanRole.secondary);
      expect(c.state.paired, isTrue);
      expect(c.state.trialNeeded, isFalse);
    });
  });

  group('pairing flow navigation', () {
    test('menu → qr/bump → match → reject back to menu', () {
      final PartnershipCubit c = build();
      c.pairOpen();
      expect(c.state.pv, PairingScreen.menu);
      c.pvQr();
      expect(c.state.pv, PairingScreen.qr);
      c.pvBump();
      expect(c.state.pv, PairingScreen.bump);
      c.pvPaired();
      expect(c.state.pv, PairingScreen.match);
      c.pvMatchReject();
      expect(c.state.pv, PairingScreen.menu);
      c.pvConfirm();
      expect(c.state.pv, PairingScreen.confirm);
      c.pairClose();
      expect(c.state.pv, PairingScreen.none);
    });
  });

  group('match legality (Sam attested DOB 1998-09-14)', () {
    test('attest line shows the fractional attested age', () {
      final PartnershipCubit c = build();
      expect(c.samAttestLineText, 'Born Sep 14, 1998 · attested age 27.8');
    });

    test('unknown own age → cannot judge, do not block', () {
      final PartnershipCubit c = build();
      expect(c.matchLegal, isNull);
      expect(c.matchCanConfirm, isTrue);
      expect(
        c.matchLegalNote,
        'Add your date of birth in Preferences so Safer Yes can confirm this '
        'link is legal where you live.',
      );
    });

    test('adult in CA → legal, verbatim note', () {
      final PartnershipCubit c = build(
        myAge: () => 26.5,
        myStateCode: () => 'CA',
      );
      expect(c.matchLegal, isTrue);
      expect(c.matchCanConfirm, isTrue);
      expect(
        c.matchLegalNote,
        'This pairing is within the legal range for California.',
      );
    });

    test('16-year-old in CA → illegal, blocked, verbatim note', () {
      final PartnershipCubit c = build(
        myAge: () => 16,
        myStateCode: () => 'CA',
      );
      expect(c.matchLegal, isFalse);
      expect(c.matchCanConfirm, isFalse);
      expect(
        c.matchLegalNote,
        'This pairing isn’t legal under California law (their attested age of '
        '27.8 is outside your legal peer range). Safer Yes can’t link you.',
      );
    });
  });

  group('pvMatchConfirm branch table (obResume × plan)', () {
    test('obResume + plan none → resumeTrial, paired, pv closed', () {
      final PartnershipCubit c = build(scenario: Scenario.newUser)..pvPaired();
      final MatchConfirmOutcome out = c.pvMatchConfirm(obResume: true);
      expect(out, MatchConfirmOutcome.resumeTrial);
      expect(c.state.paired, isTrue);
      expect(c.state.pv, PairingScreen.none);
    });

    test('obResume + plan lapsed → resumeTrial', () {
      final PartnershipCubit c = build(scenario: Scenario.covered);
      c.pvUnlink(); // secondary → lapsed
      expect(c.state.plan, PlanRole.lapsed);
      final MatchConfirmOutcome out = c.pvMatchConfirm(obResume: true);
      expect(out, MatchConfirmOutcome.resumeTrial);
      expect(c.state.paired, isTrue);
      expect(c.state.pv, PairingScreen.none);
    });

    test('obResume + plan secondary → resumeDone (already covered)', () {
      final PartnershipCubit c = build(scenario: Scenario.covered);
      final MatchConfirmOutcome out = c.pvMatchConfirm(obResume: true);
      expect(out, MatchConfirmOutcome.resumeDone);
      expect(c.state.paired, isTrue);
      expect(c.state.pv, PairingScreen.none);
    });

    test('obResume + plan primary → license (enfold partner)', () {
      final PartnershipCubit c = build();
      final MatchConfirmOutcome out = c.pvMatchConfirm(obResume: true);
      expect(out, MatchConfirmOutcome.license);
      expect(c.state.pv, PairingScreen.license);
    });

    test('no obResume → license regardless of plan', () {
      for (final Scenario scenario in Scenario.values) {
        final PartnershipCubit c = build(scenario: scenario);
        final MatchConfirmOutcome out = c.pvMatchConfirm(obResume: false);
        expect(out, MatchConfirmOutcome.license, reason: '$scenario');
        expect(c.state.paired, isTrue);
        expect(c.state.pv, PairingScreen.license);
      }
    });

    test('illegal pairing is a no-op', () {
      final PartnershipCubit c = build(
        scenario: Scenario.newUser,
        myAge: () => 16,
        myStateCode: () => 'CA',
      )..pvPaired();
      final MatchConfirmOutcome out = c.pvMatchConfirm(obResume: true);
      expect(out, MatchConfirmOutcome.blockedIllegal);
      expect(c.state.paired, isFalse);
      expect(c.state.pv, PairingScreen.match);
    });
  });

  group('license screens', () {
    test('pvLicenseConfirm → plan primary, done', () {
      final PartnershipCubit c = build(scenario: Scenario.newUser)
        ..pvLicenseConfirm();
      expect(c.state.plan, PlanRole.primary);
      expect(c.state.pv, PairingScreen.done);
    });

    test('licensepick navigation and picks', () {
      final PartnershipCubit c = build()..pvToLicensePick();
      expect(c.state.pv, PairingScreen.licensepick);
      c.pvLicenseBack();
      expect(c.state.pv, PairingScreen.license);

      c.pvPickMe();
      expect(c.state.plan, PlanRole.primary);
      expect(c.state.pv, PairingScreen.done);

      final PartnershipCubit c2 = build()..pvPickPartner();
      expect(c2.state.plan, PlanRole.secondary);
      expect(c2.state.pv, PairingScreen.done);
    });

    test('unlink license line + done coverage vary by role', () {
      final PartnershipCubit primary = build();
      expect(
        primary.pvUnlinkLicenseLine,
        'Sam keeps Safer Yes free for 30 days, then can start their own plan',
      );
      expect(
        primary.pvDoneCoverage,
        'Your Couples plan now covers you both — Sam is protected free for as '
        'long as you’re linked.',
      );

      final PartnershipCubit secondary = build(scenario: Scenario.covered);
      expect(
        secondary.pvUnlinkLicenseLine,
        'Your free coverage continues 30 days — then you can start your own plan',
      );
      expect(
        secondary.pvDoneCoverage,
        'Sam’s Couples plan now covers you both — you won’t be charged while '
        'you’re linked.',
      );
    });
  });

  group('pvDoneClose', () {
    test('not resuming → closed', () {
      final PartnershipCubit c = build()..pvLicenseConfirm();
      expect(c.pvDoneClose(obResume: false), PairingCloseOutcome.closed);
      expect(c.state.pv, PairingScreen.none);
    });

    test('resuming with a plan → resumeDone', () {
      final PartnershipCubit c = build()..pvLicenseConfirm();
      expect(c.pvDoneClose(obResume: true), PairingCloseOutcome.resumeDone);
      expect(c.state.pv, PairingScreen.none);
    });

    test('resuming while still plan-less → resumeTrial', () {
      final PartnershipCubit c = build(scenario: Scenario.newUser);
      expect(c.pvDoneClose(obResume: true), PairingCloseOutcome.resumeTrial);
    });
  });

  group('pvUnlink outcomes', () {
    test('secondary → coverage lapses; bond always severed', () {
      final PartnershipCubit c = build(scenario: Scenario.covered);
      final UnlinkOutcome out = c.pvUnlink();
      expect(out.severBond, isTrue);
      expect(out.planLapsed, isTrue);
      expect(c.state.plan, PlanRole.lapsed);
      expect(c.state.paired, isFalse);
      expect(c.state.pv, PairingScreen.menu);
    });

    test('primary keeps its plan', () {
      final PartnershipCubit c = build();
      final UnlinkOutcome out = c.pvUnlink();
      expect(out.severBond, isTrue);
      expect(out.planLapsed, isFalse);
      expect(c.state.plan, PlanRole.primary);
      expect(c.state.paired, isFalse);
    });

    test('partner identity clears immediately after unlink', () {
      final PartnershipCubit c = build();
      expect(c.pvDevName, "Sam's phone");
      expect(c.pvDevLetter, 'S');
      expect(c.plSub, 'Linked · phone paired');
      expect(c.plMenuStatus, 'Connected · keys exchanged May 3');

      c.pvUnlink();
      expect(c.pvDevName, 'Your next partner’s phone');
      expect(c.pvDevLetter, '+');
      expect(c.plSub, 'Not linked — tap to pair');
      expect(c.plMenuStatus, 'Waiting to pair');
      expect(c.planCoverName, 'No partner linked');
      expect(
        c.planCoverSub,
        'Your next partner joins free the moment you link',
      );
      expect(c.planCoverLetter, '+');
    });

    test('paired coverage card shows Sam Rivera', () {
      final PartnershipCubit c = build();
      expect(c.planCoverName, 'Sam Rivera');
      expect(
        c.planCoverSub,
        'Covered under your plan — free while you’re linked',
      );
      expect(c.planCoverLetter, 'S');
    });
  });

  group('plan string derivations (spec 07 §4.21)', () {
    test('primary annual', () {
      final PartnershipCubit c = build();
      expect(c.planTitle, 'Safer Yes Plus · Couples');
      expect(c.planRole, 'You’re the primary subscriber');
      expect(c.planPriceLine, r'$18 / year · renews Jul 2027');
      expect(c.planCycleLabel, 'Annual Plan');
      expect(
        c.billSwitchNote,
        r'You’re on the Annual Plan — $18 charged once a year. You can switch '
        'to monthly; it takes effect at your next renewal.',
      );
    });

    test('primary monthly', () {
      final PartnershipCubit c = build()..billSetMonthly();
      expect(c.state.billCycle, BillCycle.monthly);
      expect(c.planPriceLine, r'$3 / month · renews Aug 2');
      expect(c.planCycleLabel, 'Monthly Subscription');
      expect(
        c.billSwitchNote,
        r'You’re on the Monthly Subscription — $3 charged each month. Switch '
        r'to annual to save 50% ($18/yr vs $36).',
      );
      c.billSetAnnual();
      expect(c.state.billCycle, BillCycle.annual);
    });

    test('primary on trial — both cycles', () {
      final PartnershipCubit c = build(scenario: Scenario.newUser)
        ..startTrialAsPrimary();
      expect(c.state.trialActive, isTrue);
      expect(c.planRole, 'Free trial — 6 days left');
      expect(c.planPriceLine, r'Free until Jul 9, then $18 / year');
      c.billSetMonthly();
      expect(c.planPriceLine, r'Free until Jul 9, then $3 / month');
    });

    test('secondary — paired and unpaired partner naming', () {
      final PartnershipCubit paired = build(scenario: Scenario.covered);
      expect(paired.planTitle, 'Safer Yes Plus · Couples');
      expect(paired.planRole, 'Covered under Sam’s plan — free');
      expect(paired.planPriceLine, r'$0 — your partner covers the couple');

      final PartnershipCubit unpaired = build(scenario: Scenario.newUser)
        ..becomeSecondary();
      expect(unpaired.planRole, 'Covered under your partner’s plan — free');
    });

    test('lapsed', () {
      final PartnershipCubit c = build(scenario: Scenario.covered)..pvUnlink();
      expect(c.planTitle, 'Free coverage ended');
      expect(c.planRole, 'Your relationship coverage has ended');
      expect(c.planPriceLine, r'$18 / year, or $3 / month');
      c.planStartOwn();
      expect(c.state.plan, PlanRole.primary);
    });

    test('none', () {
      final PartnershipCubit c = build(scenario: Scenario.newUser);
      expect(c.planTitle, 'No active plan');
      expect(c.planRole, 'Start a plan to use Safer Yes');
      expect(c.planPriceLine, r'$18 / year, or $3 / month');
    });
  });

  group('bundle code (always no-match)', () {
    test('open resets, typing resets tried, check guards blank', () {
      final PartnershipCubit c = build()..bnOpen();
      expect(c.state.bnOpen, isTrue);
      expect(c.state.bnCode, '');
      expect(c.state.bnTried, isFalse);

      c.bnCheck(); // blank — guarded
      expect(c.state.bnTried, isFalse);
      c.bnCodeChanged('   ');
      c.bnCheck(); // whitespace — guarded
      expect(c.state.bnTried, isFalse);

      c.bnCodeChanged('TINDER-2026');
      c.bnCheck();
      expect(c.state.bnTried, isTrue);

      c.bnCodeChanged('TINDER-2027');
      expect(c.state.bnTried, isFalse, reason: 'typing resets tried');

      c.bnClose();
      expect(c.state.bnOpen, isFalse);
    });
  });
}
