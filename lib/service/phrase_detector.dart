// Copyright © 2026 Healthy Consent, Public Benefit Corp. All rights reserved.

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
    debugPrint(
      '[PhraseDetector] Original text: "$transcript" -> Normalized: "$normalized"',
    );

    // Check current transcript
    debugPrint(
      '[PhraseDetector] Checking ${_config.phrases.length} phrases for text: "$normalized"',
    );

    // Debug: Dump all phrases when looking for 'break'
    if (normalized.contains('break')) {
      debugPrint('[PhraseDetector] === ALL PHRASES IN RUNTIME CONFIG ===');
      for (int i = 0; i < _config.phrases.length; i++) {
        final phrase = _config.phrases[i];
        debugPrint(
          '[PhraseDetector] $i: "${phrase.phrase}" -> ${phrase.action} (variations: ${phrase.variations})',
        );
      }
      debugPrint('[PhraseDetector] === END PHRASE DUMP ===');
    }

    for (final phrase in _config.phrases) {
      if (phrase.phrase.toLowerCase().contains('break') ||
          phrase.phrase.toLowerCase().contains('brake')) {
        debugPrint(
          '[PhraseDetector] Checking BREAK phrase: "${phrase.phrase}"',
        );
      }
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
    // Only debug for break/brake phrases to avoid spam
    final isBreakPhrase =
        phrase.phrase.toLowerCase().contains('break') ||
        phrase.phrase.toLowerCase().contains('brake');

    if (isBreakPhrase) {
      debugPrint('[PhraseDetector] _matchesPhrase called for BREAK phrase:');
      debugPrint('[PhraseDetector]   text: "$text"');
      debugPrint('[PhraseDetector]   phrase.phrase: "${phrase.phrase}"');
      debugPrint(
        '[PhraseDetector]   phrase.regexPattern: "${phrase.regexPattern}"',
      );
      debugPrint('[PhraseDetector]   phrase.variations: ${phrase.variations}');
      debugPrint(
        '[PhraseDetector]   config.caseSensitive: ${_config.caseSensitive}',
      );
      debugPrint(
        '[PhraseDetector]   config.allowPartialMatches: ${_config.allowPartialMatches}',
      );
    }

    // Try regex pattern first if available - regex can handle both exact and partial matches
    if (phrase.regexPattern != null && phrase.regexPattern!.isNotEmpty) {
      try {
        final regex = RegExp(
          phrase.regexPattern!,
          caseSensitive: _config.caseSensitive,
        );
        // Regex patterns are designed to work regardless of allowPartialMatches setting
        // The regex itself determines what should match (e.g., \bbr[ae]kes?\b matches "brakes" in "hit the brakes")
        if (regex.hasMatch(text)) {
          if (isBreakPhrase)
            debugPrint(
              '[PhraseDetector] REGEX MATCH: true (matched: "${regex.firstMatch(text)?.group(0)}")',
            );
          return true;
        } else {
          if (isBreakPhrase)
            debugPrint(
              '[PhraseDetector] REGEX NO MATCH: pattern "${phrase.regexPattern}" did not match "$text"',
            );
        }
      } catch (e) {
        debugPrint(
          '[PhraseDetector] Invalid regex pattern: ${phrase.regexPattern}, error: $e',
        );
      }
    }

    // Check exact phrase match
    if (isBreakPhrase)
      debugPrint('[PhraseDetector] Checking exact phrase match...');
    if (_config.allowPartialMatches) {
      if (isBreakPhrase)
        debugPrint('[PhraseDetector] Using partial match mode');
      if (_config.caseSensitive) {
        if (text.contains(phrase.phrase)) {
          if (isBreakPhrase)
            debugPrint('[PhraseDetector] PARTIAL CASE-SENSITIVE MATCH: true');
          return true;
        }
      } else {
        if (text.toLowerCase().contains(phrase.phrase.toLowerCase())) {
          if (isBreakPhrase)
            debugPrint('[PhraseDetector] PARTIAL CASE-INSENSITIVE MATCH: true');
          return true;
        }
      }
    } else {
      if (isBreakPhrase) debugPrint('[PhraseDetector] Using exact match mode');
      if (_config.caseSensitive) {
        if (isBreakPhrase)
          debugPrint(
            '[PhraseDetector] Case-sensitive exact: "$text" == "${phrase.phrase}" = ${text == phrase.phrase}',
          );
        if (text == phrase.phrase) {
          if (isBreakPhrase)
            debugPrint('[PhraseDetector] EXACT CASE-SENSITIVE MATCH: true');
          return true;
        }
      } else {
        final textLower = text.toLowerCase();
        final phraseLower = phrase.phrase.toLowerCase();
        if (isBreakPhrase)
          debugPrint(
            '[PhraseDetector] Case-insensitive exact: "$textLower" == "$phraseLower" = ${textLower == phraseLower}',
          );
        if (textLower == phraseLower) {
          if (isBreakPhrase)
            debugPrint('[PhraseDetector] EXACT CASE-INSENSITIVE MATCH: true');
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

    if (isBreakPhrase)
      debugPrint('[PhraseDetector] NO MATCH FOUND: returning false');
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
