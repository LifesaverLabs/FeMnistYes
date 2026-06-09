// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

package app.safeword.mobile

import android.app.*
import android.content.Context
import android.content.Intent
import android.os.Build
import android.os.IBinder
import android.util.Log
import androidx.core.app.NotificationCompat

/**
 * Android Foreground Service for background audio processing
 *
 * Note: "Foreground Service" is Android terminology for a high-priority background service
 * that shows a persistent notification to prevent the system from killing it.
 * The "foreground" name refers to the service being visible to the user via notification,
 * not the app being in foreground.
 *
 * This service enables continuous wake word detection while the app is backgrounded.
 */
class BackgroundAudioService : Service() {

    companion object {
        const val CHANNEL_ID = "safeword_background_audio"
        const val NOTIFICATION_ID = 1001
        const val TAG = "BackgroundAudioService"

        // Intent actions
        const val ACTION_START = "app.safeword.mobile.ACTION_START"
        const val ACTION_STOP = "app.safeword.mobile.ACTION_STOP"
        const val ACTION_UPDATE_NOTIFICATION = "app.safeword.mobile.ACTION_UPDATE_NOTIFICATION"

        // Intent extras
        const val EXTRA_TITLE = "title"
        const val EXTRA_MESSAGE = "message"
    }

    override fun onCreate() {
        super.onCreate()
        Log.d(TAG, "Service created")
    }

    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        Log.d(TAG, "onStartCommand: action=${intent?.action}")

        when (intent?.action) {
            ACTION_START -> {
                val title = intent.getStringExtra(EXTRA_TITLE) ?: "Safeword Listening"
                val message = intent.getStringExtra(EXTRA_MESSAGE) ?: "Monitoring for safewords in background"
                startForegroundService(title, message)
            }
            ACTION_UPDATE_NOTIFICATION -> {
                val title = intent.getStringExtra(EXTRA_TITLE) ?: "Safeword Active"
                val message = intent.getStringExtra(EXTRA_MESSAGE) ?: "Listening for safewords"
                updateNotification(title, message)
            }
            ACTION_STOP -> {
                stopForegroundService()
            }
        }

        // START_STICKY ensures the service is restarted if killed by system
        return START_STICKY
    }

    private fun startForegroundService(title: String, message: String) {
        Log.d(TAG, "Starting foreground service: $title - $message")
        createNotificationChannel()
        val notification = createNotification(title, message)
        startForeground(NOTIFICATION_ID, notification)
    }

    private fun stopForegroundService() {
        Log.d(TAG, "Stopping foreground service")
        stopForeground(true)
        stopSelf()
    }

    private fun createNotificationChannel() {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            val channel = NotificationChannel(
                CHANNEL_ID,
                "Safeword Background Listening",
                NotificationManager.IMPORTANCE_HIGH
            ).apply {
                description = "Keeps Safeword listening for wake words in background"
                setShowBadge(true)
                enableVibration(false)
                enableLights(false)
            }
            val manager = getSystemService(NotificationManager::class.java)
            manager?.createNotificationChannel(channel)
            Log.d(TAG, "Notification channel created")
        }
    }

    private fun createNotification(title: String, message: String): Notification {
        // Intent to open the app when notification is tapped
        val intent = packageManager.getLaunchIntentForPackage(packageName)?.apply {
            flags = Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_CLEAR_TOP
        }

        val pendingIntent = PendingIntent.getActivity(
            this,
            0,
            intent,
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
                PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_UPDATE_CURRENT
            } else {
                PendingIntent.FLAG_UPDATE_CURRENT
            }
        )

        return NotificationCompat.Builder(this, CHANNEL_ID)
            .setContentTitle(title)
            .setContentText(message)
            .setSmallIcon(R.mipmap.ic_launcher)
            .setContentIntent(pendingIntent)
            .setOngoing(true) // Cannot be dismissed by user
            .setPriority(NotificationCompat.PRIORITY_HIGH)
            .setCategory(NotificationCompat.CATEGORY_SERVICE)
            .setVisibility(NotificationCompat.VISIBILITY_PUBLIC)
            .build()
    }

    fun updateNotification(title: String, message: String) {
        Log.d(TAG, "Updating notification: $title - $message")
        val notification = createNotification(title, message)
        val manager = getSystemService(NotificationManager::class.java)
        manager?.notify(NOTIFICATION_ID, notification)
    }

    override fun onBind(intent: Intent?): IBinder? {
        // This service doesn't support binding
        return null
    }

    override fun onDestroy() {
        Log.d(TAG, "Service destroyed")
        super.onDestroy()
    }
}
