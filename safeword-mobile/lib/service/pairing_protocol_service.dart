// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

// Dart imports:
import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

// Project imports:
import 'package:safeword/service/ecdh_key_service.dart';
import 'package:safeword/service/pairing_crypto_service.dart';

/// Which side of the pairing ceremony this party plays.
enum PairingRole {
  /// Displays the QR code and advertises over BLE (GATT peripheral).
  advertiser,

  /// Scans the QR code and connects over BLE (GATT central).
  scanner,
}

/// Handshake state machine states.
enum PairingProtocolState {
  /// Initial state before the QR step.
  idle,

  /// Advertiser: QR created, waiting for a `pair_request`.
  awaitingRequest,

  /// Advertiser: `pair_confirm` sent, waiting for `pair_complete`.
  awaitingComplete,

  /// Scanner: `pair_request` sent, waiting for `pair_confirm`.
  awaitingConfirm,

  /// Mutually authenticated session key established.
  paired,

  /// Handshake failed; see [PairingProtocolService.failureCode].
  failed,
}

/// Thrown on protocol misuse or when an out-of-band payload is invalid.
class PairingProtocolException implements Exception {
  PairingProtocolException(this.code, this.message);

  /// Machine-readable code: `bad_version`, `stale`, `bad_payload`,
  /// `not_paired`, or `bad_state`.
  final String code;
  final String message;

  @override
  String toString() => 'PairingProtocolException($code): $message';
}

/// Outcome of feeding one received message into the protocol.
class PairingProtocolResult {
  PairingProtocolResult({required this.state, this.reply, this.dataMessage});

  /// Bytes to send back to the peer, if the protocol requires a response.
  final Uint8List? reply;

  /// Decrypted application data, when the message was a `data` message.
  final String? dataMessage;

  /// Protocol state after processing the message.
  final PairingProtocolState state;
}

/// Pure-Dart implementation of the QR-authenticated pairing handshake.
///
/// The QR code is the trusted out-of-band channel: it carries the
/// advertiser's ephemeral X25519 public key and a random 16-byte pairing
/// token. The token keys an HMAC over both public keys, so only a scanner
/// that actually saw the QR can produce a valid `pair_request`, and a
/// man-in-the-middle cannot substitute keys. Session keys are derived with
/// HKDF-SHA256 bound to the full handshake transcript, and both sides prove
/// key possession with confirmation MACs before the session is trusted.
///
/// This class has no Flutter or BLE dependencies; transport and UI layers
/// move its messages and render its states.
class PairingProtocolService {
  PairingProtocolService.advertiser({
    final DateTime Function()? clock,
    final Random? random,
    final EcdhKeyService? keyService,
  }) : this._(PairingRole.advertiser, clock, random, keyService);

  PairingProtocolService.scanner({
    final DateTime Function()? clock,
    final Random? random,
    final EcdhKeyService? keyService,
  }) : this._(PairingRole.scanner, clock, random, keyService);

  PairingProtocolService._(
    this.role,
    final DateTime Function()? clock,
    final Random? random,
    final EcdhKeyService? keyService,
  ) : _clock = clock ?? DateTime.now,
      _random = random ?? Random.secure(),
      _keyService = keyService ?? EcdhKeyService();

  static const int protocolVersion = 1;
  static const Duration freshnessWindow = Duration(minutes: 2);
  static const String _hkdfInfoPrefix = 'safeword-pairing-v1';
  static const String _sasInfo = 'safeword/bump-sas';

  /// Derives the 6-digit short-authentication-string (SAS) code both
  /// phones display after a bump handshake (APP-308 FR-3.5).
  ///
  /// Bump pairing delivers the pairing payload in-band instead of via the
  /// out-of-band QR, so a man-in-the-middle could sit in the ceremony —
  /// but an attacker necessarily holds a *different* session key with each
  /// victim, so the two screens disagree and the couple declines. Same
  /// protection class as Bluetooth Numeric Comparison.
  static Future<String> deriveSasCode(final List<int> sessionKey) async {
    final bytes = await PairingCryptoService.hkdfSha256(
      ikm: sessionKey,
      salt: const [],
      info: utf8.encode(_sasInfo),
      length: 4,
    );
    final value =
        (bytes[0] << 24) | (bytes[1] << 16) | (bytes[2] << 8) | bytes[3];
    return (value % 1000000).toString().padLeft(6, '0');
  }

  final PairingRole role;
  final DateTime Function() _clock;
  final Random _random;
  final EcdhKeyService _keyService;

  PairingProtocolState _state = PairingProtocolState.idle;
  String? _failureCode;

  Uint8List? _token;
  int? _qrTimestampMs;
  late String _qrJson;
  late String _pairRequestJson;
  String? _peerPublicKeyBase64;
  String? _ownPublicKeyBase64;
  bool _keyPairReady = false;
  bool _tokenConsumed = false;

  late Uint8List _transcriptHash;
  List<int>? _sessionKey;
  late List<int> _confirmKey;

  /// Current handshake state.
  PairingProtocolState get state => _state;

  /// Error code when [state] is [PairingProtocolState.failed].
  String? get failureCode => _failureCode;

  /// 32-byte session key, available once key derivation has completed.
  List<int>? get sessionKey =>
      _sessionKey == null ? null : List.unmodifiable(_sessionKey!);

  /// Base64 public key of the peer, available after the QR / `pair_request`
  /// step. Persisted by the caller for audit purposes.
  String? get peerPublicKeyBase64 => _peerPublicKeyBase64;

  /// Advertiser: generates the ephemeral keypair and pairing token, returning
  /// the JSON string to render as a QR code.
  Future<String> createQrPayload() async {
    _requireRole(PairingRole.advertiser, 'createQrPayload');
    await _ensureKeyPair();

    _token = PairingCryptoService.generateToken(random: _random);
    _qrTimestampMs = _clock().millisecondsSinceEpoch;
    _qrJson = jsonEncode({
      'v': protocolVersion,
      't': base64UrlEncode(_token!),
      'pk': _ownPublicKeyBase64,
      'ts': _qrTimestampMs,
    });
    _tokenConsumed = false;
    _state = PairingProtocolState.awaitingRequest;
    return _qrJson;
  }

  /// Scanner: ingests the scanned QR payload.
  ///
  /// Throws [PairingProtocolException] with code `bad_payload`,
  /// `bad_version`, or `stale` when the QR cannot be used.
  Future<void> handleQrPayload(final String qrJson) async {
    _requireRole(PairingRole.scanner, 'handleQrPayload');

    final Map<String, dynamic> parsed;
    try {
      final decoded = jsonDecode(qrJson);
      if (decoded is! Map<String, dynamic>) {
        throw const FormatException('not a JSON object');
      }
      parsed = decoded;
    } on FormatException catch (e) {
      throw PairingProtocolException('bad_payload', 'Unreadable QR: $e');
    }

    if (parsed['v'] != protocolVersion) {
      throw PairingProtocolException(
        'bad_version',
        'Unsupported QR version: ${parsed['v']}',
      );
    }
    final tokenB64 = parsed['t'];
    final publicKey = parsed['pk'];
    final timestampMs = parsed['ts'];
    if (tokenB64 is! String || publicKey is! String || timestampMs is! int) {
      throw PairingProtocolException('bad_payload', 'QR fields missing');
    }
    if (!_isFresh(timestampMs)) {
      throw PairingProtocolException('stale', 'QR code has expired');
    }

    _token = base64Url.decode(tokenB64);
    _peerPublicKeyBase64 = publicKey;
    _qrTimestampMs = timestampMs;
    _qrJson = qrJson;
    await _ensureKeyPair();
  }

  /// Scanner: builds the `pair_request` message and derives the session keys.
  ///
  /// May be called again (e.g. for the next scan candidate) until a
  /// `pair_confirm` has been accepted.
  Future<Uint8List> createPairRequest() async {
    _requireRole(PairingRole.scanner, 'createPairRequest');
    if (_token == null || _peerPublicKeyBase64 == null) {
      throw PairingProtocolException(
        'bad_state',
        'handleQrPayload must succeed before createPairRequest',
      );
    }

    final mac = _pairRequestMac(
      scannerPublicKeyBase64: _ownPublicKeyBase64!,
      advertiserPublicKeyBase64: _peerPublicKeyBase64!,
    );
    _pairRequestJson = jsonEncode({
      'v': protocolVersion,
      'type': 'pair_request',
      'pk': _ownPublicKeyBase64,
      'mac': base64Encode(mac),
    });

    await _deriveSessionKeys(remotePublicKeyBase64: _peerPublicKeyBase64!);
    _failureCode = null;
    _state = PairingProtocolState.awaitingConfirm;
    return Uint8List.fromList(utf8.encode(_pairRequestJson));
  }

  /// Restores a previously persisted session key, skipping the handshake.
  void restoreSession(final List<int> sessionKey) {
    _sessionKey = List<int>.from(sessionKey);
    _state = PairingProtocolState.paired;
  }

  /// Encrypts application data for the paired peer.
  Future<Uint8List> sealData(final String plaintext) async {
    if (_state != PairingProtocolState.paired || _sessionKey == null) {
      throw PairingProtocolException('not_paired', 'No paired session');
    }
    final sealed = await PairingCryptoService.aesGcmSeal(
      key: _sessionKey!,
      plaintext: utf8.encode(plaintext),
    );
    final nonce = sealed.sublist(0, PairingCryptoService.aesGcmNonceLength);
    final cipherAndTag = sealed.sublist(PairingCryptoService.aesGcmNonceLength);
    return Uint8List.fromList(
      utf8.encode(
        jsonEncode({
          'v': protocolVersion,
          'type': 'data',
          'n': base64Encode(nonce),
          'c': base64Encode(cipherAndTag),
        }),
      ),
    );
  }

  /// Processes one received protocol message and returns the reply to send
  /// (if any) plus any decrypted application data.
  ///
  /// Unknown, malformed, duplicate, or out-of-order messages are ignored.
  Future<PairingProtocolResult> onMessageReceived(
    final List<int> messageBytes,
  ) async {
    final Map<String, dynamic> message;
    try {
      final decoded = jsonDecode(utf8.decode(messageBytes));
      if (decoded is! Map<String, dynamic>) {
        return _noReply();
      }
      message = decoded;
    } on FormatException {
      return _noReply();
    }

    final type = message['type'];
    if (type is! String) {
      return _noReply();
    }

    switch (type) {
      case 'pair_request':
        return _handlePairRequest(message, messageBytes);
      case 'pair_confirm':
        return _handlePairConfirm(message);
      case 'pair_complete':
        return _handlePairComplete(message);
      case 'pair_error':
        return _handlePairError(message);
      case 'data':
        return _handleData(message);
      default:
        return _noReply();
    }
  }

  // ─── Message handlers ───────────────────────────────────────────────────

  Future<PairingProtocolResult> _handlePairRequest(
    final Map<String, dynamic> message,
    final List<int> rawBytes,
  ) async {
    if (role != PairingRole.advertiser) {
      return _noReply();
    }
    if (_tokenConsumed) {
      // The token is single-use: once a pairing succeeded, any further
      // pair_request (replay or a second scanner) is rejected outright.
      return _errorReply('bad_token');
    }
    if (_state != PairingProtocolState.awaitingRequest &&
        _state != PairingProtocolState.awaitingComplete) {
      return _noReply();
    }
    // awaitingComplete is re-entrant on purpose: a partner whose link
    // dropped after pair_confirm (slow first GATT connect, scan timeout)
    // retries against the same displayed QR. The token stays single-use —
    // it is consumed only when a pair_complete verifies — and every
    // request re-proves possession of the QR token via the MAC below.
    if (message['v'] != protocolVersion) {
      return _errorReply('bad_version');
    }
    if (!_isFresh(_qrTimestampMs!)) {
      return _errorReply('stale');
    }

    final scannerPublicKey = message['pk'];
    final macB64 = message['mac'];
    if (scannerPublicKey is! String || macB64 is! String) {
      return _errorReply('bad_mac');
    }

    final expectedMac = _pairRequestMac(
      scannerPublicKeyBase64: scannerPublicKey,
      advertiserPublicKeyBase64: _ownPublicKeyBase64!,
    );
    final List<int> receivedMac;
    try {
      receivedMac = base64Decode(macB64);
    } on FormatException {
      return _errorReply('bad_mac');
    }
    if (!PairingCryptoService.constantTimeEquals(expectedMac, receivedMac)) {
      return _errorReply('bad_mac');
    }

    _peerPublicKeyBase64 = scannerPublicKey;
    _pairRequestJson = utf8.decode(rawBytes);
    await _deriveSessionKeys(remotePublicKeyBase64: scannerPublicKey);

    final confirmMac = PairingCryptoService.hmacSha256(
      key: _confirmKey,
      message: [...utf8.encode('confirm_advertiser'), ..._transcriptHash],
    );
    _state = PairingProtocolState.awaitingComplete;
    return PairingProtocolResult(
      reply: _encodeMessage({
        'v': protocolVersion,
        'type': 'pair_confirm',
        'mac': base64Encode(confirmMac),
      }),
      state: _state,
    );
  }

  Future<PairingProtocolResult> _handlePairConfirm(
    final Map<String, dynamic> message,
  ) async {
    if (role != PairingRole.scanner ||
        _state != PairingProtocolState.awaitingConfirm) {
      return _noReply();
    }

    final macB64 = message['mac'];
    if (message['v'] != protocolVersion || macB64 is! String) {
      return _fail('bad_mac');
    }
    final expectedMac = PairingCryptoService.hmacSha256(
      key: _confirmKey,
      message: [...utf8.encode('confirm_advertiser'), ..._transcriptHash],
    );
    final List<int> receivedMac;
    try {
      receivedMac = base64Decode(macB64);
    } on FormatException {
      return _fail('bad_mac');
    }
    if (!PairingCryptoService.constantTimeEquals(expectedMac, receivedMac)) {
      return _fail('bad_mac');
    }

    final completeMac = PairingCryptoService.hmacSha256(
      key: _confirmKey,
      message: [...utf8.encode('confirm_scanner'), ..._transcriptHash],
    );
    _state = PairingProtocolState.paired;
    return PairingProtocolResult(
      reply: _encodeMessage({
        'v': protocolVersion,
        'type': 'pair_complete',
        'mac': base64Encode(completeMac),
      }),
      state: _state,
    );
  }

  Future<PairingProtocolResult> _handlePairComplete(
    final Map<String, dynamic> message,
  ) async {
    if (role != PairingRole.advertiser ||
        _state != PairingProtocolState.awaitingComplete) {
      return _noReply();
    }

    final macB64 = message['mac'];
    if (message['v'] != protocolVersion || macB64 is! String) {
      return _fail('bad_mac');
    }
    final expectedMac = PairingCryptoService.hmacSha256(
      key: _confirmKey,
      message: [...utf8.encode('confirm_scanner'), ..._transcriptHash],
    );
    final List<int> receivedMac;
    try {
      receivedMac = base64Decode(macB64);
    } on FormatException {
      return _fail('bad_mac');
    }
    if (!PairingCryptoService.constantTimeEquals(expectedMac, receivedMac)) {
      return _fail('bad_mac');
    }

    _tokenConsumed = true;
    _state = PairingProtocolState.paired;
    return PairingProtocolResult(state: _state);
  }

  Future<PairingProtocolResult> _handlePairError(
    final Map<String, dynamic> message,
  ) async {
    // Only meaningful mid-handshake on the scanner side.
    if (role != PairingRole.scanner ||
        _state != PairingProtocolState.awaitingConfirm) {
      return _noReply();
    }
    final code = message['code'];
    return _fail(code is String ? code : 'unknown');
  }

  Future<PairingProtocolResult> _handleData(
    final Map<String, dynamic> message,
  ) async {
    if (_state != PairingProtocolState.paired || _sessionKey == null) {
      return _noReply();
    }
    final nonceB64 = message['n'];
    final cipherB64 = message['c'];
    if (nonceB64 is! String || cipherB64 is! String) {
      return _noReply();
    }
    try {
      final sealed = Uint8List.fromList(
        base64Decode(nonceB64) + base64Decode(cipherB64),
      );
      final plaintext = await PairingCryptoService.aesGcmOpen(
        key: _sessionKey!,
        sealed: sealed,
      );
      return PairingProtocolResult(
        dataMessage: utf8.decode(plaintext),
        state: _state,
      );
    } catch (_) {
      // Undecryptable data (tampered or wrong key) is dropped.
      return _noReply();
    }
  }

  // ─── Crypto helpers ─────────────────────────────────────────────────────

  Uint8List _pairRequestMac({
    required final String scannerPublicKeyBase64,
    required final String advertiserPublicKeyBase64,
  }) => PairingCryptoService.hmacSha256(
    key: _token!,
    message: [
      ...utf8.encode('pair_request'),
      ...base64Decode(scannerPublicKeyBase64),
      ...base64Decode(advertiserPublicKeyBase64),
      ...utf8.encode('$_qrTimestampMs'),
    ],
  );

  Future<void> _deriveSessionKeys({
    required final String remotePublicKeyBase64,
  }) async {
    final sharedSecret = await _keyService.deriveSharedSecretFromBase64(
      remotePublicKeyBase64,
    );
    final secretBytes = await sharedSecret.extractBytes();

    _transcriptHash = PairingCryptoService.sha256Bytes([
      ...utf8.encode(_qrJson),
      ...utf8.encode(_pairRequestJson),
    ]);

    final okm = await PairingCryptoService.hkdfSha256(
      ikm: secretBytes,
      salt: _token!,
      info: [...utf8.encode(_hkdfInfoPrefix), ..._transcriptHash],
      length: 64,
    );
    _sessionKey = okm.sublist(0, 32);
    _confirmKey = okm.sublist(32);
  }

  Future<void> _ensureKeyPair() async {
    if (!_keyPairReady) {
      await _keyService.generateKeyPair();
      _ownPublicKeyBase64 = await _keyService.getPublicKeyBase64();
      _keyPairReady = true;
    }
  }

  bool _isFresh(final int timestampMs) {
    final age = _clock().millisecondsSinceEpoch - timestampMs;
    return age.abs() <= freshnessWindow.inMilliseconds;
  }

  // ─── Result helpers ─────────────────────────────────────────────────────

  PairingProtocolResult _noReply() => PairingProtocolResult(state: _state);

  PairingProtocolResult _errorReply(final String code) => PairingProtocolResult(
    reply: _encodeMessage({
      'v': protocolVersion,
      'type': 'pair_error',
      'code': code,
    }),
    state: _state,
  );

  PairingProtocolResult _fail(final String code) {
    _failureCode = code;
    _state = PairingProtocolState.failed;
    return PairingProtocolResult(state: _state);
  }

  void _requireRole(final PairingRole expected, final String method) {
    if (role != expected) {
      throw PairingProtocolException(
        'bad_state',
        '$method is only valid for the ${expected.name} role',
      );
    }
  }

  static Uint8List _encodeMessage(final Map<String, dynamic> message) =>
      Uint8List.fromList(utf8.encode(jsonEncode(message)));
}
