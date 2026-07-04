// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'dart:math' as math;

import 'package:saferyes/domain/common.dart';

/// A member of the couple's enrolled voiceprint: MULTIPLE embedding
/// samples per voice (ported from safeword-mobile APP-311 — a single
/// averaged vector was too fragile to match one-word safeword
/// utterances).
class Voiceprint {
  const Voiceprint({
    required this.speaker,
    required this.embeddings,
    this.enrolledAt,
  });

  factory Voiceprint.fromJson(final Map<String, dynamic> json) {
    final samples = <List<double>>[];
    final raw = json['embeddings'];
    if (raw is List) {
      for (final sample in raw) {
        samples.add(
          (sample as List<dynamic>)
              .map((final v) => (v as num).toDouble())
              .toList(),
        );
      }
    }
    final enrolledAt = json['enrolledAt'];
    return Voiceprint(
      speaker: Speaker.values.byName(json['speaker'] as String),
      embeddings: samples,
      enrolledAt: enrolledAt is String ? DateTime.tryParse(enrolledAt) : null,
    );
  }

  final Speaker speaker;

  /// All enrollment samples for this voice.
  final List<List<double>> embeddings;

  final DateTime? enrolledAt;

  /// The stored mean voiceprint (normalized centroid of all samples);
  /// empty when nothing is enrolled.
  List<double> get mean => embeddings.isEmpty
      ? const []
      : SpeakerDiscriminator.normalizedCentroid(embeddings);

  Map<String, dynamic> toJson() => {
    'speaker': speaker.name,
    'embeddings': embeddings,
    'mean': mean,
    'enrolledAt': enrolledAt?.toIso8601String(),
  };
}

/// The outcome of a speaker identification attempt.
enum SpeakerDecision {
  /// The probe clearly matches one enrolled voice.
  matched,

  /// Both enrolled voices scored well and too close together to call.
  /// This is the critical honest answer: a couple with similar voices
  /// must never get a coin-flip attribution of who spoke a safeword.
  uncertain,

  /// The probe doesn't resemble any enrolled voice.
  unknown,
}

/// A scored identification result.
class SpeakerMatch {
  const SpeakerMatch({
    required this.decision,
    required this.similarity,
    required this.margin,
    this.speaker,
    this.runnerUp,
  });

  final SpeakerDecision decision;

  /// The winning speaker (also set for [SpeakerDecision.uncertain], as
  /// the leader — check [decision] before trusting it).
  final Speaker? speaker;

  /// The second-place speaker, when one exists.
  final Speaker? runnerUp;

  /// Best cosine similarity achieved.
  final double similarity;

  /// Lead over the runner-up (== [similarity] when only one voiceprint).
  final double margin;
}

/// Discriminative speaker identification, ported from safeword-mobile
/// (APP-311).
///
/// Replaces an absolute-threshold best-match rule, which failed both ways
/// for same-register couples: short safeword utterances rarely cleared a
/// high bar (→ everything "unknown"), and when both voices cleared it the
/// winner could lead by 0.01 (→ silent misattribution).
///
/// Rules:
/// - Each voiceprint scores the MAX cosine similarity over all its
///   enrollment samples plus their centroid — per-sample max is what
///   makes one-word utterances workable, because a probe only has to
///   resemble SOME enrolled rendition of the voice.
/// - With two or more voiceprints, the winner must beat the floor AND
///   lead the runner-up by [minMargin]; a high-but-close race is
///   [SpeakerDecision.uncertain], never a guess.
/// - With a single voiceprint there is no margin evidence, so a stricter
///   absolute bar applies.
///
/// Thresholds are starting points validated in unit tests; expect to tune
/// on the device fleet (they depend on the embedding model).
class SpeakerDiscriminator {
  const SpeakerDiscriminator({
    this.minSimilarity = 0.40,
    this.singleProfileThreshold = 0.50,
    this.minMargin = 0.10,
  });

  /// Floor any candidate must clear when several voiceprints compete.
  final double minSimilarity;

  /// Absolute bar when only one voiceprint is enrolled.
  final double singleProfileThreshold;

  /// Required lead over the runner-up to call a match.
  final double minMargin;

  /// Identifies [probe] against [voiceprints].
  SpeakerMatch identify(
    final List<double> probe,
    final List<Voiceprint> voiceprints,
  ) {
    final scored = <({Voiceprint voiceprint, double score})>[];
    for (final voiceprint in voiceprints) {
      final score = _voiceprintScore(probe, voiceprint);
      if (score != null) {
        scored.add((voiceprint: voiceprint, score: score));
      }
    }
    if (scored.isEmpty) {
      return const SpeakerMatch(
        decision: SpeakerDecision.unknown,
        similarity: 0,
        margin: 0,
      );
    }
    scored.sort((final a, final b) => b.score.compareTo(a.score));
    final best = scored.first;

    if (scored.length == 1) {
      final matched = best.score >= singleProfileThreshold;
      return SpeakerMatch(
        decision: matched ? SpeakerDecision.matched : SpeakerDecision.unknown,
        speaker: matched ? best.voiceprint.speaker : null,
        similarity: best.score,
        margin: best.score,
      );
    }

    final second = scored[1];
    final margin = best.score - second.score;
    if (best.score < minSimilarity) {
      return SpeakerMatch(
        decision: SpeakerDecision.unknown,
        similarity: best.score,
        margin: margin,
      );
    }
    if (margin < minMargin) {
      return SpeakerMatch(
        decision: SpeakerDecision.uncertain,
        speaker: best.voiceprint.speaker,
        runnerUp: second.voiceprint.speaker,
        similarity: best.score,
        margin: margin,
      );
    }
    return SpeakerMatch(
      decision: SpeakerDecision.matched,
      speaker: best.voiceprint.speaker,
      runnerUp: second.voiceprint.speaker,
      similarity: best.score,
      margin: margin,
    );
  }

  /// Cosine similarity between two vectors (1 identical direction,
  /// 0 orthogonal, -1 opposite).
  static double cosineSimilarity(final List<double> a, final List<double> b) {
    var dot = 0.0;
    for (var i = 0; i < a.length; i++) {
      dot += a[i] * b[i];
    }
    return dot / (_norm(a) * _norm(b));
  }

  /// Mean of L2-normalized samples — normalizing first keeps a single
  /// loud enrollment window from dominating the centroid.
  static List<double> normalizedCentroid(final List<List<double>> samples) {
    final dim = samples.first.length;
    final centroid = List<double>.filled(dim, 0);
    for (final sample in samples) {
      final norm = _norm(sample);
      for (var i = 0; i < dim; i++) {
        centroid[i] += sample[i] / norm;
      }
    }
    for (var i = 0; i < dim; i++) {
      centroid[i] /= samples.length;
    }
    return centroid;
  }

  /// Max cosine similarity over the voiceprint's samples and their
  /// centroid; null when the voiceprint holds no usable sample.
  double? _voiceprintScore(
    final List<double> probe,
    final Voiceprint voiceprint,
  ) {
    double? best;
    final usable = <List<double>>[];
    for (final sample in voiceprint.embeddings) {
      if (sample.isEmpty || sample.length != probe.length) {
        continue; // Corrupt or wrong-dimension sample: skip, don't crash.
      }
      usable.add(sample);
      final s = cosineSimilarity(probe, sample);
      if (best == null || s > best) {
        best = s;
      }
    }
    if (usable.length > 1) {
      final s = cosineSimilarity(probe, normalizedCentroid(usable));
      if (best == null || s > best) {
        best = s;
      }
    }
    return best;
  }

  static double _norm(final List<double> v) {
    var sum = 0.0;
    for (final x in v) {
      sum += x * x;
    }
    final norm = math.sqrt(sum);
    return norm > 0 ? norm : 1.0;
  }
}
