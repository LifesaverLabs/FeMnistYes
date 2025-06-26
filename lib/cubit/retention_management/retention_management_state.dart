// Copyright © 2025 Healthy Consent, Public Benefit Corp. All rights reserved.

import 'package:equatable/equatable.dart';

/// Enum for retention periods matching database values
enum RetentionPeriod {
  afterReading('delete_after_reading'),
  twentyFourHours('delete_after_24_hours'),
  oneWeek('delete_after_1_week'),
  oneMonth('delete_after_1_month'),
  threeMonths('delete_after_3_months'),
  sixMonths('delete_after_6_months'),
  twelveMonths('delete_after_12_months'),
  indefinite('indefinite_retention');

  final String value;
  const RetentionPeriod(this.value);

  static RetentionPeriod fromString(String value) {
    return RetentionPeriod.values.firstWhere(
      (e) => e.value == value,
      orElse: () => RetentionPeriod.sixMonths,
    );
  }
}

/// Enum for data type retention settings
enum DataTypeRetention {
  sameAsGlobal('same_as_global'),
  afterReading('delete_after_reading'),
  twentyFourHours('delete_after_24_hours'),
  oneWeek('delete_after_1_week'),
  oneMonth('delete_after_1_month'),
  threeMonths('delete_after_3_months'),
  sixMonths('delete_after_6_months'),
  twelveMonths('delete_after_12_months'),
  indefinite('indefinite_retention');

  final String value;
  const DataTypeRetention(this.value);

  static DataTypeRetention fromString(String value) {
    return DataTypeRetention.values.firstWhere(
      (e) => e.value == value,
      orElse: () => DataTypeRetention.sameAsGlobal,
    );
  }
}

/// Enum for different data types
enum DataType {
  sessionMetadata,
  safewordEvents,
  audioRecordings,
  followupData,
  analyticsData,
}

/// Retention suggestion with reasoning
class RetentionSuggestion {
  final RetentionPeriod period;
  final String reason;
  final double confidenceScore;
  final String title;
  final String description;
  final RetentionPeriod recommendedPeriod;

  RetentionSuggestion({
    required this.period,
    required this.reason,
    required this.confidenceScore,
    String? title,
    String? description,
    RetentionPeriod? recommendedPeriod,
  }) : title = title ?? reason,
       description =
           description ??
           'Confidence: ${(confidenceScore * 100).toStringAsFixed(0)}%',
       recommendedPeriod = recommendedPeriod ?? period;
}

/// State for retention management
class RetentionManagementState extends Equatable {
  final bool isLoading;
  final String? currentUserId;
  final RetentionPeriod globalRetentionPolicy;
  final DataTypeRetention sessionMetadataRetention;
  final DataTypeRetention safewordEventsRetention;
  final DataTypeRetention audioRecordingsRetention;
  final DataTypeRetention followupDataRetention;
  final DataTypeRetention analyticsDataRetention;
  final List<String> acknowledgedWarnings;
  final List<String> privacyWarnings;
  final Map<String, RetentionPeriod> partnerOverrides;
  final Map<String, RetentionPeriod> sessionOverrides;
  final DateTime? lastUpdated;
  final String? error;
  final List<RetentionSuggestion> smartRecommendations;

  // Getter for globalRetention (alias for globalRetentionPolicy)
  RetentionPeriod get globalRetention => globalRetentionPolicy;

  const RetentionManagementState({
    this.isLoading = false,
    this.currentUserId,
    this.globalRetentionPolicy = RetentionPeriod.sixMonths,
    this.sessionMetadataRetention = DataTypeRetention.sameAsGlobal,
    this.safewordEventsRetention = DataTypeRetention.sameAsGlobal,
    this.audioRecordingsRetention = DataTypeRetention.oneMonth,
    this.followupDataRetention = DataTypeRetention.sameAsGlobal,
    this.analyticsDataRetention = DataTypeRetention.twelveMonths,
    this.acknowledgedWarnings = const [],
    this.privacyWarnings = const [],
    this.partnerOverrides = const {},
    this.sessionOverrides = const {},
    this.lastUpdated,
    this.error,
    this.smartRecommendations = const [],
  });

  RetentionManagementState copyWith({
    bool? isLoading,
    String? currentUserId,
    RetentionPeriod? globalRetentionPolicy,
    DataTypeRetention? sessionMetadataRetention,
    DataTypeRetention? safewordEventsRetention,
    DataTypeRetention? audioRecordingsRetention,
    DataTypeRetention? followupDataRetention,
    DataTypeRetention? analyticsDataRetention,
    List<String>? acknowledgedWarnings,
    List<String>? privacyWarnings,
    Map<String, RetentionPeriod>? partnerOverrides,
    Map<String, RetentionPeriod>? sessionOverrides,
    DateTime? lastUpdated,
    String? error,
    List<RetentionSuggestion>? smartRecommendations,
  }) {
    return RetentionManagementState(
      isLoading: isLoading ?? this.isLoading,
      currentUserId: currentUserId ?? this.currentUserId,
      globalRetentionPolicy:
          globalRetentionPolicy ?? this.globalRetentionPolicy,
      sessionMetadataRetention:
          sessionMetadataRetention ?? this.sessionMetadataRetention,
      safewordEventsRetention:
          safewordEventsRetention ?? this.safewordEventsRetention,
      audioRecordingsRetention:
          audioRecordingsRetention ?? this.audioRecordingsRetention,
      followupDataRetention:
          followupDataRetention ?? this.followupDataRetention,
      analyticsDataRetention:
          analyticsDataRetention ?? this.analyticsDataRetention,
      acknowledgedWarnings: acknowledgedWarnings ?? this.acknowledgedWarnings,
      privacyWarnings: privacyWarnings ?? this.privacyWarnings,
      partnerOverrides: partnerOverrides ?? this.partnerOverrides,
      sessionOverrides: sessionOverrides ?? this.sessionOverrides,
      lastUpdated: lastUpdated ?? this.lastUpdated,
      error: error,
      smartRecommendations: smartRecommendations ?? this.smartRecommendations,
    );
  }

  @override
  List<Object?> get props => [
    isLoading,
    currentUserId,
    globalRetentionPolicy,
    sessionMetadataRetention,
    safewordEventsRetention,
    audioRecordingsRetention,
    followupDataRetention,
    analyticsDataRetention,
    acknowledgedWarnings,
    privacyWarnings,
    partnerOverrides,
    sessionOverrides,
    lastUpdated,
    error,
    smartRecommendations,
  ];
}
