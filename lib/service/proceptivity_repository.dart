// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

// Package imports:
import 'package:drift/drift.dart';

// Project imports:
// The Drift codegen emits its own row classes for the proceptivity tables;
// we use the richer app models from lib/models instead.
import 'package:safeword/database/drift_database.dart'
    hide ProceptivitySchedule, ProceptivityState;
import 'package:safeword/models/proceptivity.dart';

/// Encrypted-database CRUD for proceptivity state and weekly schedule
/// windows (migration 019 tables). One state row per partner; the row is
/// created on first write with the red/manual defaults.
class ProceptivityRepository {
  ProceptivityRepository(this._database, {final DateTime Function()? clock})
    : _clock = clock ?? DateTime.now;

  final SafewordDatabase _database;
  final DateTime Function() _clock;

  /// The partner's proceptivity state, or defaults when never written.
  Future<ProceptivityState> state({required final int partnerId}) async {
    final row = await _database
        .customSelect(
          'SELECT * FROM proceptivity_states WHERE partner_id = ?',
          variables: [Variable.withInt(partnerId)],
        )
        .getSingleOrNull();
    if (row == null) {
      return ProceptivityState(
        partnerId: partnerId,
        myStatus: ProceptivityStatus.red,
        mode: ProceptivityMode.manual,
      );
    }
    return ProceptivityState.fromDatabase(row.data);
  }

  /// Sets my manual status with an optional expiry (null = until changed).
  Future<void> setManualStatus({
    required final int partnerId,
    required final ProceptivityStatus status,
    final DateTime? expiresAt,
  }) async {
    final now = _clock().toIso8601String();
    await _ensureRow(partnerId);
    // Typed Variables: the on-device sqflite_sqlcipher executor rejects
    // null binds in raw statements, and a manual status without a
    // duration ("until changed") has a legitimately null expiry.
    await _database.customUpdate(
      'UPDATE proceptivity_states SET my_status = ?, my_status_mode = ?, '
      'manual_expires_at = ?, my_status_updated_at = ?, updated_at = ? '
      'WHERE partner_id = ?',
      variables: [
        Variable.withString(status.wire),
        Variable.withString(ProceptivityMode.manual.wire),
        Variable<String>(expiresAt?.toIso8601String()),
        Variable.withString(now),
        Variable.withString(now),
        Variable.withInt(partnerId),
      ],
    );
  }

  /// Switches to schedule-driven status (windows decide green/red).
  Future<void> setScheduleMode({required final int partnerId}) async {
    final now = _clock().toIso8601String();
    await _ensureRow(partnerId);
    await _database.customStatement(
      'UPDATE proceptivity_states SET my_status_mode = ?, '
      'manual_expires_at = NULL, my_status_updated_at = ?, updated_at = ? '
      'WHERE partner_id = ?',
      [ProceptivityMode.schedule.wire, now, now, partnerId],
    );
  }

  /// Records the partner's relayed status.
  Future<void> recordPartnerStatus({
    required final int partnerId,
    required final ProceptivityStatus status,
    required final DateTime reportedAt,
  }) async {
    await _ensureRow(partnerId);
    await _database.customStatement(
      'UPDATE proceptivity_states SET partner_status = ?, '
      'partner_status_updated_at = ?, updated_at = ? WHERE partner_id = ?',
      [
        status.wire,
        reportedAt.toIso8601String(),
        _clock().toIso8601String(),
        partnerId,
      ],
    );
  }

  /// Stamps the session-suggestion rate limiter.
  Future<void> recordSuggestionShown({required final int partnerId}) async {
    await _ensureRow(partnerId);
    final now = _clock().toIso8601String();
    await _database.customStatement(
      'UPDATE proceptivity_states SET last_suggestion_at = ?, updated_at = ? '
      'WHERE partner_id = ?',
      [now, now, partnerId],
    );
  }

  /// All schedule windows for the partner, active and inactive.
  Future<List<ProceptivityWindow>> windows({
    required final int partnerId,
  }) async {
    final rows = await _database
        .customSelect(
          'SELECT * FROM proceptivity_schedules WHERE partner_id = ? '
          'ORDER BY day_of_week, start_minute',
          variables: [Variable.withInt(partnerId)],
        )
        .get();
    return rows
        .map((final r) => ProceptivityWindow.fromDatabase(r.data))
        .toList();
  }

  /// Adds a weekly window; returns its id.
  Future<int> addWindow({
    required final int partnerId,
    required final int dayOfWeek,
    required final int startMinute,
    required final int endMinute,
    required final ProceptivityStatus status,
  }) async {
    assert(status.isGreen, 'Schedule windows carry a green intensity');
    final now = _clock().toIso8601String();
    await _database.customStatement(
      'INSERT INTO proceptivity_schedules (partner_id, day_of_week, '
      'start_minute, end_minute, window_status, is_active, created_at, '
      'updated_at) VALUES (?, ?, ?, ?, ?, 1, ?, ?)',
      [partnerId, dayOfWeek, startMinute, endMinute, status.wire, now, now],
    );
    final row = await _database
        .customSelect('SELECT last_insert_rowid() AS id')
        .getSingle();
    return row.data['id'] as int;
  }

  /// Removes a window.
  Future<void> removeWindow({required final int scheduleId}) async {
    await _database.customStatement(
      'DELETE FROM proceptivity_schedules WHERE schedule_id = ?',
      [scheduleId],
    );
  }

  Future<void> _ensureRow(final int partnerId) async {
    final now = _clock().toIso8601String();
    await _database.customStatement(
      'INSERT OR IGNORE INTO proceptivity_states '
      '(partner_id, created_at, updated_at) VALUES (?, ?, ?)',
      [partnerId, now, now],
    );
  }
}
