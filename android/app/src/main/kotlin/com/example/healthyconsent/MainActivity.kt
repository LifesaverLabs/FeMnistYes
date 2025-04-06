package com.saferyes.healthyconsent

import io.flutter.embedding.android.FlutterFragmentActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import android.util.Log

class MainActivity : FlutterFragmentActivity() {
    private val CHANNEL = "com.saferyes.healthyconsent/secrets"

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL).setMethodCallHandler {
            call, result ->
            if (call.method == "getSecret") {
                val key = call.argument<String>("key")
                val value = when (key) {
                    "NOONLIGHT_SECRET" -> BuildConfig.NOONLIGHT_SECRET
                    "ANALYTICS_TOKEN" -> BuildConfig.ANALYTICS_TOKEN
                    "GOOGLE_MAPS_API_KEY" -> {
                        val apiKey = BuildConfig.GOOGLE_MAPS_API_KEY
                        Log.d("Secrets", "GOOGLE_MAPS_API_KEY is a secret: $apiKey")
                        apiKey
                    }
                    else -> null
                }
                if (value != null) {
                    result.success(value)
                } else {
                    result.error("UNKNOWN_KEY", "No secret found for key: $key", null)
                }
            } else {
                result.notImplemented()
            }
        }
    }
}
