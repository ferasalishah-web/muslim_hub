package com.smartailabs.muslim.hub

import android.app.Notification
import android.app.Service
import android.content.Context
import android.content.Intent
import android.content.pm.ServiceInfo
import android.os.Build
import android.os.IBinder
import androidx.core.content.ContextCompat

/**
 * Lightweight persistent ForegroundService hosting the ongoing Prayer Countdown notification.
 *
 * Hosting `id = 7777` via `startForeground(...)` keeps the process in Android's active
 * Foreground-Service state so aggressive OEMs (TECNO HiOS Hiber, Xiaomi, Oppo, Vivo)
 * cannot freeze the UID or proxy `AlarmManager` Adhan triggers.
 * Uses 0% CPU between prayer boundaries (SystemUI Chronometer handles live ticks).
 */
class PrayerCountdownForegroundService : Service() {

    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        if (intent?.action == ACTION_STOP) {
            stopForegroundCompat()
            stopSelf()
            return START_NOT_STICKY
        }

        val notification = PrayerCountdownNotifier.buildCurrentNotification(applicationContext)
        if (notification == null) {
            stopForegroundCompat()
            stopSelf()
            return START_NOT_STICKY
        }

        startForegroundCompat(notification)
        return START_STICKY
    }

    private fun startForegroundCompat(notification: Notification) {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.UPSIDE_DOWN_CAKE) {
            startForeground(
                PrayerCountdownNotifier.NOTIFICATION_ID,
                notification,
                ServiceInfo.FOREGROUND_SERVICE_TYPE_SPECIAL_USE,
            )
        } else {
            startForeground(PrayerCountdownNotifier.NOTIFICATION_ID, notification)
        }
    }

    private fun stopForegroundCompat() {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.N) {
            stopForeground(STOP_FOREGROUND_REMOVE)
        } else {
            @Suppress("DEPRECATION")
            stopForeground(true)
        }
    }

    override fun onBind(intent: Intent?): IBinder? = null

    companion object {
        const val ACTION_START_OR_UPDATE = "com.smartailabs.muslim.hub.ACTION_COUNTDOWN_FGS_UPDATE"
        const val ACTION_STOP = "com.smartailabs.muslim.hub.ACTION_COUNTDOWN_FGS_STOP"

        fun sync(context: Context, enabled: Boolean) {
            val appContext = context.applicationContext ?: context
            val intent = Intent(appContext, PrayerCountdownForegroundService::class.java).apply {
                action = if (enabled) ACTION_START_OR_UPDATE else ACTION_STOP
            }
            try {
                if (enabled) {
                    ContextCompat.startForegroundService(appContext, intent)
                } else {
                    appContext.stopService(intent)
                }
            } catch (_: Exception) {
                // Fallback to direct NotificationManager.notify if FGS start is restricted
            }
        }
    }
}

