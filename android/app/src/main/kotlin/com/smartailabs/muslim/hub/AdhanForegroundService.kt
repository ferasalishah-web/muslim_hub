package com.smartailabs.muslim.hub

import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.app.Service
import android.content.Context
import android.content.Intent
import android.content.pm.ServiceInfo
import android.graphics.Color
import android.media.AudioAttributes
import android.media.AudioFocusRequest
import android.media.AudioManager
import android.media.MediaPlayer
import android.media.RingtoneManager
import android.net.Uri
import android.os.Build
import android.os.Handler
import android.os.IBinder
import android.os.Looper
import androidx.core.app.NotificationCompat

class AdhanForegroundService : Service() {
    private var mediaPlayer: MediaPlayer? = null
    private var audioFocusRequest: AudioFocusRequest? = null
    private val mainHandler = Handler(Looper.getMainLooper())
    private var fadeRunnable: Runnable? = null

    override fun onBind(intent: Intent?): IBinder? = null

    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        if (intent?.action == ACTION_STOP_ADHAN) {
            stopAndRelease()
            return START_NOT_STICKY
        }

        val id = intent?.getIntExtra(AdhanAlarmReceiver.EXTRA_ID, -1) ?: -1
        val title = intent?.getStringExtra(AdhanAlarmReceiver.EXTRA_TITLE) ?: "Prayer Time"
        val body = intent?.getStringExtra(AdhanAlarmReceiver.EXTRA_BODY) ?: ""
        val soundMode = intent?.getStringExtra(AdhanAlarmReceiver.EXTRA_SOUND_MODE) ?: "adhan"
        val volumeType = intent?.getStringExtra(AdhanAlarmReceiver.EXTRA_VOLUME_TYPE) ?: "alarm"
        val prayerKey = intent?.getStringExtra(AdhanAlarmReceiver.EXTRA_PRAYER_KEY) ?: ""

        ensureChannel()
        val notification = buildNotification(
            title = title,
            body = body,
            prayerKey = prayerKey,
            showStopAction = true,
            allowFullScreen = soundMode == "adhan",
        )
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
            startForeground(
                FOREGROUND_NOTIFICATION_ID,
                notification,
                ServiceInfo.FOREGROUND_SERVICE_TYPE_MEDIA_PLAYBACK,
            )
        } else {
            startForeground(FOREGROUND_NOTIFICATION_ID, notification)
        }

        activeTitle = title
        isAdhanPlaying = true
        startedAtMillis = System.currentTimeMillis()
        AdhanWakeLockHolder.extend(this, 4 * 60_000L)
        playSoundAsync(soundMode, volumeType, id, title, body, prayerKey)
        return START_NOT_STICKY
    }

    private fun playSoundAsync(
        soundMode: String,
        volumeType: String,
        alarmId: Int,
        title: String,
        body: String,
        prayerKey: String,
    ) {
        releasePlayerAndFocus()

        val usage = if (volumeType == "notification") {
            AudioAttributes.USAGE_NOTIFICATION
        } else {
            AudioAttributes.USAGE_ALARM
        }

        val audioAttributes = AudioAttributes.Builder()
            .setUsage(usage)
            .setContentType(AudioAttributes.CONTENT_TYPE_MUSIC)
            .build()

        requestAudioFocus(audioAttributes, usage)

        try {
            val player = MediaPlayer()
            player.setAudioAttributes(audioAttributes)
            if (soundMode == "default") {
                val uri = RingtoneManager.getDefaultUri(RingtoneManager.TYPE_NOTIFICATION)
                    ?: RingtoneManager.getDefaultUri(RingtoneManager.TYPE_ALARM)
                if (uri == null) {
                    postBannerFallback(alarmId, title, body, prayerKey)
                    stopAndRelease()
                    return
                }
                player.setDataSource(this, uri)
            } else {
                val uri = Uri.parse("android.resource://$packageName/${R.raw.azan1}")
                player.setDataSource(this, uri)
            }

            player.setOnPreparedListener { mp ->
                if (mediaPlayer !== mp) return@setOnPreparedListener
                if (soundMode == "adhan") {
                    mp.setVolume(0.38f, 0.38f)
                    mp.start()
                    startGentleVolumeFadeIn(mp)
                } else {
                    mp.start()
                }
            }
            player.setOnCompletionListener { stopAndRelease() }
            player.setOnErrorListener { _, _, _ ->
                postBannerFallback(alarmId, title, body, prayerKey)
                stopAndRelease()
                true
            }
            mediaPlayer = player
            player.prepareAsync()
        } catch (_: Exception) {
            postBannerFallback(alarmId, title, body, prayerKey)
            stopAndRelease()
        }
    }

    private fun startGentleVolumeFadeIn(mp: MediaPlayer) {
        cancelFade()
        var step = 0
        val totalSteps = 5
        val r = object : Runnable {
            override fun run() {
                if (mediaPlayer !== mp) return
                step++
                val v = (0.38f + (0.62f * (step.toFloat() / totalSteps))).coerceAtMost(1.0f)
                try {
                    mp.setVolume(v, v)
                } catch (_: Exception) {
                    return
                }
                if (step < totalSteps) {
                    mainHandler.postDelayed(this, 180L)
                }
            }
        }
        fadeRunnable = r
        mainHandler.postDelayed(r, 180L)
    }

    private fun cancelFade() {
        fadeRunnable?.let { mainHandler.removeCallbacks(it) }
        fadeRunnable = null
    }

    private fun postBannerFallback(alarmId: Int, title: String, body: String, prayerKey: String) {
        val manager = getSystemService(Context.NOTIFICATION_SERVICE) as? NotificationManager
            ?: return
        val fallbackId = if (alarmId >= 0) alarmId else 9102
        val notification = buildNotification(
            title = title,
            body = body,
            prayerKey = prayerKey,
            showStopAction = false,
            allowFullScreen = false,
        )
        try {
            manager.notify(fallbackId, notification)
        } catch (_: SecurityException) {}
    }

    private fun requestAudioFocus(audioAttributes: AudioAttributes, usage: Int) {
        val audioManager = getSystemService(Context.AUDIO_SERVICE) as? AudioManager ?: return
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            val request = AudioFocusRequest.Builder(AudioManager.AUDIOFOCUS_GAIN_TRANSIENT)
                .setAudioAttributes(audioAttributes)
                .setOnAudioFocusChangeListener { change ->
                    if (change == AudioManager.AUDIOFOCUS_LOSS) {
                        stopAndRelease()
                    }
                }
                .build()
            audioFocusRequest = request
            audioManager.requestAudioFocus(request)
        } else {
            @Suppress("DEPRECATION")
            val stream = if (usage == AudioAttributes.USAGE_NOTIFICATION) {
                AudioManager.STREAM_NOTIFICATION
            } else {
                AudioManager.STREAM_ALARM
            }
            @Suppress("DEPRECATION")
            audioManager.requestAudioFocus(null, stream, AudioManager.AUDIOFOCUS_GAIN_TRANSIENT)
        }
    }

    private fun ensureChannel() {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.O) return
        val manager = getSystemService(Context.NOTIFICATION_SERVICE) as? NotificationManager
            ?: return
        if (manager.getNotificationChannel(CHANNEL_ID) != null) return

        val channel = NotificationChannel(
            CHANNEL_ID,
            "Adhan Playback",
            NotificationManager.IMPORTANCE_HIGH,
        ).apply {
            description = "Exact prayer time Adhan playback"
            setSound(null, null)
            enableVibration(true)
            lockscreenVisibility = Notification.VISIBILITY_PUBLIC
        }
        manager.createNotificationChannel(channel)
    }

    private fun buildNotification(
        title: String,
        body: String,
        prayerKey: String,
        showStopAction: Boolean,
        allowFullScreen: Boolean,
    ): Notification {
        val manager = getSystemService(Context.NOTIFICATION_SERVICE) as? NotificationManager
        val launchIntent = (packageManager.getLaunchIntentForPackage(packageName)
            ?: Intent(this, MainActivity::class.java)).apply {
            putExtra(AdhanAlertActivity.EXTRA_TARGET_ROUTE, "/prayer-times/solace")
        }
        val contentIntent = PendingIntent.getActivity(
            this,
            FOREGROUND_NOTIFICATION_ID,
            launchIntent,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
        )

        val builder = NotificationCompat.Builder(this, CHANNEL_ID)
            .setSmallIcon(R.drawable.ic_stat_muslim_hub)
            .setColor(Color.parseColor("#055C43"))
            .setContentTitle(title)
            .setContentText(body)
            .setStyle(NotificationCompat.BigTextStyle().bigText(body))
            .setCategory(NotificationCompat.CATEGORY_ALARM)
            .setPriority(NotificationCompat.PRIORITY_MAX)
            .setVisibility(NotificationCompat.VISIBILITY_PUBLIC)
            .setForegroundServiceBehavior(NotificationCompat.FOREGROUND_SERVICE_IMMEDIATE)
            .setOngoing(showStopAction)
            .setAutoCancel(!showStopAction)
            .setSilent(true)
            .setContentIntent(contentIntent)

        if (allowFullScreen) {
            val canFsi = Build.VERSION.SDK_INT < Build.VERSION_CODES.UPSIDE_DOWN_CAKE ||
                try {
                    manager?.canUseFullScreenIntent() == true
                } catch (_: Exception) {
                    false
                }
            if (canFsi) {
                val fsiIntent = Intent(this, AdhanAlertActivity::class.java).apply {
                    putExtra(AdhanAlarmReceiver.EXTRA_TITLE, title)
                    putExtra(AdhanAlarmReceiver.EXTRA_BODY, body)
                    putExtra(AdhanAlarmReceiver.EXTRA_PRAYER_KEY, prayerKey)
                }
                val fsiPendingIntent = PendingIntent.getActivity(
                    this,
                    FOREGROUND_NOTIFICATION_ID + 2,
                    fsiIntent,
                    PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
                )
                builder.setFullScreenIntent(fsiPendingIntent, true)
            }
        }

        if (showStopAction) {
            val stopIntent = Intent(this, AdhanForegroundService::class.java).apply {
                action = ACTION_STOP_ADHAN
            }
            val stopPendingIntent = PendingIntent.getService(
                this,
                FOREGROUND_NOTIFICATION_ID + 1,
                stopIntent,
                PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
            )
            builder.addAction(
                R.drawable.ic_stat_muslim_hub,
                "Stop Adhan",
                stopPendingIntent,
            )
        }

        return builder.build()
    }

    private fun releasePlayerAndFocus() {
        cancelFade()
        try {
            mediaPlayer?.apply {
                setOnPreparedListener(null)
                setOnCompletionListener(null)
                setOnErrorListener(null)
                if (isPlaying) stop()
                reset()
                release()
            }
        } catch (_: Exception) {}
        mediaPlayer = null

        val audioManager = getSystemService(Context.AUDIO_SERVICE) as? AudioManager
        if (audioManager != null) {
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                audioFocusRequest?.let { audioManager.abandonAudioFocusRequest(it) }
                audioFocusRequest = null
            } else {
                @Suppress("DEPRECATION")
                audioManager.abandonAudioFocus(null)
            }
        }
    }

    private fun stopAndRelease() {
        isAdhanPlaying = false
        activeTitle = ""
        startedAtMillis = 0L
        releasePlayerAndFocus()
        AdhanWakeLockHolder.release()
        AdhanAlertActivity.dismissIfOpen(this)
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.N) {
            stopForeground(STOP_FOREGROUND_REMOVE)
        } else {
            @Suppress("DEPRECATION")
            stopForeground(true)
        }
        val manager = getSystemService(Context.NOTIFICATION_SERVICE) as? NotificationManager
        manager?.cancel(FOREGROUND_NOTIFICATION_ID)
        PrayerCountdownNotifier.update(this, triggerProgressReschedule = false)
        stopSelf()
    }

    override fun onDestroy() {
        isAdhanPlaying = false
        activeTitle = ""
        startedAtMillis = 0L
        releasePlayerAndFocus()
        AdhanWakeLockHolder.release()
        super.onDestroy()
    }

    companion object {
        const val ACTION_START_ADHAN = "com.smartailabs.muslim.hub.ACTION_START_ADHAN"
        const val ACTION_STOP_ADHAN = "com.smartailabs.muslim.hub.ACTION_STOP_ADHAN"
        private const val CHANNEL_ID = "prayer_native_adhan_playback_v1"
        private const val FOREGROUND_NOTIFICATION_ID = 7788

        @Volatile
        var isAdhanPlaying: Boolean = false
            private set

        @Volatile
        var activeTitle: String = ""
            private set

        @Volatile
        var startedAtMillis: Long = 0L
            private set
    }
}
