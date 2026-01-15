// Copyright © 2025 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'package:flutter_test/flutter_test.dart';
import 'package:safeword/service/afternoon_after_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  group('AfternoonAfterService', () {
    late AfternoonAfterService service;

    setUp(() {
      // Set up mock SharedPreferences
      SharedPreferences.setMockInitialValues({});
      service = AfternoonAfterService();
    });

    group('singleton pattern', () {
      test('factory returns same instance', () {
        final service1 = AfternoonAfterService();
        final service2 = AfternoonAfterService();

        expect(identical(service1, service2), true);
      });
    });

    group('scheduleCheckIn', () {
      test('stores session id', () async {
        await service.scheduleCheckIn(
          consentSessionId: 'session-123',
          eventEndTime: DateTime(2025, 1, 15, 10, 0, 0),
          finalEventScore: 85,
        );

        final prefs = await SharedPreferences.getInstance();
        expect(
          prefs.getString('safeword_afternoon_after_session_id'),
          'session-123',
        );
      });

      test('stores event end time as ISO8601', () async {
        final eventEndTime = DateTime(2025, 1, 15, 10, 30, 0);
        await service.scheduleCheckIn(
          consentSessionId: 'session-456',
          eventEndTime: eventEndTime,
          finalEventScore: 90,
        );

        final prefs = await SharedPreferences.getInstance();
        expect(
          prefs.getString('safeword_afternoon_after_event_end_time'),
          eventEndTime.toIso8601String(),
        );
      });

      test('stores final event score', () async {
        await service.scheduleCheckIn(
          consentSessionId: 'session-789',
          eventEndTime: DateTime(2025, 1, 15, 12, 0, 0),
          finalEventScore: 75,
        );

        final prefs = await SharedPreferences.getInstance();
        expect(
          prefs.getInt('safeword_afternoon_after_final_score'),
          75,
        );
      });

      test('sets due time to 24 hours after event end', () async {
        final eventEndTime = DateTime(2025, 1, 15, 14, 0, 0);
        await service.scheduleCheckIn(
          consentSessionId: 'session-due',
          eventEndTime: eventEndTime,
          finalEventScore: 80,
        );

        final prefs = await SharedPreferences.getInstance();
        final dueTimeStr =
            prefs.getString('safeword_afternoon_after_due_time');
        expect(dueTimeStr, isNotNull);

        final dueTime = DateTime.parse(dueTimeStr!);
        final expectedDueTime = eventEndTime.add(const Duration(hours: 24));
        expect(dueTime, expectedDueTime);
      });

      test('sets pending flag to true', () async {
        await service.scheduleCheckIn(
          consentSessionId: 'session-pending',
          eventEndTime: DateTime(2025, 1, 15, 16, 0, 0),
          finalEventScore: 95,
        );

        final prefs = await SharedPreferences.getInstance();
        expect(
          prefs.getBool('safeword_afternoon_after_pending'),
          true,
        );
      });

      test('stores zero score', () async {
        await service.scheduleCheckIn(
          consentSessionId: 'session-zero',
          eventEndTime: DateTime(2025, 1, 15, 18, 0, 0),
          finalEventScore: 0,
        );

        final prefs = await SharedPreferences.getInstance();
        expect(
          prefs.getInt('safeword_afternoon_after_final_score'),
          0,
        );
      });

      test('stores maximum score', () async {
        await service.scheduleCheckIn(
          consentSessionId: 'session-max',
          eventEndTime: DateTime(2025, 1, 15, 20, 0, 0),
          finalEventScore: 100,
        );

        final prefs = await SharedPreferences.getInstance();
        expect(
          prefs.getInt('safeword_afternoon_after_final_score'),
          100,
        );
      });

      test('overwrites previous check-in data', () async {
        await service.scheduleCheckIn(
          consentSessionId: 'session-first',
          eventEndTime: DateTime(2025, 1, 15, 8, 0, 0),
          finalEventScore: 70,
        );

        await service.scheduleCheckIn(
          consentSessionId: 'session-second',
          eventEndTime: DateTime(2025, 1, 16, 10, 0, 0),
          finalEventScore: 85,
        );

        final prefs = await SharedPreferences.getInstance();
        expect(
          prefs.getString('safeword_afternoon_after_session_id'),
          'session-second',
        );
        expect(
          prefs.getInt('safeword_afternoon_after_final_score'),
          85,
        );
      });
    });

    group('hasPendingCheckIn', () {
      test('returns false when no check-in scheduled', () async {
        final result = await service.hasPendingCheckIn();
        expect(result, false);
      });

      test('returns false when pending flag is false', () async {
        SharedPreferences.setMockInitialValues({
          'safeword_afternoon_after_pending': false,
        });

        final result = await service.hasPendingCheckIn();
        expect(result, false);
      });

      test('returns false when due time is missing', () async {
        SharedPreferences.setMockInitialValues({
          'safeword_afternoon_after_pending': true,
        });

        final result = await service.hasPendingCheckIn();
        expect(result, false);
      });

      test('returns false when event end time is missing', () async {
        final dueTime = DateTime.now().add(const Duration(hours: 12));
        SharedPreferences.setMockInitialValues({
          'safeword_afternoon_after_pending': true,
          'safeword_afternoon_after_due_time': dueTime.toIso8601String(),
        });

        final result = await service.hasPendingCheckIn();
        expect(result, false);
      });

      test('returns false when less than 12 hours passed', () async {
        final now = DateTime.now();
        final eventEndTime = now.subtract(const Duration(hours: 6));
        final dueTime = eventEndTime.add(const Duration(hours: 24));

        SharedPreferences.setMockInitialValues({
          'safeword_afternoon_after_pending': true,
          'safeword_afternoon_after_event_end_time':
              eventEndTime.toIso8601String(),
          'safeword_afternoon_after_due_time': dueTime.toIso8601String(),
        });

        final result = await service.hasPendingCheckIn();
        expect(result, false);
      });

      test('returns false when due time has passed', () async {
        final now = DateTime.now();
        final eventEndTime = now.subtract(const Duration(hours: 30));
        final dueTime = eventEndTime.add(const Duration(hours: 24));

        SharedPreferences.setMockInitialValues({
          'safeword_afternoon_after_pending': true,
          'safeword_afternoon_after_event_end_time':
              eventEndTime.toIso8601String(),
          'safeword_afternoon_after_due_time': dueTime.toIso8601String(),
        });

        final result = await service.hasPendingCheckIn();
        expect(result, false);
      });

      test('returns true when within valid window', () async {
        final now = DateTime.now();
        final eventEndTime = now.subtract(const Duration(hours: 15));
        final dueTime = eventEndTime.add(const Duration(hours: 24));

        SharedPreferences.setMockInitialValues({
          'safeword_afternoon_after_pending': true,
          'safeword_afternoon_after_event_end_time':
              eventEndTime.toIso8601String(),
          'safeword_afternoon_after_due_time': dueTime.toIso8601String(),
        });

        final result = await service.hasPendingCheckIn();
        expect(result, true);
      });

      test('returns true at exactly 12 hours after event', () async {
        final now = DateTime.now();
        final eventEndTime =
            now.subtract(const Duration(hours: 12, minutes: 1));
        final dueTime = eventEndTime.add(const Duration(hours: 24));

        SharedPreferences.setMockInitialValues({
          'safeword_afternoon_after_pending': true,
          'safeword_afternoon_after_event_end_time':
              eventEndTime.toIso8601String(),
          'safeword_afternoon_after_due_time': dueTime.toIso8601String(),
        });

        final result = await service.hasPendingCheckIn();
        expect(result, true);
      });
    });

    group('getPendingCheckInData', () {
      test('returns null when no pending check-in', () async {
        final result = await service.getPendingCheckInData();
        expect(result, isNull);
      });

      test('returns null when session id is missing', () async {
        final now = DateTime.now();
        final eventEndTime = now.subtract(const Duration(hours: 15));
        final dueTime = eventEndTime.add(const Duration(hours: 24));

        SharedPreferences.setMockInitialValues({
          'safeword_afternoon_after_pending': true,
          'safeword_afternoon_after_event_end_time':
              eventEndTime.toIso8601String(),
          'safeword_afternoon_after_due_time': dueTime.toIso8601String(),
          'safeword_afternoon_after_final_score': 80,
        });

        final result = await service.getPendingCheckInData();
        expect(result, isNull);
      });

      test('returns null when final score is missing', () async {
        final now = DateTime.now();
        final eventEndTime = now.subtract(const Duration(hours: 15));
        final dueTime = eventEndTime.add(const Duration(hours: 24));

        SharedPreferences.setMockInitialValues({
          'safeword_afternoon_after_pending': true,
          'safeword_afternoon_after_session_id': 'session-123',
          'safeword_afternoon_after_event_end_time':
              eventEndTime.toIso8601String(),
          'safeword_afternoon_after_due_time': dueTime.toIso8601String(),
        });

        final result = await service.getPendingCheckInData();
        expect(result, isNull);
      });

      test('returns data map when all fields present', () async {
        final now = DateTime.now();
        final eventEndTime = now.subtract(const Duration(hours: 15));
        final dueTime = eventEndTime.add(const Duration(hours: 24));

        SharedPreferences.setMockInitialValues({
          'safeword_afternoon_after_pending': true,
          'safeword_afternoon_after_session_id': 'session-complete',
          'safeword_afternoon_after_event_end_time':
              eventEndTime.toIso8601String(),
          'safeword_afternoon_after_due_time': dueTime.toIso8601String(),
          'safeword_afternoon_after_final_score': 90,
        });

        final result = await service.getPendingCheckInData();

        expect(result, isNotNull);
        expect(result!['consentSessionId'], 'session-complete');
        expect(result['eventEndTime'], eventEndTime.toIso8601String());
        expect(result['finalEventScore'], 90);
      });
    });

    group('markCheckInCompleted', () {
      test('sets pending flag to false', () async {
        SharedPreferences.setMockInitialValues({
          'safeword_afternoon_after_pending': true,
        });

        await service.markCheckInCompleted();

        final prefs = await SharedPreferences.getInstance();
        expect(
          prefs.getBool('safeword_afternoon_after_pending'),
          false,
        );
      });

      test('handles missing pending flag gracefully', () async {
        await service.markCheckInCompleted();

        final prefs = await SharedPreferences.getInstance();
        expect(
          prefs.getBool('safeword_afternoon_after_pending'),
          false,
        );
      });
    });

    group('completeCheckIn', () {
      test('stores check-in report', () async {
        final now = DateTime.now();
        final eventEndTime = now.subtract(const Duration(hours: 15));
        final dueTime = eventEndTime.add(const Duration(hours: 24));

        SharedPreferences.setMockInitialValues({
          'safeword_afternoon_after_pending': true,
          'safeword_afternoon_after_session_id': 'session-report',
          'safeword_afternoon_after_event_end_time':
              eventEndTime.toIso8601String(),
          'safeword_afternoon_after_due_time': dueTime.toIso8601String(),
          'safeword_afternoon_after_final_score': 85,
        });

        await service.completeCheckIn(
          comfortLevel: 4,
          communicationQuality: 5,
          boundariesRespected: true,
          additionalComments: 'Great experience',
        );

        final prefs = await SharedPreferences.getInstance();
        final reportJson =
            prefs.getString('afternoon_after_report_session-report');
        expect(reportJson, isNotNull);
      });

      test('stores comfort level in report', () async {
        final now = DateTime.now();
        final eventEndTime = now.subtract(const Duration(hours: 15));
        final dueTime = eventEndTime.add(const Duration(hours: 24));

        SharedPreferences.setMockInitialValues({
          'safeword_afternoon_after_pending': true,
          'safeword_afternoon_after_session_id': 'session-comfort',
          'safeword_afternoon_after_event_end_time':
              eventEndTime.toIso8601String(),
          'safeword_afternoon_after_due_time': dueTime.toIso8601String(),
          'safeword_afternoon_after_final_score': 80,
        });

        await service.completeCheckIn(
          comfortLevel: 3,
          communicationQuality: 4,
          boundariesRespected: true,
          additionalComments: '',
        );

        final prefs = await SharedPreferences.getInstance();
        final reportJson =
            prefs.getString('afternoon_after_report_session-comfort');
        expect(reportJson, contains('"comfortLevel":3'));
      });

      test('stores communication quality in report', () async {
        final now = DateTime.now();
        final eventEndTime = now.subtract(const Duration(hours: 15));
        final dueTime = eventEndTime.add(const Duration(hours: 24));

        SharedPreferences.setMockInitialValues({
          'safeword_afternoon_after_pending': true,
          'safeword_afternoon_after_session_id': 'session-comm',
          'safeword_afternoon_after_event_end_time':
              eventEndTime.toIso8601String(),
          'safeword_afternoon_after_due_time': dueTime.toIso8601String(),
          'safeword_afternoon_after_final_score': 75,
        });

        await service.completeCheckIn(
          comfortLevel: 4,
          communicationQuality: 2,
          boundariesRespected: true,
          additionalComments: '',
        );

        final prefs = await SharedPreferences.getInstance();
        final reportJson =
            prefs.getString('afternoon_after_report_session-comm');
        expect(reportJson, contains('"communicationQuality":2'));
      });

      test('stores boundaries respected flag in report', () async {
        final now = DateTime.now();
        final eventEndTime = now.subtract(const Duration(hours: 15));
        final dueTime = eventEndTime.add(const Duration(hours: 24));

        SharedPreferences.setMockInitialValues({
          'safeword_afternoon_after_pending': true,
          'safeword_afternoon_after_session_id': 'session-boundaries',
          'safeword_afternoon_after_event_end_time':
              eventEndTime.toIso8601String(),
          'safeword_afternoon_after_due_time': dueTime.toIso8601String(),
          'safeword_afternoon_after_final_score': 70,
        });

        await service.completeCheckIn(
          comfortLevel: 3,
          communicationQuality: 3,
          boundariesRespected: false,
          additionalComments: 'Some concerns',
        );

        final prefs = await SharedPreferences.getInstance();
        final reportJson =
            prefs.getString('afternoon_after_report_session-boundaries');
        expect(reportJson, contains('"boundariesRespected":false'));
      });

      test('stores additional comments in report', () async {
        final now = DateTime.now();
        final eventEndTime = now.subtract(const Duration(hours: 15));
        final dueTime = eventEndTime.add(const Duration(hours: 24));

        SharedPreferences.setMockInitialValues({
          'safeword_afternoon_after_pending': true,
          'safeword_afternoon_after_session_id': 'session-comments',
          'safeword_afternoon_after_event_end_time':
              eventEndTime.toIso8601String(),
          'safeword_afternoon_after_due_time': dueTime.toIso8601String(),
          'safeword_afternoon_after_final_score': 90,
        });

        await service.completeCheckIn(
          comfortLevel: 5,
          communicationQuality: 5,
          boundariesRespected: true,
          additionalComments: 'Everything was wonderful!',
        );

        final prefs = await SharedPreferences.getInstance();
        final reportJson =
            prefs.getString('afternoon_after_report_session-comments');
        expect(reportJson, contains('Everything was wonderful!'));
      });

      test('adds report key to submitted reports list', () async {
        final now = DateTime.now();
        final eventEndTime = now.subtract(const Duration(hours: 15));
        final dueTime = eventEndTime.add(const Duration(hours: 24));

        SharedPreferences.setMockInitialValues({
          'safeword_afternoon_after_pending': true,
          'safeword_afternoon_after_session_id': 'session-list',
          'safeword_afternoon_after_event_end_time':
              eventEndTime.toIso8601String(),
          'safeword_afternoon_after_due_time': dueTime.toIso8601String(),
          'safeword_afternoon_after_final_score': 85,
        });

        await service.completeCheckIn(
          comfortLevel: 4,
          communicationQuality: 4,
          boundariesRespected: true,
          additionalComments: '',
        );

        final prefs = await SharedPreferences.getInstance();
        final reportsList =
            prefs.getStringList('safeword_submitted_reports');
        expect(reportsList, contains('afternoon_after_report_session-list'));
      });

      test('does not duplicate report key in submitted reports list',
          () async {
        final now = DateTime.now();
        final eventEndTime = now.subtract(const Duration(hours: 15));
        final dueTime = eventEndTime.add(const Duration(hours: 24));

        SharedPreferences.setMockInitialValues({
          'safeword_afternoon_after_pending': true,
          'safeword_afternoon_after_session_id': 'session-nodupe',
          'safeword_afternoon_after_event_end_time':
              eventEndTime.toIso8601String(),
          'safeword_afternoon_after_due_time': dueTime.toIso8601String(),
          'safeword_afternoon_after_final_score': 80,
          'safeword_submitted_reports': [
            'afternoon_after_report_session-nodupe',
          ],
        });

        await service.completeCheckIn(
          comfortLevel: 4,
          communicationQuality: 4,
          boundariesRespected: true,
          additionalComments: '',
        );

        final prefs = await SharedPreferences.getInstance();
        final reportsList =
            prefs.getStringList('safeword_submitted_reports');
        expect(
          reportsList!
              .where((final k) => k == 'afternoon_after_report_session-nodupe')
              .length,
          1,
        );
      });

      test('marks check-in as completed', () async {
        final now = DateTime.now();
        final eventEndTime = now.subtract(const Duration(hours: 15));
        final dueTime = eventEndTime.add(const Duration(hours: 24));

        SharedPreferences.setMockInitialValues({
          'safeword_afternoon_after_pending': true,
          'safeword_afternoon_after_session_id': 'session-mark',
          'safeword_afternoon_after_event_end_time':
              eventEndTime.toIso8601String(),
          'safeword_afternoon_after_due_time': dueTime.toIso8601String(),
          'safeword_afternoon_after_final_score': 75,
        });

        await service.completeCheckIn(
          comfortLevel: 3,
          communicationQuality: 3,
          boundariesRespected: true,
          additionalComments: '',
        );

        final prefs = await SharedPreferences.getInstance();
        expect(
          prefs.getBool('safeword_afternoon_after_pending'),
          false,
        );
      });

      test('throws when session id is missing', () async {
        final now = DateTime.now();
        final eventEndTime = now.subtract(const Duration(hours: 15));
        final dueTime = eventEndTime.add(const Duration(hours: 24));

        SharedPreferences.setMockInitialValues({
          'safeword_afternoon_after_pending': true,
          'safeword_afternoon_after_event_end_time':
              eventEndTime.toIso8601String(),
          'safeword_afternoon_after_due_time': dueTime.toIso8601String(),
          'safeword_afternoon_after_final_score': 80,
        });

        expect(
          () => service.completeCheckIn(
            comfortLevel: 4,
            communicationQuality: 4,
            boundariesRespected: true,
            additionalComments: '',
          ),
          throwsException,
        );
      });

      test('throws when event end time is missing', () async {
        final now = DateTime.now();
        final eventEndTime = now.subtract(const Duration(hours: 15));
        final dueTime = eventEndTime.add(const Duration(hours: 24));

        SharedPreferences.setMockInitialValues({
          'safeword_afternoon_after_pending': true,
          'safeword_afternoon_after_session_id': 'session-missing-time',
          'safeword_afternoon_after_due_time': dueTime.toIso8601String(),
          'safeword_afternoon_after_final_score': 80,
        });

        expect(
          () => service.completeCheckIn(
            comfortLevel: 4,
            communicationQuality: 4,
            boundariesRespected: true,
            additionalComments: '',
          ),
          throwsException,
        );
      });

      test('throws when final score is missing', () async {
        final now = DateTime.now();
        final eventEndTime = now.subtract(const Duration(hours: 15));
        final dueTime = eventEndTime.add(const Duration(hours: 24));

        SharedPreferences.setMockInitialValues({
          'safeword_afternoon_after_pending': true,
          'safeword_afternoon_after_session_id': 'session-missing-score',
          'safeword_afternoon_after_event_end_time':
              eventEndTime.toIso8601String(),
          'safeword_afternoon_after_due_time': dueTime.toIso8601String(),
        });

        expect(
          () => service.completeCheckIn(
            comfortLevel: 4,
            communicationQuality: 4,
            boundariesRespected: true,
            additionalComments: '',
          ),
          throwsException,
        );
      });

      test('stores submission time in report', () async {
        final now = DateTime.now();
        final eventEndTime = now.subtract(const Duration(hours: 15));
        final dueTime = eventEndTime.add(const Duration(hours: 24));

        SharedPreferences.setMockInitialValues({
          'safeword_afternoon_after_pending': true,
          'safeword_afternoon_after_session_id': 'session-time',
          'safeword_afternoon_after_event_end_time':
              eventEndTime.toIso8601String(),
          'safeword_afternoon_after_due_time': dueTime.toIso8601String(),
          'safeword_afternoon_after_final_score': 85,
        });

        await service.completeCheckIn(
          comfortLevel: 4,
          communicationQuality: 4,
          boundariesRespected: true,
          additionalComments: '',
        );

        final prefs = await SharedPreferences.getInstance();
        final reportJson =
            prefs.getString('afternoon_after_report_session-time');
        expect(reportJson, contains('submissionTime'));
      });
    });

    group('getSubmittedReports', () {
      test('returns empty list when no reports', () async {
        final result = await service.getSubmittedReports();
        expect(result, isEmpty);
      });

      test('returns empty list when reports list is empty', () async {
        SharedPreferences.setMockInitialValues({
          'safeword_submitted_reports': <String>[],
        });

        final result = await service.getSubmittedReports();
        expect(result, isEmpty);
      });

      test('returns single report', () async {
        SharedPreferences.setMockInitialValues({
          'safeword_submitted_reports': ['afternoon_after_report_session-single'],
          'afternoon_after_report_session-single':
              '{"sessionId":"session-single","eventEndTime":"2025-01-15T10:00:00.000","finalEventScore":85,"comfortLevel":4,"communicationQuality":5,"boundariesRespected":true,"additionalComments":"Good","submissionTime":"2025-01-16T10:00:00.000"}',
        });

        final result = await service.getSubmittedReports();
        expect(result.length, 1);
        expect(result.first['sessionId'], 'session-single');
      });

      test('returns multiple reports sorted by submission time', () async {
        SharedPreferences.setMockInitialValues({
          'safeword_submitted_reports': [
            'afternoon_after_report_session-older',
            'afternoon_after_report_session-newer',
          ],
          'afternoon_after_report_session-older':
              '{"sessionId":"session-older","submissionTime":"2025-01-14T10:00:00.000"}',
          'afternoon_after_report_session-newer':
              '{"sessionId":"session-newer","submissionTime":"2025-01-16T10:00:00.000"}',
        });

        final result = await service.getSubmittedReports();
        expect(result.length, 2);
        // Newer should be first
        expect(result[0]['sessionId'], 'session-newer');
        expect(result[1]['sessionId'], 'session-older');
      });

      test('skips reports with invalid JSON', () async {
        SharedPreferences.setMockInitialValues({
          'safeword_submitted_reports': [
            'afternoon_after_report_session-valid',
            'afternoon_after_report_session-invalid',
          ],
          'afternoon_after_report_session-valid':
              '{"sessionId":"session-valid","submissionTime":"2025-01-16T10:00:00.000"}',
          'afternoon_after_report_session-invalid': 'not valid json',
        });

        final result = await service.getSubmittedReports();
        expect(result.length, 1);
        expect(result.first['sessionId'], 'session-valid');
      });

      test('skips reports with missing data', () async {
        SharedPreferences.setMockInitialValues({
          'safeword_submitted_reports': [
            'afternoon_after_report_session-exists',
            'afternoon_after_report_session-missing',
          ],
          'afternoon_after_report_session-exists':
              '{"sessionId":"session-exists","submissionTime":"2025-01-16T10:00:00.000"}',
          // Note: afternoon_after_report_session-missing is not in the values
        });

        final result = await service.getSubmittedReports();
        expect(result.length, 1);
        expect(result.first['sessionId'], 'session-exists');
      });

      test('preserves all report fields', () async {
        SharedPreferences.setMockInitialValues({
          'safeword_submitted_reports': ['afternoon_after_report_session-full'],
          'afternoon_after_report_session-full':
              '{"sessionId":"session-full","eventEndTime":"2025-01-15T10:00:00.000","finalEventScore":90,"comfortLevel":5,"communicationQuality":5,"boundariesRespected":true,"additionalComments":"Perfect experience","submissionTime":"2025-01-16T10:00:00.000"}',
        });

        final result = await service.getSubmittedReports();
        expect(result.length, 1);

        final report = result.first;
        expect(report['sessionId'], 'session-full');
        expect(report['eventEndTime'], '2025-01-15T10:00:00.000');
        expect(report['finalEventScore'], 90);
        expect(report['comfortLevel'], 5);
        expect(report['communicationQuality'], 5);
        expect(report['boundariesRespected'], true);
        expect(report['additionalComments'], 'Perfect experience');
        expect(report['submissionTime'], '2025-01-16T10:00:00.000');
      });
    });

    group('integration scenarios', () {
      test('full workflow: schedule, complete, retrieve', () async {
        // Schedule a check-in
        final eventEndTime = DateTime.now().subtract(const Duration(hours: 15));
        await service.scheduleCheckIn(
          consentSessionId: 'integration-session',
          eventEndTime: eventEndTime,
          finalEventScore: 88,
        );

        // Check if pending (should be true - within valid window)
        final hasPending = await service.hasPendingCheckIn();
        expect(hasPending, true);

        // Complete the check-in
        await service.completeCheckIn(
          comfortLevel: 4,
          communicationQuality: 5,
          boundariesRespected: true,
          additionalComments: 'Integration test comment',
        );

        // Verify no longer pending
        final hasPendingAfter = await service.hasPendingCheckIn();
        expect(hasPendingAfter, false);

        // Retrieve submitted reports
        final reports = await service.getSubmittedReports();
        expect(reports.length, 1);
        expect(reports.first['sessionId'], 'integration-session');
        expect(reports.first['comfortLevel'], 4);
        expect(
          reports.first['additionalComments'],
          'Integration test comment',
        );
      });

      test('multiple check-ins workflow', () async {
        // First check-in
        var eventEndTime = DateTime.now().subtract(const Duration(hours: 15));
        await service.scheduleCheckIn(
          consentSessionId: 'session-1',
          eventEndTime: eventEndTime,
          finalEventScore: 80,
        );
        await service.completeCheckIn(
          comfortLevel: 3,
          communicationQuality: 4,
          boundariesRespected: true,
          additionalComments: 'First session',
        );

        // Second check-in
        eventEndTime = DateTime.now().subtract(const Duration(hours: 14));
        await service.scheduleCheckIn(
          consentSessionId: 'session-2',
          eventEndTime: eventEndTime,
          finalEventScore: 90,
        );
        await service.completeCheckIn(
          comfortLevel: 5,
          communicationQuality: 5,
          boundariesRespected: true,
          additionalComments: 'Second session',
        );

        // Verify both reports exist
        final reports = await service.getSubmittedReports();
        expect(reports.length, 2);
      });
    });
  });
}
