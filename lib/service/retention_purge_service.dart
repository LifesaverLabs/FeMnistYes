// Copyright © 2025 Healthy Consent, Public Benefit Corp. All rights reserved.

// Dart imports:
import 'dart:async';
import 'dart:io';

// Flutter imports:
import 'package:flutter/foundation.dart';

// Package imports:
import 'package:drift/drift.dart';
import 'package:workmanager/workmanager.dart';

// Project imports:
import 'package:steadyyes/database/drift_database.dart';
import 'package:steadyyes/service/notification_service.dart';

/// Service responsible for automatically purging consent sessions
/// based on retention policies
class RetentionPurgeService {
  RetentionPurgeService({
    required final SteadyYesDatabase database,
    required final NotificationService notificationService,
  }) : _database = database,
       _notificationService = notificationService;
  static const String _purgeTaskName = 'retention_purge_task';
  static const String _purgeTaskTag = 'retention_purge';
  static const Duration _purgeCheckInterval = Duration(hours: 24);

  final SteadyYesDatabase _database;
  final NotificationService _notificationService;

  Timer? _purgeTimer;
  bool _isRunning = false;

  /// Initialize the purge service
  Future<void> initialize() async {
    debugPrint('RetentionPurgeService: Initializing...');

    // Register background task for mobile platforms
    if (!kIsWeb && (Platform.isAndroid || Platform.isIOS)) {
      await _registerBackgroundTask();
    }

    // Start periodic purge checks
    _startPeriodicPurgeCheck();
  }

  /// Register background task with WorkManager
  Future<void> _registerBackgroundTask() async {
    try {
      await Workmanager().registerPeriodicTask(
        _purgeTaskName,
        _purgeTaskName,
        tag: _purgeTaskTag,
        frequency: _purgeCheckInterval,
        initialDelay: const Duration(minutes: 15),
        constraints: Constraints(
          networkType: NetworkType.not_required,
          requiresBatteryNotLow: true,
          requiresCharging: false,
          requiresDeviceIdle: false,
          requiresStorageNotLow: true,
        ),
      );
      debugPrint('RetentionPurgeService: Background task registered');
    } catch (e) {
      debugPrint(
        'RetentionPurgeService: Failed to register background task: $e',
      );
    }
  }

  /// Start periodic purge checks
  void _startPeriodicPurgeCheck() {
    _purgeTimer?.cancel();
    _purgeTimer = Timer.periodic(_purgeCheckInterval, (_) {
      performPurgeCheck();
    });

    // Perform initial check after a delay
    Future<void>.delayed(const Duration(minutes: 5), performPurgeCheck);
  }

  /// Perform a purge check and delete sessions as needed
  Future<void> performPurgeCheck() async {
    if (_isRunning) {
      debugPrint(
        'RetentionPurgeService: Purge already in progress, skipping...',
      );
      return;
    }

    _isRunning = true;
    debugPrint('RetentionPurgeService: Starting purge check...');

    try {
      final now = DateTime.now();

      // Find sessions due for purging
      final sessionsToPurge =
          await (_database.select(_database.consentSessions)
                ..where((final tbl) => tbl.scheduledPurgeDate.isNotNull())
                ..where(
                  (final tbl) =>
                      tbl.scheduledPurgeDate.isSmallerOrEqualValue(now),
                ))
              .get();

      if (sessionsToPurge.isEmpty) {
        debugPrint('RetentionPurgeService: No sessions to purge');
        return;
      }

      debugPrint(
        'RetentionPurgeService: Found ${sessionsToPurge.length} sessions to purge',
      );

      // Group by user for notifications
      final sessionsByUser = <String, List<ConsentSession>>{};
      for (final session in sessionsToPurge) {
        sessionsByUser.putIfAbsent(session.userId, () => []).add(session);
      }

      // Process each user's sessions
      for (final entry in sessionsByUser.entries) {
        await _purgeUserSessions(entry.key, entry.value);
      }

      debugPrint('RetentionPurgeService: Purge completed');
    } catch (e) {
      debugPrint('RetentionPurgeService: Error during purge: $e');
    } finally {
      _isRunning = false;
    }
  }

  /// Purge sessions for a specific user
  Future<void> _purgeUserSessions(
    final String userId,
    final List<ConsentSession> sessions,
  ) async {
    // Send notification before purging
    await _sendPurgeNotification(userId, sessions.length);

    // Batch delete for performance
    final sessionIds = sessions.map((final s) => s.sessionId).toList();

    await _database.transaction(() async {
      // Delete related data first
      await (_database.delete(
        _database.safewordEvents,
      )..where((final tbl) => tbl.sessionId.isIn(sessionIds))).go();

      await (_database.delete(
        _database.conflictRecordings,
      )..where((final tbl) => tbl.sessionId.isIn(sessionIds))).go();

      // Delete sessions
      await (_database.delete(
        _database.consentSessions,
      )..where((final tbl) => tbl.sessionId.isIn(sessionIds))).go();
    });

    debugPrint(
      'RetentionPurgeService: Purged ${sessions.length} sessions for user $userId',
    );
  }

  /// Send notification about upcoming purge
  Future<void> _sendPurgeNotification(
    final String userId,
    final int sessionCount,
  ) async {
    try {
      await _notificationService.showNotification(
        id: userId.hashCode,
        title: 'Consent History Cleanup',
        body:
            '$sessionCount session${sessionCount > 1 ? 's' : ''} have been removed based on your retention settings',
      );
    } catch (e) {
      debugPrint('RetentionPurgeService: Failed to send notification: $e');
    }
  }

  /// Update purge dates for all sessions based on current retention policies
  Future<void> updateAllPurgeDates() async {
    debugPrint('RetentionPurgeService: Updating all purge dates...');

    try {
      // Get all users
      final users = await _database.select(_database.users).get();

      for (final user in users) {
        await updateUserPurgeDates(user.userId);
      }
    } catch (e) {
      debugPrint('RetentionPurgeService: Error updating purge dates: $e');
    }
  }

  /// Update purge dates for a specific user's sessions
  Future<void> updateUserPurgeDates(final String userId) async {
    // Get user preferences
    final preferences = await (_database.select(
      _database.userRetentionPreferences,
    )..where((final tbl) => tbl.userId.equals(userId))).getSingleOrNull();

    final globalRetention =
        preferences?.globalRetentionPolicy ?? 'delete_after_6_months';

    // Get all sessions for user
    final sessions = await _database.getConsentSessionsByUserId(userId);

    for (final session in sessions) {
      // Skip if already has a purge date in the past (about to be deleted)
      if (session.scheduledPurgeDate != null &&
          session.scheduledPurgeDate!.isBefore(DateTime.now())) {
        continue;
      }

      // Determine effective retention period
      String effectiveRetention = globalRetention;

      // Check for session override
      if (session.retentionOverride != null) {
        effectiveRetention = session.retentionOverride!;
      } else if (session.currentPartnerId != null) {
        // Check for partner override
        final partner =
            await (_database.select(_database.partners)..where(
                  (final tbl) =>
                      tbl.partnerId.equals(session.currentPartnerId!),
                ))
                .getSingleOrNull();

        if (partner?.retentionOverride != null) {
          effectiveRetention = partner!.retentionOverride!;
        }
      }

      // Calculate new purge date
      final purgeDate = _calculatePurgeDate(
        effectiveRetention,
        session.viewedAt ?? session.endTime,
      );

      // Update if changed
      if (session.scheduledPurgeDate != purgeDate) {
        await (_database.update(
          _database.consentSessions,
        )..where((final tbl) => tbl.sessionId.equals(session.sessionId))).write(
          ConsentSessionsCompanion(scheduledPurgeDate: Value(purgeDate)),
        );
      }
    }
  }

  /// Calculate purge date based on retention period
  DateTime _calculatePurgeDate(
    final String retentionPeriod,
    final DateTime fromDate,
  ) {
    switch (retentionPeriod) {
      case 'afterReading':
        return fromDate; // Immediate after viewing
      case 'twentyFourHours':
        return fromDate.add(const Duration(days: 1));
      case 'oneWeek':
        return fromDate.add(const Duration(days: 7));
      case 'oneMonth':
        return fromDate.add(const Duration(days: 30));
      case 'threeMonths':
        return fromDate.add(const Duration(days: 90));
      case 'sixMonths':
        return fromDate.add(const Duration(days: 180));
      case 'twelveMonths':
        return fromDate.add(const Duration(days: 365));
      case 'indefinite':
        return DateTime(2100); // Far future
      default:
        return fromDate.add(const Duration(days: 180)); // Default 6 months
    }
  }

  /// Mark a session as viewed and update purge date if needed
  Future<void> markSessionViewed(final String sessionId) async {
    final session = await _database.getConsentSession(sessionId);
    if (session == null) {
      return;
    }

    // Update viewed timestamp
    await (_database.update(_database.consentSessions)
          ..where((final tbl) => tbl.sessionId.equals(sessionId)))
        .write(ConsentSessionsCompanion(viewedAt: Value(DateTime.now())));

    // If retention is 'afterReading', schedule immediate purge
    if (session.retentionOverride == 'afterReading' ||
        (session.retentionOverride == null &&
            await _shouldUseAfterReadingRetention(session))) {
      await (_database.update(
        _database.consentSessions,
      )..where((final tbl) => tbl.sessionId.equals(sessionId))).write(
        ConsentSessionsCompanion(scheduledPurgeDate: Value(DateTime.now())),
      );

      // Trigger immediate purge check
      Future<void>.delayed(const Duration(seconds: 5), performPurgeCheck);
    }
  }

  /// Check if session should use 'after reading' retention
  Future<bool> _shouldUseAfterReadingRetention(
    final ConsentSession session,
  ) async {
    // Check partner retention
    if (session.currentPartnerId != null) {
      final partner =
          await (_database.select(_database.partners)..where(
                (final tbl) => tbl.partnerId.equals(session.currentPartnerId!),
              ))
              .getSingleOrNull();

      if (partner?.retentionOverride == 'afterReading') {
        return true;
      }
    }

    // Check global retention
    final preferences =
        await (_database.select(_database.userRetentionPreferences)
              ..where((final tbl) => tbl.userId.equals(session.userId)))
            .getSingleOrNull();

    return preferences?.globalRetentionPolicy == 'delete_after_reading';
  }

  /// Get upcoming purges for notification
  Future<List<ConsentSession>> getUpcomingPurges(
    final String userId, {
    final Duration within = const Duration(days: 7),
  }) async {
    final now = DateTime.now();
    final future = now.add(within);

    return (_database.select(_database.consentSessions)
          ..where((final tbl) => tbl.userId.equals(userId))
          ..where((final tbl) => tbl.scheduledPurgeDate.isNotNull())
          ..where(
            (final tbl) => tbl.scheduledPurgeDate.isBiggerOrEqualValue(now),
          )
          ..where(
            (final tbl) => tbl.scheduledPurgeDate.isSmallerOrEqualValue(future),
          )
          ..orderBy([
            (final tbl) => OrderingTerm(expression: tbl.scheduledPurgeDate),
          ]))
        .get();
  }

  /// Cancel all scheduled purges for a user
  Future<void> cancelAllPurges(final String userId) async {
    await (_database.update(_database.consentSessions)
          ..where((final tbl) => tbl.userId.equals(userId)))
        .write(const ConsentSessionsCompanion(scheduledPurgeDate: Value(null)));
  }

  /// Dispose of the service
  void dispose() {
    _purgeTimer?.cancel();
    _isRunning = false;
  }
}

/// Background task callback for WorkManager
@pragma('vm:entry-point')
void callbackDispatcher() {
  Workmanager().executeTask((final task, final inputData) async {
    debugPrint('RetentionPurgeService: Background task executing: $task');

    try {
      // Initialize database and services
      final database = await SteadyYesDatabase.instance;
      final notificationService = NotificationService();
      await notificationService.initialize();

      final purgeService = RetentionPurgeService(
        database: database,
        notificationService: notificationService,
      );

      // Perform purge check
      await purgeService.performPurgeCheck();

      // Cleanup
      await database.close();

      return true;
    } catch (e) {
      debugPrint('RetentionPurgeService: Background task error: $e');
      return false;
    }
  });
}
