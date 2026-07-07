// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:saferyes/data/services/pairing/ecdh_key_service.dart'
    show SecureStore;

/// How a PIN entry compares against what's stored.
enum PinVerdict {
  /// Matches the backup PIN — the gate opens.
  match,

  /// Matches the DURESS PIN — the gate opens normally on screen, and the
  /// caller silently raises the alarm. Indistinguishable from [match] to
  /// anyone watching the phone.
  duress,

  /// Matches neither.
  noMatch,

  /// No backup PIN has ever been stored (pre-upgrade installs, or
  /// biometrics-only setups). The gate treats this as fail-closed.
  notSet,
}

/// Salted-hash PIN storage in the platform keychain/keystore — the real
/// system behind the onboarding lock step, Security's change-PIN and duress
/// setup, and the biometric gate's PIN fallback. The digits themselves are
/// never stored: each PIN keeps its own random salt and a
/// SHA-256(salt‖digits) hash.
class PinStore {
  PinStore({required final SecureStore store, final Random? random})
    : _store = store,
      _random = random ?? Random.secure();

  static const String _pinKey = 'security.pin';
  static const String _duressKey = 'security.duress_pin';

  final SecureStore _store;
  final Random _random;

  /// True once a backup PIN has been stored.
  Future<bool> hasPin() async => await _store.read(_pinKey) != null;

  /// True once a duress PIN has been stored.
  Future<bool> hasDuressPin() async => await _store.read(_duressKey) != null;

  /// Stores [digits] as the backup PIN (replacing any previous one).
  Future<void> setPin(final String digits) =>
      _store.write(_pinKey, _encode(digits));

  /// Stores [digits] as the duress PIN.
  Future<void> setDuressPin(final String digits) =>
      _store.write(_duressKey, _encode(digits));

  /// Verifies an entered PIN. The duress PIN is checked FIRST so that a
  /// duress code equal to the backup PIN still raises the silent alarm.
  Future<PinVerdict> verify(final String digits) async {
    final String? duress = await _store.read(_duressKey);
    if (duress != null && _matches(duress, digits)) {
      return PinVerdict.duress;
    }
    final String? pin = await _store.read(_pinKey);
    if (pin == null) {
      return PinVerdict.notSet;
    }
    return _matches(pin, digits) ? PinVerdict.match : PinVerdict.noMatch;
  }

  /// Removes only the duress PIN (Security → duress → remove).
  Future<void> removeDuressPin() => _store.delete(_duressKey);

  /// Forgets both PINs (account deletion).
  Future<void> clear() async {
    await _store.delete(_pinKey);
    await _store.delete(_duressKey);
  }

  String _encode(final String digits) {
    final salt = List<int>.generate(16, (final _) => _random.nextInt(256));
    return '${base64Encode(salt)}:${_hash(salt, digits)}';
  }

  bool _matches(final String stored, final String digits) {
    final parts = stored.split(':');
    if (parts.length != 2) {
      return false;
    }
    return _hash(base64Decode(parts[0]), digits) == parts[1];
  }

  static String _hash(final List<int> salt, final String digits) =>
      sha256.convert([...salt, ...utf8.encode(digits)]).toString();
}
