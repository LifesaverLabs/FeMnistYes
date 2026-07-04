// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'dart:convert';
import 'dart:math';

import 'package:saferyes/data/services/pairing/ecdh_key_service.dart';

/// Secure-storage key for this install's conflict-recording clip key.
const String storageKeyRecordingClipKey = 'saferyes_recording_clip_key';

/// Length in bytes of the AES-256 clip key.
const int recordingClipKeyLength = 32;

/// Loads (or, on first run, generates and persists) the 32-byte AES key this
/// phone uses to encrypt the conflict-recording clips *it* seals, held in the
/// platform keychain/keystore via [SecureStore].
///
/// Clips are equally owned: this key protects the clips this phone sealed;
/// mirrored copies of the partner's clips arrive already ciphertext and are
/// stored as-is. Losing this key makes this phone's own sealed clips
/// unreadable — which is the intended at-rest protection.
Future<List<int>> loadOrCreateRecordingClipKey(
  final SecureStore store, {
  final Random? random,
}) async {
  final String? existing = await store.read(storageKeyRecordingClipKey);
  if (existing != null && existing.isNotEmpty) {
    return base64Url.decode(existing);
  }
  final Random rnd = random ?? Random.secure();
  final List<int> bytes = List<int>.generate(
    recordingClipKeyLength,
    (final _) => rnd.nextInt(256),
  );
  await store.write(storageKeyRecordingClipKey, base64UrlEncode(bytes));
  return bytes;
}
