// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'package:saferyes/features/sti/health/platform_health_records_service.dart'
    show PlatformHealthRecordsService;
import 'package:saferyes/features/sti/health/sti_test_result.dart';

/// Reads the user's STD test results from the platform health-records store —
/// Apple Health (HealthKit clinical records) on iOS, Health Connect on Android.
///
/// The STI feature talks only to this seam. The default
/// [UnavailableHealthRecordsService] reports no access (demo / tests / platforms
/// without a records provider); `main` injects [PlatformHealthRecordsService] on
/// device. Everything the records contain is processed on-device and never
/// leaves the phone (consistent with the rest of Safer Yes).
abstract class HealthRecordsService {
  /// Whether this platform can read clinical lab records at all (a records
  /// provider exists / is installed).
  Future<bool> isAvailable();

  /// Requests the user's authorization to read the relevant lab records.
  /// Returns whether access was granted. Safe to call repeatedly.
  Future<bool> requestAuthorization();

  /// Reads and normalizes the user's STD test results (the eight tracked
  /// panels). Returns an empty list when nothing relevant is on file, access
  /// wasn't granted, or the platform can't read records.
  Future<List<StiTestResult>> readStiResults();
}

/// The demo / test / unsupported-platform default: no records access.
class UnavailableHealthRecordsService implements HealthRecordsService {
  const UnavailableHealthRecordsService();

  @override
  Future<bool> isAvailable() async => false;

  @override
  Future<bool> requestAuthorization() async => false;

  @override
  Future<List<StiTestResult>> readStiResults() async => const <StiTestResult>[];
}
