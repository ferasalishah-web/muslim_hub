package com.smartailabs.muslim.hub

import android.app.Notification
import android.app.Service
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.content.IntentFilter
import android.content.pm.ServiceInfo
import android.os.Build
import android.os.Handler
import android.os.IBinder
import android.os.Looper
import androidx.core.content.ContextCompat
import java.util.concurrent.Executors

/**
 * Lightweight persistent ForegroundService hosting the ongoing Prayer Countdown notification.
 *
 * Hosting `id = 7777` via `startForeground(...)` keeps the process in Android's active
 * Foreground-Service state and provides a self-healing boundary guard:
 * - Schedules a single-shot Handler callback at `nextPrayerMillis`
 * - Listens to SCREEN_ON / USER_PRESENT / TIME_TICK (while screen is interactive)
 * so even if an OEM (TECNO HiOS, MIUI, ColorOS) defers AlarmManager broadcasts,
 * Adhan fires at T=0 and the live countdown never freezes in negative (-MM:SS) state.
 */
class PrayerCountdownForegroundService : Service() {

    private val mainHandler = Handler(Looper.getMainLooper())
    private val bgExecutor = Executors.newSingleThreadExecutor()
    private var nextBoundaryMillis: Long = 0L
    private var receiverRegistered = false

    private val boundaryRunnable = Runnable {
        checkBoundaryAndRollForward()
    }

    private val screenAndTickReceiver = object : BroadcastReceiver() {
        override fun onReceive(context: Context, intent: Intent?) {
            checkBoundaryAndRollForward()
        }
    }

    override fun onCreate() {
        super.onCreate()
        registerBoundaryReceiver()
    }

    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        if (intent?.action == ACTION_STOP) {
            mainHandler.removeCallbacks(boundaryRunnable)
            stopForegroundCompat()
            stopSelf()
            return START_NOT_STICKY
        }

        val notification = PrayerCountdownNotifier.buildCurrentNotification(applicationContext)
        if (notification == null) {
            mainHandler.removeCallbacks(boundaryRunnable)
            stopForegroundCompat()
            stopSelf()
            return START_NOT_STICKY
        }

        startForegroundCompat(notification)
        scheduleNextBoundaryCheck()
        if (intent == null) {
            // OS START_STICKY restart: immediately verify whether a boundary passed while stopped.
            checkBoundaryAndRollForward()
        }
        return START_STICKY
    }

    override fun onDestroy() {
        mainHandler.removeCallbacks(boundaryRunnable)
        unregisterBoundaryReceiver()
        bgExecutor.shutdownNow()
        super.onDestroy()
    }

    private fun scheduleNextBoundaryCheck() {
        mainHandler.removeCallbacks(boundaryRunnable)
        val config = NativePrayerConfigStore.load(applicationContext) ?: return
        if (!config.hasLocation) return
        val now = NativeClock.now()
        val snapshot = OfflinePrayerCalculator.computeTimelineSnapshot(config, now) ?: return
        nextBoundaryMillis = snapshot.nextPrayerMillis
        val delayMs = (snapshot.nextPrayerMillis - now + 250L).coerceIn(500L, 12 * 60 * 60 * 1000L)
        mainHandler.postDelayed(boundaryRunnable, delayMs)
    }

    private fun checkBoundaryAndRollForward() {
        bgExecutor.execute {
            try {
                val appContext = applicationContext ?: return@execute
                val now = NativeClock.now()

                // 1. If a scheduled Adhan is due/past-due (e.g. OEM throttled AlarmManager), dispatch idempotently.
                val dueAlarm = AdhanAlarmScheduler.findDueStoredAlarm(appContext, nowMillis = now)
                if (dueAlarm != null) {
                    AdhanWakeLockHolder.acquire(appContext, 30_000L)
                    AdhanAlarmReceiver.dispatchAdhanIfNotAlreadyFired(
                        context = appContext,
                        id = dueAlarm.id,
                        triggerAt = dueAlarm.triggerAtMillis,
                        title = dueAlarm.title,
                        body = dueAlarm.body,
                        soundMode = dueAlarm.soundMode,
                        volumeType = dueAlarm.volumeType,
                        prayerKey = dueAlarm.prayerKey,
                    )
                    if (dueAlarm.id != 9999) {
                        AdhanAlarmScheduler.removeAlarm(appContext, dueAlarm.id)
                    }
                    val effectiveNow = maxOf(now, dueAlarm.triggerAtMillis + 1_500L)
                    AdhanAlarmScheduler.syncEngine(appContext, effectiveNow)
                    mainHandler.post { scheduleNextBoundaryCheck() }
                    return@execute
                }

                // 2. Otherwise if the tracked or persisted prayer boundary passed, roll countdown & alarms forward immediately.
                val persistedBoundary = PrayerCountdownNotifier.getLastPostedBoundaryMillis(appContext)
                val effectiveBoundary = when {
                    nextBoundaryMillis > 0L && persistedBoundary > 0L -> minOf(nextBoundaryMillis, persistedBoundary)
                    nextBoundaryMillis > 0L -> nextBoundaryMillis
                    else -> persistedBoundary
                }
                if (effectiveBoundary > 0L && now >= effectiveBoundary) {
                    val effectiveNow = maxOf(now, effectiveBoundary + 1_500L)
                    AdhanAlarmScheduler.syncEngine(appContext, effectiveNow)
                    mainHandler.post { scheduleNextBoundaryCheck() }
                }
            } catch (_: Exception) {}
        }
    }

    private fun registerBoundaryReceiver() {
        if (receiverRegistered) return
        val filter = IntentFilter().apply {
            addAction(Intent.ACTION_SCREEN_ON)
            addAction(Intent.ACTION_USER_PRESENT)
            addAction(Intent.ACTION_TIME_TICK)
        }
        try {
            ContextCompat.registerReceiver(
                this,
                screenAndTickReceiver,
                filter,
                ContextCompat.RECEIVER_EXPORTED,
            )
            receiverRegistered = true
        } catch (_: Exception) {}
    }

    private fun unregisterBoundaryReceiver() {
        if (!receiverRegistered) return
        try {
            unregisterReceiver(screenAndTickReceiver)
        } catch (_: Exception) {}
        receiverRegistered = false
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
