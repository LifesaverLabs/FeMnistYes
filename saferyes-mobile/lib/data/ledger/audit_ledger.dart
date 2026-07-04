// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:meta/meta.dart';

import 'package:saferyes/core/util/clock.dart';
import 'package:saferyes/data/ledger/ledger_signature.dart';

/// Every important step the app records. The ledger is append-only,
/// hash-chained, and device-key-signed so records are tamper-evident and
/// verifiable offline (see docs/ARCHITECTURE.md rule 6).
enum AuditEventType {
  consentSigned,
  consentPrepped,
  consentFreshReSign,
  sessionStarted,
  sessionEnded,
  safewordGreen,
  safewordYellow,
  safewordRed,
  safewordBlockedLift,
  morningAfterLogged,
  bondCertified,
  bondSevered,
  bondJournaled,
  stiTopicSealed,
  groundRulesChanged,
  groundRulesConfirmed,
  birthControlSaved,
  closenessSignalSent,
  partnerPaired,
  partnerUnlinked,
  soloAgeAttested,
  journalNoteEdited,
  journalNoteDeleted,
  journalBulkDeleted,
  clipSealed,
  clipAccessCovenantAgreed,
  clipAccessed,
  clipDeleteRequested,
  clipDeleted,
  sosRaised,
  sosStoodDown,
  safetyTimerAlerted,
  safetyTimerCleared,
  drillCompleted,
  biometricGatePassed,
  accountDeleted,
  syncApplied,
  healthDataConsentGranted,
  healthDataConsentWithdrawn,
  healthDataRead,
  healthDataDeleted,
}

/// A single tamper-evident ledger record.
@immutable
class AuditRecord {
  const AuditRecord({
    required this.seq,
    required this.timestampUtc,
    required this.type,
    required this.payload,
    required this.prevHash,
    required this.hash,
    required this.signature,
  });

  factory AuditRecord.fromJson(final Map<String, Object?> json) => AuditRecord(
        seq: json['seq']! as int,
        timestampUtc: DateTime.parse(json['ts']! as String),
        type: AuditEventType.values.byName(json['type']! as String),
        payload: (json['payload']! as Map).cast<String, Object?>(),
        prevHash: json['prevHash']! as String,
        hash: json['hash']! as String,
        signature: json['signature']! as String,
      );

  final int seq;
  final DateTime timestampUtc;
  final AuditEventType type;

  /// Structured event details. Keep it minimal and non-sensitive where
  /// possible; the DB layer encrypts everything at rest anyway.
  final Map<String, Object?> payload;

  /// Hex SHA-256 of the previous record ([AuditLedger.genesisHash] for seq 0).
  final String prevHash;

  /// Hex SHA-256 over this record's canonical encoding.
  final String hash;

  /// Signature over [hash] from the device key (empty if signer unavailable).
  final String signature;

  Map<String, Object?> toJson() => {
        'seq': seq,
        'ts': timestampUtc.toIso8601String(),
        'type': type.name,
        'payload': payload,
        'prevHash': prevHash,
        'hash': hash,
        'signature': signature,
      };
}

/// Signs ledger hashes with a device-held key. The production implementation
/// uses a Secure Enclave / StrongBox key via `biometric_signature`; tests and
/// headless contexts use [NullSigner].
abstract class LedgerSigner {
  Future<String> sign(final String hashHex);

  /// Public key (or identifier) that verifiers can use offline.
  Future<String> publicKey();
}

class NullSigner implements LedgerSigner {
  const NullSigner();

  @override
  Future<String> sign(final String hashHex) async => '';

  @override
  Future<String> publicKey() async => '';
}

/// Persistence for ledger records. Drift implementation lives in
/// data/db; tests use [InMemoryLedgerStore].
abstract class LedgerStore {
  Future<void> append(final AuditRecord record);
  Future<AuditRecord?> last();
  Future<List<AuditRecord>> all();
}

class InMemoryLedgerStore implements LedgerStore {
  final List<AuditRecord> _records = [];

  @override
  Future<void> append(final AuditRecord record) async => _records.add(record);

  @override
  Future<AuditRecord?> last() async =>
      _records.isEmpty ? null : _records.last;

  @override
  Future<List<AuditRecord>> all() async => List.unmodifiable(_records);
}

/// Result of verifying the chain: [ok] when every link and hash checks out;
/// otherwise [firstBadSeq] identifies the earliest corrupted record.
@immutable
class LedgerVerification {
  const LedgerVerification.ok({required this.length})
      : ok = true,
        firstBadSeq = null;

  const LedgerVerification.bad({required this.length, required this.firstBadSeq})
      : ok = false;

  final bool ok;
  final int length;
  final int? firstBadSeq;
}

/// Append-only hash-chained audit ledger.
///
/// Each record's [AuditRecord.hash] covers (seq, timestamp, type, payload,
/// prevHash) in a canonical JSON encoding, and chains to the previous
/// record's hash — so any retroactive edit, deletion, or reordering is
/// detectable by [verify]. Records are additionally signed by the device key
/// so a whole-chain rewrite by something that isn't this device also fails
/// verification against the exported public key.
class AuditLedger {
  AuditLedger({
    required final LedgerStore store,
    final LedgerSigner signer = const NullSigner(),
    final Clock clock = const SystemClock(),
  })  : _store = store,
        _signer = signer,
        _clock = clock;

  final LedgerStore _store;
  final LedgerSigner _signer;
  final Clock _clock;

  static const String genesisHash =
      '0000000000000000000000000000000000000000000000000000000000000000';

  /// Canonical encoding kept stable forever — verification depends on it.
  @visibleForTesting
  static String canonical({
    required final int seq,
    required final DateTime timestampUtc,
    required final AuditEventType type,
    required final Map<String, Object?> payload,
    required final String prevHash,
  }) {
    final Map<String, Object?> sortedPayload = Map.fromEntries(
      payload.entries.toList()..sort((final a, final b) => a.key.compareTo(b.key)),
    );
    return jsonEncode({
      'seq': seq,
      'ts': timestampUtc.toIso8601String(),
      'type': type.name,
      'payload': sortedPayload,
      'prevHash': prevHash,
    });
  }

  static String _sha256Hex(final String input) =>
      sha256.convert(utf8.encode(input)).toString();

  /// Appends a new signed record and returns it.
  Future<AuditRecord> record(
    final AuditEventType type, [
    final Map<String, Object?> payload = const {},
  ]) async {
    final AuditRecord? prev = await _store.last();
    final int seq = (prev?.seq ?? -1) + 1;
    final String prevHash = prev?.hash ?? genesisHash;
    final DateTime ts = _clock.now().toUtc();
    final String hash = _sha256Hex(canonical(
      seq: seq,
      timestampUtc: ts,
      type: type,
      payload: payload,
      prevHash: prevHash,
    ));
    final String signature = await _signer.sign(hash);
    final AuditRecord rec = AuditRecord(
      seq: seq,
      timestampUtc: ts,
      type: type,
      payload: payload,
      prevHash: prevHash,
      hash: hash,
      signature: signature,
    );
    await _store.append(rec);
    return rec;
  }

  /// Recomputes every hash and link in the chain.
  Future<LedgerVerification> verify() async {
    final List<AuditRecord> records = await _store.all();
    String expectedPrev = genesisHash;
    for (int i = 0; i < records.length; i++) {
      final AuditRecord r = records[i];
      final String recomputed = _sha256Hex(canonical(
        seq: r.seq,
        timestampUtc: r.timestampUtc,
        type: r.type,
        payload: r.payload,
        prevHash: r.prevHash,
      ));
      final bool bad =
          r.seq != i || r.prevHash != expectedPrev || recomputed != r.hash;
      if (bad) {
        return LedgerVerification.bad(length: records.length, firstBadSeq: i);
      }
      expectedPrev = r.hash;
    }
    return LedgerVerification.ok(length: records.length);
  }

  /// Verifies each record's device signature over its hash against this
  /// device's public key — the authorship attestation that complements [verify]
  /// (which checks the hash chain). Returns false if the ledger is unsigned
  /// (empty public key, e.g. [NullSigner]) or any record's signature fails, so
  /// a chain rewritten by something that isn't this device's key is detectable.
  Future<bool> verifySignatures() async {
    final String pub = await _signer.publicKey();
    if (pub.isEmpty) {
      return false;
    }
    for (final AuditRecord r in await _store.all()) {
      if (!LedgerSignatureVerifier.verify(
        message: r.hash,
        signatureBase64: r.signature,
        publicKeyBase64: pub,
      )) {
        return false;
      }
    }
    return true;
  }

  /// Exports the whole chain as JSON for external verification.
  Future<String> export() async {
    final List<AuditRecord> records = await _store.all();
    return jsonEncode({
      'publicKey': await _signer.publicKey(),
      'records': [for (final r in records) r.toJson()],
    });
  }
}
