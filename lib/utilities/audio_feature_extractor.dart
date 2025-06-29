// Copyright © 2025 Healthy Consent, Public Benefit Corp. All rights reserved.

// Dart imports:
import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

/// Audio feature extractor for speaker identification
/// Converts raw audio to features suitable for TFLite models
class AudioFeatureExtractor {
  // Private constructor to prevent instantiation
  AudioFeatureExtractor._();

  // Audio parameters
  static const int sampleRate = 16000;
  static const int frameLength = 512; // 32ms at 16kHz
  static const int frameStep = 160; // 10ms at 16kHz
  static const int numMelBins = 80;
  static const int numMfccCoeffs = 13;

  /// Extract log mel-spectrogram features from audio file
  /// For FRILL-NoFrontend: produces [96, 64] = 6144 values
  static Future<Float32List> extractMelSpectrogram(final File audioFile) async {
    // Read audio file
    final audioData = await _readAudioFile(audioFile);

    // Convert to FRILL-compatible mel-spectrogram [96 time frames x 64 mel bins]
    final melSpectrogram = _computeFrillMelSpectrogram(audioData);

    return melSpectrogram;
  }

  /// Extract MFCC features from audio file
  static Future<Float32List> extractMFCC(final File audioFile) async {
    // Read audio file
    final audioData = await _readAudioFile(audioFile);

    // Compute MFCC
    final mfcc = _computeMFCC(audioData);

    return mfcc;
  }

  /// Extract features from raw audio samples
  static Float32List extractFeaturesFromSamples(
    final Float32List samples, {
    final bool useMFCC = false,
  }) {
    if (useMFCC) {
      return _computeMFCC(samples);
    } else {
      return _computeMelSpectrogram(samples);
    }
  }

  /// Read audio file and convert to Float32List
  static Future<Float32List> _readAudioFile(final File audioFile) async {
    // This is a simplified version - in production, use a proper audio library
    // For now, assuming the file is already in the correct format
    final bytes = await audioFile.readAsBytes();

    // Skip WAV header (44 bytes) if present
    final headerSize = _detectWavHeader(bytes) ? 44 : 0;

    // Convert bytes to float samples
    final samples = Float32List((bytes.length - headerSize) ~/ 2);
    for (int i = 0; i < samples.length; i++) {
      final index = headerSize + i * 2;
      final sample = bytes[index] | (bytes[index + 1] << 8);
      // Convert from int16 to float32 [-1, 1]
      samples[i] = (sample - 32768) / 32768.0;
    }

    return samples;
  }

  /// Detect if the audio data has a WAV header
  static bool _detectWavHeader(final Uint8List bytes) {
    if (bytes.length < 44) {
      return false;
    }
    // Check for 'RIFF' signature
    return bytes[0] == 0x52 &&
        bytes[1] == 0x49 &&
        bytes[2] == 0x46 &&
        bytes[3] == 0x46;
  }

  /// Compute FRILL-compatible mel-spectrogram [96 time frames x 64 mel bins]
  static Float32List _computeFrillMelSpectrogram(final Float32List samples) {
    // FRILL-NoFrontend expects: [96, 64, 1] = 6144 values
    const int targetTimeFrames = 96;
    const int targetMelBins = 64;
    const int targetFrameLength = 400; // 25ms at 16kHz
    const int targetFrameStep = 160; // 10ms at 16kHz

    // Ensure we have enough samples for 96 frames
    const minSamples =
        (targetTimeFrames - 1) * targetFrameStep + targetFrameLength;
    Float32List processedSamples;

    if (samples.length < minSamples) {
      // Pad with zeros if too short
      processedSamples = Float32List(minSamples);
      processedSamples.setRange(0, samples.length, samples);
    } else if (samples.length > minSamples * 2) {
      // Truncate if too long (take middle portion)
      final start = (samples.length - minSamples) ~/ 2;
      processedSamples = samples.sublist(start, start + minSamples);
    } else {
      processedSamples = samples;
    }

    final melSpectrogram = Float32List(targetTimeFrames * targetMelBins);

    // Pre-emphasis
    final preEmphasized = _preEmphasis(processedSamples);

    // Frame the signal for exactly 96 frames
    for (int frameIdx = 0; frameIdx < targetTimeFrames; frameIdx++) {
      final start = frameIdx * targetFrameStep;
      final end = start + targetFrameLength;

      if (end <= preEmphasized.length) {
        final frame = preEmphasized.sublist(start, end);

        // Apply window
        final windowed = _applyHammingWindow(frame);

        // Compute FFT
        final spectrum = _computeFFT(windowed);

        // Convert to 64 mel bins (instead of default 80)
        final melFrame = _spectrumToMelFrill(spectrum, targetMelBins);

        // Store log mel values
        for (int i = 0; i < targetMelBins; i++) {
          melSpectrogram[frameIdx * targetMelBins + i] = log(
            melFrame[i] + 1e-10,
          );
        }
      } else {
        // Fill with zeros if we run out of samples
        for (int i = 0; i < targetMelBins; i++) {
          melSpectrogram[frameIdx * targetMelBins + i] = log(1e-10);
        }
      }
    }

    return melSpectrogram;
  }

  /// Compute mel-spectrogram from audio samples (original method)
  static Float32List _computeMelSpectrogram(final Float32List samples) {
    final numFrames = ((samples.length - frameLength) ~/ frameStep) + 1;
    final melSpectrogram = Float32List(numFrames * numMelBins);

    // Pre-emphasis
    final preEmphasized = _preEmphasis(samples);

    // Frame the signal
    for (int frameIdx = 0; frameIdx < numFrames; frameIdx++) {
      final start = frameIdx * frameStep;
      final frame = preEmphasized.sublist(start, start + frameLength);

      // Apply window
      final windowed = _applyHammingWindow(frame);

      // Compute FFT (simplified - use proper FFT library in production)
      final spectrum = _computeFFT(windowed);

      // Convert to mel scale
      final melFrame = _spectrumToMel(spectrum);

      // Store in output
      for (int i = 0; i < numMelBins; i++) {
        melSpectrogram[frameIdx * numMelBins + i] = log(melFrame[i] + 1e-10);
      }
    }

    return melSpectrogram;
  }

  /// Compute MFCC from audio samples
  static Float32List _computeMFCC(final Float32List samples) {
    // First compute mel-spectrogram
    final melSpectrogram = _computeMelSpectrogram(samples);
    final numFrames = melSpectrogram.length ~/ numMelBins;

    final mfcc = Float32List(numFrames * numMfccCoeffs);

    // Apply DCT to each frame
    for (int frameIdx = 0; frameIdx < numFrames; frameIdx++) {
      final melFrame = melSpectrogram.sublist(
        frameIdx * numMelBins,
        (frameIdx + 1) * numMelBins,
      );

      // Apply DCT
      final mfccFrame = _dct(melFrame, numMfccCoeffs);

      // Store in output
      for (int i = 0; i < numMfccCoeffs; i++) {
        mfcc[frameIdx * numMfccCoeffs + i] = mfccFrame[i];
      }
    }

    return mfcc;
  }

  /// Pre-emphasis filter
  static Float32List _preEmphasis(
    final Float32List samples, {
    final double alpha = 0.97,
  }) {
    final output = Float32List(samples.length);
    output[0] = samples[0];

    for (int i = 1; i < samples.length; i++) {
      output[i] = samples[i] - alpha * samples[i - 1];
    }

    return output;
  }

  /// Apply Hamming window
  static Float32List _applyHammingWindow(final Float32List frame) {
    final windowed = Float32List(frame.length);

    for (int i = 0; i < frame.length; i++) {
      final window = 0.54 - 0.46 * cos(2 * pi * i / (frame.length - 1));
      windowed[i] = frame[i] * window;
    }

    return windowed;
  }

  /// Simplified FFT (use proper FFT library in production)
  static Float32List _computeFFT(final Float32List frame) {
    // This is a placeholder - use a proper FFT implementation
    const fftSize = 512;
    final spectrum = Float32List(fftSize ~/ 2 + 1);

    // Simplified: just return magnitude spectrum
    for (int k = 0; k < spectrum.length; k++) {
      double real = 0;
      double imag = 0;

      for (int n = 0; n < frame.length; n++) {
        final angle = -2 * pi * k * n / fftSize;
        real += frame[n] * cos(angle);
        imag += frame[n] * sin(angle);
      }

      spectrum[k] = sqrt(real * real + imag * imag);
    }

    return spectrum;
  }

  /// Convert spectrum to mel scale (FRILL version with configurable mel bins)
  static Float32List _spectrumToMelFrill(
    final Float32List spectrum,
    final int targetMelBins,
  ) {
    final melFilters = _createMelFilterBankFrill(
      spectrum.length,
      targetMelBins,
    );
    final melFrame = Float32List(targetMelBins);

    for (int i = 0; i < targetMelBins; i++) {
      double sum = 0;
      for (int j = 0; j < spectrum.length; j++) {
        sum += spectrum[j] * melFilters[i][j];
      }
      melFrame[i] = sum;
    }

    return melFrame;
  }

  /// Convert spectrum to mel scale (original method)
  static Float32List _spectrumToMel(final Float32List spectrum) {
    final melFilters = _createMelFilterBank(spectrum.length);
    final melFrame = Float32List(numMelBins);

    for (int i = 0; i < numMelBins; i++) {
      double sum = 0;
      for (int j = 0; j < spectrum.length; j++) {
        sum += spectrum[j] * melFilters[i][j];
      }
      melFrame[i] = sum;
    }

    return melFrame;
  }

  /// Create FRILL mel filter bank with configurable mel bins
  static List<List<double>> _createMelFilterBankFrill(
    final int numFFTBins,
    final int targetMelBins,
  ) {
    final filters = List.generate(
      targetMelBins,
      (_) => List<double>.filled(numFFTBins, 0),
    );

    final melMin = _hzToMel(0);
    final melMax = _hzToMel(sampleRate / 2);
    final melPoints = List<double>.generate(
      targetMelBins + 2,
      (final i) => melMin + i * (melMax - melMin) / (targetMelBins + 1),
    );

    final hzPoints = melPoints.map(_melToHz).toList();
    final binPoints = hzPoints
        .map((final hz) => (hz * numFFTBins * 2 / sampleRate).floor())
        .toList();

    for (int i = 0; i < targetMelBins; i++) {
      final start = binPoints[i];
      final center = binPoints[i + 1];
      final end = binPoints[i + 2];

      for (int j = start; j < center; j++) {
        if (j < numFFTBins) {
          filters[i][j] = (j - start) / (center - start).toDouble();
        }
      }

      for (int j = center; j < end; j++) {
        if (j < numFFTBins) {
          filters[i][j] = (end - j) / (end - center).toDouble();
        }
      }
    }

    return filters;
  }

  /// Create mel filter bank (original method)
  static List<List<double>> _createMelFilterBank(final int numFFTBins) {
    // Simplified mel filter bank creation
    final filters = List.generate(
      numMelBins,
      (_) => List<double>.filled(numFFTBins, 0),
    );

    final melMin = _hzToMel(0);
    final melMax = _hzToMel(sampleRate / 2);
    final melPoints = List<double>.generate(
      numMelBins + 2,
      (final i) => melMin + i * (melMax - melMin) / (numMelBins + 1),
    );

    final hzPoints = melPoints.map(_melToHz).toList();
    final binPoints = hzPoints
        .map((final hz) => (hz * numFFTBins * 2 / sampleRate).floor())
        .toList();

    for (int i = 0; i < numMelBins; i++) {
      final start = binPoints[i];
      final center = binPoints[i + 1];
      final end = binPoints[i + 2];

      for (int j = start; j < center; j++) {
        if (j < numFFTBins) {
          filters[i][j] = (j - start) / (center - start).toDouble();
        }
      }

      for (int j = center; j < end; j++) {
        if (j < numFFTBins) {
          filters[i][j] = (end - j) / (end - center).toDouble();
        }
      }
    }

    return filters;
  }

  /// Convert Hz to Mel scale
  static double _hzToMel(final double hz) => 2595 * log(1 + hz / 700) / ln10;

  /// Convert Mel to Hz scale
  static double _melToHz(final double mel) => 700 * (pow(10, mel / 2595) - 1);

  /// Discrete Cosine Transform
  static Float32List _dct(final Float32List input, final int numCoeffs) {
    final output = Float32List(numCoeffs);
    final N = input.length;

    for (int k = 0; k < numCoeffs; k++) {
      double sum = 0;
      for (int n = 0; n < N; n++) {
        sum += input[n] * cos(pi * k * (n + 0.5) / N);
      }
      output[k] = sum * sqrt(2.0 / N);
    }

    return output;
  }
}
