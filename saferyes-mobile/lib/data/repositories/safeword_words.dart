// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'package:saferyes/data/repositories/settings_store.dart';

/// Prototype default safewords (spec 05 §7 / spec 06 §3.6). The single source
/// of truth — the onboarding and profile copy constants alias these so the
/// words the session listens for can never drift from the words the UI shows.
const String kDefaultYellowSafeword = 'Yellow';
const String kDefaultRedSafeword = 'Red light';

/// The couple's CONFIRMED safewords — the ones the live session actually
/// listens for.
///
/// Words are only written here after they pass the live speak-check
/// (ASR heard the word AND the voiceprint matched the speaker), so
/// everything downstream can trust that a stored word is detectable in this
/// user's voice. Unconfirmed drafts (mid-onboarding, mid-edit) never land
/// here.
class SafewordWordsStore {
  const SafewordWordsStore(this._store);

  static const String yellowKey = 'safewords.yellow';
  static const String redKey = 'safewords.red';

  final SettingsStore _store;

  /// The confirmed words, falling back to the prototype defaults before the
  /// first confirmation.
  Future<({String yellow, String red})> load() async {
    final String? yellow = await _store.getString(yellowKey);
    final String? red = await _store.getString(redKey);
    return (
      yellow: (yellow == null || yellow.isEmpty)
          ? kDefaultYellowSafeword
          : yellow,
      red: (red == null || red.isEmpty) ? kDefaultRedSafeword : red,
    );
  }

  /// Persists freshly CONFIRMED words. Call only after the live speak-check
  /// has passed for both.
  Future<void> save({
    required final String yellow,
    required final String red,
  }) async {
    await _store.setString(yellowKey, yellow.trim());
    await _store.setString(redKey, red.trim());
  }
}
