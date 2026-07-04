// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'dart:async';
import 'dart:convert';

import 'package:meta/meta.dart';
import 'package:saferyes/data/repositories/settings_store.dart';

/// A Flic 2 button's shareable setup details — the technical id and a friendly
/// location label ("Our bed", "Cabin"). No secrets; just enough for a partner's
/// phone to recognise / attempt to connect to the button at that bed.
@immutable
class FlicButtonRef {
  const FlicButtonRef({required this.uuid, this.label = ''});

  final String uuid;
  final String label;

  Map<String, Object?> toJson() => <String, Object?>{
    'uuid': uuid,
    'label': label,
  };

  static FlicButtonRef? fromJson(final Object? json) {
    if (json is Map && json['uuid'] is String) {
      return FlicButtonRef(
        uuid: json['uuid']! as String,
        label: json['label'] is String ? json['label']! as String : '',
      );
    }
    return null;
  }

  @override
  bool operator ==(final Object other) =>
      other is FlicButtonRef && other.uuid == uuid && other.label == label;

  @override
  int get hashCode => Object.hash(uuid, label);
}

/// Stores this device's own Flic buttons and the partner's (received over
/// couple-sync), so either phone knows the couple's full button set across both
/// bed locations. Persisted in the encrypted settings store; emits on change so
/// the sync handler broadcasts and the button service re-listens.
class FlicConfigRepository {
  FlicConfigRepository(this._store);

  final SettingsStore _store;
  static const String _keyMine = 'flic.buttons.mine';
  static const String _keyPartner = 'flic.buttons.partner';

  final StreamController<List<FlicButtonRef>> _mineChanges =
      StreamController<List<FlicButtonRef>>.broadcast();

  /// Emits this device's own button list whenever it changes (for the sync
  /// handler to broadcast to the partner).
  Stream<List<FlicButtonRef>> get myButtonChanges => _mineChanges.stream;

  Future<List<FlicButtonRef>> myButtons() => _read(_keyMine);
  Future<List<FlicButtonRef>> partnerButtons() => _read(_keyPartner);

  /// Every button known to this phone — its own plus the partner's, de-duped by
  /// uuid — i.e. the couple's buttons across both beds.
  Future<List<FlicButtonRef>> allButtons() async {
    final Map<String, FlicButtonRef> byUuid = <String, FlicButtonRef>{};
    for (final FlicButtonRef b in await myButtons()) {
      byUuid[b.uuid] = b;
    }
    for (final FlicButtonRef b in await partnerButtons()) {
      byUuid.putIfAbsent(b.uuid, () => b);
    }
    return byUuid.values.toList();
  }

  /// Records a button this device paired, and notifies listeners (so it syncs).
  Future<void> addMyButton(final FlicButtonRef button) async {
    final List<FlicButtonRef> mine = await myButtons();
    if (mine.any((final FlicButtonRef b) => b.uuid == button.uuid)) {
      return;
    }
    final List<FlicButtonRef> next = <FlicButtonRef>[...mine, button];
    await _write(_keyMine, next);
    _mineChanges.add(next);
  }

  /// Replaces the partner's known buttons (from an inbound sync payload).
  Future<void> setPartnerButtons(final List<FlicButtonRef> buttons) =>
      _write(_keyPartner, buttons);

  Future<void> _write(final String key, final List<FlicButtonRef> buttons) =>
      _store.setString(
        key,
        jsonEncode(<Object?>[
          for (final FlicButtonRef b in buttons) b.toJson(),
        ]),
      );

  Future<List<FlicButtonRef>> _read(final String key) async {
    final String? raw = await _store.getString(key);
    if (raw == null || raw.isEmpty) {
      return const <FlicButtonRef>[];
    }
    try {
      final Object? decoded = jsonDecode(raw);
      if (decoded is List) {
        return <FlicButtonRef>[
          for (final Object? e in decoded)
            if (FlicButtonRef.fromJson(e) case final FlicButtonRef b) b,
        ];
      }
    } on FormatException {
      // Corrupt value — treat as empty.
    }
    return const <FlicButtonRef>[];
  }

  Future<void> dispose() => _mineChanges.close();
}
