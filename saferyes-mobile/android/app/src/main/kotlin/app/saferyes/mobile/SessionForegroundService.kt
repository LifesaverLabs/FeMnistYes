// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

package app.saferyes.mobile

import android.Manifest
import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.Service
import android.content.Intent
import android.content.pm.PackageManager
import android.content.pm.ServiceInfo
import android.os.Build
import android.os.IBinder

/**
 * Foreground **microphone** service that keeps on-device safeword listening
 * alive while a session runs and the app is backgrounded. It does no audio work
 * itself — the mic + ASR pipeline runs in the Flutter process; this service just
 * keeps that process foregrounded (with the required ongoing notification) so
 * Android doesn't suspend it or revoke background mic access.
 *
 * Started/stopped from [MainActivity] over the `app.saferyes/session_service`
 * channel, driven by SessionCubit's session lifecycle.
 */
class SessionForegroundService : Service() {
    companion object {
        private const val CHANNEL_ID = "saferyes_session"
        private const val NOTIFICATION_ID = 7002
    }

    override fun onBind(intent: Intent?): IBinder? = null

    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        // Localised copy comes from the Dart side (resolved from the ARB); fall
        // back to English if a start ever arrives without extras.
        val title = intent?.getStringExtra("title") ?: "Safer Yes is listening"
        val body = intent?.getStringExtra("body")
            ?: "Listening for your safewords · audio stays on this phone"
        val channelName = intent?.getStringExtra("channelName") ?: "Session listening"
        val channelDescription = intent?.getStringExtra("channelDescription")
            ?: "Shown while Safer Yes listens for your safewords."

        // Android 14+ CRASHES the whole app (ejecting it to the background) if a
        // microphone-typed foreground service is started without RECORD_AUDIO
        // actually granted. If the mic permission isn't held yet, don't start —
        // foreground listening still works while the app is on-screen (the Dart
        // side requests the mic then), and the next session starts this service
        // once the grant is in place. Never let the start throw.
        if (checkSelfPermission(Manifest.permission.RECORD_AUDIO)
            != PackageManager.PERMISSION_GRANTED) {
            stopSelf()
            return START_NOT_STICKY
        }

        createChannel(channelName, channelDescription)
        val notification = buildNotification(title, body)
        try {
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
                startForeground(
                    NOTIFICATION_ID,
                    notification,
                    ServiceInfo.FOREGROUND_SERVICE_TYPE_MICROPHONE,
                )
            } else {
                startForeground(NOTIFICATION_ID, notification)
            }
        } catch (e: Exception) {
            // Safety net: a foreground-service start failure must never crash
            // the app or push it to the background.
            stopSelf()
            return START_NOT_STICKY
        }
        return START_STICKY
    }

    private fun createChannel(name: String, description: String) {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            val channel = NotificationChannel(
                CHANNEL_ID,
                name,
                NotificationManager.IMPORTANCE_LOW,
            ).apply {
                this.description = description
                setShowBadge(false)
            }
            getSystemService(NotificationManager::class.java)
                .createNotificationChannel(channel)
        }
    }

    private fun buildNotification(title: String, body: String): Notification {
        val builder = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            Notification.Builder(this, CHANNEL_ID)
        } else {
            @Suppress("DEPRECATION")
            Notification.Builder(this)
        }
        return builder
            .setContentTitle(title)
            .setContentText(body)
            .setSmallIcon(applicationInfo.icon)
            .setOngoing(true)
            .build()
    }

    override fun onDestroy() {
        stopForeground(STOP_FOREGROUND_REMOVE)
        super.onDestroy()
    }
}
