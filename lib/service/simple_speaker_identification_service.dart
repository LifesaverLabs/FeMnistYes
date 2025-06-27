// Copyright © 2025 Healthy Consent, Public Benefit Corp. All rights reserved.

import 'dart:convert';
import 'dart:math';
import 'package:flutter/foundation.dart';
import 'package:steadyyes/database/drift_database_helper.dart';

/// Simple speaker profile using audio fingerprints
class SimpleSpeakerProfile {
  SimpleSpeakerProfile({
    required this.speakerName,
    required this.voiceFingerprint,
    required this.createdAt,
  });
  final String speakerName;
  final List<double> voiceFingerprint;
  final DateTime createdAt;
}

/// Simple speaker identification service using audio fingerprinting
/// More reliable than deep learning for basic speaker verification
class SimpleSpeakerIdentificationService {
  // Larger fingerprint for better discrimination

  SimpleSpeakerIdentificationService();
  final List<SimpleSpeakerProfile> _registeredSpeakers = [];
  bool _isInitialized = false;

  // Configuration
  static const double similarityThreshold =
      0.60; // Much more restrictive threshold
  static const int fingerprintSize = 128;

  /// Initialize the service
  Future<void> initialize() async {
    try {
      debugPrint(
        '[DEBUG] Initializing simple speaker identification service...',
      );

      // Load registered speakers from database
      await _loadSpeakersFromDatabase();

      _isInitialized = true;
      debugPrint(
        '[DEBUG] Simple speaker identification initialized with ${_registeredSpeakers.length} registered speakers',
      );
    } catch (e) {
      debugPrint(
        '[ERROR] Failed to initialize simple speaker identification: $e',
      );
      rethrow;
    }
  }

  /// Extract enhanced voice fingerprint with MFCC-like features
  List<double> _extractVoiceFingerprint(final Float32List audioSamples) {
    try {
      debugPrint(
        '[DEBUG] Extracting enhanced voice fingerprint from ${audioSamples.length} samples',
      );

      final fingerprint = List<double>.filled(fingerprintSize, 0);

      if (audioSamples.isEmpty) {
        return fingerprint;
      }

      int featureIndex = 0;

      // 1. MFCC-inspired features (Mel-frequency cepstral coefficients)
      final mfccFeatures = _extractMFCCFeatures(audioSamples);
      for (
        int i = 0;
        i < mfccFeatures.length && featureIndex < fingerprintSize;
        i++
      ) {
        fingerprint[featureIndex++] = mfccFeatures[i];
      }

      // 2. Pitch dynamics (fundamental frequency variations)
      final pitchFeatures = _extractPitchDynamics(audioSamples);
      for (
        int i = 0;
        i < pitchFeatures.length && featureIndex < fingerprintSize;
        i++
      ) {
        fingerprint[featureIndex++] = pitchFeatures[i];
      }

      // 3. Formant analysis (vowel characteristics)
      final formantFeatures = _extractFormantFeatures(audioSamples);
      for (
        int i = 0;
        i < formantFeatures.length && featureIndex < fingerprintSize;
        i++
      ) {
        fingerprint[featureIndex++] = formantFeatures[i];
      }

      // 4. Spectral envelope characteristics
      final spectralEnvelope = _extractSpectralEnvelope(audioSamples);
      for (
        int i = 0;
        i < spectralEnvelope.length && featureIndex < fingerprintSize;
        i++
      ) {
        fingerprint[featureIndex++] = spectralEnvelope[i];
      }

      // 5. Voice quality measures
      final voiceQuality = _extractVoiceQuality(audioSamples);
      for (
        int i = 0;
        i < voiceQuality.length && featureIndex < fingerprintSize;
        i++
      ) {
        fingerprint[featureIndex++] = voiceQuality[i];
      }

      // Fill remaining with zeros if needed
      while (featureIndex < fingerprintSize) {
        fingerprint[featureIndex++] = 0.0;
      }

      // Apply whitening transformation for better discrimination
      final whitenedFingerprint = _applyWhitening(fingerprint);

      debugPrint(
        '[DEBUG] Enhanced voice fingerprint extracted: ${whitenedFingerprint.take(5).toList()}...',
      );
      debugPrint(
        '[DEBUG] Fingerprint std dev: ${_computeStandardDeviation(whitenedFingerprint).toStringAsFixed(4)}',
      );
      return whitenedFingerprint;
    } catch (e) {
      debugPrint('[ERROR] Failed to extract voice fingerprint: $e');
      return List<double>.filled(fingerprintSize, 0);
    }
  }

  /// Compute spectral centroid (brightness of sound)
  double _computeSpectralCentroid(final Float32List frame) {
    final spectrum = _computeSimpleSpectrum(frame);
    double weightedSum = 0;
    double totalMagnitude = 0;

    for (int i = 0; i < spectrum.length; i++) {
      weightedSum += i * spectrum[i];
      totalMagnitude += spectrum[i];
    }

    return totalMagnitude > 0 ? weightedSum / totalMagnitude : 0.0;
  }

  /// Compute spectral rolloff (frequency below which 85% of energy is concentrated)
  double _computeSpectralRolloff(final Float32List frame) {
    final spectrum = _computeSimpleSpectrum(frame);
    final double totalEnergy = spectrum.fold(
      0,
      (final sum, final val) => sum + val * val,
    );
    final double threshold = 0.85 * totalEnergy;

    double cumulativeEnergy = 0;
    for (int i = 0; i < spectrum.length; i++) {
      cumulativeEnergy += spectrum[i] * spectrum[i];
      if (cumulativeEnergy >= threshold) {
        return i / spectrum.length.toDouble();
      }
    }

    return 1;
  }

  /// Compute spectral flux (rate of change in spectrum)
  double _computeSpectralFlux(final Float32List frame) {
    final spectrum = _computeSimpleSpectrum(frame);
    double flux = 0;

    for (int i = 1; i < spectrum.length; i++) {
      final double diff = spectrum[i] - spectrum[i - 1];
      if (diff > 0) {
        flux += diff;
      }
    }

    return flux / spectrum.length;
  }

  /// Simple spectrum computation (magnitude of DFT)
  List<double> _computeSimpleSpectrum(final Float32List frame) {
    const int fftSize = 256;
    final spectrum = List<double>.filled(fftSize ~/ 2, 0);

    // Simplified DFT for key frequency bins
    for (int k = 0; k < spectrum.length; k++) {
      double real = 0;
      double imag = 0;

      for (int n = 0; n < min(frame.length, fftSize); n++) {
        final angle = -2 * pi * k * n / fftSize;
        real += frame[n] * cos(angle);
        imag += frame[n] * sin(angle);
      }

      spectrum[k] = sqrt(real * real + imag * imag);
    }

    return spectrum;
  }

  /// Estimate fundamental frequency (pitch)
  double _estimateFundamentalFrequency(final Float32List samples) {
    const int minPeriod = 50; // ~320Hz max
    const int maxPeriod = 400; // ~40Hz min

    double bestCorrelation = 0;
    int bestPeriod = minPeriod;

    for (
      int period = minPeriod;
      period <= maxPeriod && period < samples.length ~/ 2;
      period++
    ) {
      double correlation = 0;
      int count = 0;

      for (int i = 0; i < samples.length - period; i++) {
        correlation += samples[i] * samples[i + period];
        count++;
      }

      correlation /= count;

      if (correlation > bestCorrelation) {
        bestCorrelation = correlation;
        bestPeriod = period;
      }
    }

    return 16000.0 / bestPeriod; // Convert to Hz (assuming 16kHz sample rate)
  }

  /// Estimate formant frequencies (vowel characteristics)
  List<double> _estimateFormants(final Float32List samples) {
    final spectrum = _computeSimpleSpectrum(samples);
    final formants = <double>[];

    // Find peaks in spectrum (simplified formant detection)
    for (int i = 1; i < spectrum.length - 1; i++) {
      if (spectrum[i] > spectrum[i - 1] &&
          spectrum[i] > spectrum[i + 1] &&
          spectrum[i] > 0.1) {
        final double freq = i * 8000.0 / spectrum.length; // Convert bin to Hz
        if (freq > 200 && freq < 4000) {
          // Typical formant range
          formants.add(freq);
        }
      }
    }

    // Return first 3 formants or zeros
    final result = <double>[];
    for (int i = 0; i < 3; i++) {
      result.add(i < formants.length ? formants[i] : 0.0);
    }

    return result;
  }

  /// Extract MFCC-inspired features for better speaker discrimination
  List<double> _extractMFCCFeatures(final Float32List audioSamples) {
    const int numMfcc = 13;
    const int frameSize = 512;
    const int frameStep = 256;
    final features = <double>[];

    for (
      int start = 0;
      start < audioSamples.length - frameSize;
      start += frameStep
    ) {
      final frame = audioSamples.sublist(start, start + frameSize);

      // Apply windowing
      final windowedFrame = _applyHammingWindow(frame);

      // Compute power spectrum
      final powerSpectrum = _computePowerSpectrum(windowedFrame);

      // Apply mel filter bank
      final melFeatures = _applyMelFilterBank(powerSpectrum);

      // Take DCT to get MFCC-like features
      final mfccFrame = _computeDCT(melFeatures, numMfcc);
      features.addAll(mfccFrame);

      if (features.length >= 39) {
        break; // Limit to 3 frames worth
      }
    }

    return features.take(39).toList(); // 3 frames * 13 MFCC = 39 features
  }

  /// Extract pitch dynamics (fundamental frequency variations)
  List<double> _extractPitchDynamics(final Float32List audioSamples) {
    const int frameSize = 1024;
    const int frameStep = 512;
    final pitchValues = <double>[];

    for (
      int start = 0;
      start < audioSamples.length - frameSize;
      start += frameStep
    ) {
      final frame = audioSamples.sublist(start, start + frameSize);
      final pitch = _estimateFundamentalFrequency(frame);
      pitchValues.add(pitch);
    }

    if (pitchValues.isEmpty) {
      return [0.0, 0.0, 0.0, 0.0];
    }

    // Compute pitch statistics
    final meanPitch =
        pitchValues.reduce((final a, final b) => a + b) / pitchValues.length;
    final pitchVariance =
        pitchValues
            .map((final p) => pow(p - meanPitch, 2))
            .reduce((final a, final b) => a + b) /
        pitchValues.length;
    final minPitch = pitchValues.reduce(min);
    final maxPitch = pitchValues.reduce(max);

    return [meanPitch, sqrt(pitchVariance), minPitch, maxPitch];
  }

  /// Extract formant features (vowel characteristics)
  List<double> _extractFormantFeatures(final Float32List audioSamples) {
    const int frameSize = 1024;
    const int frameStep = 512;
    final allFormants = <List<double>>[];

    for (
      int start = 0;
      start < audioSamples.length - frameSize;
      start += frameStep
    ) {
      final frame = audioSamples.sublist(start, start + frameSize);
      final formants = _estimateFormants(frame);
      allFormants.add(formants);
    }

    if (allFormants.isEmpty) {
      return List.filled(12, 0);
    }

    // Compute statistics for each formant
    final features = <double>[];
    for (int formantIdx = 0; formantIdx < 3; formantIdx++) {
      final formantValues = allFormants
          .map((final f) => f[formantIdx])
          .where((final v) => v > 0)
          .toList();
      if (formantValues.isNotEmpty) {
        final mean =
            formantValues.reduce((final a, final b) => a + b) /
            formantValues.length;
        final variance =
            formantValues
                .map((final f) => pow(f - mean, 2))
                .reduce((final a, final b) => a + b) /
            formantValues.length;
        final minVal = formantValues.reduce(min);
        final maxVal = formantValues.reduce(max);
        features.addAll([mean, sqrt(variance), minVal, maxVal]);
      } else {
        features.addAll([0.0, 0.0, 0.0, 0.0]);
      }
    }

    return features;
  }

  /// Extract spectral envelope characteristics
  List<double> _extractSpectralEnvelope(final Float32List audioSamples) {
    const int frameSize = 512;
    const int frameStep = 256;
    final envelopeFeatures = <double>[];

    for (
      int start = 0;
      start < audioSamples.length - frameSize;
      start += frameStep
    ) {
      final frame = audioSamples.sublist(start, start + frameSize);
      final spectrum = _computeSimpleSpectrum(frame);

      // Compute spectral characteristics
      final centroid = _computeSpectralCentroid(frame);
      final rolloff = _computeSpectralRolloff(frame);
      final flux = _computeSpectralFlux(frame);
      final bandwidth = _computeSpectralBandwidth(spectrum);

      envelopeFeatures.addAll([centroid, rolloff, flux, bandwidth]);

      if (envelopeFeatures.length >= 16) {
        break; // Limit to 4 frames
      }
    }

    return envelopeFeatures.take(16).toList();
  }

  /// Extract voice quality measures
  List<double> _extractVoiceQuality(final Float32List audioSamples) {
    // 1. Zero crossing rate
    int zeroCrossings = 0;
    for (int i = 1; i < audioSamples.length; i++) {
      if ((audioSamples[i - 1] >= 0) != (audioSamples[i] >= 0)) {
        zeroCrossings++;
      }
    }
    final zcr = zeroCrossings / audioSamples.length;

    // 2. Energy statistics
    double energy = 0;
    for (final sample in audioSamples) {
      energy += sample * sample;
    }
    energy /= audioSamples.length;

    // 3. Amplitude statistics
    final maxAmplitude = audioSamples.map((final s) => s.abs()).reduce(max);
    final meanAmplitude =
        audioSamples
            .map((final s) => s.abs())
            .reduce((final a, final b) => a + b) /
        audioSamples.length;

    // 4. Dynamic range
    final dynamicRange = maxAmplitude / (meanAmplitude + 1e-10);

    return [zcr, energy, maxAmplitude, meanAmplitude, dynamicRange];
  }

  /// Apply whitening transformation for better discrimination
  List<double> _applyWhitening(final List<double> features) {
    final mean = features.reduce((final a, final b) => a + b) / features.length;
    final variance =
        features
            .map((final f) => pow(f - mean, 2))
            .reduce((final a, final b) => a + b) /
        features.length;
    final stdDev = sqrt(variance + 1e-10);

    return features.map((final f) => (f - mean) / stdDev).toList();
  }

  /// Compute standard deviation of features
  double _computeStandardDeviation(final List<double> values) {
    final mean = values.reduce((final a, final b) => a + b) / values.length;
    final variance =
        values
            .map((final v) => pow(v - mean, 2))
            .reduce((final a, final b) => a + b) /
        values.length;
    return sqrt(variance);
  }

  /// Apply Hamming window to frame
  Float32List _applyHammingWindow(final Float32List frame) {
    final windowed = Float32List(frame.length);
    for (int i = 0; i < frame.length; i++) {
      final window = 0.54 - 0.46 * cos(2 * pi * i / (frame.length - 1));
      windowed[i] = frame[i] * window;
    }
    return windowed;
  }

  /// Compute power spectrum
  List<double> _computePowerSpectrum(final Float32List frame) {
    final spectrum = _computeSimpleSpectrum(frame);
    return spectrum.map((final s) => s * s).toList();
  }

  /// Apply mel filter bank
  List<double> _applyMelFilterBank(final List<double> powerSpectrum) {
    const int numFilters = 26;
    const double lowFreq = 80;
    const double highFreq = 8000;
    const double sampleRate = 16000;

    // Convert to mel scale
    final lowMel = 2595 * log(1 + lowFreq / 700) / ln10;
    final highMel = 2595 * log(1 + highFreq / 700) / ln10;

    final melFilters = <double>[];
    for (int m = 0; m < numFilters; m++) {
      double filterSum = 0;
      final centerMel = lowMel + (highMel - lowMel) * m / (numFilters - 1);

      for (int k = 0; k < powerSpectrum.length; k++) {
        final freq = k * sampleRate / (2 * powerSpectrum.length);
        final mel = 2595 * log(1 + freq / 700) / ln10;

        // Triangular filter
        final filterResponse = max(0, 1.0 - (mel - centerMel).abs() / 100.0);
        filterSum += powerSpectrum[k] * filterResponse;
      }

      melFilters.add(log(filterSum + 1e-10));
    }

    return melFilters;
  }

  /// Compute DCT for MFCC-like features
  List<double> _computeDCT(
    final List<double> melFeatures,
    final int numCoeffs,
  ) {
    final dctCoeffs = <double>[];
    for (int k = 0; k < numCoeffs; k++) {
      double sum = 0;
      for (int n = 0; n < melFeatures.length; n++) {
        sum += melFeatures[n] * cos(pi * k * (n + 0.5) / melFeatures.length);
      }
      dctCoeffs.add(sum);
    }
    return dctCoeffs;
  }

  /// Compute spectral bandwidth
  double _computeSpectralBandwidth(final List<double> spectrum) {
    final centroid = _computeSpectralCentroidFromSpectrum(spectrum);
    double bandwidth = 0;
    double totalMagnitude = 0;

    for (int i = 0; i < spectrum.length; i++) {
      bandwidth += pow(i - centroid, 2) * spectrum[i];
      totalMagnitude += spectrum[i];
    }

    return totalMagnitude > 0 ? sqrt(bandwidth / totalMagnitude) : 0.0;
  }

  /// Compute spectral centroid from spectrum
  double _computeSpectralCentroidFromSpectrum(final List<double> spectrum) {
    double weightedSum = 0;
    double totalMagnitude = 0;

    for (int i = 0; i < spectrum.length; i++) {
      weightedSum += i * spectrum[i];
      totalMagnitude += spectrum[i];
    }

    return totalMagnitude > 0 ? weightedSum / totalMagnitude : 0.0;
  }

  /// Register a new speaker
  Future<bool> registerSpeaker(
    final String speakerName,
    final Float32List audioSamples,
  ) async {
    if (!_isInitialized) {
      throw StateError('Service not initialized. Call initialize() first.');
    }

    try {
      debugPrint('[DEBUG] Registering speaker: $speakerName');

      // Extract voice fingerprint
      final fingerprint = _extractVoiceFingerprint(audioSamples);
      debugPrint(
        '[DEBUG] Registration fingerprint sample: ${fingerprint.take(10).toList()}',
      );
      debugPrint(
        '[DEBUG] Registration fingerprint length: ${fingerprint.length}',
      );

      // Check if speaker already exists
      final existingIndex = _registeredSpeakers.indexWhere(
        (final speaker) => speaker.speakerName == speakerName,
      );

      if (existingIndex >= 0) {
        // Update existing speaker
        _registeredSpeakers[existingIndex] = SimpleSpeakerProfile(
          speakerName: speakerName,
          voiceFingerprint: fingerprint,
          createdAt: DateTime.now(),
        );
      } else {
        // Add new speaker
        _registeredSpeakers.add(
          SimpleSpeakerProfile(
            speakerName: speakerName,
            voiceFingerprint: fingerprint,
            createdAt: DateTime.now(),
          ),
        );
      }

      // Save to database
      await _saveSpeakerToDatabase(speakerName, fingerprint);

      debugPrint(
        '[DEBUG] Speaker registered successfully. Total speakers: ${_registeredSpeakers.length}',
      );
      return true;
    } catch (e) {
      debugPrint('[ERROR] Failed to register speaker: $e');
      return false;
    }
  }

  /// Identify speaker from audio samples
  Future<String?> identifySpeaker(final Float32List audioSamples) async {
    if (!_isInitialized) {
      debugPrint('[WARNING] Service not initialized, returning null');
      return null;
    }

    try {
      debugPrint(
        '[DEBUG] Identifying speaker from ${audioSamples.length} audio samples',
      );

      if (_registeredSpeakers.isEmpty) {
        debugPrint('[DEBUG] No registered speakers to compare against');
        return null;
      }

      // Extract fingerprint from audio
      final fingerprint = _extractVoiceFingerprint(audioSamples);

      // Debug: Show current fingerprint sample
      debugPrint(
        '[DEBUG] Current fingerprint sample: ${fingerprint.take(10).toList()}',
      );

      // Find best match
      String? bestMatch;
      double bestSimilarity = 0;

      for (final speaker in _registeredSpeakers) {
        debugPrint('[DEBUG] Comparing with ${speaker.speakerName}');
        debugPrint(
          '[DEBUG] Stored fingerprint sample: ${speaker.voiceFingerprint.take(10).toList()}',
        );

        final similarity = _computeCosineSimilarity(
          fingerprint,
          speaker.voiceFingerprint,
        );
        debugPrint(
          '[DEBUG] Similarity with ${speaker.speakerName}: ${similarity.toStringAsFixed(6)}',
        );

        // Debug similarity calculation details
        double dotProduct = 0;
        double normA = 0;
        double normB = 0;

        for (
          int i = 0;
          i < fingerprint.length && i < speaker.voiceFingerprint.length;
          i++
        ) {
          dotProduct += fingerprint[i] * speaker.voiceFingerprint[i];
          normA += fingerprint[i] * fingerprint[i];
          normB += speaker.voiceFingerprint[i] * speaker.voiceFingerprint[i];
        }

        debugPrint(
          '[DEBUG] Dot product: $dotProduct, NormA: ${sqrt(normA)}, NormB: ${sqrt(normB)}',
        );

        if (similarity > bestSimilarity && similarity >= similarityThreshold) {
          bestSimilarity = similarity;
          bestMatch = speaker.speakerName;
        }
      }

      if (bestMatch != null) {
        debugPrint(
          '[DEBUG] Identified speaker: $bestMatch (similarity: ${bestSimilarity.toStringAsFixed(3)})',
        );
      } else {
        debugPrint(
          '[DEBUG] No speaker identified (best similarity: ${bestSimilarity.toStringAsFixed(3)})',
        );
      }

      return bestMatch;
    } catch (e) {
      debugPrint('[ERROR] Failed to identify speaker: $e');
      return null;
    }
  }

  /// Compute cosine similarity between two fingerprints
  double _computeCosineSimilarity(final List<double> a, final List<double> b) {
    if (a.length != b.length) {
      return 0;
    }

    double dotProduct = 0;
    double normA = 0;
    double normB = 0;

    for (int i = 0; i < a.length; i++) {
      dotProduct += a[i] * b[i];
      normA += a[i] * a[i];
      normB += b[i] * b[i];
    }

    normA = sqrt(normA);
    normB = sqrt(normB);

    if (normA == 0.0 || normB == 0.0) {
      return 0;
    }

    return dotProduct / (normA * normB);
  }

  /// Save speaker to database
  Future<void> _saveSpeakerToDatabase(
    final String speakerName,
    final List<double> fingerprint,
  ) async {
    debugPrint('[DEBUG] Saving speaker $speakerName to database');
    debugPrint(
      '[DEBUG] Fingerprint to save: ${fingerprint.take(5).toList()}...',
    );

    // Convert to JSON string, then to bytes (more reliable than manual conversion)
    final jsonString = jsonEncode(fingerprint);
    final bytes = utf8.encode(jsonString);

    debugPrint('[DEBUG] Converted to ${bytes.length} bytes via JSON');
    await DriftDatabaseHelper.insertSpeakerEmbedding(speakerName, bytes);
    debugPrint('[DEBUG] Speaker saved to database successfully');
  }

  /// Load speakers from database
  Future<void> _loadSpeakersFromDatabase() async {
    debugPrint('[DEBUG] Loading speakers from database...');
    final rows = await DriftDatabaseHelper.getAllSpeakerEmbeddings();
    _registeredSpeakers.clear();

    debugPrint('[DEBUG] Found ${rows.length} speakers in database');

    for (final row in rows) {
      final speakerName = row.speakerName;
      final embeddingBytes = row.embedding;

      debugPrint(
        '[DEBUG] Loading speaker: $speakerName with ${embeddingBytes.length} bytes',
      );

      // Convert bytes back to fingerprint using JSON (more reliable)
      try {
        final jsonString = utf8.decode(embeddingBytes);
        final jsonList = jsonDecode(jsonString) as List<dynamic>;
        final fingerprint = jsonList.cast<double>();

        debugPrint(
          '[DEBUG] Loaded fingerprint for $speakerName: ${fingerprint.take(5).toList()}...',
        );
        debugPrint('[DEBUG] Loaded fingerprint length: ${fingerprint.length}');

        _registeredSpeakers.add(
          SimpleSpeakerProfile(
            speakerName: speakerName,
            voiceFingerprint: fingerprint,
            createdAt: DateTime.now(),
          ),
        );
      } catch (e) {
        debugPrint('[ERROR] Failed to decode fingerprint for $speakerName: $e');
        // Skip this speaker if we can't decode the fingerprint
      }
    }

    debugPrint(
      '[DEBUG] Loaded ${_registeredSpeakers.length} speakers from database',
    );
  }

  /// Remove a speaker
  Future<void> removeSpeaker(final String speakerName) async {
    _registeredSpeakers.removeWhere(
      (final speaker) => speaker.speakerName == speakerName,
    );
    await DriftDatabaseHelper.deleteSpeakerEmbedding(speakerName);
  }

  /// Clear all speakers
  Future<void> clearAllSpeakers() async {
    _registeredSpeakers.clear();
    await DriftDatabaseHelper.deleteAllSpeakerEmbeddings();
  }

  /// Get list of registered speaker names
  List<String> getRegisteredSpeakers() =>
      _registeredSpeakers.map((final speaker) => speaker.speakerName).toList();

  /// Get detailed info about registered speakers (for debugging)
  List<Map<String, dynamic>> getRegisteredSpeakersDebug() => _registeredSpeakers
      .map(
        (final speaker) => {
          'name': speaker.speakerName,
          'createdAt': speaker.createdAt.toIso8601String(),
          'fingerprintLength': speaker.voiceFingerprint.length,
          'fingerprintSample': speaker.voiceFingerprint.take(5).toList(),
        },
      )
      .toList();

  /// Force refresh speakers from database
  Future<void> refreshSpeakersFromDatabase() async {
    debugPrint('[DEBUG] Force refreshing speakers from database...');
    await _loadSpeakersFromDatabase();
    debugPrint(
      '[DEBUG] Loaded ${_registeredSpeakers.length} speakers from database',
    );
  }

  /// Dispose resources
  void dispose() {
    _isInitialized = false;
  }
}
