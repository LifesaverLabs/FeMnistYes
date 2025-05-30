import 'package:sherpa_onnx/sherpa_onnx.dart';
import 'dart:io';
import 'dart:typed_data';
import '../utilities/encrypted_db_helper.dart';

/// A service class for speaker identification using the sherpa_onnx package.
class SherpaSpeakerIdentificationService {
  late final SpeakerEmbeddingExtractor _extractor;
  late SpeakerEmbeddingManager _manager;
  final int _dim;
  final EncryptedDatabaseHelper _dbHelper;

  SherpaSpeakerIdentificationService({
    required String modelPath,
    int numThreads = 1,
    bool debug = false,
    String provider = 'cpu',
    EncryptedDatabaseHelper? dbHelper,
  })  : _dim = _initDim(modelPath, numThreads, debug, provider),
        _dbHelper = dbHelper ?? EncryptedDatabaseHelper() {
    _extractor = SpeakerEmbeddingExtractor(
      config: SpeakerEmbeddingExtractorConfig(
        model: modelPath,
        numThreads: numThreads,
        debug: debug,
        provider: provider,
      ),
    );
    _manager = SpeakerEmbeddingManager(_extractor.dim);
  }

  /// Call this after constructing the service to load all known speakers from DB.
  Future<void> init() async {
    final rows = await _dbHelper.getAllSpeakerEmbeddings();
    for (final row in rows) {
      final String speakerName = row['speaker_name'] as String;
      final List<int> embeddingBytes = row['embedding'] as List<int>;
      final Float32List embedding = _bytesToFloat32List(embeddingBytes);
      _manager.add(name: speakerName, embedding: embedding);
    }
  }

  static int _initDim(String modelPath, int numThreads, bool debug, String provider) {
    final extractor = SpeakerEmbeddingExtractor(
      config: SpeakerEmbeddingExtractorConfig(
        model: modelPath,
        numThreads: numThreads,
        debug: debug,
        provider: provider,
      ),
    );
    final dim = extractor.dim;
    extractor.free();
    return dim;
  }

  /// Registers a speaker with a given name and audio file.
  Future<bool> registerSpeaker(String speakerName, File audioFile) async {
    final embedding = await _extractEmbedding(audioFile);
    if (embedding == null) return false;
    final success = _manager.add(name: speakerName, embedding: embedding);
    if (success) {
      await _dbHelper.insertSpeakerEmbedding(speakerName, embedding.buffer.asUint8List());
    }
    return success;
  }

  /// Identifies the speaker from an audio file. Returns the speaker name or empty string if not found.
  Future<String> identifySpeaker(File audioFile, {double threshold = 0.7}) async {
    final embedding = await _extractEmbedding(audioFile);
    if (embedding == null) return '';
    return _manager.search(embedding: embedding, threshold: threshold);
  }

  /// Clears all registered speakers from the manager and database.
  Future<void> clearAllSpeakers() async {
    _manager.free();
    _manager = SpeakerEmbeddingManager(_dim);
    await _dbHelper.deleteAllSpeakerEmbeddings();
  }

  /// Helper: Extracts speaker embedding from an audio file.
  Future<Float32List?> _extractEmbedding(File audioFile) async {
    // This implementation assumes the file is a WAV file readable by readWave.
    // If your audio is not WAV, you need to convert it to PCMu 16-bit mono WAV first.
    try {
      final waveData = readWave(audioFile.path);
      if (waveData.samples.isEmpty || waveData.sampleRate == 0) {
        return null;
      }
      final stream = _extractor.createStream();
      try {
        stream.acceptWaveform(samples: waveData.samples, sampleRate: waveData.sampleRate);
        stream.inputFinished();
        // Optionally, check if extractor.isReady(stream) is true before compute
        return _extractor.compute(stream);
      } finally {
        stream.free();
      }
    } catch (e) {
      // Handle error, e.g., file not found, unsupported format, etc.
      return null;
    }
  }

  /// Removes a single speaker by name from both memory and database.
  Future<void> removeSpeaker(String speakerName) async {
    _manager.remove(speakerName);
    await _dbHelper.deleteSpeakerEmbedding(speakerName);
  }

  /// Helper: Convert bytes from DB to Float32List
  Float32List _bytesToFloat32List(List<int> bytes) {
    final buffer = Uint8List.fromList(bytes).buffer;
    return Float32List.view(buffer);
  }

  /// Call this to release resources when done.
  void dispose() {
    _extractor.free();
    _manager.free();
  }
}
