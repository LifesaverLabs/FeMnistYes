// Copyright © 2026 Healthy Consent, Public Benefit Corp. All rights reserved.

// Package imports:
import 'package:equatable/equatable.dart';
// Flutter imports:
import 'package:flutter/foundation.dart';
// Project imports:
import 'package:safeword/database/drift_database.dart';
import 'package:safeword/presentation/screens/session_summary/session_summary_screen.dart';

/// Represents a conflict recording with its file path and human-readable display name
@immutable
class ConflictRecordingData {
  const ConflictRecordingData({
    required this.filePath,
    required this.displayName,
  });
  final String filePath;
  final String displayName;

  @override
  bool operator ==(final Object other) {
    if (identical(this, other)) {
      return true;
    }
    return other is ConflictRecordingData &&
        other.filePath == filePath &&
        other.displayName == displayName;
  }

  @override
  int get hashCode => filePath.hashCode ^ displayName.hashCode;
}

abstract class ConsentSessionState extends Equatable {
  const ConsentSessionState();

  @override
  List<Object?> get props => [];
}

class ConsentSessionInitial extends ConsentSessionState {}

class ConsentSessionLoading extends ConsentSessionState {}

class ConsentSessionActive extends ConsentSessionState {
  const ConsentSessionActive({
    required this.sessionId,
    required this.userId,
    required this.consentMode,
    required this.practiceMode,
    required this.initialScore,
    required this.currentScore,
    required this.sessionLow,
    required this.startTime,
    required this.safewordEvents,
    required this.conflictRecordings,
    this.locationId,
    this.isConflictRecording = false,
    this.currentRecordingId,
  });
  final String sessionId;
  final String userId;
  final String consentMode;
  final bool practiceMode;
  final int initialScore;
  final int currentScore;
  final int sessionLow;
  final DateTime startTime;
  final List<SafewordEvent> safewordEvents;
  final List<ConflictRecordingData> conflictRecordings;
  final int? locationId;
  final bool isConflictRecording;
  final int? currentRecordingId;

  ConsentSessionActive copyWith({
    final String? sessionId,
    final String? userId,
    final String? consentMode,
    final bool? practiceMode,
    final int? initialScore,
    final int? currentScore,
    final int? sessionLow,
    final DateTime? startTime,
    final List<SafewordEvent>? safewordEvents,
    final List<ConflictRecordingData>? conflictRecordings,
    final int? locationId,
    final bool? isConflictRecording,
    final int? currentRecordingId,
  }) => ConsentSessionActive(
    sessionId: sessionId ?? this.sessionId,
    userId: userId ?? this.userId,
    consentMode: consentMode ?? this.consentMode,
    practiceMode: practiceMode ?? this.practiceMode,
    initialScore: initialScore ?? this.initialScore,
    currentScore: currentScore ?? this.currentScore,
    sessionLow: sessionLow ?? this.sessionLow,
    startTime: startTime ?? this.startTime,
    safewordEvents: safewordEvents ?? this.safewordEvents,
    conflictRecordings: conflictRecordings ?? this.conflictRecordings,
    locationId: locationId ?? this.locationId,
    isConflictRecording: isConflictRecording ?? this.isConflictRecording,
    currentRecordingId: currentRecordingId ?? this.currentRecordingId,
  );

  @override
  List<Object?> get props => [
    sessionId,
    userId,
    consentMode,
    practiceMode,
    initialScore,
    currentScore,
    sessionLow,
    startTime,
    safewordEvents,
    conflictRecordings,
    locationId,
    isConflictRecording,
    currentRecordingId,
  ];
}

class ConsentSessionEnded extends ConsentSessionState {
  const ConsentSessionEnded({
    required this.sessionId,
    required this.finalScore,
    required this.initialScore,
    required this.sessionLow,
    required this.duration,
    required this.safewordEvents,
    required this.conflictRecordings,
    required this.consentMode,
    required this.practiceMode,
    this.locationId,
  });
  final String sessionId;
  final int finalScore;
  final int initialScore;
  final int sessionLow;
  final Duration duration;
  final List<SafewordEvent> safewordEvents;
  final List<ConflictRecordingData> conflictRecordings;
  final String consentMode;
  final bool practiceMode;
  final int? locationId;

  @override
  List<Object?> get props => [
    sessionId,
    finalScore,
    initialScore,
    sessionLow,
    duration,
    safewordEvents,
    conflictRecordings,
    consentMode,
    practiceMode,
    locationId,
  ];
}

class ConsentSessionHistory extends ConsentSessionState {
  const ConsentSessionHistory(this.sessions);
  final List<ConsentSession> sessions;

  @override
  List<Object?> get props => [sessions];
}

class ConsentSessionError extends ConsentSessionState {
  const ConsentSessionError(this.message);
  final String message;

  @override
  List<Object?> get props => [message];
}
