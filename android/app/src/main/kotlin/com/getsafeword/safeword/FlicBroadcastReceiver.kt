package com.getsafeword.safeword

import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.util.Log
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.embedding.engine.FlutterEngineCache
import io.flutter.plugin.common.MethodChannel

class FlicBroadcastReceiver : BroadcastReceiver() {

    private val CHANNEL = "com.getsafeword.safeword/flic_channel"

    override fun onReceive(context: Context, intent: Intent) {
        val action = intent.action
        val buttonIdentifier = intent.getStringExtra("buttonIdentifier")

        Log.d("FlicBroadcastReceiver", "Received action: $action from button: $buttonIdentifier")

        if (action == "io.flic.flic2.ACTION_BUTTON_SINGLE_CLICK" ||
                        action == "io.flic.flic2.ACTION_BUTTON_DOUBLE_CLICK" ||
                        action == "io.flic.flic2.ACTION_BUTTON_HOLD"
        ) {
            // Launch app if not running
            val launchIntent = context.packageManager.getLaunchIntentForPackage(context.packageName)
            if (launchIntent != null) {
                launchIntent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                launchIntent.putExtra("flic_action", action)
                launchIntent.putExtra("buttonIdentifier", buttonIdentifier)
                context.startActivity(launchIntent)
                Log.d("FlicBroadcastReceiver", "Launched app with action: $action")
            } else {
                Log.e(
                        "FlicBroadcastReceiver",
                        "Could not get launch intent for package ${context.packageName}"
                )
            }

            // Send data to Flutter if engine is already running
            try {
                val flutterEngine: FlutterEngine? =
                        FlutterEngineCache.getInstance().get("safeword_engine")
                if (flutterEngine != null) {
                    val methodChannel =
                            MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL)
                    val args =
                            mapOf("flic_action" to action, "buttonIdentifier" to buttonIdentifier)
                    methodChannel.invokeMethod("onFlicEvent", args)
                    Log.d("FlicBroadcastReceiver", "Sent event to Flutter")
                } else {
                    Log.w("FlicBroadcastReceiver", "No FlutterEngine running to deliver event")
                }
            } catch (e: Exception) {
                Log.e("FlicBroadcastReceiver", "Error sending event to Flutter", e)
            }
        }
    }
}
