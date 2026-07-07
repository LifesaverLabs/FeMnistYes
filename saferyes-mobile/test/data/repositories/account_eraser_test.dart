// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:saferyes/data/db/app_database.dart';
import 'package:saferyes/data/repositories/account_eraser.dart';
import 'package:saferyes/data/services/auth/auth_service.dart';
import 'package:saferyes/data/services/listening/speaker_discriminator.dart';
import 'package:saferyes/data/services/listening/voiceprint_store.dart';
import 'package:saferyes/data/services/pairing/ecdh_key_service.dart'
    show InMemorySecureStore;
import 'package:saferyes/domain/common.dart';

class _FakeAuth implements AuthService {
  int deletions = 0;
  bool throwOnDelete = false;

  @override
  AuthUser? get currentUser => null;

  @override
  Future<AuthUser?> signInWithApple() async => null;
  @override
  Future<AuthUser?> signInWithGoogle() async => null;
  @override
  Future<AuthUser?> signInWithEmail({
    required final String email,
    required final String password,
    final String? displayName,
  }) async => null;

  @override
  Future<void> signOut() async {}

  @override
  Future<void> deleteAccount() async {
    if (throwOnDelete) {
      throw StateError('requires-recent-login');
    }
    deletions++;
  }
}

void main() {
  late AppDatabase db;
  late InMemorySecureStore secure;
  late Directory tempDir;
  late VoiceprintStore voiceprints;
  late _FakeAuth auth;

  setUp(() async {
    db = AppDatabase(NativeDatabase.memory());
    secure = InMemorySecureStore();
    tempDir = await Directory.systemTemp.createTemp('eraser_test');
    voiceprints = VoiceprintStore(directoryProvider: () async => tempDir);
    auth = _FakeAuth();

    // Seed every store the way a lived-in install looks.
    await db.setValue('safewords.yellow', 'Pineapple');
    await db.setValue('onboarding.completed', 'true');
    await secure.write('security.pin', 'salt:hash');
    await secure.write('saferyes_session_key_x', 'secret');
    await voiceprints.save(
      const Voiceprint(
        speaker: Speaker.you,
        embeddings: [
          [0.1, 0.2],
        ],
      ),
    );
    await voiceprints.save(
      const Voiceprint(
        speaker: Speaker.partner,
        embeddings: [
          [0.3, 0.4],
        ],
      ),
    );
  });

  tearDown(() async {
    await db.close();
    if (tempDir.existsSync()) {
      await tempDir.delete(recursive: true);
    }
  });

  test('eraseAll wipes DB, voiceprints, keychain, and the cloud identity',
      () async {
    await AccountEraser(
      db: db,
      secureStore: secure,
      voiceprints: voiceprints,
      auth: auth,
    ).eraseAll();

    expect(await db.getValue('safewords.yellow'), isNull);
    expect(await db.getValue('onboarding.completed'), isNull);
    expect(await secure.read('security.pin'), isNull);
    expect(await secure.read('saferyes_session_key_x'), isNull);
    expect(await voiceprints.load(), isEmpty,
        reason: 'both partners’ biometric prints must go');
    expect(auth.deletions, 1);
  });

  test('a failing cloud deletion never blocks the on-device wipe', () async {
    auth.throwOnDelete = true;
    await AccountEraser(
      db: db,
      secureStore: secure,
      voiceprints: voiceprints,
      auth: auth,
    ).eraseAll();

    expect(await db.getValue('safewords.yellow'), isNull);
    expect(await secure.read('security.pin'), isNull);
    expect(await voiceprints.load(), isEmpty);
  });
}
