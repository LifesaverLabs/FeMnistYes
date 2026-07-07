// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:record/record.dart';

import 'package:saferyes/data/services/listening_service.dart';
import 'package:saferyes/domain/common.dart';

/// Onboarding voiceprint enrolment: records the user's short prompts and turns
/// them into the couple's stored voiceprint. Everything downstream (CAM++
/// embedding, `VoiceprintStore` persistence, session-time attribution) is
/// already handled by the injected [ListeningService.enrollVoice] — this seam
/// only adds the mic capture and is fully mockable so the onboarding cubit
/// stays testable (spec 06 §3.7).
abstract interface class VoiceEnrollmentService {
  /// Record one enrolment sample to a WAV file and return its path, or `null`
  /// if the mic permission is missing or capture failed. [duration] is how
  /// long the mic records — each `VoiceEnrollmentScript` prompt sizes its
  /// own window.
  Future<String?> captureSample({
    final Duration duration = const Duration(seconds: 4),
  });

  /// Enrol the captured [samplePaths] as the user's ([Speaker.you]) voiceprint.
  /// Returns `true` on success; `false` (never throws) if the audio was too
  /// short/quiet to yield an embedding.
  Future<bool> enroll(final List<String> samplePaths);
}

/// Real implementation: captures 16 kHz mono WAV via `record`, then enrols
/// through the same `SherpaListeningService` the live session uses (so the
/// voiceprint it saves is the one attribution reads back). Device-only.
class PlatformVoiceEnrollmentService implements VoiceEnrollmentService {
  PlatformVoiceEnrollmentService({
    required final ListeningService listening,
    final AudioRecorder? recorder,
  }) : _listening = listening,
       _recorder = recorder ?? AudioRecorder();

  final ListeningService _listening;
  final AudioRecorder _recorder;

  int _seq = 0;

  /// [duration] must exceed the 3 s enrolment window used by
  /// `SherpaListeningService` so the recording yields at least one
  /// voiceprint sample.
  @override
  Future<String?> captureSample({
    final Duration duration = const Duration(seconds: 4),
  }) async {
    try {
      if (!await _recorder.hasPermission()) {
        return null;
      }
      final Directory dir = await getTemporaryDirectory();
      final String path = p.join(dir.path, 'voiceprint_${_seq++}.wav');
      await _recorder.start(
        const RecordConfig(
          encoder: AudioEncoder.wav,
          sampleRate: 16000,
          numChannels: 1,
        ),
        path: path,
      );
      await Future<void>.delayed(duration);
      final String? out = await _recorder.stop();
      return out ?? path;
    } on Object catch (e) {
      debugPrint('[VoiceEnrollment] capture failed: $e');
      return null;
    }
  }

  @override
  Future<bool> enroll(final List<String> samplePaths) async {
    try {
      await _listening.enrollVoice(Speaker.you, samplePaths);
      return true;
    } on Object catch (e) {
      // enrollVoice throws when the recordings held no usable speech; surface
      // that as a soft failure the UI can prompt a re-record for.
      debugPrint('[VoiceEnrollment] enrol failed: $e');
      return false;
    }
  }
}
