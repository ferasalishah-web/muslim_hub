package com.smartailabs.muslim.hub

import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.graphics.Color
import android.media.AudioAttributes
import android.media.RingtoneManager
import android.net.Uri
import android.os.Build
import androidx.core.app.NotificationCompat
import androidx.core.content.ContextCompat
import java.util.concurrent.Executors

/**
 * Private (`exported="false"`) receiver for internal Adhan triggers, rollover boundaries,
 * progress ticks, and notification action buttons. System boot/update broadcasts are
 * handled separately by [AdhanSystemBootReceiver].
 */
class AdhanAlarmReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        val appContext = context.applicationContext ?: context
        when (intent.action) {
            ACTION_ROLLOVER_COUNTDOWN,
            ACTION_REFRESH_PROGRESS,
            -> {
                val targetBoundary = intent.getLongExtra(EXTRA_TRIGGER_AT, 0L)
                val work = Runnable {
                    val now = NativeClock.now()
                    if (intent.action == ACTION_ROLLOVER_COUNTDOWN) {
                        val effectiveNow = if (targetBoundary > 0L) {
                            maxOf(now, targetBoundary + 1_500L)
                        } else {
                            now
                        }
                        AdhanAlarmScheduler.syncEngine(appContext, effectiveNow)
                    } else {
                        PrayerCountdownNotifier.update(
                            appContext,
                            triggerProgressReschedule = true,
                            nowMillis = now,
                        )
                    }
                }
                if (inlineExecutionForTest) {
                    work.run()
                    return
                }
                AdhanWakeLockHolder.acquire(appContext, 10_000L)
                val pendingResult = goAsync()
                BG_EXECUTOR.execute {
                    try {
                        work.run()
                    } finally {
                        AdhanWakeLockHolder.release()
                        pendingResult.finish()
                    }
                }
                return
            }

            ACTION_MARK_PRAYED -> {
                val key = intent.getStringExtra(EXTRA_PRAYER_KEY) ?: ""
                val work = Runnable {
                    if (key.isNotEmpty()) {
                        NativeAmalLogger.markPrayerLoggedToday(appContext, key)
                        PrayerCountdownNotifier.update(appContext)
                        MainActivity.notifyAmalUpdated()
                    }
                }
                if (inlineExecutionForTest) {
                    work.run()
                    return
                }
                AdhanWakeLockHolder.acquire(appContext, 6_000L)
                val pendingResult = goAsync()
                BG_EXECUTOR.execute {
                    try {
                        work.run()
                    } finally {
                        AdhanWakeLockHolder.release()
                        pendingResult.finish()
                    }
                }
                return
            }

            ACTION_TOGGLE_MUTE_NEXT -> {
                val key = intent.getStringExtra(EXTRA_PRAYER_KEY) ?: ""
                val triggerAt = intent.getLongExtra(EXTRA_TRIGGER_AT, 0L)
                val work = Runnable {
                    val current = NativePrayerConfigStore.load(appContext)
                    if (current != null && key.isNotEmpty() && triggerAt > 0L) {
                        if (current.isPrayerMutedOnce(key, triggerAt)) {
                            NativePrayerConfigStore.clearMuteOverride(appContext)
                        } else {
                            NativePrayerConfigStore.updateMuteOverride(appContext, key, triggerAt)
                        }
                        AdhanAlarmScheduler.syncEngine(appContext)
                    }
                }
                if (inlineExecutionForTest) {
                    work.run()
                    return
                }
                AdhanWakeLockHolder.acquire(appContext, 10_000L)
                val pendingResult = goAsync()
                BG_EXECUTOR.execute {
                    try {
                        work.run()
                    } finally {
                        AdhanWakeLockHolder.release()
                        pendingResult.finish()
                    }
                }
                return
            }

            ACTION_FIRE_ADHAN -> {
                // Hold CPU WakeLock immediately before anything can sleep between receiver exit & service start
                AdhanWakeLockHolder.acquire(appContext, 30_000L)

                val id = intent.getIntExtra(EXTRA_ID, -1)
                val triggerAt = intent.getLongExtra(EXTRA_TRIGGER_AT, 0L)
                val title = intent.getStringExtra(EXTRA_TITLE) ?: "Prayer Time"
                val body = intent.getStringExtra(EXTRA_BODY) ?: ""
                val soundMode = intent.getStringExtra(EXTRA_SOUND_MODE) ?: "adhan"
                val volumeType = intent.getStringExtra(EXTRA_VOLUME_TYPE) ?: "alarm"
                val prayerKey = intent.getStringExtra(EXTRA_PRAYER_KEY) ?: ""

                if (id >= 0) {
                    AdhanAlarmScheduler.removeAlarm(appContext, id)
                }

                // Clear 1-time mute override after this prayer arrived
                val config = NativePrayerConfigStore.load(appContext)
                if (config != null && prayerKey.isNotEmpty() &&
                    config.isPrayerMutedOnce(prayerKey, triggerAt)
                ) {
                    NativePrayerConfigStore.clearMuteOverride(appContext)
                }

                // Stale-Alarm Dropper:
                // - Up to 15 min delay (e.g. minor OEM Doze): still play full Adhan.
                // - 15..45 min delay: post a prayer banner without blasting full late audio.
                // - Over 45 min delay (e.g. phone turned off for hours): drop cleanly.
                val lagMs = NativeClock.now() - triggerAt
                if (triggerAt <= 0L || lagMs > MAX_BANNER_WINDOW_MS) {
                    AdhanWakeLockHolder.release()
                    return
                }

                // Dispatch Adhan audio/notification FIRST so syncEngine never races or delays it.
                dispatchAdhanIfNotAlreadyFired(
                    context = appContext,
                    id = id,
                    triggerAt = triggerAt,
                    title = title,
                    body = body,
                    soundMode = soundMode,
                    volumeType = volumeType,
                    prayerKey = prayerKey,
                )

                // Chain next 48h alarms + roll countdown notification forward past this prayer boundary
                val effectiveNow = maxOf(NativeClock.now(), triggerAt + 1_500L)
                if (inlineExecutionForTest) {
                    if (id != 9999) {
                        AdhanAlarmScheduler.syncEngine(appContext, effectiveNow)
                    }
                } else {
                    val pendingResult = goAsync()
                    BG_EXECUTOR.execute {
                        try {
                            if (id != 9999) {
                                AdhanAlarmScheduler.syncEngine(appContext, effectiveNow)
                            }
                        } finally {
                            pendingResult.finish()
                        }
                    }
                }
            }
        }
    }

    private fun postFallbackNotification(
        context: Context,
        id: Int,
        title: String,
        body: String,
        soundMode: String,
        volumeType: String,
        prayerKey: String,
    ) {
        val manager = context.getSystemService(Context.NOTIFICATION_SERVICE) as? NotificationManager
            ?: return

        val isAdhan = soundMode == "adhan"
        val isAlarmVolume = isAdhan && volumeType == "alarm"
        val channelId = when {
            isAdhan && isAlarmVolume -> FALLBACK_ADHAN_ALARM_CHANNEL_ID
            isAdhan -> FALLBACK_ADHAN_NOTIF_CHANNEL_ID
            else -> FALLBACK_DEFAULT_CHANNEL_ID
        }

        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O &&
            manager.getNotificationChannel(channelId) == null
        ) {
            val channelName = when {
                isAdhan && isAlarmVolume -> "Prayer Times - Adhan (Alarm Volume)"
                isAdhan -> "Prayer Times - Adhan (Notification Volume)"
                else -> "Prayer Times - Default"
            }
            val soundUri: Uri? = if (isAdhan) {
                Uri.parse("android.resource://${context.packageName}/${R.raw.azan1}")
            } else {
                RingtoneManager.getDefaultUri(RingtoneManager.TYPE_NOTIFICATION)
            }
            val usage = if (isAlarmVolume) {
                AudioAttributes.USAGE_ALARM
            } else {
                AudioAttributes.USAGE_NOTIFICATION
            }
            val attrs = AudioAttributes.Builder()
                .setUsage(usage)
                .setContentType(AudioAttributes.CONTENT_TYPE_SONIFICATION)
                .build()

            val channel = NotificationChannel(
                channelId,
                channelName,
                NotificationManager.IMPORTANCE_HIGH,
            ).apply {
                setSound(soundUri, attrs)
                enableVibration(true)
                lockscreenVisibility = Notification.VISIBILITY_PUBLIC
            }
            manager.createNotificationChannel(channel)
        }

        val notifId = if (id >= 0) id else 9101
        val launchIntent = (context.packageManager.getLaunchIntentForPackage(context.packageName)
            ?: Intent(context, MainActivity::class.java)).apply {
            putExtra(AdhanAlertActivity.EXTRA_TARGET_ROUTE, "/prayer-times/solace")
        }
        val contentIntent = PendingIntent.getActivity(
            context,
            notifId,
            launchIntent,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
        )

        val builder = NotificationCompat.Builder(context, channelId)
            .setSmallIcon(R.drawable.ic_stat_muslim_hub)
            .setColor(Color.parseColor("#055C43"))
            .setContentTitle(title)
            .setContentText(body)
            .setStyle(NotificationCompat.BigTextStyle().bigText(body))
            .setCategory(NotificationCompat.CATEGORY_ALARM)
            .setPriority(NotificationCompat.PRIORITY_MAX)
            .setVisibility(NotificationCompat.VISIBILITY_PUBLIC)
            .setAutoCancel(true)
            .setContentIntent(contentIntent)

        if (isAdhan) {
            builder.setSound(Uri.parse("android.resource://${context.packageName}/${R.raw.azan1}"))
            val canFsi = Build.VERSION.SDK_INT < Build.VERSION_CODES.UPSIDE_DOWN_CAKE ||
                try {
                    manager.canUseFullScreenIntent()
                } catch (_: Exception) {
                    false
                }
            if (canFsi) {
                val fsiIntent = Intent(context, AdhanAlertActivity::class.java).apply {
                    putExtra(EXTRA_TITLE, title)
                    putExtra(EXTRA_BODY, body)
                    putExtra(EXTRA_PRAYER_KEY, prayerKey)
                }
                val fsiPi = PendingIntent.getActivity(
                    context,
                    notifId + 500,
                    fsiIntent,
                    PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
                )
                builder.setFullScreenIntent(fsiPi, true)
            }
        } else {
            RingtoneManager.getDefaultUri(RingtoneManager.TYPE_NOTIFICATION)?.let {
                builder.setSound(it)
            }
        }

        try {
            manager.notify(notifId, builder.build())
        } catch (_: SecurityException) {}
    }

    private fun postSilentNotification(
        context: Context,
        id: Int,
        title: String,
        body: String,
    ) {
        val manager = context.getSystemService(Context.NOTIFICATION_SERVICE) as? NotificationManager
            ?: return

        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            val channel = NotificationChannel(
                SILENT_CHANNEL_ID,
                "Prayer Times - Silent",
                NotificationManager.IMPORTANCE_HIGH,
            ).apply {
                setSound(null, null)
                enableVibration(false)
            }
            manager.createNotificationChannel(channel)
        }

        val launchIntent = context.packageManager.getLaunchIntentForPackage(context.packageName)
            ?: Intent(context, MainActivity::class.java)
        val contentIntent = PendingIntent.getActivity(
            context,
            if (id >= 0) id else 9100,
            launchIntent,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
        )

        val notification = NotificationCompat.Builder(context, SILENT_CHANNEL_ID)
            .setSmallIcon(R.drawable.ic_stat_muslim_hub)
            .setColor(Color.parseColor("#055C43"))
            .setContentTitle(title)
            .setContentText(body)
            .setStyle(NotificationCompat.BigTextStyle().bigText(body))
            .setCategory(NotificationCompat.CATEGORY_ALARM)
            .setPriority(NotificationCompat.PRIORITY_HIGH)
            .setAutoCancel(true)
            .setSilent(true)
            .setContentIntent(contentIntent)
            .build()

        try {
            manager.notify(if (id >= 0) id else 9100, notification)
        } catch (_: SecurityException) {}
    }

    companion object {
        const val ACTION_FIRE_ADHAN = "com.smartailabs.muslim.hub.ACTION_FIRE_ADHAN"
        const val ACTION_ROLLOVER_COUNTDOWN = "com.smartailabs.muslim.hub.ACTION_ROLLOVER_COUNTDOWN"
        const val ACTION_REFRESH_PROGRESS = "com.smartailabs.muslim.hub.ACTION_REFRESH_PROGRESS"
        const val ACTION_TOGGLE_MUTE_NEXT = "com.smartailabs.muslim.hub.ACTION_TOGGLE_MUTE_NEXT"
        const val ACTION_MARK_PRAYED = "com.smartailabs.muslim.hub.ACTION_MARK_PRAYED"

        const val EXTRA_ID = "id"
        const val EXTRA_TRIGGER_AT = "triggerAtMillis"
        const val EXTRA_TITLE = "title"
        const val EXTRA_BODY = "body"
        const val EXTRA_SOUND_MODE = "soundMode"
        const val EXTRA_VOLUME_TYPE = "volumeType"
        const val EXTRA_PRAYER_KEY = "prayerKey"

        private val BG_EXECUTOR = Executors.newSingleThreadExecutor()

        @Volatile
        internal var inlineExecutionForTest: Boolean = false

        private const val FULL_ADHAN_WINDOW_MS = 15 * 60 * 1000L
        private const val MAX_BANNER_WINDOW_MS = 45 * 60 * 1000L
        private const val DEDUP_PREFS = "muslim_hub_adhan_dispatch_dedup"
        private const val KEY_LAST_FIRED_TOKEN = "last_fired_token"
        private const val SILENT_CHANNEL_ID = "prayer_silent_v4"
        private const val FALLBACK_ADHAN_ALARM_CHANNEL_ID = "prayer_adhan_azan1_v4_alarm"
        private const val FALLBACK_ADHAN_NOTIF_CHANNEL_ID = "prayer_adhan_azan1_v4_notif"
        private const val FALLBACK_DEFAULT_CHANNEL_ID = "prayer_default_v4"

        /**
         * Idempotently claims and dispatches an Adhan alert so dual triggers
         * (AlarmManager + ForegroundService boundary guard) never double-play the same prayer.
         * Returns true if this call claimed and dispatched the alert.
         */
        @Synchronized
        fun dispatchAdhanIfNotAlreadyFired(
            context: Context,
            id: Int,
            triggerAt: Long,
            title: String,
            body: String,
            soundMode: String,
            volumeType: String,
            prayerKey: String,
        ): Boolean {
            val appContext = context.applicationContext ?: context
            if (id != 9999 && triggerAt > 0L) {
                val token = "$prayerKey:$triggerAt"
                val storageCtx = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.N &&
                    !appContext.isDeviceProtectedStorage
                ) {
                    appContext.createDeviceProtectedStorageContext()
                } else {
                    appContext
                }
                val prefs = storageCtx.getSharedPreferences(DEDUP_PREFS, Context.MODE_PRIVATE)
                if (prefs.getString(KEY_LAST_FIRED_TOKEN, null) == token) {
                    AdhanWakeLockHolder.release()
                    return false
                }
                prefs.edit().putString(KEY_LAST_FIRED_TOKEN, token).apply()
            }

            val lagMs = NativeClock.now() - triggerAt
            if (soundMode == "silent") {
                AdhanAlarmReceiver().postSilentNotification(appContext, id, title, body)
                AdhanWakeLockHolder.release()
                return true
            }
            if (lagMs > FULL_ADHAN_WINDOW_MS) {
                AdhanAlarmReceiver().postFallbackNotification(
                    context = appContext,
                    id = id,
                    title = title,
                    body = body,
                    soundMode = "default",
                    volumeType = "notification",
                    prayerKey = prayerKey,
                )
                AdhanWakeLockHolder.release()
                return true
            }

            val serviceIntent = Intent(appContext, AdhanForegroundService::class.java).apply {
                action = AdhanForegroundService.ACTION_START_ADHAN
                putExtra(EXTRA_ID, id)
                putExtra(EXTRA_TITLE, title)
                putExtra(EXTRA_BODY, body)
                putExtra(EXTRA_SOUND_MODE, soundMode)
                putExtra(EXTRA_VOLUME_TYPE, volumeType)
                putExtra(EXTRA_PRAYER_KEY, prayerKey)
            }
            try {
                ContextCompat.startForegroundService(appContext, serviceIntent)
            } catch (_: Exception) {
                AdhanAlarmReceiver().postFallbackNotification(
                    context = appContext,
                    id = id,
                    title = title,
                    body = body,
                    soundMode = soundMode,
                    volumeType = volumeType,
                    prayerKey = prayerKey,
                )
                AdhanWakeLockHolder.release()
            }
            return true
        }
    }
}
