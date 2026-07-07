// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'dart:math';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:saferyes/data/db/app_database.dart';
import 'package:saferyes/data/repositories/settings_store.dart';
import 'package:saferyes/data/services/pairing/invite_service.dart';

void main() {
  group('InviteCodes', () {
    final random = Random(42);

    test('personalizes with the first name, uppercased, letters only', () {
      final code = InviteCodes.mint(random: random, firstName: 'Jess-Marie 3');
      expect(code, startsWith('JESSMA-'));
      expect(RegExp(r'^[A-Z]{1,6}-[A-Z2-9]{4}$').hasMatch(code), isTrue);
    });

    test('caps the prefix at six letters', () {
      final code = InviteCodes.mint(random: random, firstName: 'Alexandria');
      expect(code, startsWith('ALEXAN-'));
    });

    test('falls back warmly when the name has no usable letters', () {
      for (final name in [null, '', '123', '···']) {
        final code = InviteCodes.mint(random: random, firstName: name);
        expect(code, startsWith('SAFER-'), reason: 'name: $name');
      }
    });

    test('suffix never uses lookalike characters (I, L, O, 0, 1)', () {
      for (var i = 0; i < 200; i++) {
        final code = InviteCodes.mint(random: random, firstName: 'Sam');
        final suffix = code.split('-').last;
        expect(suffix, hasLength(4));
        expect(
          suffix.contains(RegExp('[ILO01]')),
          isFalse,
          reason: 'codes get read out loud: $code',
        );
      }
    });
  });

  group('ShareInviteService', () {
    late AppDatabase db;
    late SettingsStore store;

    setUp(() {
      db = AppDatabase(NativeDatabase.memory());
      store = SettingsStore(db);
    });

    tearDown(() => db.close());

    test('mints once and keeps the URL stable across calls and instances',
        () async {
      final a = ShareInviteService(store: store, random: Random(1));
      final url1 = await a.inviteUrl(firstName: 'Jess');
      final url2 = await a.inviteUrl(firstName: 'Jess');
      expect(url1, url2);
      expect(url1, startsWith('$kInviteLinkBase/JESS-'));

      // A fresh service over the same store (an app relaunch) reuses the
      // persisted code — the link a partner already received keeps working.
      final b = ShareInviteService(store: store, random: Random(99));
      expect(await b.inviteUrl(firstName: 'Jess'), url1);
    });

    test('shares a warm personalized message carrying the link', () async {
      final shared = <String>[];
      final service = ShareInviteService(
        store: store,
        random: Random(7),
        share: (final message) async {
          shared.add(message);
          return true;
        },
      );
      final sent = await service.shareInvite(firstName: 'Jess');
      expect(sent, isTrue);
      expect(shared, hasLength(1));
      expect(shared.single, contains('Jess invited you to Safer Yes'));
      expect(shared.single, contains(await service.inviteUrl()));
    });

    test('a missing name still shares, without an awkward blank', () async {
      final shared = <String>[];
      final service = ShareInviteService(
        store: store,
        random: Random(7),
        share: (final message) async {
          shared.add(message);
          return true;
        },
      );
      await service.shareInvite();
      expect(shared.single, contains('Join me on Safer Yes'));
      expect(shared.single, contains('$kInviteLinkBase/SAFER-'));
    });
  });
}
