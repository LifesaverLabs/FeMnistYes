// Copyright © 2025 Healthy Consent, Public Benefit Corp. All rights reserved.

// Dart imports:
import 'dart:convert';

// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:shared_preferences/shared_preferences.dart';

/// A simpler service for scheduling and managing 'Afternoon After' check-ins
/// This avoids using the flutter_local_notifications package which is causing compilation issues
class AfternoonAfterService {
  factory AfternoonAfterService() => _instance;

  AfternoonAfterService._internal();
  static final AfternoonAfterService _instance =
      AfternoonAfterService._internal();

  /// Schedule an 'Afternoon After' check-in
  /// This stores the check-in data in SharedPreferences
  Future<void> scheduleCheckIn({
    required final String consentSessionId,
    required final DateTime eventEndTime,
    required final int finalEventScore,
  }) async {
    try {
      final prefs = await SharedPreferences.getInstance();

      // Store the check-in data
      await prefs.setString(
        'steady_yes_afternoon_after_session_id',
        consentSessionId,
      );
      await prefs.setString(
        'steady_yes_afternoon_after_event_end_time',
        eventEndTime.toIso8601String(),
      );
      await prefs.setInt(
        'steady_yes_afternoon_after_final_score',
        finalEventScore,
      );

      // Set the check-in due time (24 hours after event end)
      final dueTime = eventEndTime.add(const Duration(hours: 24));
      await prefs.setString(
        'steady_yes_afternoon_after_due_time',
        dueTime.toIso8601String(),
      );

      // For testing, set a flag to show the check-in immediately
      // In production, you'd check this when the app starts
      await prefs.setBool('steady_yes_afternoon_after_pending', true);

      debugPrint('Scheduled Afternoon After check-in for $dueTime');
    } catch (e) {
      debugPrint('Error scheduling Afternoon After check-in: $e');
    }
  }

  /// Check if there's a pending 'Afternoon After' check-in
  Future<bool> hasPendingCheckIn() async {
    try {
      final prefs = await SharedPreferences.getInstance();

      // Check if there's a pending check-in
      if (!prefs.containsKey('steady_yes_afternoon_after_pending') ||
          !prefs.getBool('steady_yes_afternoon_after_pending')!) {
        return false;
      }

      // Check if the check-in is due
      final dueTimeStr = prefs.getString('steady_yes_afternoon_after_due_time');
      if (dueTimeStr == null) {
        return false;
      }

      final dueTime = DateTime.parse(dueTimeStr);
      final eventEndTimeStr = prefs.getString(
        'steady_yes_afternoon_after_event_end_time',
      );

      if (eventEndTimeStr == null) {
        return false;
      }

      final eventEndTime = DateTime.parse(eventEndTimeStr);
      final now = DateTime.now();

      // Check if at least 12 hours have passed since the event ended
      // and the due time hasn't passed yet
      return now.isAfter(eventEndTime.add(const Duration(hours: 12))) &&
          now.isBefore(dueTime);
    } catch (e) {
      debugPrint('Error checking for pending Afternoon After check-in: $e');
      return false;
    }
  }

  /// Get the data for a pending 'Afternoon After' check-in
  Future<Map<String, dynamic>?> getPendingCheckInData() async {
    try {
      final prefs = await SharedPreferences.getInstance();

      if (!await hasPendingCheckIn()) {
        return null;
      }

      final sessionId = prefs.getString(
        'steady_yes_afternoon_after_session_id',
      );
      final eventEndTimeStr = prefs.getString(
        'steady_yes_afternoon_after_event_end_time',
      );
      final finalScore = prefs.getInt('steady_yes_afternoon_after_final_score');

      if (sessionId == null || eventEndTimeStr == null || finalScore == null) {
        return null;
      }

      return {
        'consentSessionId': sessionId,
        'eventEndTime': eventEndTimeStr,
        'finalEventScore': finalScore,
      };
    } catch (e) {
      debugPrint('Error getting pending Afternoon After check-in data: $e');
      return null;
    }
  }

  /// Mark the pending check-in as completed
  Future<void> markCheckInCompleted() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool('steady_yes_afternoon_after_pending', false);
    } catch (e) {
      debugPrint('Error marking Afternoon After check-in as completed: $e');
    }
  }

  /// Complete a check-in with the provided responses
  Future<void> completeCheckIn({
    required final int comfortLevel,
    required final int communicationQuality,
    required final bool boundariesRespected,
    required final String additionalComments,
  }) async {
    try {
      final prefs = await SharedPreferences.getInstance();

      // Get the session data
      final sessionId = prefs.getString(
        'steady_yes_afternoon_after_session_id',
      );
      final eventEndTimeStr = prefs.getString(
        'steady_yes_afternoon_after_event_end_time',
      );
      final finalScore = prefs.getInt('steady_yes_afternoon_after_final_score');

      if (sessionId == null || eventEndTimeStr == null || finalScore == null) {
        throw Exception('Missing session data for check-in');
      }

      // Create the check-in report
      final checkInReport = {
        'sessionId': sessionId,
        'eventEndTime': eventEndTimeStr,
        'finalEventScore': finalScore,
        'comfortLevel': comfortLevel,
        'communicationQuality': communicationQuality,
        'boundariesRespected': boundariesRespected,
        'additionalComments': additionalComments,
        'submissionTime': DateTime.now().toIso8601String(),
      };

      // Store the report
      final reportKey = 'afternoon_after_report_$sessionId';
      await prefs.setString(reportKey, jsonEncode(checkInReport));

      // Add to the list of submitted reports
      final reportsList =
          prefs.getStringList('steady_yes_submitted_reports') ?? [];
      if (!reportsList.contains(reportKey)) {
        reportsList.add(reportKey);
        await prefs.setStringList('steady_yes_submitted_reports', reportsList);
      }

      // Mark the check-in as completed
      await markCheckInCompleted();

      debugPrint('Afternoon After check-in completed successfully');
    } catch (e) {
      debugPrint('Error completing Afternoon After check-in: $e');
      rethrow;
    }
  }

  /// Get all submitted Afternoon After reports
  /// Returns a list of report data maps
  Future<List<Map<String, dynamic>>> getSubmittedReports() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final reportsList =
          prefs.getStringList('steady_yes_submitted_reports') ?? [];

      final reports = <Map<String, dynamic>>[];

      for (final reportKey in reportsList) {
        final reportJson = prefs.getString(reportKey);
        if (reportJson != null) {
          try {
            final reportData = jsonDecode(reportJson) as Map<String, dynamic>;
            reports.add(reportData);
          } catch (e) {
            debugPrint('Error decoding report data: $e');
          }
        }
      }

      // Sort reports by submission time (newest first)
      reports.sort((final a, final b) {
        final aTime = DateTime.parse(a['submissionTime'] as String);
        final bTime = DateTime.parse(b['submissionTime'] as String);
        return bTime.compareTo(aTime);
      });

      return reports;
    } catch (e) {
      debugPrint('Error getting submitted Afternoon After reports: $e');
      return [];
    }
  }
}
