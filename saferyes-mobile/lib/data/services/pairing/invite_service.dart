// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'dart:math';

import 'package:saferyes/data/repositories/settings_store.dart';
import 'package:share_plus/share_plus.dart';

/// Where invite links live: Firebase Hosting serves `/j/<CODE>` as a smart
/// redirect page (Play Store on Android, App Store on iPhone — see
/// `hosting/` and MANDATORY_INTEGRATION_SETUP §7). Swap for the custom
/// domain (get.saferyes.app) once it's connected in the Firebase console —
/// this constant is the only place the base lives.
const String kInviteLinkBase = 'https://saferyes-mobile.web.app/j';

/// Personalized invite codes, e.g. `JESS-7K2P`: a name prefix so the invite
/// feels personal, plus a random suffix so codes are distinct. The suffix
/// alphabet omits lookalikes (I/L/O/0/1) — people read these out loud.
// Intentionally a static-only namespace (same pattern as AudioWindowing).
// ignore: avoid_classes_with_only_static_members
abstract final class InviteCodes {
  static const String _alphabet = 'ABCDEFGHJKMNPQRSTUVWXYZ23456789';
  static const int _suffixLength = 4;
  static const int _prefixMax = 6;
  static const String _fallbackPrefix = 'SAFER';

  /// Mints a fresh code for [firstName] (letters only, uppercased, at most
  /// [_prefixMax]; a name with no usable letters falls back to
  /// [_fallbackPrefix]).
  static String mint({required final Random random, final String? firstName}) {
    final letters = (firstName ?? '')
        .toUpperCase()
        .replaceAll(RegExp('[^A-Z]'), '');
    final prefix = letters.isEmpty
        ? _fallbackPrefix
        : letters.substring(0, letters.length.clamp(0, _prefixMax));
    final suffix = String.fromCharCodes(
      List<int>.generate(
        _suffixLength,
        (final _) => _alphabet.codeUnitAt(random.nextInt(_alphabet.length)),
      ),
    );
    return '$prefix-$suffix';
  }
}

/// Sends [message] through the OS share sheet (or a test double); returns
/// whether it was dispatched.
typedef ShareTextFn = Future<bool> Function(String message);

/// The real partner-invite system behind the onboarding pair step (spec 06
/// §3.8's "Share invite link", replacing the prototype's placeholder link):
/// a stable personalized link this user can send through any app, landing on
/// the hosted redirect page that installs Safer Yes.
abstract interface class InviteService {
  /// This user's stable invite URL (minted once, persisted — the same link
  /// keeps working across sessions and re-shares).
  Future<String> inviteUrl({final String? firstName});

  /// Opens the OS share sheet with the invite message + link. Returns
  /// whether the user actually sent it somewhere.
  Future<bool> shareInvite({final String? firstName});
}

/// Production [InviteService]: persists the minted code in the encrypted
/// settings store and shares via `share_plus` (no contact permission — the
/// user picks the channel, same pattern as the trusted-contact invite).
class ShareInviteService implements InviteService {
  ShareInviteService({
    required final SettingsStore store,
    final ShareTextFn? share,
    final Random? random,
  }) : _store = store,
       _share = share ?? _sharePlus,
       _random = random ?? Random.secure();

  static const String _codeKey = 'invite.code';

  final SettingsStore _store;
  final ShareTextFn _share;
  final Random _random;

  @override
  Future<String> inviteUrl({final String? firstName}) async {
    var code = await _store.getString(_codeKey);
    if (code == null || code.isEmpty) {
      code = InviteCodes.mint(random: _random, firstName: firstName);
      await _store.setString(_codeKey, code);
    }
    return '$kInviteLinkBase/$code';
  }

  @override
  Future<bool> shareInvite({final String? firstName}) async {
    final url = await inviteUrl(firstName: firstName);
    final name = (firstName ?? '').trim();
    final opener = name.isEmpty
        ? 'Join me on Safer Yes'
        : '$name invited you to Safer Yes';
    return _share(
      '$opener — we pair our phones and they listen out for our safewords, '
      'together. One link sets you up: $url',
    );
  }

  static Future<bool> _sharePlus(final String message) async {
    try {
      final ShareResult result = await SharePlus.instance.share(
        ShareParams(text: message),
      );
      return result.status == ShareResultStatus.success;
    } on Object {
      return false;
    }
  }
}
