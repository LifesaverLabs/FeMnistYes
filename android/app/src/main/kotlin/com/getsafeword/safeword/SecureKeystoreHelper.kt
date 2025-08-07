package com.getsafeword.safeword

import android.content.Context
import android.security.keystore.KeyGenParameterSpec
import android.security.keystore.KeyProperties
import android.util.Base64
import java.security.KeyStore
import javax.crypto.Cipher
import javax.crypto.KeyGenerator
import javax.crypto.SecretKey
import javax.crypto.spec.GCMParameterSpec

object SecureKeystoreHelper {
    private const val ANDROID_KEYSTORE = "AndroidKeyStore"
    private const val TRANSFORMATION = "AES/GCM/NoPadding"
    private const val PREFS_NAME = "secure_prefs"

    // Store a secret value for a given key
    fun storeSecret(context: Context, key: String, secret: String) {
        val secretKey = getOrCreateSecretKey(key)
        val cipher = Cipher.getInstance(TRANSFORMATION)
        cipher.init(Cipher.ENCRYPT_MODE, secretKey)
        val iv = cipher.iv
        val encrypted = cipher.doFinal(secret.toByteArray(Charsets.UTF_8))
        val prefs = context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
        prefs.edit()
                .putString("${key}_iv", Base64.encodeToString(iv, Base64.DEFAULT))
                .putString("${key}_encrypted", Base64.encodeToString(encrypted, Base64.DEFAULT))
                .apply()
    }

    // Retrieve a secret value for a given key
    fun getSecret(context: Context, key: String): String? {
        val prefs = context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
        val ivString = prefs.getString("${key}_iv", null) ?: return null
        val encryptedString = prefs.getString("${key}_encrypted", null) ?: return null
        val iv = Base64.decode(ivString, Base64.DEFAULT)
        val encrypted = Base64.decode(encryptedString, Base64.DEFAULT)
        val secretKey = getOrCreateSecretKey(key)
        val cipher = Cipher.getInstance(TRANSFORMATION)
        val spec = GCMParameterSpec(128, iv)
        cipher.init(Cipher.DECRYPT_MODE, secretKey, spec)
        val decrypted = cipher.doFinal(encrypted)
        return String(decrypted, Charsets.UTF_8)
    }

    // Get or create a unique SecretKey for each key
    private fun getOrCreateSecretKey(key: String): SecretKey {
        val keyStore = KeyStore.getInstance(ANDROID_KEYSTORE)
        keyStore.load(null)
        val alias = "${key}_alias"
        if (keyStore.containsAlias(alias)) {
            return keyStore.getKey(alias, null) as SecretKey
        }
        val keyGenerator =
                KeyGenerator.getInstance(KeyProperties.KEY_ALGORITHM_AES, ANDROID_KEYSTORE)
        val spec =
                KeyGenParameterSpec.Builder(
                                alias,
                                KeyProperties.PURPOSE_ENCRYPT or KeyProperties.PURPOSE_DECRYPT
                        )
                        .setBlockModes(KeyProperties.BLOCK_MODE_GCM)
                        .setEncryptionPaddings(KeyProperties.ENCRYPTION_PADDING_NONE)
                        .build()
        keyGenerator.init(spec)
        return keyGenerator.generateKey()
    }
}
