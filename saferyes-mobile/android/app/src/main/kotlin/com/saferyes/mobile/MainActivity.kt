package com.saferyes.mobile

import android.Manifest
import android.content.Intent
import android.content.pm.PackageManager
import android.os.Build
import android.os.Bundle
import androidx.activity.result.ActivityResultLauncher
import androidx.health.connect.client.PermissionController
import io.flutter.embedding.android.FlutterFragmentActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

// FlutterFragmentActivity (not FlutterActivity) so AndroidX
// registerForActivityResult is available for the Health Connect permission flow.
class MainActivity : FlutterFragmentActivity() {
    private val healthReader by lazy { HealthConnectMedicalReader(applicationContext) }
    private lateinit var healthPermissionLauncher: ActivityResultLauncher<Set<String>>
    private var pendingHealthPermission: MethodChannel.Result? = null

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        // Must be registered before the activity is started.
        healthPermissionLauncher = registerForActivityResult(
            PermissionController.createRequestPermissionResultContract()
        ) { granted: Set<String> ->
            pendingHealthPermission?.success(
                granted.contains(HealthConnectMedicalReader.LAB_PERMISSION)
            )
            pendingHealthPermission = null
        }
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, LedgerSigner.CHANNEL)
            .setMethodCallHandler(LedgerSigner())

        // Health Connect medical records (clinical lab results) for the STI flow.
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "com.saferyes/health_records")
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "isAvailable" -> result.success(healthReader.isAvailable())
                    "requestAuthorization" -> {
                        if (!healthReader.isAvailable()) {
                            result.success(false)
                        } else {
                            healthReader.hasLabPermission { granted ->
                                if (granted) {
                                    result.success(true)
                                } else {
                                    pendingHealthPermission = result
                                    healthPermissionLauncher.launch(
                                        setOf(HealthConnectMedicalReader.LAB_PERMISSION)
                                    )
                                }
                            }
                        }
                    }
                    "readStiResults" -> healthReader.readLabFhir { fhir -> result.success(fhir) }
                    else -> result.notImplemented()
                }
            }

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "com.saferyes/session_service")
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "start" -> {
                        // Android 14+ kills the whole app with
                        // ForegroundServiceDidNotStartInTimeException if
                        // startForegroundService() isn't followed by
                        // startForeground() within ~5s. Our mic-typed service can
                        // only call startForeground() once RECORD_AUDIO is held,
                        // so never START it without the grant — otherwise the
                        // service's own permission guard returns without
                        // foregrounding and the watchdog crashes us. On-screen
                        // listening still works (the Dart pipeline requests the
                        // mic), and the next session starts the service once the
                        // grant is in place. Returns whether the service started.
                        val micGranted = checkSelfPermission(Manifest.permission.RECORD_AUDIO) ==
                            PackageManager.PERMISSION_GRANTED
                        if (!micGranted) {
                            result.success(false)
                        } else {
                            // Notification copy is resolved from the ARB on the
                            // Dart side and passed down so it stays localised.
                            val intent = Intent(this, SessionForegroundService::class.java).apply {
                                putExtra("title", call.argument<String>("title"))
                                putExtra("body", call.argument<String>("body"))
                                putExtra("channelName", call.argument<String>("channelName"))
                                putExtra("channelDescription", call.argument<String>("channelDescription"))
                            }
                            // Started while the app is foreground (user taps
                            // Start), so background-start limits don't apply.
                            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                                startForegroundService(intent)
                            } else {
                                startService(intent)
                            }
                            result.success(true)
                        }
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
