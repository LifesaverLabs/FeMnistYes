import 'dart:math';
import 'package:flutter/foundation.dart';
import '../utilities/encrypted_db_helper.dart';

/// Simple speaker profile using audio fingerprints
class SimpleSpeakerProfile {
  final String speakerName;
  final List<double> voiceFingerprint;
  final DateTime createdAt;

  SimpleSpeakerProfile({
    required this.speakerName,
    required this.voiceFingerprint,
    required this.createdAt,
  });
}

/// Simple speaker identification service using audio fingerprinting
/// More reliable than deep learning for basic speaker verification
class SimpleSpeakerIdentificationService {
  final List<SimpleSpeakerProfile> _registeredSpeakers = [];
  final EncryptedDatabaseHelper _dbHelper;
  bool _isInitialized = false;
  
  // Configuration
  static const double similarityThreshold = 0.75; // More relaxed threshold
  static const int fingerprintSize = 64; // Smaller fingerprint for better reliability
  
  SimpleSpeakerIdentificationService({
    EncryptedDatabaseHelper? dbHelper,
  }) : _dbHelper = dbHelper ?? EncryptedDatabaseHelper();

  /// Initialize the service
  Future<void> initialize() async {
    try {
      debugPrint('[DEBUG] Initializing simple speaker identification service...');
      
      // Load registered speakers from database
      await _loadSpeakersFromDatabase();
      
      _isInitialized = true;
      debugPrint('[DEBUG] Simple speaker identification initialized with ${_registeredSpeakers.length} registered speakers');
    } catch (e) {
      debugPrint('[ERROR] Failed to initialize simple speaker identification: $e');
      rethrow;
    }
  }

  /// Extract simple voice fingerprint from audio samples
  List<double> _extractVoiceFingerprint(Float32List audioSamples) {
    try {
      debugPrint('[DEBUG] Extracting voice fingerprint from ${audioSamples.length} samples');
      
      final fingerprint = List<double>.filled(fingerprintSize, 0.0);
      
      if (audioSamples.isEmpty) {
        return fingerprint;
      }
      
      // 1. Basic audio statistics
      double mean = 0.0;
      double energy = 0.0;
      double maxAmplitude = 0.0;
      
      for (final sample in audioSamples) {
        mean += sample;
        energy += sample * sample;
        maxAmplitude = max(maxAmplitude, sample.abs());
      }
      
      mean /= audioSamples.length;
      energy /= audioSamples.length;
      
      fingerprint[0] = mean;
      fingerprint[1] = energy;
      fingerprint[2] = maxAmplitude;
      
      // 2. Zero crossing rate (voice characteristic)
      int zeroCrossings = 0;
      for (int i = 1; i < audioSamples.length; i++) {
        if ((audioSamples[i-1] >= 0) != (audioSamples[i] >= 0)) {
          zeroCrossings++;
        }
      }
      fingerprint[3] = zeroCrossings / audioSamples.length;
      
      // 3. Spectral features (simplified)
      const int frameSize = 512;
      const int frameStep = 256;
      int featureIndex = 4;
      
      for (int start = 0; start < audioSamples.length - frameSize && featureIndex < fingerprintSize; start += frameStep) {
        final frame = audioSamples.sublist(start, start + frameSize);
        
        // Simple spectral characteristics
        double spectralCentroid = _computeSpectralCentroid(frame);
        double spectralRolloff = _computeSpectralRolloff(frame);
        double spectralFlux = _computeSpectralFlux(frame);
        
        if (featureIndex < fingerprintSize) fingerprint[featureIndex++] = spectralCentroid;
        if (featureIndex < fingerprintSize) fingerprint[featureIndex++] = spectralRolloff;
        if (featureIndex < fingerprintSize) fingerprint[featureIndex++] = spectralFlux;
      }
      
      // 4. Pitch-related features
      double fundamentalFreq = _estimateFundamentalFrequency(audioSamples);
      if (featureIndex < fingerprintSize) fingerprint[featureIndex++] = fundamentalFreq;
      
      // 5. Formant estimates (simplified)
      final formants = _estimateFormants(audioSamples);
      for (int i = 0; i < formants.length && featureIndex < fingerprintSize; i++) {
        fingerprint[featureIndex++] = formants[i];
      }
      
      // Normalize fingerprint
      final normalizedFingerprint = _normalizeFingerprint(fingerprint);
      
      debugPrint('[DEBUG] Voice fingerprint extracted: ${normalizedFingerprint.take(5).toList()}...');
      return normalizedFingerprint;
      
    } catch (e) {
      debugPrint('[ERROR] Failed to extract voice fingerprint: $e');
      return List<double>.filled(fingerprintSize, 0.0);
    }
  }

  /// Compute spectral centroid (brightness of sound)
  double _computeSpectralCentroid(Float32List frame) {
    final spectrum = _computeSimpleSpectrum(frame);
    double weightedSum = 0.0;
    double totalMagnitude = 0.0;
    
    for (int i = 0; i < spectrum.length; i++) {
      weightedSum += i * spectrum[i];
      totalMagnitude += spectrum[i];
    }
    
    return totalMagnitude > 0 ? weightedSum / totalMagnitude : 0.0;
  }

  /// Compute spectral rolloff (frequency below which 85% of energy is concentrated)
  double _computeSpectralRolloff(Float32List frame) {
    final spectrum = _computeSimpleSpectrum(frame);
    double totalEnergy = spectrum.fold(0.0, (sum, val) => sum + val * val);
    double threshold = 0.85 * totalEnergy;
    
    double cumulativeEnergy = 0.0;
    for (int i = 0; i < spectrum.length; i++) {
      cumulativeEnergy += spectrum[i] * spectrum[i];
      if (cumulativeEnergy >= threshold) {
        return i / spectrum.length.toDouble();
      }
    }
    
    return 1.0;
  }

  /// Compute spectral flux (rate of change in spectrum)
  double _computeSpectralFlux(Float32List frame) {
    final spectrum = _computeSimpleSpectrum(frame);
    double flux = 0.0;
    
    for (int i = 1; i < spectrum.length; i++) {
      double diff = spectrum[i] - spectrum[i-1];
      if (diff > 0) flux += diff;
    }
    
    return flux / spectrum.length;
  }

  /// Simple spectrum computation (magnitude of DFT)
  List<double> _computeSimpleSpectrum(Float32List frame) {
    const int fftSize = 256;
    final spectrum = List<double>.filled(fftSize ~/ 2, 0.0);
    
    // Simplified DFT for key frequency bins
    for (int k = 0; k < spectrum.length; k++) {
      double real = 0.0;
      double imag = 0.0;
      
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
  double _estimateFundamentalFrequency(Float32List samples) {
    const int minPeriod = 50;  // ~320Hz max
    const int maxPeriod = 400; // ~40Hz min
    
    double bestCorrelation = 0.0;
    int bestPeriod = minPeriod;
    
    for (int period = minPeriod; period <= maxPeriod && period < samples.length ~/ 2; period++) {
      double correlation = 0.0;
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
  List<double> _estimateFormants(Float32List samples) {
    final spectrum = _computeSimpleSpectrum(samples);
    final formants = <double>[];
    
    // Find peaks in spectrum (simplified formant detection)
    for (int i = 1; i < spectrum.length - 1; i++) {
      if (spectrum[i] > spectrum[i-1] && spectrum[i] > spectrum[i+1] && spectrum[i] > 0.1) {
        double freq = i * 8000.0 / spectrum.length; // Convert bin to Hz
        if (freq > 200 && freq < 4000) { // Typical formant range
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

  /// Normalize fingerprint to [0, 1] range
  List<double> _normalizeFingerprint(List<double> fingerprint) {
    final minVal = fingerprint.reduce(min);
    final maxVal = fingerprint.reduce(max);
    final range = maxVal - minVal;
    
    if (range == 0) return fingerprint;
    
    return fingerprint.map((val) => (val - minVal) / range).toList();
  }

  /// Register a new speaker
  Future<bool> registerSpeaker(String speakerName, Float32List audioSamples) async {
    if (!_isInitialized) {
      throw StateError('Service not initialized. Call initialize() first.');
    }
    
    try {
      debugPrint('[DEBUG] Registering speaker: $speakerName');
      
      // Extract voice fingerprint
      final fingerprint = _extractVoiceFingerprint(audioSamples);
      debugPrint('[DEBUG] Registration fingerprint sample: ${fingerprint.take(10).toList()}');
      debugPrint('[DEBUG] Registration fingerprint length: ${fingerprint.length}');
      
      // Check if speaker already exists
      final existingIndex = _registeredSpeakers.indexWhere(
        (speaker) => speaker.speakerName == speakerName,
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
        _registeredSpeakers.add(SimpleSpeakerProfile(
          speakerName: speakerName,
          voiceFingerprint: fingerprint,
          createdAt: DateTime.now(),
        ));
      }
      
      // Save to database
      await _saveSpeakerToDatabase(speakerName, fingerprint);
      
      debugPrint('[DEBUG] Speaker registered successfully. Total speakers: ${_registeredSpeakers.length}');
      return true;
    } catch (e) {
      debugPrint('[ERROR] Failed to register speaker: $e');
      return false;
    }
  }

  /// Identify speaker from audio samples
  Future<String?> identifySpeaker(Float32List audioSamples) async {
    if (!_isInitialized) {
      debugPrint('[WARNING] Service not initialized, returning null');
      return null;
    }
    
    try {
      debugPrint('[DEBUG] Identifying speaker from ${audioSamples.length} audio samples');
      
      if (_registeredSpeakers.isEmpty) {
        debugPrint('[DEBUG] No registered speakers to compare against');
        return null;
      }
      
      // Extract fingerprint from audio
      final fingerprint = _extractVoiceFingerprint(audioSamples);
      
      // Debug: Show current fingerprint sample
      debugPrint('[DEBUG] Current fingerprint sample: ${fingerprint.take(10).toList()}');
      
      // Find best match
      String? bestMatch;
      double bestSimilarity = 0.0;
      
      for (final speaker in _registeredSpeakers) {
        debugPrint('[DEBUG] Comparing with ${speaker.speakerName}');
        debugPrint('[DEBUG] Stored fingerprint sample: ${speaker.voiceFingerprint.take(10).toList()}');
        
        final similarity = _computeCosineSimilarity(fingerprint, speaker.voiceFingerprint);
        debugPrint('[DEBUG] Similarity with ${speaker.speakerName}: ${similarity.toStringAsFixed(6)}');
        
        // Debug similarity calculation details
        double dotProduct = 0.0;
        double normA = 0.0;
        double normB = 0.0;
        
        for (int i = 0; i < fingerprint.length && i < speaker.voiceFingerprint.length; i++) {
          dotProduct += fingerprint[i] * speaker.voiceFingerprint[i];
          normA += fingerprint[i] * fingerprint[i];
          normB += speaker.voiceFingerprint[i] * speaker.voiceFingerprint[i];
        }
        
        debugPrint('[DEBUG] Dot product: $dotProduct, NormA: ${sqrt(normA)}, NormB: ${sqrt(normB)}');
        
        if (similarity > bestSimilarity && similarity >= similarityThreshold) {
          bestSimilarity = similarity;
          bestMatch = speaker.speakerName;
        }
      }
      
      if (bestMatch != null) {
        debugPrint('[DEBUG] Identified speaker: $bestMatch (similarity: ${bestSimilarity.toStringAsFixed(3)})');
      } else {
        debugPrint('[DEBUG] No speaker identified (best similarity: ${bestSimilarity.toStringAsFixed(3)})');
      }
      
      return bestMatch;
    } catch (e) {
      debugPrint('[ERROR] Failed to identify speaker: $e');
      return null;
    }
  }

  /// Compute cosine similarity between two fingerprints
  double _computeCosineSimilarity(List<double> a, List<double> b) {
    if (a.length != b.length) return 0.0;
    
    double dotProduct = 0.0;
    double normA = 0.0;
    double normB = 0.0;
    
    for (int i = 0; i < a.length; i++) {
      dotProduct += a[i] * b[i];
      normA += a[i] * a[i];
      normB += b[i] * b[i];
    }
    
    normA = sqrt(normA);
    normB = sqrt(normB);
    
    if (normA == 0.0 || normB == 0.0) return 0.0;
    
    return dotProduct / (normA * normB);
  }

  /// Save speaker to database
  Future<void> _saveSpeakerToDatabase(String speakerName, List<double> fingerprint) async {
    debugPrint('[DEBUG] Saving speaker $speakerName to database');
    debugPrint('[DEBUG] Fingerprint to save: ${fingerprint.take(5).toList()}...');
    
    // Convert to bytes for storage
    final bytes = <int>[];
    for (final value in fingerprint) {
      final intValue = (value * 1000000).round(); // Scale and round
      bytes.addAll([
        (intValue >> 24) & 0xFF,
        (intValue >> 16) & 0xFF,
        (intValue >> 8) & 0xFF,
        intValue & 0xFF,
      ]);
    }
    
    debugPrint('[DEBUG] Converted to ${bytes.length} bytes for storage');
    await _dbHelper.insertSpeakerEmbedding(speakerName, bytes);
    debugPrint('[DEBUG] Speaker saved to database successfully');
  }

  /// Load speakers from database
  Future<void> _loadSpeakersFromDatabase() async {
    debugPrint('[DEBUG] Loading speakers from database...');
    final rows = await _dbHelper.getAllSpeakerEmbeddings();
    _registeredSpeakers.clear();
    
    debugPrint('[DEBUG] Found ${rows.length} speakers in database');
    
    for (final row in rows) {
      final speakerName = row['speaker_name'] as String;
      final embeddingBytes = row['embedding'] as List<int>;
      
      debugPrint('[DEBUG] Loading speaker: $speakerName with ${embeddingBytes.length} bytes');
      
      // Convert bytes back to fingerprint
      final fingerprint = <double>[];
      for (int i = 0; i < embeddingBytes.length; i += 4) {
        if (i + 3 < embeddingBytes.length) {
          final intValue = (embeddingBytes[i] << 24) |
                          (embeddingBytes[i + 1] << 16) |
                          (embeddingBytes[i + 2] << 8) |
                          embeddingBytes[i + 3];
          fingerprint.add(intValue / 1000000.0);
        }
      }
      
      debugPrint('[DEBUG] Loaded fingerprint for $speakerName: ${fingerprint.take(5).toList()}...');
      debugPrint('[DEBUG] Loaded fingerprint length: ${fingerprint.length}');
      
      _registeredSpeakers.add(SimpleSpeakerProfile(
        speakerName: speakerName,
        voiceFingerprint: fingerprint,
        createdAt: DateTime.now(),
      ));
    }
    
    debugPrint('[DEBUG] Loaded ${_registeredSpeakers.length} speakers from database');
  }

  /// Remove a speaker
  Future<void> removeSpeaker(String speakerName) async {
    _registeredSpeakers.removeWhere((speaker) => speaker.speakerName == speakerName);
    await _dbHelper.deleteSpeakerEmbedding(speakerName);
  }

  /// Clear all speakers
  Future<void> clearAllSpeakers() async {
    _registeredSpeakers.clear();
    await _dbHelper.deleteAllSpeakerEmbeddings();
  }

  /// Get list of registered speaker names
  List<String> getRegisteredSpeakers() {
    return _registeredSpeakers.map((speaker) => speaker.speakerName).toList();
  }

  /// Get detailed info about registered speakers (for debugging)
  List<Map<String, dynamic>> getRegisteredSpeakersDebug() {
    return _registeredSpeakers.map((speaker) => {
      'name': speaker.speakerName,
      'createdAt': speaker.createdAt.toIso8601String(),
      'fingerprintLength': speaker.voiceFingerprint.length,
      'fingerprintSample': speaker.voiceFingerprint.take(5).toList(),
    }).toList();
  }

  /// Force refresh speakers from database
  Future<void> refreshSpeakersFromDatabase() async {
    debugPrint('[DEBUG] Force refreshing speakers from database...');
    await _loadSpeakersFromDatabase();
    debugPrint('[DEBUG] Loaded ${_registeredSpeakers.length} speakers from database');
  }

  /// Dispose resources
  void dispose() {
    _isInitialized = false;
  }
}