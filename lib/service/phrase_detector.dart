// Copyright © 2025 Healthy Consent, Public Benefit Corp. All rights reserved.

// Flutter imports:
import 'package:flutter/foundation.dart';
// Project imports:
import 'package:safeword/service/phrase_config_manager.dart';
import 'package:safeword/service/sherpa_onnx_service.dart';

/// Detects configured phrases in transcribed text with regex support
class PhraseDetector {
  PhraseDetector({
    required final PhraseConfig config,
    final int maxBufferSize = 10,
  }) : _config = config,
       _maxBufferSize = maxBufferSize;
  final PhraseConfig _config;
  final int _maxBufferSize;
  final List<String> _recentTranscriptions = [];
  
  // Track timestamp of transcriptions to detect authentic multi-word phrases
  final List<DateTime> _transcriptionTimestamps = [];
  static const Duration _multiWordWindowDuration = Duration(seconds: 2);
  
  // Allow disabling time window checks for testing
  bool _useTimeWindowFiltering = true;

  /// Detect phrases in the given transcript
  PhraseDetection? detectPhrase(final String transcript) {
    final detections = detectAllPhrases(transcript);
    return detections.isNotEmpty ? detections.first : null;
  }

  /// Detect all phrases in the given transcript
  List<PhraseDetection> detectAllPhrases(final String transcript) {
    if (transcript.isEmpty) {
      return [];
    }

    final now = DateTime.now();
    
    // Add to recent transcriptions buffer with timestamp
    _recentTranscriptions.add(transcript);
    _transcriptionTimestamps.add(now);
    
    if (_recentTranscriptions.length > _maxBufferSize) {
      _recentTranscriptions.removeAt(0);
      _transcriptionTimestamps.removeAt(0);
    }

    final detections = <PhraseDetection>[];
    final detectedPhrases =
        <String>{}; // Track already detected phrases to avoid duplicates

    final normalized = _normalizeText(transcript);

    // Check current transcript
    for (final phrase in _config.phrases) {
      if (!detectedPhrases.contains(phrase.phrase) &&
          _matchesPhrase(normalized, phrase)) {
        detections.add(
          PhraseDetection(
            phrase: phrase.phrase,
            matchedText: transcript,
            confidence: _calculateConfidence(normalized, phrase),
            timestamp: DateTime.now(),
            action: phrase.action,
          ),
        );
        detectedPhrases.add(phrase.phrase);
      }
    }

    // Check sliding window for multi-word phrases
    // Only combine transcriptions that are close together in time (or if time filtering is disabled for testing)
    final windowText = _useTimeWindowFiltering 
        ? _getRecentTextWithinTimeWindow(now)
        : _getRecentText();
    if (windowText != transcript && windowText.isNotEmpty) {
      final normalizedWindow = _normalizeText(windowText);

      for (final phrase in _config.phrases) {
        if (!detectedPhrases.contains(phrase.phrase) &&
            _matchesPhrase(normalizedWindow, phrase)) {
          detections.add(
            PhraseDetection(
              phrase: phrase.phrase,
              matchedText: windowText,
              confidence: _calculateConfidence(normalizedWindow, phrase),
              timestamp: DateTime.now(),
              action: phrase.action,
            ),
          );
          detectedPhrases.add(phrase.phrase);
        }
      }
    }

    return detections;
  }

  /// Normalize text for matching
  String _normalizeText(final String text) {
    var normalized = text.trim();

    // Remove extra whitespace
    normalized = normalized.replaceAll(RegExp(r'\s+'), ' ');

    // Convert to lowercase if not case sensitive
    if (!_config.caseSensitive) {
      normalized = normalized.toLowerCase();
    }

    return normalized;
  }

  /// Check if text matches a phrase entry
  bool _matchesPhrase(final String text, final PhraseEntry phrase) {
    // Try regex pattern first if available
    if (phrase.regexPattern != null && phrase.regexPattern!.isNotEmpty) {
      try {
        final regex = RegExp(
          phrase.regexPattern!,
          caseSensitive: _config.caseSensitive,
        );
        // For regex, use full match unless partial matches are allowed
        if (_config.allowPartialMatches) {
          if (regex.hasMatch(text)) {
            return true;
          }
        } else {
          // Check for exact match of the regex
          final match = regex.firstMatch(text);
          if (match != null && match.group(0) == text) {
            return true;
          }
        }
      } catch (e) {
        debugPrint(
          '[PhraseDetector] Invalid regex pattern: ${phrase.regexPattern}, error: $e',
        );
      }
    }

    // Check exact phrase match
    if (_config.allowPartialMatches) {
      if (_config.caseSensitive) {
        if (text.contains(phrase.phrase)) {
          return true;
        }
      } else {
        if (text.toLowerCase().contains(phrase.phrase.toLowerCase())) {
          return true;
        }
      }
    } else {
      if (_config.caseSensitive) {
        if (text == phrase.phrase) {
          return true;
        }
      } else {
        if (text.toLowerCase() == phrase.phrase.toLowerCase()) {
          return true;
        }
      }
    }

    // Check variations
    for (final variation in phrase.variations) {
      if (_config.allowPartialMatches) {
        if (_config.caseSensitive) {
          if (text.contains(variation)) {
            return true;
          }
        } else {
          if (text.toLowerCase().contains(variation.toLowerCase())) {
            return true;
          }
        }
      } else {
        if (_config.caseSensitive) {
          if (text == variation) {
            return true;
          }
        } else {
          if (text.toLowerCase() == variation.toLowerCase()) {
            return true;
          }
        }
      }
    }

    return false;
  }

  /// Calculate confidence score for a match
  double _calculateConfidence(final String text, final PhraseEntry phrase) {
    // Base confidence from configuration
    double confidence = phrase.confidenceThreshold;

    // Boost confidence for exact matches
    if (_config.caseSensitive) {
      if (text == phrase.phrase) {
        confidence = (confidence + 0.1).clamp(0.0, 1.0);
      }
    } else {
      if (text.toLowerCase() == phrase.phrase.toLowerCase()) {
        confidence = (confidence + 0.1).clamp(0.0, 1.0);
      }
    }

    // Reduce confidence for partial matches
    if (_config.allowPartialMatches && !text.contains(phrase.phrase)) {
      confidence = (confidence - 0.1).clamp(0.0, 1.0);
    }

    return confidence;
  }

  /// Get recent transcriptions as a single string
  String _getRecentText() => _recentTranscriptions.join(' ');
  
  /// Get recent transcriptions within a time window for authentic multi-word detection
  String _getRecentTextWithinTimeWindow(final DateTime currentTime) {
    if (_transcriptionTimestamps.isEmpty) {
      return '';
    }
    
    final recentTexts = <String>[];
    
    // Work backwards from most recent transcriptions
    for (int i = _transcriptionTimestamps.length - 1; i >= 0; i--) {
      final timeDiff = currentTime.difference(_transcriptionTimestamps[i]);
      
      // Only include transcriptions within the multi-word window
      if (timeDiff <= _multiWordWindowDuration) {
        recentTexts.insert(0, _recentTranscriptions[i]);
      } else {
        // Stop once we hit transcriptions outside the window
        break;
      }
    }
    
    return recentTexts.join(' ');
  }

  /// Clear the transcription buffer
  void clearBuffer() {
    _recentTranscriptions.clear();
    _transcriptionTimestamps.clear();
  }

  /// Get current buffer size
  int get bufferSize => _recentTranscriptions.length;
  
  /// Enable/disable time window filtering (mainly for testing)
  /// In production, this should always be true to prevent false multi-word detections
  void setTimeWindowFiltering(final bool enabled) {
    _useTimeWindowFiltering = enabled;
  }
}
