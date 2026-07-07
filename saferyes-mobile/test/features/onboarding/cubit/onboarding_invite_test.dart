// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'dart:convert';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:saferyes/core/util/clock.dart';
import 'package:saferyes/data/db/app_database.dart';
import 'package:saferyes/data/repositories/settings_store.dart';
import 'package:saferyes/data/services/pairing/invite_link_receiver.dart';
import 'package:saferyes/data/services/pairing/invite_service.dart';
import 'package:saferyes/features/identity/cubit/identity_cubit.dart';
import 'package:saferyes/features/onboarding/cubit/onboarding_copy.dart';
import 'package:saferyes/features/onboarding/cubit/onboarding_cubit.dart';

/// Scripted [InviteService]: fixed URL, records share calls.
class _FakeInvite implements InviteService {
  final List<String?> sharedFor = [];
  int urlCalls = 0;

  @override
  Future<String> inviteUrl({final String? firstName}) async {
    urlCalls++;
    return 'https://saferyes-mobile.web.app/j/JESS-7K2P';
  }

  @override
  Future<bool> shareInvite({final String? firstName}) async {
    sharedFor.add(firstName);
    return true;
  }
}

Future<void> _settle() => Future<void>.delayed(Duration.zero);

void main() {
  OnboardingCubit build({final InviteService? invite}) => OnboardingCubit(
    identity: IdentityCubit(clock: FixedClock(DateTime(2026, 7, 7))),
    invite: invite,
  );

  group('real partner invite (pair step, needs sub-step)', () {
    test('opening "needs the app" loads the personalized URL once', () async {
      final invite = _FakeInvite();
      final c = build(invite: invite);
      c
        ..toPair()
        ..pairNeedsPartner();
      await _settle();
      expect(
        c.state.inviteUrl,
        'https://saferyes-mobile.web.app/j/JESS-7K2P',
      );
      expect(c.inviteLinkDisplay, 'saferyes-mobile.web.app/j/JESS-7K2P');

      // Re-entering the sub-step doesn't re-mint.
      c
        ..pairBack()
        ..pairNeedsPartner();
      await _settle();
      expect(invite.urlCalls, 1);
      await c.close();
    });

    test('share sends through the service with the first name', () async {
      final invite = _FakeInvite();
      final c = build(invite: invite);
      c
        ..nameChanged('Jess Chen')
        ..emailChanged('jess@example.com')
        ..accountEmailDone();
      await c.shareInvite();
      expect(invite.sharedFor, ['Jess']);
      await c.close();
    });

    test('demo path (no service) keeps the prototype toast + placeholder',
        () async {
      final c = build();
      c
        ..toPair()
        ..pairNeedsPartner();
      await _settle();
      expect(c.state.inviteUrl, isNull);
      expect(c.inviteLinkDisplay, kInviteLink);
      await c.shareInvite();
      expect(c.state.inviteCopied, isTrue, reason: 'the prototype state '
          'effect is the contract on the demo path');
      await c.close();
    });
  });

  group('resume hydration', () {
    test('resuming directly onto the needs sub-step still loads the URL',
        () async {
      // A background kill on the invite screen resumes via the persisted
      // snapshot without ever calling pairNeedsPartner() — the personalized
      // URL must load anyway (seen on device: placeholder link after kill).
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      final store = SettingsStore(db);
      await store.setString(
        'onboarding.progress',
        jsonEncode(<String, Object?>{
          'step': 'pair',
          'pairSubStep': 'needs',
          'accountName': 'Jess Chen',
        }),
      );

      final invite = _FakeInvite();
      final c = OnboardingCubit(
        identity: IdentityCubit(clock: FixedClock(DateTime(2026, 7, 7))),
        store: store,
        invite: invite,
      );
      await _settle();
      await _settle();
      expect(c.state.pairSubStep.name, 'needs');
      expect(
        c.state.inviteUrl,
        'https://saferyes-mobile.web.app/j/JESS-7K2P',
      );
      expect(invite.sharedFor, isEmpty);
      await c.close();
    });
  });

  group('invite deep-link receive side', () {
    test('codeFromUri accepts /j/<CODE> on any host, rejects the rest', () {
      expect(
        InviteLinks.codeFromUri(
          Uri.parse('https://saferyes-mobile.web.app/j/JESS-7K2P'),
        ),
        'JESS-7K2P',
      );
      expect(
        InviteLinks.codeFromUri(Uri.parse('https://get.saferyes.app/j/sam-2x9k')),
        'SAM-2X9K',
        reason: 'future custom domain + case-insensitive codes',
      );
      expect(
        InviteLinks.codeFromUri(Uri.parse('https://saferyes-mobile.web.app/')),
        isNull,
      );
      expect(
        InviteLinks.codeFromUri(
          Uri.parse('https://saferyes-mobile.web.app/j/'),
        ),
        isNull,
      );
      expect(
        InviteLinks.codeFromUri(
          Uri.parse('https://saferyes-mobile.web.app/x/JESS-7K2P'),
        ),
        isNull,
      );
      expect(
        InviteLinks.codeFromUri(
          Uri.parse('https://saferyes-mobile.web.app/j/has%20space!!'),
        ),
        isNull,
        reason: 'codes are strictly [A-Z0-9-]',
      );
    });

    test('a received code lands in state, shows on the pair step, and rides '
        'the resume snapshot', () {
      final c = build();
      c.receiveInviteCode('JESS-7K2P');
      expect(c.state.pendingInviteCode, 'JESS-7K2P');
      expect(
        c.state.toProgressJson()['pendingInviteCode'],
        'JESS-7K2P',
        reason: 'an invite must survive a background kill mid-onboarding',
      );
    });
  });
}
