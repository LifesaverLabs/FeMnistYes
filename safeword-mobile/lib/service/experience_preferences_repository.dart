// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

// Package imports:
import 'package:drift/drift.dart';

// Project imports:
import 'package:safeword/database/drift_database.dart';
import 'package:safeword/models/experience_preferences.dart';

/// Encrypted-database access for experience preferences (APP-307):
/// the user's orientation and division, and the division a partner
/// stated. Local-only data — never the cloud relay, never the BLE
/// advertisement, never logs or analytics.
///
/// All nullable writes use typed [Variable]s: the on-device
/// sqflite_sqlcipher executor rejects null binds in raw args lists.
class ExperiencePreferencesRepository {
  ExperiencePreferencesRepository(
    this._database, {
    final DateTime Function()? clock,
  }) : _clock = clock ?? DateTime.now;

  final SafewordDatabase _database;
  final DateTime Function() _clock;

  // ─── User preferences ────────────────────────────────────────────────

  /// The user's self-described orientation; [Orientation.undisclosed]
  /// when never set or deliberately undisclosed.
  Future<Orientation> userOrientation() async {
    final row = await _database
        .customSelect('SELECT orientation FROM users LIMIT 1')
        .getSingleOrNull();
    return Orientation.fromWire(row?.data['orientation'] as String?);
  }

  Future<void> setUserOrientation(final Orientation orientation) async {
    await _database.customUpdate(
      'UPDATE users SET orientation = ?, updated_at = ?',
      variables: [
        Variable.withString(orientation.wire),
        Variable.withString(_clock().toIso8601String()),
      ],
    );
  }

  /// The user's experience division; [ExperienceDivision.conservative]
  /// when never set (the schema default).
  Future<ExperienceDivision> userDivision() async {
    final row = await _database
        .customSelect('SELECT experience_division FROM users LIMIT 1')
        .getSingleOrNull();
    return ExperienceDivision.fromWire(
      row?.data['experience_division'] as String?,
    );
  }

  Future<void> setUserDivision(final ExperienceDivision division) async {
    await _database.customUpdate(
      'UPDATE users SET experience_division = ?, updated_at = ?',
      variables: [
        Variable.withString(division.wire),
        Variable.withString(_clock().toIso8601String()),
      ],
    );
  }

  // ─── Partner-stated values ───────────────────────────────────────────

  /// Records the division a partner stated. [verified] is true when it
  /// arrived over the sealed pairing channel, false when the user
  /// recorded it manually ("as told to you").
  Future<void> recordPartnerDivision({
    required final int partnerId,
    required final ExperienceDivision division,
    required final bool verified,
  }) async {
    final now = _clock().toIso8601String();
    await _database.customUpdate(
      'UPDATE partners SET stated_division = ?, division_verified = ?, '
      'division_disclosed_at = ?, updated_at = ? WHERE partner_id = ?',
      variables: [
        Variable.withString(division.wire),
        Variable.withInt(verified ? 1 : 0),
        Variable.withString(now),
        Variable.withString(now),
        Variable.withInt(partnerId),
      ],
    );
  }

  /// The division the partner stated, or null when never disclosed —
  /// callers feed this straight into
  /// [ExperienceDivision.mostConservative], which narrows null to
  /// conservative.
  Future<({ExperienceDivision? division, bool verified})> partnerDivision({
    required final int partnerId,
  }) async {
    final row = await _database
        .customSelect(
          'SELECT stated_division, division_verified FROM partners '
          'WHERE partner_id = ?',
          variables: [Variable.withInt(partnerId)],
        )
        .getSingleOrNull();
    return (
      division: ExperienceDivision.fromWireOrNull(
        row?.data['stated_division'] as String?,
      ),
      verified: row?.data['division_verified'] == 1,
    );
  }

  /// Records the partner's gender (optional, for couple configuration).
  Future<void> setPartnerGender({
    required final int partnerId,
    required final String? gender,
  }) async {
    await _database.customUpdate(
      'UPDATE partners SET gender = ?, updated_at = ? WHERE partner_id = ?',
      variables: [
        Variable<String>(gender),
        Variable.withString(_clock().toIso8601String()),
        Variable.withInt(partnerId),
      ],
    );
  }

  Future<String?> partnerGender({required final int partnerId}) async {
    final row = await _database
        .customSelect(
          'SELECT gender FROM partners WHERE partner_id = ?',
          variables: [Variable.withInt(partnerId)],
        )
        .getSingleOrNull();
    return row?.data['gender'] as String?;
  }

  // ─── The conservative mixture ────────────────────────────────────────

  /// The division a session with [partnerId] operates at: the most
  /// conservative of the user's division and the partner's stated one
  /// (PRD §3.2). An undisclosed partner division narrows to
  /// conservative — absence of information never widens.
  Future<ExperienceDivision> effectiveDivision({
    required final int partnerId,
  }) async {
    final mine = await userDivision();
    final theirs = await partnerDivision(partnerId: partnerId);
    return ExperienceDivision.mostConservative(mine, theirs.division);
  }
}
