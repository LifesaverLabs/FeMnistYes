// Copyright © 2025 Healthy Consent, Public Benefit Corp. All rights reserved.

import 'dart:io';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';
import 'package:steadyyes/database/drift_database_helper.dart';
import 'package:tflite_flutter/tflite_flutter.dart';

/// Speaker profile containing embedding and metadata
class SpeakerProfile {
  SpeakerProfile({
    required this.speakerName,
    required this.embedding,
    required this.createdAt,
  });
  final String speakerName;
  final Float32List embedding;
  final DateTime createdAt;
}

/// TensorFlow Lite-based speaker identification service
/// Compatible with flutter_wake_word - no ONNX Runtime conflicts
class TFLiteSpeakerIdentificationService {
  // Reasonable threshold for TitaNet

  TFLiteSpeakerIdentificationService();
  Interpreter? _interpreter;
  final List<SpeakerProfile> _registeredSpeakers = [];
  bool _isInitialized = false;
  bool _isMockMode = false; // For testing without a real model

  // Model configuration for TitaNet model
  static const int embeddingSize = 192; // TitaNet outputs 192-dim embeddings
  static const int expectedMelBins = 80; // Mel spectrogram bins
  static const int expectedTimeFrames = 400; // Fixed time frames for model
  static const double similarityThreshold = 0.85;

  /// Initialize the service and load the TFLite model
  Future<void> initialize({required final String modelPath}) async {
    try {
      debugPrint(
        '[DEBUG] Initializing TFLite speaker identification service...',
      );
      debugPrint('[INFO] Using TitaNet-like model for speaker identification');
      debugPrint(
        '[INFO] Model expects mel spectrogram input: [$expectedMelBins, $expectedTimeFrames]',
      );
      debugPrint(
        '[INFO] Model outputs: [$embeddingSize]-dimensional embeddings',
      );

      // Copy model from assets if needed
      final modelFile = await _copyAssetToFile(modelPath);

      // Load the TFLite model
      try {
        _interpreter = Interpreter.fromFile(modelFile);
        debugPrint('[DEBUG] TFLite model loaded successfully');

        // Examine the model's input and output shapes
        final inputTensor = _interpreter!.getInputTensor(0);
        final outputTensor = _interpreter!.getOutputTensor(0);
        final inputShape = inputTensor.shape;
        final outputShape = outputTensor.shape;
        final inputSize = inputShape.reduce((final a, final b) => a * b);
        final outputSize = outputShape.reduce((final a, final b) => a * b);

        debugPrint('[DEBUG] Model details:');
        debugPrint('[DEBUG]   Input shape: $inputShape (size: $inputSize)');
        debugPrint('[DEBUG]   Input type: ${inputTensor.type}');
        debugPrint('[DEBUG]   Input name: ${inputTensor.name}');
        debugPrint('[DEBUG]   Output shape: $outputShape (size: $outputSize)');
        debugPrint('[DEBUG]   Output type: ${outputTensor.type}');
        debugPrint('[DEBUG]   Output name: ${outputTensor.name}');

        // Check if there are multiple input/output tensors
        final numInputs = _interpreter!.getInputTensors().length;
        final numOutputs = _interpreter!.getOutputTensors().length;
        debugPrint('[DEBUG]   Number of inputs: $numInputs');
        debugPrint('[DEBUG]   Number of outputs: $numOutputs');

        if (inputSize <= 1) {
          debugPrint('[WARNING] Model input size is too small ($inputSize)');
          debugPrint(
            '[DEBUG] Attempting to test the model with a single input value...',
          );

          // Test the model with proper tensor allocation
          try {
            debugPrint(
              '[DEBUG] Testing model with proper tensor allocation...',
            );

            // Allocate tensors properly
            _interpreter!.allocateTensors();

            // Get input tensor and set data
            final inputTensor = _interpreter!.getInputTensor(0);
            final outputTensor = _interpreter!.getOutputTensor(0);

            debugPrint('[DEBUG] Input tensor shape: ${inputTensor.shape}');
            debugPrint('[DEBUG] Output tensor shape: ${outputTensor.shape}');

            // Test with different approaches to fix tensor data issue
            try {
              debugPrint('[DEBUG] Trying different tensor input methods...');

              // Method 1: Use tensor.setData() directly
              try {
                final inputTensor = _interpreter!.getInputTensor(0);
                final outputTensor = _interpreter!.getOutputTensor(0);

                // Create input data as ByteData
                final inputData = Float32List(1);
                inputData[0] = 0.5;

                // Try setting tensor data directly
                final inputBytes = inputData.buffer.asUint8List();
                inputTensor.data = inputBytes;

                _interpreter!.invoke();

                // Get output data
                final outputBytes = outputTensor.data;
                // outputBytes is never null, so we can directly process it
                final outputData = outputBytes.buffer.asFloat32List();
                debugPrint(
                  '[DEBUG] Method 1 successful! Output sample: ${outputData.take(5).toList()}...',
                );

                // Check if outputs are meaningful
                final bool hasNonZeroOutput = outputData.any(
                  (final value) => value.abs() > 0.001,
                );

                if (hasNonZeroOutput) {
                  debugPrint(
                    '[DEBUG] Model produces meaningful outputs with direct tensor access',
                  );
                  _isMockMode = false; // Use the real model
                } else {
                  debugPrint(
                    '[WARNING] Model outputs all zeros, using mock mode',
                  );
                  _isMockMode = true;
                }
              } catch (e1) {
                debugPrint('[DEBUG] Method 1 failed: $e1');

                // Method 2: Try with different tensor allocation
                try {
                  debugPrint(
                    '[DEBUG] Trying method 2: Basic run with list input...',
                  );

                  final input = [0.5];
                  final output = List<double>.filled(outputSize, 0);

                  _interpreter!.run(input, output);
                  debugPrint(
                    '[DEBUG] Method 2 successful! Output sample: ${output.take(5).toList()}...',
                  );

                  final bool hasNonZeroOutput = output.any(
                    (final value) => value.abs() > 0.001,
                  );
                  if (hasNonZeroOutput) {
                    debugPrint('[DEBUG] Model works with basic run method');
                    _isMockMode = false;
                  } else {
                    debugPrint(
                      '[WARNING] Model outputs all zeros, using mock mode',
                    );
                    _isMockMode = true;
                  }
                } catch (e2) {
                  debugPrint('[DEBUG] Method 2 failed: $e2');
                  debugPrint(
                    '[WARNING] Model appears to have issues, using mock mode',
                  );
                  _isMockMode = true;
                }
              }
            } catch (e) {
              debugPrint('[ERROR] All tensor methods failed: $e');
              _isMockMode = true;
            }
          } catch (e) {
            debugPrint('[ERROR] Model tensor allocation failed: $e');
            debugPrint('[WARNING] Running in mock mode for testing');
            _isMockMode = true;
          }
        } else if (inputSize > 100000) {
          debugPrint(
            '[WARNING] Model input size is very large ($inputSize), may need different preprocessing',
          );
          debugPrint(
            '[DEBUG] Using real model but may need input preprocessing adjustments',
          );
          _isMockMode = false;
        } else {
          debugPrint('[DEBUG] Model input size: $inputSize, using real model');
          _isMockMode = false;
        }
      } catch (e) {
        debugPrint('[WARNING] Could not load TFLite model: $e');
        debugPrint('[WARNING] Running in mock mode for testing');
        _isMockMode = true;
        // In mock mode, we'll generate fake embeddings for testing
      }

      // Load registered speakers from database
      await _loadSpeakersFromDatabase();

      _isInitialized = true;
      debugPrint(
        '[DEBUG] Speaker identification service initialized with ${_registeredSpeakers.length} registered speakers',
      );
    } catch (e) {
      debugPrint(
        '[ERROR] Failed to initialize speaker identification service: $e',
      );
      rethrow;
    }
  }

  /// Copy asset to file system for TFLite to access
  Future<File> _copyAssetToFile(final String assetPath) async {
    try {
      final data = await rootBundle.load(assetPath);
      final bytes = data.buffer.asUint8List();
      final tempDir = await getTemporaryDirectory();
      final fileName = assetPath.split('/').last;
      final file = File('${tempDir.path}/$fileName');
      await file.writeAsBytes(bytes);
      return file;
    } catch (e) {
      debugPrint(
        '[WARNING] Could not load asset $assetPath, creating dummy file for testing',
      );
      // Create a dummy file for testing
      final tempDir = await getTemporaryDirectory();
      final fileName = assetPath.split('/').last;
      final file = File('${tempDir.path}/$fileName');
      await file.writeAsBytes(Uint8List(0));
      return file;
    }
  }

  /// Extract speaker embedding from audio features
  Future<Float32List> extractEmbedding(final Float32List audioFeatures) async {
    if (!_isInitialized) {
      throw StateError('Service not initialized. Call initialize() first.');
    }

    try {
      if (_isMockMode) {
        // In mock mode, generate a deterministic embedding based on audio features
        debugPrint(
          '[WARNING] Using MOCK MODE for speaker embedding - this will not work properly!',
        );
        debugPrint(
          '[DEBUG] Audio features sample: ${audioFeatures.take(5).toList()}...',
        );
        final embedding = Float32List(embeddingSize);

        // Create a simple hash-based embedding from the audio features
        for (int i = 0; i < embeddingSize; i++) {
          // Use a simple deterministic function based on audio features
          double sum = 0;
          for (int j = i; j < audioFeatures.length; j += embeddingSize) {
            sum += audioFeatures[j];
          }
          embedding[i] = (sum / audioFeatures.length) * (i + 1);
        }

        return _normalizeEmbedding(embedding);
      } else {
        // Real model inference
        debugPrint('[DEBUG] Using REAL TFLite model for speaker embedding');
        final inputShape = _interpreter!.getInputTensor(0).shape;
        final outputShape = _interpreter!.getOutputTensor(0).shape;

        debugPrint(
          '[DEBUG] Input shape: $inputShape, Output shape: $outputShape',
        );
        debugPrint('[DEBUG] Audio features length: ${audioFeatures.length}');

        // Check if this is the new TitaNet model (shape: [1, 80, 400])
        if (inputShape.length == 3 &&
            inputShape[1] == expectedMelBins &&
            inputShape[2] == expectedTimeFrames) {
          debugPrint(
            '[DEBUG] Detected TitaNet model with expected shape: $inputShape',
          );
          return await _extractEmbeddingTitaNet(audioFeatures);
        }

        // Check if the model input shape matches our audio features
        final int expectedInputSize = inputShape.reduce(
          (final a, final b) => a * b,
        );

        if (expectedInputSize == 1) {
          // Special case: Model expects single value input
          // Use a simple aggregate of audio features as input
          debugPrint(
            '[DEBUG] Using aggregate audio feature for single-value input model',
          );

          double aggregateValue = 0;
          for (int i = 0; i < audioFeatures.length; i++) {
            aggregateValue += audioFeatures[i];
          }
          aggregateValue = aggregateValue / audioFeatures.length; // Mean

          // Normalize to reasonable range
          aggregateValue = aggregateValue.clamp(-1.0, 1.0);

          debugPrint('[DEBUG] Aggregate audio value: $aggregateValue');

          // Try both methods that worked during initialization
          try {
            // Method 1: Direct tensor access
            final inputTensor = _interpreter!.getInputTensor(0);
            final outputTensor = _interpreter!.getOutputTensor(0);

            final inputData = Float32List(1);
            inputData[0] = aggregateValue;

            final inputBytes = inputData.buffer.asUint8List();
            inputTensor.data = inputBytes;

            _interpreter!.invoke();

            final outputBytes = outputTensor.data;
            final outputData = outputBytes.buffer.asFloat32List();
            debugPrint('[DEBUG] Direct tensor method successful');

            final embedding = Float32List(embeddingSize);
            final int outputSize = outputData.length < embeddingSize
                ? outputData.length
                : embeddingSize;
            for (int i = 0; i < outputSize; i++) {
              embedding[i] = outputData[i];
            }

            return _normalizeEmbedding(embedding);
          } catch (e1) {
            debugPrint(
              '[DEBUG] Direct tensor method failed: $e1, trying basic run...',
            );

            try {
              // Method 2: Basic run
              final input = [aggregateValue];
              final output = List<double>.filled(
                outputShape.reduce((final a, final b) => a * b),
                0,
              );

              _interpreter!.run(input, output);

              debugPrint('[DEBUG] Basic run method successful');

              final embedding = Float32List(embeddingSize);
              final int outputSize = output.length < embeddingSize
                  ? output.length
                  : embeddingSize;
              for (int i = 0; i < outputSize; i++) {
                embedding[i] = output[i];
              }

              return _normalizeEmbedding(embedding);
            } catch (e2) {
              debugPrint('[ERROR] Both inference methods failed: $e1, $e2');
              throw Exception('Model inference failed');
            }
          }
        } else if (expectedInputSize != audioFeatures.length) {
          debugPrint(
            "[WARNING] Model input size ($expectedInputSize) doesn't match audio features (${audioFeatures.length})",
          );
          debugPrint('[WARNING] Falling back to mock mode for this inference.');

          // Fall back to mock mode if the model doesn't match our data
          final embedding = Float32List(embeddingSize);
          for (int i = 0; i < embeddingSize; i++) {
            double sum = 0;
            for (int j = i; j < audioFeatures.length; j += embeddingSize) {
              sum += audioFeatures[j];
            }
            embedding[i] = (sum / audioFeatures.length) * (i + 1);
          }
          return _normalizeEmbedding(embedding);
        } else {
          // Normal case: Input size matches
          debugPrint('[DEBUG] Reshaping input for model: $inputShape');

          // Reshape the flat audio features to match the expected input shape
          // For FRILL-NoFrontend: [1, 96, 64, 1]
          final input = audioFeatures.buffer.asFloat32List(
            0,
            expectedInputSize,
          );

          // Create properly shaped output tensor to match [1, 2048]
          final output = List.generate(
            outputShape[0],
            (_) => List<double>.filled(outputShape[1], 0),
          );

          if (inputShape.length == 4) {
            // Reshape for 4D input [batch, height, width, channels] = [1, 96, 64, 1]
            final batch = inputShape[0]; // 1
            final height = inputShape[1]; // 96 time frames
            final width = inputShape[2]; // 64 mel bins
            final channels = inputShape[3]; // 1 channel

            // Create 4D tensor directly without extra array wrapping
            final reshapedInput = List.generate(
              batch,
              (_) => List.generate(
                height,
                (final h) => List.generate(
                  width,
                  (final w) => List.generate(channels, (final c) {
                    final index = h * width * channels + w * channels + c;
                    return index < input.length ? input[index] : 0.0;
                  }),
                ),
              ),
            );

            // Run inference - pass the 4D tensor directly, not wrapped in another array
            _interpreter!.run(reshapedInput, output);

            debugPrint('[DEBUG] Model inference successful with shaped input');
          } else {
            throw Exception('Unexpected input shape: $inputShape');
          }

          // Convert 2D output [1, 2048] to Float32List
          final embedding = Float32List(embeddingSize);
          final flatOutput = output[0]; // Get the first (and only) batch
          final int outputSize = flatOutput.length < embeddingSize
              ? flatOutput.length
              : embeddingSize;
          for (int i = 0; i < outputSize; i++) {
            embedding[i] = flatOutput[i];
          }

          // Normalize embedding
          return _normalizeEmbedding(embedding);
        }
      }
    } catch (e) {
      debugPrint('[ERROR] Failed to extract embedding: $e');
      rethrow;
    }
  }

  /// Extract embedding using TitaNet model with mel spectrogram input
  Future<Float32List> _extractEmbeddingTitaNet(
    final Float32List audioFeatures,
  ) async {
    try {
      debugPrint('[DEBUG] Processing audio features for TitaNet model');
      debugPrint(
        '[DEBUG] Input audio features length: ${audioFeatures.length}',
      );

      // Convert audio features to mel spectrogram format
      // Expected input: [1, 80, 400] = [batch, mel_bins, time_frames]
      final melSpectrogram = _convertToMelSpectrogram(audioFeatures);

      debugPrint(
        '[DEBUG] Mel spectrogram shape: [1, $expectedMelBins, $expectedTimeFrames]',
      );

      // Create input tensor data
      final inputData = Float32List(1 * expectedMelBins * expectedTimeFrames);

      // Copy mel spectrogram data to input tensor
      for (int i = 0; i < melSpectrogram.length && i < inputData.length; i++) {
        inputData[i] = melSpectrogram[i];
      }

      // For TensorFlow Lite, we need to use the tensor input/output approach
      // Get input and output tensors
      final inputTensor = _interpreter!.getInputTensor(0);
      final outputTensor = _interpreter!.getOutputTensor(0);

      // Set input data directly to the tensor
      inputTensor.data = inputData.buffer.asUint8List();

      // Run inference
      _interpreter!.invoke();

      // Get output data
      final outputBytes = outputTensor.data;
      final outputData = outputBytes.buffer.asFloat32List();

      // Create embedding from output
      final embedding = Float32List(embeddingSize);
      for (int i = 0; i < embeddingSize && i < outputData.length; i++) {
        embedding[i] = outputData[i];
      }

      debugPrint(
        '[DEBUG] TitaNet inference successful, embedding sample: ${embedding.take(5).toList()}',
      );

      return _normalizeEmbedding(embedding);
    } catch (e) {
      debugPrint('[ERROR] TitaNet inference failed: $e');
      rethrow;
    }
  }

  /// Convert audio features to mel spectrogram format
  Float32List _convertToMelSpectrogram(final Float32List audioFeatures) {
    final melSpectrogram = Float32List(expectedMelBins * expectedTimeFrames);

    // Simple conversion: reshape and pad/truncate as needed
    // In a real implementation, you'd compute actual mel spectrograms
    if (audioFeatures.length >= expectedMelBins * expectedTimeFrames) {
      // Truncate if too long
      for (int i = 0; i < melSpectrogram.length; i++) {
        melSpectrogram[i] = audioFeatures[i];
      }
    } else {
      // Pad with zeros if too short, or repeat if necessary
      for (int i = 0; i < melSpectrogram.length; i++) {
        melSpectrogram[i] = audioFeatures[i % audioFeatures.length];
      }
    }

    // Normalize values to reasonable range for mel spectrograms
    for (int i = 0; i < melSpectrogram.length; i++) {
      melSpectrogram[i] = melSpectrogram[i].clamp(-10.0, 10.0);
    }

    return melSpectrogram;
  }

  /// Register a new speaker
  Future<bool> registerSpeaker(
    final String speakerName,
    final Float32List audioFeatures,
  ) async {
    try {
      debugPrint('[DEBUG] Registering speaker: $speakerName');
      debugPrint('[DEBUG] Audio features length: ${audioFeatures.length}');

      // Extract embedding from audio features
      debugPrint('[DEBUG] Extracting embedding...');
      final embedding = await extractEmbedding(audioFeatures);
      debugPrint(
        '[DEBUG] Embedding extracted successfully: ${embedding.length} dimensions',
      );
      debugPrint('[DEBUG] Embedding sample: ${embedding.take(5).toList()}');

      // Check if speaker already exists
      final existingIndex = _registeredSpeakers.indexWhere(
        (final speaker) => speaker.speakerName == speakerName,
      );

      if (existingIndex >= 0) {
        debugPrint('[DEBUG] Updating existing speaker at index $existingIndex');
        // Update existing speaker
        _registeredSpeakers[existingIndex] = SpeakerProfile(
          speakerName: speakerName,
          embedding: embedding,
          createdAt: DateTime.now(),
        );
      } else {
        debugPrint(
          '[DEBUG] Adding new speaker to list (current count: ${_registeredSpeakers.length})',
        );
        // Add new speaker
        _registeredSpeakers.add(
          SpeakerProfile(
            speakerName: speakerName,
            embedding: embedding,
            createdAt: DateTime.now(),
          ),
        );
      }

      // Save to database
      debugPrint('[DEBUG] Saving speaker to database...');
      await _saveSpeakerToDatabase(speakerName, embedding);
      debugPrint('[DEBUG] Speaker saved to database successfully');

      debugPrint(
        '[DEBUG] Speaker registered successfully. Total speakers: ${_registeredSpeakers.length}',
      );
      return true;
    } catch (e) {
      debugPrint('[ERROR] Failed to register speaker: $e');
      debugPrint('[ERROR] Stack trace: ${StackTrace.current}');
      return false;
    }
  }

  /// Identify speaker from audio features
  Future<String?> identifySpeaker(final Float32List audioFeatures) async {
    try {
      debugPrint(
        '[DEBUG] Identifying speaker from ${audioFeatures.length} audio features',
      );
      debugPrint(
        '[DEBUG] Currently registered speakers: ${_registeredSpeakers.length}',
      );

      if (_registeredSpeakers.isEmpty) {
        debugPrint('[DEBUG] No registered speakers to compare against');
        // Try to reload from database in case they weren't loaded
        debugPrint('[DEBUG] Attempting to reload speakers from database...');
        await _loadSpeakersFromDatabase();
        debugPrint(
          '[DEBUG] After reload: ${_registeredSpeakers.length} speakers',
        );

        if (_registeredSpeakers.isEmpty) {
          debugPrint(
            '[DEBUG] Still no registered speakers after database reload',
          );
          return null;
        }
      }

      // Extract embedding from audio features
      debugPrint('[DEBUG] Extracting embedding for identification...');
      final embedding = await extractEmbedding(audioFeatures);
      debugPrint(
        '[DEBUG] Identification embedding extracted: ${embedding.take(5).toList()}',
      );

      // Find best match
      String? bestMatch;
      double bestSimilarity = 0;

      for (final speaker in _registeredSpeakers) {
        final similarity = _cosineSimilarity(embedding, speaker.embedding);
        debugPrint(
          '[DEBUG] Similarity with ${speaker.speakerName}: $similarity',
        );

        if (similarity > bestSimilarity && similarity >= similarityThreshold) {
          bestSimilarity = similarity;
          bestMatch = speaker.speakerName;
        }
      }

      if (bestMatch != null) {
        debugPrint(
          '[DEBUG] Identified speaker: $bestMatch (similarity: $bestSimilarity)',
        );
      } else {
        debugPrint(
          '[DEBUG] No speaker identified (best similarity: $bestSimilarity)',
        );
      }

      return bestMatch;
    } catch (e) {
      debugPrint('[ERROR] Failed to identify speaker: $e');
      return null;
    }
  }

  /// Compute cosine similarity between two embeddings
  double _cosineSimilarity(final Float32List a, final Float32List b) {
    if (a.length != b.length) {
      throw ArgumentError('Embeddings must have the same length');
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

  /// Normalize embedding to unit length
  Float32List _normalizeEmbedding(final Float32List embedding) {
    double norm = 0;
    for (final value in embedding) {
      norm += value * value;
    }
    norm = sqrt(norm);

    if (norm == 0.0) {
      return embedding;
    }

    final normalized = Float32List(embedding.length);
    for (int i = 0; i < embedding.length; i++) {
      normalized[i] = embedding[i] / norm;
    }

    return normalized;
  }

  /// Save speaker to database
  Future<void> _saveSpeakerToDatabase(
    final String speakerName,
    final Float32List embedding,
  ) async {
    await DriftDatabaseHelper.insertSpeakerEmbedding(
      speakerName,
      embedding.buffer.asUint8List(),
    );
  }

  /// Load speakers from database
  Future<void> _loadSpeakersFromDatabase() async {
    final rows = await DriftDatabaseHelper.getAllSpeakerEmbeddings();
    _registeredSpeakers.clear();

    for (final row in rows) {
      final speakerName = row.speakerName;
      final embeddingBytes = row.embedding;
      final embedding = Float32List.view(
        Uint8List.fromList(embeddingBytes).buffer,
      );

      _registeredSpeakers.add(
        SpeakerProfile(
          speakerName: speakerName,
          embedding: embedding,
          createdAt: DateTime.now(), // Could store this in DB if needed
        ),
      );
    }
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
          'embeddingLength': speaker.embedding.length,
          'embeddingSample': speaker.embedding.take(5).toList(),
        },
      )
      .toList();

  /// Force refresh speakers from database (useful if database was locked during registration)
  Future<void> refreshSpeakersFromDatabase() async {
    debugPrint('[DEBUG] Force refreshing speakers from database...');
    await _loadSpeakersFromDatabase();
    debugPrint(
      '[DEBUG] Loaded ${_registeredSpeakers.length} speakers from database',
    );
    for (final info in getRegisteredSpeakersDebug()) {
      debugPrint(
        '[DEBUG] Speaker: ${info['name']}, created: ${info['createdAt']}, embedding sample: ${info['embeddingSample']}',
      );
    }
  }

  /// Dispose resources
  void dispose() {
    _interpreter?.close();
    _isInitialized = false;
    _isMockMode = false;
  }
}
