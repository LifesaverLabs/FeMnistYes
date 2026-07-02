// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

// Dart imports:
import 'dart:math' as math;

// Project imports:
import 'package:safeword/service/speaker_embedding_storage.dart';

/// The outcome of a speaker identification attempt.
enum SpeakerDecision {
  /// The probe clearly matches one enrolled voice.
  matched,

  /// Two enrolled voices both scored well and too close together to call.
  /// For Safeword this is the critical honest answer: a couple with
  /// similar voices must never get a coin-flip attribution of who spoke
  /// a safeword.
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
    this.profile,
    this.runnerUp,
  });

  /// The winning profile (also set for [SpeakerDecision.uncertain], as
  /// the leader — check [decision] before trusting it).
  final SpeakerProfile? profile;

  /// The second-place profile, when one exists.
  final SpeakerProfile? runnerUp;

  /// Best cosine similarity achieved.
  final double similarity;

  /// Lead over the runner-up (== [similarity] when only one profile).
  final double margin;

  final SpeakerDecision decision;
}

/// Discriminative speaker identification (APP-311).
///
/// Replaces the old absolute-threshold best-match rule, which failed both
/// ways for same-register couples: short safeword utterances rarely
/// cleared the 0.7 bar (→ everything "Unknown"), and when both voices
/// cleared it the winner could lead by 0.01 (→ silent misattribution).
///
/// Rules:
/// - Each profile scores the MAX cosine similarity over all its
///   enrollment samples plus their centroid — per-sample max is what
///   makes one-word utterances workable, because a probe only has to
///   resemble SOME enrolled rendition of the voice.
/// - With two or more profiles, the winner must beat the floor AND lead
///   the runner-up by [minMargin]; a high-but-close race is
///   [SpeakerDecision.uncertain], never a guess.
/// - With a single profile there is no margin evidence, so a stricter
///   absolute bar applies.
///
/// Thresholds are starting points validated in unit tests; expect to
/// tune on the device fleet (they depend on the embedding model).
class SpeakerDiscriminator {
  const SpeakerDiscriminator({
    this.minSimilarity = 0.40,
    this.singleProfileThreshold = 0.50,
    this.minMargin = 0.10,
  });

  /// Floor any candidate must clear when several profiles compete.
  final double minSimilarity;

  /// Absolute bar when only one profile is enrolled.
  final double singleProfileThreshold;

  /// Required lead over the runner-up to call a match.
  final double minMargin;

  /// Identifies [probe] against [profiles].
  SpeakerMatch identify(
    final List<double> probe,
    final List<SpeakerProfile> profiles,
  ) {
    final scored = <({SpeakerProfile profile, double score})>[];
    for (final profile in profiles) {
      final score = _profileScore(probe, profile);
      if (score != null) {
        scored.add((profile: profile, score: score));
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
      return SpeakerMatch(
        decision: best.score >= singleProfileThreshold
            ? SpeakerDecision.matched
            : SpeakerDecision.unknown,
        profile: best.score >= singleProfileThreshold ? best.profile : null,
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
        profile: best.profile,
        runnerUp: second.profile,
        similarity: best.score,
        margin: margin,
      );
    }
    return SpeakerMatch(
      decision: SpeakerDecision.matched,
      profile: best.profile,
      runnerUp: second.profile,
      similarity: best.score,
      margin: margin,
    );
  }

  /// Max cosine similarity over the profile's samples and their
  /// centroid; null when the profile holds no usable sample.
  double? _profileScore(
    final List<double> probe,
    final SpeakerProfile profile,
  ) {
    double? best;
    final usable = <List<double>>[];
    for (final sample in profile.embeddings) {
      if (sample.isEmpty || sample.length != probe.length) {
        continue; // Corrupt or wrong-dimension sample: skip, don't crash.
      }
      usable.add(sample);
      final s = _cosine(probe, sample);
      if (best == null || s > best) {
        best = s;
      }
    }
    if (usable.length > 1) {
      final centroid = _normalizedCentroid(usable);
      final s = _cosine(probe, centroid);
      if (best == null || s > best) {
        best = s;
      }
    }
    return best;
  }

  /// Mean of L2-normalized samples — normalizing first keeps a single
  /// loud enrollment window from dominating the centroid.
  List<double> _normalizedCentroid(final List<List<double>> samples) {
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

  double _cosine(final List<double> a, final List<double> b) {
    double dot = 0;
    for (var i = 0; i < a.length; i++) {
      dot += a[i] * b[i];
    }
    return dot / (_norm(a) * _norm(b));
  }

  double _norm(final List<double> v) {
    double sum = 0;
    for (final x in v) {
      sum += x * x;
    }
    final norm = math.sqrt(sum);
    return norm > 0 ? norm : 1.0;
  }
}
