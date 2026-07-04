// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

package app.saferyes.mobile

import android.os.Build
import android.security.keystore.KeyGenParameterSpec
import android.security.keystore.KeyProperties
import android.util.Base64
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import java.security.KeyPairGenerator
import java.security.KeyStore
import java.security.Signature
import java.security.interfaces.ECPublicKey
import java.security.spec.ECGenParameterSpec

/**
 * Device-key signer for the audit ledger, backed by the Android Keystore.
 *
 * Generates (once) a non-exportable EC P-256 private key in hardware — StrongBox
 * when the device has it, otherwise the TEE — and signs each ledger hash with
 * ECDSA-SHA256 (DER). The matching public key is exported as the X9.62
 * uncompressed point (`0x04||X||Y`) so the Dart `LedgerSignatureVerifier`, and
 * any standard tool, can verify an exported ledger offline.
 */
class LedgerSigner : MethodChannel.MethodCallHandler {
    companion object {
        const val CHANNEL = "app.saferyes/ledger_signer"
        private const val ALIAS = "app.saferyes.ledger.signing.key"
        private const val KEYSTORE = "AndroidKeyStore"
    }

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        try {
            when (call.method) {
                "sign" -> {
                    val message = call.argument<String>("message")
                    if (message == null) {
                        result.error("bad_args", "message required", null)
                    } else {
                        result.success(sign(message))
                    }
                }
                "publicKey" -> result.success(publicKeyBase64())
                else -> result.notImplemented()
            }
        } catch (e: Exception) {
            result.error("ledger_signer_failed", e.message, null)
        }
    }

    private fun keyStore(): KeyStore =
        KeyStore.getInstance(KEYSTORE).apply { load(null) }

    private fun ensureKey() {
        if (keyStore().containsAlias(ALIAS)) return
        // Prefer StrongBox (API 28+); fall back to the TEE if the device has no
        // StrongBox hardware. Catch broadly so we never reference the
        // StrongBox-specific exception class on older API levels.
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.P) {
            try {
                generate(strongBox = true)
                return
            } catch (e: Exception) {
                // StrongBox unavailable on this device — fall through to the TEE.
            }
        }
        generate(strongBox = false)
    }

    private fun generate(strongBox: Boolean) {
        val builder = KeyGenParameterSpec.Builder(ALIAS, KeyProperties.PURPOSE_SIGN)
            .setAlgorithmParameterSpec(ECGenParameterSpec("secp256r1"))
            .setDigests(KeyProperties.DIGEST_SHA256)
        if (strongBox && Build.VERSION.SDK_INT >= Build.VERSION_CODES.P) {
            builder.setIsStrongBoxBacked(true)
        }
        val kpg = KeyPairGenerator.getInstance(
            KeyProperties.KEY_ALGORITHM_EC, KEYSTORE)
        kpg.initialize(builder.build())
        kpg.generateKeyPair()
    }

    private fun sign(message: String): String {
        ensureKey()
        val entry = keyStore().getEntry(ALIAS, null) as KeyStore.PrivateKeyEntry
        val signature = Signature.getInstance("SHA256withECDSA").apply {
            initSign(entry.privateKey)
            update(message.toByteArray(Charsets.UTF_8))
        }
        return Base64.encodeToString(signature.sign(), Base64.NO_WRAP)
    }

    private fun publicKeyBase64(): String {
        ensureKey()
        val publicKey = keyStore().getCertificate(ALIAS).publicKey as ECPublicKey
        val x = toFixed(publicKey.w.affineX.toByteArray(), 32)
        val y = toFixed(publicKey.w.affineY.toByteArray(), 32)
        val point = ByteArray(65)
        point[0] = 0x04
        System.arraycopy(x, 0, point, 1, 32)
        System.arraycopy(y, 0, point, 33, 32)
        return Base64.encodeToString(point, Base64.NO_WRAP)
    }

    /** Left-pads / trims a BigInteger's big-endian bytes to exactly [size]. */
    private fun toFixed(bytes: ByteArray, size: Int): ByteArray {
        if (bytes.size == size) return bytes
        val out = ByteArray(size)
        if (bytes.size > size) {
            System.arraycopy(bytes, bytes.size - size, out, 0, size)
        } else {
            System.arraycopy(bytes, 0, out, size - bytes.size, bytes.size)
        }
        return out
    }
}
