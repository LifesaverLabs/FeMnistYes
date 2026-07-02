// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

// Dart imports:
import 'dart:convert';

/// Typed messages exchanged between paired partners over the sealed
/// channel. Everything still travels as an opaque encrypted string; this
/// layer only structures the plaintext.
enum PartnerMessageType {
  /// On connect: my proximity opt-in + current green status.
  statusSync('status_sync'),

  /// Scanner → peer: computed closeness zone (on change + heartbeat).
  proximityZone('proximity_zone'),

  /// Effective proceptivity status changed.
  greenStatus('green_status'),

  /// A proximity/cloud opt-in toggle changed while connected.
  optInState('opt_in_state'),

  /// Ambient role negotiation (platform-assigned roles).
  roleSelect('role_select'),

  /// My experience division (APP-307), shared on pairing and on change.
  divisionSync('division_sync'),

  /// Bump pairing (APP-308): advertiser → scanner, the pairing payload
  /// (the same data the QR displays) plus the sender's bump timestamp.
  bumpHello('bump_hello'),

  /// Cheating-aware unpair (APP-308): "this pairing has ended", sent
  /// best-effort before teardown so the former partner hears it from us.
  unpairNotice('unpair_notice'),

  /// Post-pairing honesty exchange (APP-308): my last unpair timestamp
  /// (or null), so a new partner can see a disconnection within 7 days.
  pairDisclosure('pair_disclosure'),

  /// Forward compatibility: a type (or envelope version) this build does
  /// not understand. Ignored by the router.
  unknown('unknown');

  const PartnerMessageType(this.wire);

  /// The value carried in the envelope's `type` field.
  final String wire;

  static PartnerMessageType fromWire(final String wire) =>
      PartnerMessageType.values.firstWhere(
        (final t) => t.wire == wire && t != PartnerMessageType.unknown,
        orElse: () => PartnerMessageType.unknown,
      );
}

/// A decoded partner message.
class PartnerMessage {
  const PartnerMessage({
    required this.type,
    required this.rawType,
    required this.timestamp,
    required this.seq,
    required this.payload,
  });

  final PartnerMessageType type;

  /// The wire type string, preserved for unknown types.
  final String rawType;
  final DateTime timestamp;
  final int seq;
  final Map<String, dynamic> payload;
}

/// Encodes/decodes the JSON envelope `{env, type, ts, seq, payload}`.
///
/// Anything that is not a well-formed envelope decodes to null and is
/// treated as legacy free text — the original pairing demo messaging keeps
/// working unchanged.
class PartnerMessageCodec {
  PartnerMessageCodec._();

  /// Current envelope version. Messages from NEWER versions decode as
  /// [PartnerMessageType.unknown] rather than failing.
  static const int envelopeVersion = 1;

  static String encode({
    required final PartnerMessageType type,
    required final Map<String, dynamic> payload,
    required final DateTime timestamp,
    required final int seq,
  }) => jsonEncode({
    'env': envelopeVersion,
    'type': type.wire,
    'ts': timestamp.millisecondsSinceEpoch,
    'seq': seq,
    'payload': payload,
  });

  /// Returns the decoded message, or null when [text] is not an envelope.
  static PartnerMessage? decode(final String text) {
    final Object? parsed;
    try {
      parsed = jsonDecode(text);
    } on FormatException {
      return null;
    }
    if (parsed is! Map<String, dynamic>) {
      return null;
    }
    final env = parsed['env'];
    final rawType = parsed['type'];
    final ts = parsed['ts'];
    if (env is! int || rawType is! String || ts is! int) {
      return null;
    }
    final payload = parsed['payload'];
    return PartnerMessage(
      type: env == envelopeVersion
          ? PartnerMessageType.fromWire(rawType)
          : PartnerMessageType.unknown,
      rawType: rawType,
      timestamp: DateTime.fromMillisecondsSinceEpoch(ts),
      seq: parsed['seq'] is int ? parsed['seq'] as int : 0,
      payload: payload is Map<String, dynamic>
          ? payload
          : const <String, dynamic>{},
    );
  }
}
