// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'package:drift/native.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:saferyes/core/util/clock.dart';
import 'package:saferyes/data/db/app_database.dart';
import 'package:saferyes/data/repositories/paired_partner_repository.dart';
import 'package:saferyes/data/repositories/settings_store.dart';
import 'package:saferyes/domain/common.dart';
import 'package:saferyes/features/partnership/cubit/partnership_cubit.dart';
import 'package:saferyes/features/partnership/cubit/partnership_state.dart';
import 'package:saferyes/features/partnership/screens/match_card_labels.dart';
import 'package:saferyes/features/partnership/screens/plan_card_labels.dart';
import 'package:saferyes/features/recordings/consent/recording_authorization.dart';
import 'package:saferyes/features/recordings/consent/recording_consent_gate.dart';
import 'package:saferyes/features/recordings/consent/recording_consent_repository.dart';
import 'package:saferyes/l10n/app_localizations.dart';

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
      expect(c.state.pairingScreen, PairingScreen.menu);
      c.showPairingQr();
      expect(c.state.pairingScreen, PairingScreen.qr);
      c.showPairingBump();
      expect(c.state.pairingScreen, PairingScreen.bump);
      c.showReceivedCard();
      expect(c.state.pairingScreen, PairingScreen.match);
      c.rejectMatch();
      expect(c.state.pairingScreen, PairingScreen.menu);
      c.openUnlinkConfirm();
      expect(c.state.pairingScreen, PairingScreen.confirm);
      c.pairClose();
      expect(c.state.pairingScreen, PairingScreen.none);
    });
  });

  group('receiveScannedPairing (real scanned QR card)', () {
    test('stores the scanned name/dob/id and shows the match card', () {
      final PartnershipCubit c = build()
        ..receiveScannedPairing(
          name: 'Robin',
          dateOfBirthIso: '1995-05-20',
          partnerId: 'partner-device-1',
        );
      expect(c.state.pairingScreen, PairingScreen.match);
      expect(c.state.scannedPartnerName, 'Robin');
      expect(c.state.scannedPartnerDobIso, '1995-05-20');
      expect(c.state.scannedPartnerId, 'partner-device-1');
      expect(c.matchPartnerName, 'Robin');
      expect(c.matchPartnerInitial, 'R');
    });

    test(
      'match legality runs against the scanned DOB, not the demo partner',
      () {
        // Scanned partner is ~16 as of the pinned now — illegal for a CA adult,
        // whereas the demo partner (born 1998) would read as legal.
        final PartnershipCubit c =
            build(myAge: () => 26.5, myStateCode: () => 'CA')
              ..receiveScannedPairing(
                name: 'Kid',
                dateOfBirthIso: '2010-01-01',
                partnerId: 'x',
              );
        expect(c.matchLegal, isFalse);
      },
    );

    test('falls back to the demo partner name when nothing was scanned', () {
      final PartnershipCubit c = build()..showReceivedCard();
      expect(c.state.scannedPartnerName, isNull);
      expect(c.matchPartnerName, isNotEmpty);
    });
  });

  group('match legality (partner attested DOB 1998-09-14)', () {
    late AppLocalizations l10n;
    setUpAll(() async {
      l10n = await AppLocalizations.delegate.load(const Locale('en'));
    });
    test('attest line shows the fractional attested age', () {
      final PartnershipCubit c = build();
      expect(matchAttestLine(c, l10n), 'Born Sep 14, 1998 · attested age 27.8');
    });

    test('unknown own age → cannot judge, do not block', () {
      final PartnershipCubit c = build();
      expect(c.matchLegal, isNull);
      expect(c.matchCanConfirm, isTrue);
      expect(
        matchLegalNote(c, l10n),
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
        matchLegalNote(c, l10n),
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
        matchLegalNote(c, l10n),
        'This pairing isn’t legal under California law (their attested age of '
        '27.8 is outside your legal peer range). Safer Yes can’t link you.',
      );
    });
  });

  group('confirmMatch branch table (obResume × plan)', () {
    test('obResume + plan none → resumeTrial, paired, pairing closed', () {
      final PartnershipCubit c = build(scenario: Scenario.newUser)
        ..showReceivedCard();
      final MatchConfirmOutcome out = c.confirmMatch(obResume: true);
      expect(out, MatchConfirmOutcome.resumeTrial);
      expect(c.state.paired, isTrue);
      expect(c.state.pairingScreen, PairingScreen.none);
    });

    test('obResume + plan lapsed → resumeTrial', () {
      final PartnershipCubit c = build(scenario: Scenario.covered);
      c.unlink(); // secondary → lapsed
      expect(c.state.plan, PlanRole.lapsed);
      final MatchConfirmOutcome out = c.confirmMatch(obResume: true);
      expect(out, MatchConfirmOutcome.resumeTrial);
      expect(c.state.paired, isTrue);
      expect(c.state.pairingScreen, PairingScreen.none);
    });

    test('obResume + plan secondary → resumeDone (already covered)', () {
      final PartnershipCubit c = build(scenario: Scenario.covered);
      final MatchConfirmOutcome out = c.confirmMatch(obResume: true);
      expect(out, MatchConfirmOutcome.resumeDone);
      expect(c.state.paired, isTrue);
      expect(c.state.pairingScreen, PairingScreen.none);
    });

    test('obResume + plan primary → license (enfold partner)', () {
      final PartnershipCubit c = build();
      final MatchConfirmOutcome out = c.confirmMatch(obResume: true);
      expect(out, MatchConfirmOutcome.license);
      expect(c.state.pairingScreen, PairingScreen.license);
    });

    test('no obResume → license regardless of plan', () {
      for (final Scenario scenario in Scenario.values) {
        final PartnershipCubit c = build(scenario: scenario);
        final MatchConfirmOutcome out = c.confirmMatch(obResume: false);
        expect(out, MatchConfirmOutcome.license, reason: '$scenario');
        expect(c.state.paired, isTrue);
        expect(c.state.pairingScreen, PairingScreen.license);
      }
    });

    test('illegal pairing is a no-op', () {
      final PartnershipCubit c = build(
        scenario: Scenario.newUser,
        myAge: () => 16,
        myStateCode: () => 'CA',
      )..showReceivedCard();
      final MatchConfirmOutcome out = c.confirmMatch(obResume: true);
      expect(out, MatchConfirmOutcome.blockedIllegal);
      expect(c.state.paired, isFalse);
      expect(c.state.pairingScreen, PairingScreen.match);
    });
  });

  group('license screens', () {
    test('confirmLicense → plan primary, done', () {
      final PartnershipCubit c = build(scenario: Scenario.newUser)
        ..confirmLicense();
      expect(c.state.plan, PlanRole.primary);
      expect(c.state.pairingScreen, PairingScreen.done);
    });

    test('licensepick navigation and picks', () {
      final PartnershipCubit c = build()..toLicensePick();
      expect(c.state.pairingScreen, PairingScreen.licensepick);
      c.licenseBack();
      expect(c.state.pairingScreen, PairingScreen.license);

      c.pickMeForLicense();
      expect(c.state.plan, PlanRole.primary);
      expect(c.state.pairingScreen, PairingScreen.done);

      final PartnershipCubit c2 = build()..pickPartnerForLicense();
      expect(c2.state.plan, PlanRole.secondary);
      expect(c2.state.pairingScreen, PairingScreen.done);
    });

    test('unlink license line + done coverage vary by role', () {
      final PartnershipCubit primary = build();
      expect(
        primary.unlinkLicenseLine,
        'Your partner keeps Safer Yes free for 30 days, then can start their own plan',
      );
      expect(
        primary.doneCoverageLine,
        'Your Couples plan now covers you both — your partner is protected free '
        'for as long as you’re linked.',
      );

      final PartnershipCubit secondary = build(scenario: Scenario.covered);
      expect(
        secondary.unlinkLicenseLine,
        'Your free coverage continues 30 days — then you can start your own plan',
      );
      expect(
        secondary.doneCoverageLine,
        'Your partner’s Couples plan now covers you both — you won’t be charged '
        'while you’re linked.',
      );
    });
  });

  group('closePairedDone', () {
    test('not resuming → closed', () {
      final PartnershipCubit c = build()..confirmLicense();
      expect(c.closePairedDone(obResume: false), PairingCloseOutcome.closed);
      expect(c.state.pairingScreen, PairingScreen.none);
    });

    test('resuming with a plan → resumeDone', () {
      final PartnershipCubit c = build()..confirmLicense();
      expect(c.closePairedDone(obResume: true), PairingCloseOutcome.resumeDone);
      expect(c.state.pairingScreen, PairingScreen.none);
    });

    test('resuming while still plan-less → resumeTrial', () {
      final PartnershipCubit c = build(scenario: Scenario.newUser);
      expect(
        c.closePairedDone(obResume: true),
        PairingCloseOutcome.resumeTrial,
      );
    });
  });

  group('unlink outcomes', () {
    test('secondary → coverage lapses; bond always severed', () {
      final PartnershipCubit c = build(scenario: Scenario.covered);
      final UnlinkOutcome out = c.unlink();
      expect(out.severBond, isTrue);
      expect(out.planLapsed, isTrue);
      expect(c.state.plan, PlanRole.lapsed);
      expect(c.state.paired, isFalse);
      expect(c.state.pairingScreen, PairingScreen.menu);
    });

    test('primary keeps its plan', () {
      final PartnershipCubit c = build();
      final UnlinkOutcome out = c.unlink();
      expect(out.severBond, isTrue);
      expect(out.planLapsed, isFalse);
      expect(c.state.plan, PlanRole.primary);
      expect(c.state.paired, isFalse);
    });

    test('partner identity clears immediately after unlink', () {
      final PartnershipCubit c = build();
      expect(c.pairingDeviceName, "Partner's phone");
      expect(c.pairingDeviceLetter, 'P');
      expect(c.linkStatusSub, 'Linked · phone paired');
      expect(c.linkMenuStatus, 'Connected · keys exchanged May 3');

      c.unlink();
      expect(c.pairingDeviceName, 'Your next partner’s phone');
      expect(c.pairingDeviceLetter, '+');
      expect(c.linkStatusSub, 'Not linked — tap to pair');
      expect(c.linkMenuStatus, 'Waiting to pair');
      expect(c.planCoverName, 'No partner linked');
      expect(
        c.planCoverSub,
        'Your next partner joins free the moment you link',
      );
      expect(c.planCoverLetter, '+');
    });

    test('paired coverage card shows the partner name', () {
      final PartnershipCubit c = build();
      expect(c.planCoverName, 'Partner');
      expect(
        c.planCoverSub,
        'Covered under your plan — free while you’re linked',
      );
      expect(c.planCoverLetter, 'P');
    });
  });

  group('plan string derivations (spec 07 §4.21)', () {
    late AppLocalizations l10n;
    setUpAll(() async {
      l10n = await AppLocalizations.delegate.load(const Locale('en'));
    });
    String planTitle(final PartnershipCubit c) => planCardTitle(c.state, l10n);
    String planRole(final PartnershipCubit c) => planCardRole(c.state, l10n);

    test('primary annual', () {
      final PartnershipCubit c = build();
      expect(planTitle(c), 'Safer Yes Plus · Couples');
      expect(planRole(c), 'You’re the primary subscriber');
      expect(c.planPriceLine, r'$18 / year · renews Jul 2027');
      expect(c.planCycleLabel, 'Annual Plan');
      expect(
        c.billSwitchNote,
        r'You’re on the Annual Plan — $18 charged once a year. You can switch '
        'to monthly; it takes effect at your next renewal.',
      );
    });

    test('primary monthly', () async {
      final PartnershipCubit c = build();
      await c.billSetMonthly();
      expect(c.state.billCycle, BillCycle.monthly);
      expect(c.planPriceLine, r'$3 / month · renews Aug 2');
      expect(c.planCycleLabel, 'Monthly Subscription');
      expect(
        c.billSwitchNote,
        r'You’re on the Monthly Subscription — $3 charged each month. Switch '
        r'to annual to save 50% ($18/yr vs $36).',
      );
      await c.billSetAnnual();
      expect(c.state.billCycle, BillCycle.annual);
    });

    test('primary on trial — both cycles', () async {
      final PartnershipCubit c = build(scenario: Scenario.newUser);
      await c.startTrialAsPrimary();
      expect(c.state.trialActive, isTrue);
      expect(planRole(c), 'Free trial — 6 days left');
      expect(c.planPriceLine, r'Free until Jul 9, then $18 / year');
      await c.billSetMonthly();
      expect(c.planPriceLine, r'Free until Jul 9, then $3 / month');
    });

    test('secondary — paired and unpaired partner naming', () async {
      final PartnershipCubit paired = build(scenario: Scenario.covered);
      expect(planTitle(paired), 'Safer Yes Plus · Couples');
      expect(planRole(paired), 'Covered under Partner’s plan — free');
      expect(paired.planPriceLine, r'$0 — your partner covers the couple');

      final PartnershipCubit unpaired = build(scenario: Scenario.newUser);
      await unpaired.becomeSecondary();
      expect(planRole(unpaired), 'Covered under your partner’s plan — free');
    });

    test('lapsed', () async {
      final PartnershipCubit c = build(scenario: Scenario.covered)..unlink();
      expect(planTitle(c), 'Free coverage ended');
      expect(planRole(c), 'Your relationship coverage has ended');
      expect(c.planPriceLine, r'$18 / year, or $3 / month');
      await c.planStartOwn();
      expect(c.state.plan, PlanRole.primary);
    });

    test('none', () {
      final PartnershipCubit c = build(scenario: Scenario.newUser);
      expect(planTitle(c), 'No active plan');
      expect(planRole(c), 'Start a plan to use Safer Yes');
      expect(c.planPriceLine, r'$18 / year, or $3 / month');
    });
  });

  group('pairing captures partner recording consent + a stable linkId', () {
    late AppDatabase db;
    late SettingsStore store;
    late RecordingConsentRepository repo;
    late RecordingAuthorization auth;

    setUp(() {
      db = AppDatabase(NativeDatabase.memory());
      store = SettingsStore(db);
      repo = RecordingConsentRepository(store);
      auth = RecordingAuthorization(repo);
    });
    tearDown(() async => db.close());

    PartnershipCubit build({final Scenario scenario = Scenario.subscriber}) =>
        PartnershipCubit(
          scenario: scenario,
          clock: FixedClock(now),
          store: store,
          recordingAuthorization: auth,
        );

    Future<void> pump([final int turns = 10]) async {
      for (var i = 0; i < turns; i++) {
        await Future<void>.delayed(Duration.zero);
      }
    }

    test('receiveScannedPairing sets a partner-derived stable linkId and '
        'records the partner consent against it', () async {
      final PartnershipCubit c = build()
        ..receiveScannedPairing(
          name: 'Robin',
          dateOfBirthIso: '1995-05-20',
          partnerId: 'partner-device-1',
        );
      expect(c.state.linkId, 'link_partner-device-1');
      await pump();

      final RecordingConsent? partner = await repo.partnerConsent(
        'link_partner-device-1',
      );
      expect(partner, isNotNull);
      expect(partner!.accepted, isTrue);
      expect(partner.termsVersion, kRecordingTermsVersion);
    });

    test(
      'the linkId is stable across confirmMatch (reuses the scanned one)',
      () async {
        final PartnershipCubit c = build(scenario: Scenario.newUser)
          ..receiveScannedPairing(
            name: 'Robin',
            dateOfBirthIso: '1995-05-20',
            partnerId: 'partner-device-1',
          );
        final String? established = c.state.linkId;
        expect(established, 'link_partner-device-1');

        c.confirmMatch(obResume: true);
        expect(c.state.paired, isTrue);
        expect(c.state.linkId, established, reason: 'linkId is stable');
        await pump();
        expect((await repo.partnerConsent(established!))?.accepted, isTrue);
      },
    );

    test('confirmMatch on the demo path (no scan) still mints + persists a '
        'stable linkId and captures consent', () async {
      final PartnershipCubit c = build();
      expect(c.state.linkId, isNull);
      c.confirmMatch(obResume: false);
      final String? linkId = c.state.linkId;
      expect(linkId, isNotNull);
      expect(linkId, startsWith('link_'));
      // Persisted, so a coordinator can read the same stable id later.
      expect(await store.getString('partnership.linkId'), linkId);
      await pump();
      expect((await repo.partnerConsent(linkId!))?.accepted, isTrue);
    });

    test('an illegal pairing is a blocked no-op (never pairs)', () async {
      // Adult in CA scanning a ~16-year-old partner → illegal.
      final PartnershipCubit illegal =
          PartnershipCubit(
            scenario: Scenario.newUser,
            clock: FixedClock(now),
            store: store,
            recordingAuthorization: auth,
            myAge: () => 26.5,
            myStateCode: () => 'CA',
          )..receiveScannedPairing(
            name: 'Kid',
            dateOfBirthIso: '2010-01-01',
            partnerId: 'kid-device',
          );
      final MatchConfirmOutcome out = illegal.confirmMatch(obResume: true);
      expect(out, MatchConfirmOutcome.blockedIllegal);
      expect(illegal.state.paired, isFalse);
      // Let the scan-time consent write settle before the db closes.
      await pump();
    });

    test(
      'no injected RecordingAuthorization → still sets linkId, no throw',
      () async {
        final PartnershipCubit c = PartnershipCubit(clock: FixedClock(now))
          ..receiveScannedPairing(
            name: 'Robin',
            dateOfBirthIso: '1995-05-20',
            partnerId: 'p1',
          );
        expect(c.state.linkId, 'link_p1');
      },
    );

    test('with myDeviceId, the linkId is SYMMETRIC (sorted device-id pair) so '
        'both phones agree on one id', () {
      // This phone sees itself as "bbb" and the partner as "aaa".
      final PartnershipCubit mine =
          PartnershipCubit(clock: FixedClock(now), myDeviceId: 'bbb')
            ..receiveScannedPairing(
              name: 'Robin',
              dateOfBirthIso: '1995-05-20',
              partnerId: 'aaa',
            );
      // The partner phone: its own id is "aaa", it scans "bbb".
      final PartnershipCubit theirs =
          PartnershipCubit(clock: FixedClock(now), myDeviceId: 'aaa')
            ..receiveScannedPairing(
              name: 'Me',
              dateOfBirthIso: '1994-01-01',
              partnerId: 'bbb',
            );
      expect(mine.state.linkId, 'link_aaa_bbb');
      expect(theirs.state.linkId, 'link_aaa_bbb');
      expect(
        mine.state.linkId,
        theirs.state.linkId,
        reason: 'both ends derive the identical scoping linkId',
      );
    });

    test('without myDeviceId, linkId keeps the legacy partner-only form', () {
      final PartnershipCubit c = PartnershipCubit(clock: FixedClock(now))
        ..receiveScannedPairing(
          name: 'Robin',
          dateOfBirthIso: '1995-05-20',
          partnerId: 'aaa',
        );
      expect(c.state.linkId, 'link_aaa');
    });

    test('receiveScannedPairing persists the durable partner so the couple '
        'link can re-establish after restart', () async {
      final DurablePairedPartner durable = DurablePairedPartner(
        partnerId: 'partner-device-1',
        name: 'Robin',
        publicKey: 'agreement-pub',
        signingPublicKeyBase64: 'signing-pub',
        sharedSecretRef: 'saferyes_session_key_partner-device-1',
        pairedAt: now,
      );
      build().receiveScannedPairing(
        name: 'Robin',
        dateOfBirthIso: '1995-05-20',
        partnerId: 'partner-device-1',
        durablePartner: durable,
      );
      await pump();

      final DurablePairedPartner? stored = await PairedPartnerRepository(
        store,
      ).load();
      expect(stored, isNotNull);
      expect(stored!.partnerId, 'partner-device-1');
      expect(stored.signingPublicKeyBase64, 'signing-pub');
      expect(stored.sharedSecretRef, durable.sharedSecretRef);
    });

    test('unlink clears the durable partner (severed link drops it)', () async {
      final DurablePairedPartner durable = DurablePairedPartner(
        partnerId: 'partner-device-1',
        name: 'Robin',
        publicKey: 'agreement-pub',
        signingPublicKeyBase64: 'signing-pub',
        sharedSecretRef: 'saferyes_session_key_partner-device-1',
        pairedAt: now,
      );
      final PartnershipCubit c = build()
        ..receiveScannedPairing(
          name: 'Robin',
          dateOfBirthIso: '1995-05-20',
          partnerId: 'partner-device-1',
          durablePartner: durable,
        );
      await pump();
      expect(await PairedPartnerRepository(store).load(), isNotNull);

      c.unlink();
      await pump();
      expect(await PairedPartnerRepository(store).load(), isNull);
    });
  });

  group('bundle code (always no-match)', () {
    test('open resets, typing resets tried, check guards blank', () {
      final PartnershipCubit c = build()..openBundle();
      expect(c.state.bundleOpen, isTrue);
      expect(c.state.bundleCode, '');
      expect(c.state.bundleTried, isFalse);

      c.checkBundle(); // blank — guarded
      expect(c.state.bundleTried, isFalse);
      c.bundleCodeChanged('   ');
      c.checkBundle(); // whitespace — guarded
      expect(c.state.bundleTried, isFalse);

      c.bundleCodeChanged('TINDER-2026');
      c.checkBundle();
      expect(c.state.bundleTried, isTrue);

      c.bundleCodeChanged('TINDER-2027');
      expect(c.state.bundleTried, isFalse, reason: 'typing resets tried');

      c.closeBundle();
      expect(c.state.bundleOpen, isFalse);
    });
  });
}
