package app.safeword.mobile

import android.content.Context
import android.content.Intent
import android.net.wifi.WifiManager
import android.util.Log
import io.flutter.embedding.android.FlutterFragmentActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.embedding.engine.FlutterEngineCache
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterFragmentActivity() {

    private val SECRETS_CHANNEL = "app.safeword.mobile/secrets"
    private val BACKGROUND_AUDIO_CHANNEL = "com.healthyconsent.safeword/background_audio"

    private var multicastLock: WifiManager.MulticastLock? = null

    // Note: Bluetooth pairing (advertising, GATT server, central role) is
    // handled entirely by the bluetooth_low_energy Flutter plugin; no custom
    // BLE code is needed here.

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "multicast_lock")
                .setMethodCallHandler { call, result ->
                    if (call.method == "acquire") {
                        val wifi =
                                applicationContext.getSystemService(Context.WIFI_SERVICE) as
                                        WifiManager
                        multicastLock = wifi.createMulticastLock("wiz_light_lock")
                        multicastLock?.setReferenceCounted(true)
                        multicastLock?.acquire()
                        result.success(true)
                    } else if (call.method == "release") {
                        multicastLock?.release()
                        result.success(true)
                    } else {
                        result.notImplemented()
                    }
                }

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, SECRETS_CHANNEL)
                .setMethodCallHandler { call, result ->
                    when (call.method) {
                        "getSecret" -> {
                            val key = call.argument<String>("key")
                            val value =
                                    when (key) {
                                        "NOONLIGHT_SECRET" -> BuildConfig.NOONLIGHT_SECRET
                                        "ANALYTICS_TOKEN" -> BuildConfig.ANALYTICS_TOKEN
                                        "GOOGLE_MAPS_API_KEY" -> BuildConfig.GOOGLE_MAPS_API_KEY
                                        "DAVOICE_API_KEY" -> BuildConfig.DAVOICE_API_KEY
                                        else -> null
                                    }
                            if (value != null) {
                                result.success(value)
                            } else {
                                result.error("UNKNOWN_KEY", "No secret found for key: $key", null)
                            }
                        }
                        else -> result.notImplemented()
                    }
                }

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, BACKGROUND_AUDIO_CHANNEL)
                .setMethodCallHandler { call, result ->
                    when (call.method) {
                        "setupAndroidForegroundService" -> {
                            // Setup is implicit - service will be started when needed
                            Log.d("BackgroundAudio", "Android foreground service setup acknowledged")
                            result.success(null)
                        }
                        "startForegroundService" -> {
                            val title = call.argument<String>("title") ?: "Safeword Listening"
                            val message = call.argument<String>("message") ?: "Monitoring for safewords in background"

                            val intent = Intent(this, BackgroundAudioService::class.java).apply {
                                action = BackgroundAudioService.ACTION_START
                                putExtra(BackgroundAudioService.EXTRA_TITLE, title)
                                putExtra(BackgroundAudioService.EXTRA_MESSAGE, message)
                            }

                            if (android.os.Build.VERSION.SDK_INT >= android.os.Build.VERSION_CODES.O) {
                                startForegroundService(intent)
                            } else {
                                startService(intent)
                            }

                            Log.d("BackgroundAudio", "Foreground service started: $title")
                            result.success(null)
                        }
                        "stopForegroundService" -> {
                            val intent = Intent(this, BackgroundAudioService::class.java).apply {
                                action = BackgroundAudioService.ACTION_STOP
                            }
                            startService(intent)

                            Log.d("BackgroundAudio", "Foreground service stop requested")
                            result.success(null)
                        }
                        "updateNotification" -> {
                            val title = call.argument<String>("title") ?: "Safeword Active"
                            val message = call.argument<String>("message") ?: "Listening for safewords"

                            val intent = Intent(this, BackgroundAudioService::class.java).apply {
                                action = BackgroundAudioService.ACTION_UPDATE_NOTIFICATION
                                putExtra(BackgroundAudioService.EXTRA_TITLE, title)
                                putExtra(BackgroundAudioService.EXTRA_MESSAGE, message)
                            }
                            startService(intent)

                            Log.d("BackgroundAudio", "Notification updated: $title")
                            result.success(null)
                        }
                        "bringToForeground" -> {
                            // On Android, we can bring the app to foreground programmatically
                            val intent = packageManager.getLaunchIntentForPackage(packageName)?.apply {
                                flags = Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_CLEAR_TOP
                            }

                            if (intent != null) {
                                startActivity(intent)
                                Log.d("BackgroundAudio", "Bringing app to foreground")
                                result.success(true)
                            } else {
                                Log.e("BackgroundAudio", "Failed to create launch intent")
                                result.success(false)
                            }
                        }
                        else -> result.notImplemented()
                    }
                }

        // Cache the engine for broadcast receiver access
        FlutterEngineCache.getInstance().put("safeword_engine", flutterEngine)
    }
}
