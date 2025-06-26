// Copyright © 2025 Healthy Consent, Public Benefit Corp. All rights reserved.

import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sherpa_onnx/sherpa_onnx.dart' as sherpa_onnx;

/// Class to store speaker embedding data
class SpeakerProfile {
  final String id;
  final String name;
  final List<double> embedding;
  final DateTime registeredAt;

  SpeakerProfile({
    required this.id,
    required this.name,
    required this.embedding,
    required this.registeredAt,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'embedding': embedding,
    'registeredAt': registeredAt.toIso8601String(),
  };

  factory SpeakerProfile.fromJson(Map<String, dynamic> json) => SpeakerProfile(
    id: json['id'],
    name: json['name'],
    embedding: List<double>.from(json['embedding']),
    registeredAt: DateTime.parse(json['registeredAt']),
  );
}

/// Service for managing speaker embeddings and identification
class SpeakerEmbeddingStorage {
  static const String _storageKey = 'speaker_profiles';
  static const double _similarityThreshold = 0.7; // Cosine similarity threshold

  // Singleton instance
  static final SpeakerEmbeddingStorage _instance =
      SpeakerEmbeddingStorage._internal();
  factory SpeakerEmbeddingStorage() => _instance;
  SpeakerEmbeddingStorage._internal();

  /// Get all registered speaker profiles
  Future<List<SpeakerProfile>> getAllProfiles() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final profilesJson = prefs.getString(_storageKey);

      if (profilesJson == null) {
        return [];
      }

      final List<dynamic> profilesList = json.decode(profilesJson);
      return profilesList.map((p) => SpeakerProfile.fromJson(p)).toList();
    } catch (e) {
      debugPrint('[SpeakerEmbeddingStorage] Error loading profiles: $e');
      return [];
    }
  }

  /// Save a new speaker profile
  Future<bool> saveProfile(SpeakerProfile profile) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final profiles = await getAllProfiles();

      // Check if profile with same ID already exists
      profiles.removeWhere((p) => p.id == profile.id);
      profiles.add(profile);

      final profilesJson = json.encode(
        profiles.map((p) => p.toJson()).toList(),
      );
      return await prefs.setString(_storageKey, profilesJson);
    } catch (e) {
      debugPrint('[SpeakerEmbeddingStorage] Error saving profile: $e');
      return false;
    }
  }

  /// Delete a speaker profile by ID
  Future<bool> deleteProfile(String profileId) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final profiles = await getAllProfiles();

      profiles.removeWhere((p) => p.id == profileId);

      final profilesJson = json.encode(
        profiles.map((p) => p.toJson()).toList(),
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

  /// Find the best matching speaker profile for a given embedding
  Future<SpeakerProfile?> identifySpeaker(List<double> embedding) async {
    try {
      final profiles = await getAllProfiles();

      if (profiles.isEmpty) {
        debugPrint('[SpeakerEmbeddingStorage] No profiles registered');
        return null;
      }

      SpeakerProfile? bestMatch;
      double bestSimilarity = 0.0;

      for (final profile in profiles) {
        final similarity = _cosineSimilarity(embedding, profile.embedding);
        debugPrint(
          '[SpeakerEmbeddingStorage] Similarity with ${profile.name}: ${similarity.toStringAsFixed(3)}',
        );

        if (similarity > bestSimilarity && similarity >= _similarityThreshold) {
          bestSimilarity = similarity;
          bestMatch = profile;
        }
      }

      if (bestMatch != null) {
        debugPrint(
          '[SpeakerEmbeddingStorage] Best match: ${bestMatch.name} (similarity: ${bestSimilarity.toStringAsFixed(3)})',
        );
      } else {
        debugPrint('[SpeakerEmbeddingStorage] No match found above threshold');
      }

      return bestMatch;
    } catch (e) {
      debugPrint('[SpeakerEmbeddingStorage] Error identifying speaker: $e');
      return null;
    }
  }

  /// Calculate cosine similarity between two embeddings
  double _cosineSimilarity(List<double> a, List<double> b) {
    if (a.length != b.length) {
      throw ArgumentError('Embeddings must have the same dimension');
    }

    double dotProduct = 0.0;
    double normA = 0.0;
    double normB = 0.0;

    for (int i = 0; i < a.length; i++) {
      dotProduct += a[i] * b[i];
      normA += a[i] * a[i];
      normB += b[i] * b[i];
    }

    normA = normA > 0 ? math.sqrt(normA) : 1.0;
    normB = normB > 0 ? math.sqrt(normB) : 1.0;

    return dotProduct / (normA * normB);
  }

  /// Create a speaker embedding manager from registered profiles
  Future<sherpa_onnx.SpeakerEmbeddingManager?> createEmbeddingManager(
    int dimension,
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
