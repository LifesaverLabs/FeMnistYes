// Copyright © 2026 Healthy Consent, Public Benefit Corp. All rights reserved.

// Dart imports:
import 'dart:convert';

// Flutter imports:
import 'package:flutter/foundation.dart';

// Package imports:
import 'package:safeword/service/speaker_discriminator.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sherpa_onnx/sherpa_onnx.dart' as sherpa_onnx;

/// A registered speaker's voiceprint (APP-311: now MULTIPLE enrollment
/// samples per speaker — a single averaged vector was too fragile to
/// match one-word safeword utterances).
class SpeakerProfile {
  SpeakerProfile({
    required this.id,
    required this.name,
    required this.registeredAt,
    final List<List<double>>? embeddings,
    final List<double>? embedding,
  }) : embeddings = embeddings ?? (embedding == null ? [] : [embedding]);

  /// Reads both formats: v2 `embeddings` (list of samples) and the
  /// legacy single `embedding`, which loads as one sample.
  factory SpeakerProfile.fromJson(final Map<String, dynamic> json) {
    final samples = <List<double>>[];
    final v2 = json['embeddings'];
    if (v2 is List) {
      for (final sample in v2) {
        samples.add(List<double>.from(sample as List<dynamic>));
      }
    } else if (json['embedding'] is List) {
      samples.add(List<double>.from(json['embedding'] as List<dynamic>));
    }
    return SpeakerProfile(
      id: json['id'] as String,
      name: json['name'] as String,
      embeddings: samples,
      registeredAt: DateTime.parse(json['registeredAt'] as String),
    );
  }

  final String id;
  final String name;

  /// All enrollment samples for this voice.
  final List<List<double>> embeddings;

  final DateTime registeredAt;

  /// Legacy view: the first enrollment sample (empty when none). Kept so
  /// existing single-embedding call sites keep working.
  List<double> get embedding => embeddings.isEmpty ? [] : embeddings.first;

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'embeddings': embeddings,
    'registeredAt': registeredAt.toIso8601String(),
  };
}

/// Service for managing speaker embeddings and identification.
class SpeakerEmbeddingStorage {
  factory SpeakerEmbeddingStorage() => _instance;
  SpeakerEmbeddingStorage._internal();
  static const String _storageKey = 'speaker_profiles';

  // Singleton instance
  static final SpeakerEmbeddingStorage _instance =
      SpeakerEmbeddingStorage._internal();

  /// Discriminative scorer (APP-311): per-sample max similarity, margin
  /// rule between candidates, honest 'uncertain' instead of coin flips.
  static const SpeakerDiscriminator discriminator = SpeakerDiscriminator();

  /// Get all registered speaker profiles
  Future<List<SpeakerProfile>> getAllProfiles() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final profilesJson = prefs.getString(_storageKey);

      if (profilesJson == null) {
        return [];
      }

      final profilesList = json.decode(profilesJson) as List<dynamic>;
      return profilesList
          .map((final p) => SpeakerProfile.fromJson(p as Map<String, dynamic>))
          .toList();
    } catch (e) {
      debugPrint('[SpeakerEmbeddingStorage] Error loading profiles: $e');
      return [];
    }
  }

  /// Save a new speaker profile
  Future<bool> saveProfile(final SpeakerProfile profile) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final profiles = await getAllProfiles();

      // Check if profile with same ID already exists
      profiles.removeWhere((final p) => p.id == profile.id);
      profiles.add(profile);

      final profilesJson = json.encode(
        profiles.map((final p) => p.toJson()).toList(),
      );
      return await prefs.setString(_storageKey, profilesJson);
    } catch (e) {
      debugPrint('[SpeakerEmbeddingStorage] Error saving profile: $e');
      return false;
    }
  }

  /// Appends an enrollment sample to an existing profile (e.g. a
  /// re-enrollment pass or an additional safeword rendition).
  Future<bool> addEmbeddingToProfile(
    final String profileId,
    final List<double> sample,
  ) async {
    try {
      final profiles = await getAllProfiles();
      final index = profiles.indexWhere((final p) => p.id == profileId);
      if (index < 0) {
        return false;
      }
      final existing = profiles[index];
      final updated = SpeakerProfile(
        id: existing.id,
        name: existing.name,
        embeddings: [...existing.embeddings, sample],
        registeredAt: existing.registeredAt,
      );
      return await saveProfile(updated);
    } catch (e) {
      debugPrint('[SpeakerEmbeddingStorage] Error adding embedding: $e');
      return false;
    }
  }

  /// Delete a speaker profile by ID
  Future<bool> deleteProfile(final String profileId) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final profiles = await getAllProfiles();

      profiles.removeWhere((final p) => p.id == profileId);

      final profilesJson = json.encode(
        profiles.map((final p) => p.toJson()).toList(),
      );
      return await prefs.setString(_storageKey, profilesJson);
    } catch (e) {
      debugPrint('[SpeakerEmbeddingStorage] Error deleting profile: $e');
      return false;
    }
  }

  /// Clear all speaker profiles
  Future<bool> clearAllProfiles() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return await prefs.remove(_storageKey);
    } catch (e) {
      debugPrint('[SpeakerEmbeddingStorage] Error clearing profiles: $e');
      return false;
    }
  }

  /// Full discriminative identification: match, uncertain, or unknown,
  /// with similarity and margin for logging/UI.
  Future<SpeakerMatch> identifySpeakerDetailed(
    final List<double> embedding,
  ) async {
    try {
      final profiles = await getAllProfiles();
      final match = discriminator.identify(embedding, profiles);
      debugPrint(
        '[SpeakerEmbeddingStorage] ${match.decision.name}: '
        '${match.profile?.name ?? '-'} '
        '(similarity ${match.similarity.toStringAsFixed(3)}, '
        'margin ${match.margin.toStringAsFixed(3)})',
      );
      return match;
    } catch (e) {
      debugPrint('[SpeakerEmbeddingStorage] Error identifying speaker: $e');
      return const SpeakerMatch(
        decision: SpeakerDecision.unknown,
        similarity: 0,
        margin: 0,
      );
    }
  }

  /// Legacy convenience: the matched profile, or null for uncertain and
  /// unknown alike. Prefer [identifySpeakerDetailed], which can tell a
  /// too-close-to-call couple apart from a stranger.
  Future<SpeakerProfile?> identifySpeaker(final List<double> embedding) async {
    final match = await identifySpeakerDetailed(embedding);
    return match.decision == SpeakerDecision.matched ? match.profile : null;
  }

  /// Create a speaker embedding manager from registered profiles
  Future<sherpa_onnx.SpeakerEmbeddingManager?> createEmbeddingManager(
    final int dimension,
  ) async {
    try {
      final profiles = await getAllProfiles();

      if (profiles.isEmpty) {
        debugPrint(
          '[SpeakerEmbeddingStorage] No profiles to load into manager',
        );
        return null;
      }

      final manager = sherpa_onnx.SpeakerEmbeddingManager(dimension);

      for (final profile in profiles) {
        if (profile.embedding.isEmpty) {
          continue;
        }
        // Convert List<double> to Float32List
        final embedding = Float32List.fromList(profile.embedding);
        final added = manager.add(name: profile.name, embedding: embedding);

        if (added) {
          debugPrint(
            '[SpeakerEmbeddingStorage] Added ${profile.name} to embedding manager',
          );
        } else {
          debugPrint(
            '[SpeakerEmbeddingStorage] Failed to add ${profile.name} to embedding manager',
          );
        }
      }

      return manager;
    } catch (e) {
      debugPrint(
        '[SpeakerEmbeddingStorage] Error creating embedding manager: $e',
      );
      return null;
    }
  }
}
