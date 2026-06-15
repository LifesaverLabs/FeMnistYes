// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

/// Proceptivity ("Green mode") status a partner sets for themselves.
///
/// Two green intensities let partners distinguish strong interest in
/// consent from a lighter openness; the default is always [red].
enum ProceptivityStatus {
  /// Strong interest in consent now / during this window.
  darkGreen('dark_green', 'Dark Green'),

  /// Open to consent, lighter interest.
  lightGreen('light_green', 'Light Green'),

  /// Maybe — ask first.
  yellow('yellow', 'Yellow'),

  /// Not now.
  red('red', 'Red');

  const ProceptivityStatus(this.wire, this.displayName);

  /// Value stored in the database and sent over the wire.
  final String wire;
  final String displayName;

  /// Whether this status counts as "in a Green band".
  bool get isGreen => this == darkGreen || this == lightGreen;

  static ProceptivityStatus fromWire(final String? wire) =>
      ProceptivityStatus.values.firstWhere(
        (final s) => s.wire == wire,
        orElse: () => ProceptivityStatus.red,
      );
}

/// How the current own-status was produced.
enum ProceptivityMode {
  /// Explicitly chosen via the selector (optionally with an expiry).
  manual('manual'),

  /// Follow the weekly schedule windows.
  schedule('schedule');

  const ProceptivityMode(this.wire);

  final String wire;

  static ProceptivityMode fromWire(final String? wire) =>
      ProceptivityMode.values.firstWhere(
        (final m) => m.wire == wire,
        orElse: () => ProceptivityMode.manual,
      );
}

/// One weekly recurring window during which the schedule yields a green
/// status of [status] intensity.
class ProceptivityWindow {
  const ProceptivityWindow({
    required this.scheduleId,
    required this.dayOfWeek,
    required this.startMinute,
    required this.endMinute,
    required this.status,
    required this.isActive,
  });

  factory ProceptivityWindow.fromDatabase(final Map<String, dynamic> row) =>
      ProceptivityWindow(
        scheduleId: row['schedule_id'] as int,
        dayOfWeek: row['day_of_week'] as int,
        startMinute: row['start_minute'] as int,
        endMinute: row['end_minute'] as int,
        status: ProceptivityStatus.fromWire(row['window_status'] as String?),
        isActive: row['is_active'] == 1,
      );

  final int scheduleId;

  /// 0 = Monday … 6 = Sunday (DateTime.weekday - 1).
  final int dayOfWeek;

  /// Minutes from midnight, inclusive start.
  final int startMinute;

  /// Minutes from midnight, exclusive end.
  final int endMinute;

  /// Green intensity for this window (dark or light green only).
  final ProceptivityStatus status;
  final bool isActive;

  /// Whether [moment] falls inside this window.
  bool contains(final DateTime moment) {
    if (!isActive || moment.weekday - 1 != dayOfWeek) {
      return false;
    }
    final minute = moment.hour * 60 + moment.minute;
    return minute >= startMinute && minute < endMinute;
  }
}

/// Per-partner proceptivity record (one row in proceptivity_states).
class ProceptivityState {
  const ProceptivityState({
    required this.partnerId,
    required this.myStatus,
    required this.mode,
    this.manualExpiresAt,
    this.myStatusUpdatedAt,
    this.partnerStatus,
    this.partnerStatusUpdatedAt,
    this.lastSuggestionAt,
  });

  factory ProceptivityState.fromDatabase(final Map<String, dynamic> row) =>
      ProceptivityState(
        partnerId: row['partner_id'] as int,
        myStatus: ProceptivityStatus.fromWire(row['my_status'] as String?),
        mode: ProceptivityMode.fromWire(row['my_status_mode'] as String?),
        manualExpiresAt: _parse(row['manual_expires_at']),
        myStatusUpdatedAt: _parse(row['my_status_updated_at']),
        partnerStatus: row['partner_status'] == null
            ? null
            : ProceptivityStatus.fromWire(row['partner_status'] as String?),
        partnerStatusUpdatedAt: _parse(row['partner_status_updated_at']),
        lastSuggestionAt: _parse(row['last_suggestion_at']),
      );

  final int partnerId;
  final ProceptivityStatus myStatus;
  final ProceptivityMode mode;
  final DateTime? manualExpiresAt;
  final DateTime? myStatusUpdatedAt;
  final ProceptivityStatus? partnerStatus;
  final DateTime? partnerStatusUpdatedAt;
  final DateTime? lastSuggestionAt;

  static DateTime? _parse(final Object? value) =>
      value == null ? null : DateTime.tryParse(value as String);
}
