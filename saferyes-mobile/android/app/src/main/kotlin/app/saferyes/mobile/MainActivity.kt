package app.saferyes.mobile

import android.content.Intent
import android.os.Build
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, LedgerSigner.CHANNEL)
            .setMethodCallHandler(LedgerSigner())

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, HealthRecordsHandler.CHANNEL)
            .setMethodCallHandler(HealthRecordsHandler())

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "app.saferyes/session_service")
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "start" -> {
                        // Notification copy is resolved from the ARB on the Dart
                        // side and passed down so it stays localised.
                        val intent = Intent(this, SessionForegroundService::class.java).apply {
                            putExtra("title", call.argument<String>("title"))
                            putExtra("body", call.argument<String>("body"))
                            putExtra("channelName", call.argument<String>("channelName"))
                            putExtra("channelDescription", call.argument<String>("channelDescription"))
                        }
                        // Started while the app is foreground (user taps Start),
                        // so background-start limits don't apply.
                        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                            startForegroundService(intent)
                        } else {
                            startService(intent)
                        }
                        result.success(null)
                    }
                    "stop" -> {
                        stopService(Intent(this, SessionForegroundService::class.java))
                        result.success(null)
                    }
                    else -> result.notImplemented()
                }
            }
    }
}
