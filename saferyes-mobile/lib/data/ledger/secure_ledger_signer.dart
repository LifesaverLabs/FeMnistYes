// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'package:flutter/services.dart';

import 'package:saferyes/data/ledger/audit_ledger.dart';

/// A [LedgerSigner] backed by the platform's hardware-isolated key store — an
/// iOS **Secure Enclave** key and an Android **Keystore** key (StrongBox when
/// the device has it, otherwise the TEE). The EC P-256 private key is generated
/// once and never leaves secure hardware; each ledger hash is signed there, and
/// the matching X9.62 public key is exported so an exported ledger verifies
/// offline (see `LedgerSignatureVerifier`).
///
/// Signatures are DER-encoded ECDSA over `SHA-256(hashHex)` — the standard
/// output of both platforms. If the platform channel is unavailable (a context
/// with no plugin, or a platform without the native side), signing fails soft
/// (empty string) so the ledger still records the hash chain rather than
/// crashing: the chain stays tamper-evident; only the device-signature
/// attestation is absent.
class SecureLedgerSigner implements LedgerSigner {
  const SecureLedgerSigner();

  static const MethodChannel _channel = MethodChannel(
    'app.saferyes/ledger_signer',
  );

  @override
  Future<String> sign(final String hashHex) async {
    try {
      final String? signature = await _channel.invokeMethod<String>(
        'sign',
        <String, Object?>{'message': hashHex},
      );
      return signature ?? '';
    } on PlatformException {
      return '';
    } on MissingPluginException {
      return '';
    }
  }

  @override
  Future<String> publicKey() async {
    try {
      final String? key = await _channel.invokeMethod<String>('publicKey');
      return key ?? '';
    } on PlatformException {
      return '';
    } on MissingPluginException {
      return '';
    }
  }
}
