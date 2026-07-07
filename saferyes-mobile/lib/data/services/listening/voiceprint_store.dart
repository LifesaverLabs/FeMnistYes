// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:saferyes/data/services/listening/speaker_discriminator.dart';
import 'package:saferyes/domain/common.dart';

/// Supplies the directory voiceprints persist in. Production uses the
/// app-support directory; tests inject a temp dir so no platform channel
/// is needed.
typedef DirectoryProvider = Future<Directory> Function();

/// On-device JSON persistence for enrolled voiceprints. Embeddings never
/// leave the device — this file lives in the app-support directory (not
/// user-visible documents, not backed-up caches).
class VoiceprintStore {
  VoiceprintStore({final DirectoryProvider? directoryProvider})
    : _directoryProvider = directoryProvider ?? getApplicationSupportDirectory;

  static const String _fileName = 'voiceprints.json';

  final DirectoryProvider _directoryProvider;

  // Lives as long as the app (stores are composition-root singletons).
  // ignore: close_sinks
  final StreamController<void> _changes = StreamController<void>.broadcast();

  /// Fires after every mutation ([save] / [remove] / [clear]) — the
  /// voiceprint couple-sync handler listens here to mirror this device's
  /// own print to the partner's phone.
  Stream<void> get changes => _changes.stream;

  /// All enrolled voiceprints (at most one per [Speaker]). Missing or
  /// unreadable storage loads as empty rather than crashing the session.
  Future<List<Voiceprint>> load() async {
    try {
      final file = await _file();
      if (!file.existsSync()) {
        return [];
      }
      final decoded = json.decode(await file.readAsString()) as List<dynamic>;
      return decoded
          .map((final v) => Voiceprint.fromJson(v as Map<String, dynamic>))
          .toList();
    } catch (e) {
      // Generic catch on purpose: a corrupt file can throw TypeError from
      // the casts, and an unreadable store must never crash a session.
      debugPrint('[VoiceprintStore] Failed to load voiceprints: $e');
      return [];
    }
  }

  /// Saves [voiceprint], replacing any existing print for the same
  /// speaker.
  Future<void> save(final Voiceprint voiceprint) async {
    final existing = await load();
    final updated = [
      ...existing.where((final v) => v.speaker != voiceprint.speaker),
      voiceprint,
    ];
    final file = await _file();
    await file.writeAsString(
      json.encode(updated.map((final v) => v.toJson()).toList()),
    );
    _changes.add(null);
  }

  /// Removes the voiceprint for [speaker], if any.
  Future<void> remove(final Speaker speaker) async {
    final existing = await load();
    final updated = existing.where((final v) => v.speaker != speaker).toList();
    final file = await _file();
    await file.writeAsString(
      json.encode(updated.map((final v) => v.toJson()).toList()),
    );
    _changes.add(null);
  }

  /// Deletes all enrolled voiceprints.
  Future<void> clear() async {
    final file = await _file();
    if (file.existsSync()) {
      await file.delete();
    }
    _changes.add(null);
  }

  Future<File> _file() async {
    final dir = await _directoryProvider();
    if (!dir.existsSync()) {
      await dir.create(recursive: true);
    }
    return File(p.join(dir.path, _fileName));
  }
}
