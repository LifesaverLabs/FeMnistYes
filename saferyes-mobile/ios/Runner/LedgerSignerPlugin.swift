// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import Flutter
import Foundation
import Security

/// Device-key signer for the audit ledger, backed by the Secure Enclave.
///
/// Generates (once) a non-exportable EC P-256 private key in the Secure Enclave
/// and signs each ledger hash with ECDSA-SHA256 (DER / X9.62). The matching
/// public key is exported as the X9.62 uncompressed point (`0x04||X||Y`) so the
/// Dart `LedgerSignatureVerifier` — and any standard tool — can verify an
/// exported ledger offline. On the simulator (no Secure Enclave) it falls back
/// to a software keychain key so the flow still works in development.
public class LedgerSignerPlugin: NSObject, FlutterPlugin {
  private static let channelName = "app.saferyes/ledger_signer"
  private static let keyTag = "app.saferyes.ledger.signing.key".data(using: .utf8)!

  public static func register(with registrar: FlutterPluginRegistrar) {
    let channel = FlutterMethodChannel(
      name: channelName, binaryMessenger: registrar.messenger())
    registrar.addMethodCallDelegate(LedgerSignerPlugin(), channel: channel)
  }

  public func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
    do {
      switch call.method {
      case "sign":
        guard
          let args = call.arguments as? [String: Any],
          let message = args["message"] as? String
        else {
          result(FlutterError(code: "bad_args", message: "message required", details: nil))
          return
        }
        result(try sign(message: message))
      case "publicKey":
        result(try publicKeyBase64())
      default:
        result(FlutterMethodNotImplemented)
      }
    } catch {
      result(FlutterError(
        code: "ledger_signer_failed", message: "\(error)", details: nil))
    }
  }

  // MARK: - Key management

  private func loadOrCreateKey() throws -> SecKey {
    let query: [String: Any] = [
      kSecClass as String: kSecClassKey,
      kSecAttrApplicationTag as String: Self.keyTag,
      kSecAttrKeyType as String: kSecAttrKeyTypeECSECPrimeRandom,
      kSecReturnRef as String: true,
    ]
    var item: CFTypeRef?
    let status = SecItemCopyMatching(query as CFDictionary, &item)
    if status == errSecSuccess, let existing = item {
      return existing as! SecKey
    }
    return try createKey()
  }

  private func createKey() throws -> SecKey {
    var error: Unmanaged<CFError>?
    // Usable while the device is unlocked, this device only, and NO biometric
    // prompt: ledger signing must be silent and frequent.
    guard
      let access = SecAccessControlCreateWithFlags(
        kCFAllocatorDefault,
        kSecAttrAccessibleWhenUnlockedThisDeviceOnly,
        .privateKeyUsage,
        &error)
    else { throw error!.takeRetainedValue() as Error }

    let privateKeyAttrs: [String: Any] = [
      kSecAttrIsPermanent as String: true,
      kSecAttrApplicationTag as String: Self.keyTag,
      kSecAttrAccessControl as String: access,
    ]
    var attributes: [String: Any] = [
      kSecAttrKeyType as String: kSecAttrKeyTypeECSECPrimeRandom,
      kSecAttrKeySizeInBits as String: 256,
      kSecPrivateKeyAttrs as String: privateKeyAttrs,
    ]

    #if !targetEnvironment(simulator)
    attributes[kSecAttrTokenID as String] = kSecAttrTokenIDSecureEnclave
    #endif

    if let key = SecKeyCreateRandomKey(attributes as CFDictionary, &error) {
      return key
    }
    // Secure Enclave unavailable on this device — retry as a software key.
    if attributes[kSecAttrTokenID as String] != nil {
      attributes.removeValue(forKey: kSecAttrTokenID as String)
      error = nil
      if let softKey = SecKeyCreateRandomKey(attributes as CFDictionary, &error) {
        return softKey
      }
    }
    throw error!.takeRetainedValue() as Error
  }

  // MARK: - Operations

  private func sign(message: String) throws -> String {
    let privateKey = try loadOrCreateKey()
    var error: Unmanaged<CFError>?
    guard
      let signature = SecKeyCreateSignature(
        privateKey,
        .ecdsaSignatureMessageX962SHA256,
        Data(message.utf8) as CFData,
        &error)
    else { throw error!.takeRetainedValue() as Error }
    return (signature as Data).base64EncodedString()
  }

  private func publicKeyBase64() throws -> String {
    let privateKey = try loadOrCreateKey()
    guard let publicKey = SecKeyCopyPublicKey(privateKey) else {
      throw NSError(domain: "ledger_signer", code: -1)
    }
    var error: Unmanaged<CFError>?
    guard let data = SecKeyCopyExternalRepresentation(publicKey, &error) else {
      throw error!.takeRetainedValue() as Error
    }
    // For an EC public key this is the X9.62 uncompressed point (0x04||X||Y).
    return (data as Data).base64EncodedString()
  }
}
