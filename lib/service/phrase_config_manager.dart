// Copyright © 2026 Healthy Consent, Public Benefit Corp. All rights reserved.

// Dart imports:
import 'dart:async';
import 'dart:convert';
import 'dart:io';

// Flutter imports:
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

// Package imports:
import 'package:path_provider/path_provider.dart';

/// Represents a single phrase configuration entry
class PhraseEntry {
  PhraseEntry({
    required this.phrase,
    required this.variations,
    required this.action,
    required this.confidenceThreshold,
    this.regexPattern,
  });

  factory PhraseEntry.fromJson(final Map<String, dynamic> json) => PhraseEntry(
    phrase: json['phrase'] as String,
    regexPattern: json['regexPattern'] as String?,
    variations: List<String>.from(
      (json['variations'] ?? <dynamic>[]) as List<dynamic>,
    ),
    action: json['action'] as String,
    confidenceThreshold: ((json['confidence'] ?? 0.8) as num).toDouble(),
  );
  final String phrase;
  final String? regexPattern;
  final List<String> variations;
  final String action;
  final double confidenceThreshold;

  Map<String, dynamic> toJson() => {
    'phrase': phrase,
    'regexPattern': regexPattern,
    'variations': variations,
    'action': action,
    'confidence': confidenceThreshold,
  };
}

/// Represents the complete phrase configuration
class PhraseConfig {
  PhraseConfig({
    required this.phrases,
    required this.caseSensitive,
    required this.allowPartialMatches,
  });

  factory PhraseConfig.fromJson(final Map<String, dynamic> json) =>
      PhraseConfig(
        phrases: (json['phrases'] as List)
            .map((final p) => PhraseEntry.fromJson(p as Map<String, dynamic>))
            .toList(),
        caseSensitive: (json['caseSensitive'] ?? false) as bool,
        allowPartialMatches: (json['allowPartialMatches'] ?? false) as bool,
      );
  final List<PhraseEntry> phrases;
  final bool caseSensitive;
  final bool allowPartialMatches;

  Map<String, dynamic> toJson() => {
    'phrases': phrases.map((final p) => p.toJson()).toList(),
    'caseSensitive': caseSensitive,
    'allowPartialMatches': allowPartialMatches,
  };
}

/// Manages dynamic phrase configuration with hot-reload capability
class PhraseConfigManager {
  static const String defaultConfigPath = 'assets/phrases/default_phrases.json';
  static const String configFileName = 'phrases_config.json';

  File? _configFile;
  PhraseConfig? _config;
  final _configChangeController = StreamController<PhraseConfig>.broadcast();
  StreamSubscription<FileSystemEvent>? _fileWatcher;

  PhraseConfig? get config => _config;
  Stream<PhraseConfig> get configChanges => _configChangeController.stream;

  /// Initialize the configuration manager
  Future<void> initialize() async {
    try {
      // Get the app documents directory
      final docsDir = await getApplicationDocumentsDirectory();
      _configFile = File('${docsDir.path}/$configFileName');

      // Always sync user config with latest assets file to ensure up-to-date phrases
      debugPrint(
        '[PhraseConfigManager] Syncing user config with latest assets...',
      );
      final defaultConfig = await rootBundle.loadString(defaultConfigPath);
      await _configFile!.writeAsString(defaultConfig);
      debugPrint(
        '[PhraseConfigManager] User config updated from assets: ${_configFile!.path}',
      );

      // Load the configuration
      await loadConfig();

      // Set up file watching for hot-reload
      _watchConfigFile();
    } catch (e) {
      debugPrint('[PhraseConfigManager] Failed to initialize: $e');
      // Load default config from assets as fallback
      await _loadDefaultConfig();
    }
  }

  /// Load configuration from file
  Future<void> loadConfig() async {
    if (_configFile == null || !_configFile!.existsSync()) {
      await _loadDefaultConfig();
      return;
    }

    try {
      final configJson = await _configFile!.readAsString();
      final jsonData = json.decode(configJson) as Map<String, dynamic>;
      _config = PhraseConfig.fromJson(jsonData);
      _configChangeController.add(_config!);
      debugPrint('[PhraseConfigManager] Config loaded successfully');
    } catch (e) {
      debugPrint('[PhraseConfigManager] Failed to load config: $e');
      await _loadDefaultConfig();
    }
  }

  /// Load default configuration from assets
  Future<void> _loadDefaultConfig() async {
    try {
      final defaultConfig = await rootBundle.loadString(defaultConfigPath);
      final jsonData = json.decode(defaultConfig) as Map<String, dynamic>;
      _config = PhraseConfig.fromJson(jsonData);
      _configChangeController.add(_config!);
      debugPrint('[PhraseConfigManager] Default config loaded');
    } catch (e) {
      debugPrint('[PhraseConfigManager] Failed to load default config: $e');
      // Create minimal config as last resort
      _config = PhraseConfig(
        phrases: [],
        caseSensitive: false,
        allowPartialMatches: false,
      );
    }
  }

  /// Update configuration
  Future<void> updateConfig(final PhraseConfig newConfig) async {
    if (_configFile == null) {
      throw Exception('Configuration manager not initialized');
    }

    try {
      final jsonString = const JsonEncoder.withIndent(
        '  ',
      ).convert(newConfig.toJson());
      await _configFile!.writeAsString(jsonString);
      _config = newConfig;
      _configChangeController.add(_config!);
      debugPrint('[PhraseConfigManager] Config updated successfully');
    } catch (e) {
      debugPrint('[PhraseConfigManager] Failed to update config: $e');
      rethrow;
    }
  }

  /// Add a new phrase to the configuration
  Future<void> addPhrase(final PhraseEntry phrase) async {
    if (_config == null) {
      throw Exception('Configuration not loaded');
    }

    final updatedPhrases = List<PhraseEntry>.from(_config!.phrases)
      ..add(phrase);
    final newConfig = PhraseConfig(
      phrases: updatedPhrases,
      caseSensitive: _config!.caseSensitive,
      allowPartialMatches: _config!.allowPartialMatches,
    );

    await updateConfig(newConfig);
  }

  /// Remove a phrase from the configuration
  Future<void> removePhrase(final String phrase) async {
    if (_config == null) {
      throw Exception('Configuration not loaded');
    }

    final updatedPhrases = _config!.phrases
        .where((final p) => p.phrase != phrase)
        .toList();

    final newConfig = PhraseConfig(
      phrases: updatedPhrases,
      caseSensitive: _config!.caseSensitive,
      allowPartialMatches: _config!.allowPartialMatches,
    );

    await updateConfig(newConfig);
  }

  /// Watch configuration file for changes
  void _watchConfigFile() {
    if (_configFile == null) {
      return;
    }

    try {
      _fileWatcher = _configFile!.parent.watch().listen((
        final FileSystemEvent event,
      ) {
        if (event.path == _configFile!.path &&
            event.type == FileSystemEvent.modify) {
          debugPrint('[PhraseConfigManager] Config file changed, reloading...');
          loadConfig();
        }
      });
    } catch (e) {
      debugPrint('[PhraseConfigManager] Failed to set up file watcher: $e');
    }
  }

  /// Clean up resources
  void dispose() {
    _fileWatcher?.cancel();
    _configChangeController.close();
  }
}
