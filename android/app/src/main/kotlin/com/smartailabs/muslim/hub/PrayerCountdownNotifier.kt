package com.smartailabs.muslim.hub

import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.content.Context
import android.content.Intent
import android.graphics.Color
import android.os.Build
import android.os.SystemClock
import android.view.View
import android.widget.RemoteViews
import androidx.core.app.NotificationCompat
import androidx.core.graphics.drawable.IconCompat

/**
 * Builds and dispatches the world-class ongoing Prayer Countdown Notification
 * cleanly offline using OS-native Chronometer countdowns (0% CPU tick drain).
 *
 * Dual adaptive rendering:
 * 1) Android 16+ (API 36+) when user allows Live Updates (`canPostPromotedNotifications`):
 *    Renders native `NotificationCompat.ProgressStyle` with 5 colored daily prayer segments,
 *    a live status-bar chip (`Asr 14m`), and lock-screen promoted placement.
 * 2) Android 7-15 & standard Android 16:
 *    Renders `DecoratedCustomViewStyle` custom collapsed + expanded RemoteViews dashboard
 *    with tabular Chronometer pill, interval ProgressBar, Hijri date, location, urgent <15m
 *    accent, full 5-prayer daily timeline strip, and quick Mute/Open actions.
 */
object PrayerCountdownNotifier {

    const val NOTIFICATION_ID = 7777
    private const val CHANNEL_DASHBOARD_ID = "prayer_ongoing_dashboard_v5"
    private const val CHANNEL_PROMOTED_ID = "prayer_ongoing_promoted_v5"
    private const val URGENT_THRESHOLD_MS = 15 * 60_000L
    internal const val EXPIRY_GRACE_MS = 4_000L

    internal fun computeTimeoutAfterMs(remainingMs: Long): Long {
        return (remainingMs.coerceAtLeast(0L) + EXPIRY_GRACE_MS).coerceAtLeast(2_000L)
    }

    fun update(
        context: Context,
        triggerProgressReschedule: Boolean = false,
        nowMillis: Long = NativeClock.now(),
    ) {
        val appContext = context.applicationContext ?: context
        val config = NativePrayerConfigStore.load(appContext)
        val manager = appContext.getSystemService(Context.NOTIFICATION_SERVICE) as? NotificationManager

        if (config == null || !config.hasLocation) {
            cancel(appContext)
            return
        }

        val now = nowMillis
        // Auto-clear expired 1-prayer mute override once its prayer passes
        if (config.mutedUntilMillis > 0L && now > config.mutedUntilMillis + 15 * 60_000L) {
            NativePrayerConfigStore.clearMuteOverride(appContext)
        }
        val activeConfig = NativePrayerConfigStore.load(appContext) ?: config

        val snapshot = OfflinePrayerCalculator.computeTimelineSnapshot(activeConfig, now) ?: run {
            cancel(appContext)
            return
        }

        val isUrdu = activeConfig.language == "ur"
        val nextName = OfflinePrayerFormatter.prayerName(
            snapshot.nextPrayerKey,
            activeConfig.language,
            snapshot.nextPrayerMillis,
        )
        val nextTimeStr = OfflinePrayerFormatter.formatTime(
            snapshot.nextPrayerMillis,
            activeConfig.is24Hour,
        )
        val prevName = OfflinePrayerFormatter.prayerName(
            snapshot.prevPrayerKey,
            activeConfig.language,
            snapshot.prevPrayerMillis,
        )
        val prevCompactStr = OfflinePrayerFormatter.formatCompactStripTime(
            snapshot.prevPrayerMillis,
            activeConfig.is24Hour,
        )

        val remainingMs = (snapshot.nextPrayerMillis - now).coerceAtLeast(0L)
        val isUrgent = remainingMs <= URGENT_THRESHOLD_MS
        val isMutedOnce = activeConfig.isPrayerMutedOnce(
            snapshot.nextPrayerKey,
            snapshot.nextPrayerMillis,
        )
        val locLabel = activeConfig.locationLabel().ifEmpty {
            if (isUrdu) "مقامی وقت" else "Local Schedule"
        }

        // Sync Home Screen Widget cleanly even when status-bar notification is disabled
        PrayerHomeWidgetProvider.updateFromSnapshot(
            context = appContext,
            config = activeConfig,
            snapshot = snapshot,
            now = now,
        )

        if (!activeConfig.showOngoingNotification || manager == null) {
            cancel(appContext)
            if (triggerProgressReschedule) {
                AdhanAlarmScheduler.scheduleCountdownTicks(appContext, snapshot, nowMillis = now)
            }
            return
        }

        val openAppIntent = (appContext.packageManager.getLaunchIntentForPackage(appContext.packageName)
            ?: Intent(appContext, MainActivity::class.java)).apply {
            addFlags(Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_SINGLE_TOP)
            putExtra(AdhanAlertActivity.EXTRA_TARGET_ROUTE, "/prayer-times/solace")
        }
        val contentPendingIntent = PendingIntent.getActivity(
            appContext,
            NOTIFICATION_ID,
            openAppIntent,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
        )

        val muteIntent = Intent(appContext, AdhanAlarmReceiver::class.java).apply {
            action = AdhanAlarmReceiver.ACTION_TOGGLE_MUTE_NEXT
            putExtra(AdhanAlarmReceiver.EXTRA_PRAYER_KEY, snapshot.nextPrayerKey)
            putExtra(AdhanAlarmReceiver.EXTRA_TRIGGER_AT, snapshot.nextPrayerMillis)
        }
        val mutePendingIntent = PendingIntent.getBroadcast(
            appContext,
            NOTIFICATION_ID + 2,
            muteIntent,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
        )
        val muteActionTitle = if (isMutedOnce) {
            if (isUrdu) "اذان بحال کریں" else "Restore $nextName"
        } else {
            if (isUrdu) "اگلی اذان خاموش" else "Skip Next Adhan"
        }

        val canPromote = Build.VERSION.SDK_INT >= 36 &&
            try {
                manager.canPostPromotedNotifications()
            } catch (_: Exception) {
                false
            }

        val notification = if (canPromote) {
            buildPromotedLiveUpdate(
                context = appContext,
                manager = manager,
                config = activeConfig,
                snapshot = snapshot,
                now = now,
                nextName = nextName,
                nextTimeStr = nextTimeStr,
                prevName = prevName,
                remainingMs = remainingMs,
                isUrgent = isUrgent,
                isMutedOnce = isMutedOnce,
                locLabel = locLabel,
                contentPendingIntent = contentPendingIntent,
                muteActionTitle = muteActionTitle,
                mutePendingIntent = mutePendingIntent,
            )
        } else {
            buildCustomDashboardNotification(
                context = appContext,
                manager = manager,
                config = activeConfig,
                snapshot = snapshot,
                now = now,
                nextName = nextName,
                nextTimeStr = nextTimeStr,
                prevName = prevName,
                prevCompactStr = prevCompactStr,
                remainingMs = remainingMs,
                isUrgent = isUrgent,
                isMutedOnce = isMutedOnce,
                locLabel = locLabel,
                contentPendingIntent = contentPendingIntent,
                muteActionTitle = muteActionTitle,
                mutePendingIntent = mutePendingIntent,
            )
        }

        try {
            manager.notify(NOTIFICATION_ID, notification)
        } catch (_: SecurityException) {
            // POST_NOTIFICATIONS denied by user
        } catch (_: Exception) {}

        PrayerCountdownForegroundService.sync(appContext, enabled = true)

        if (triggerProgressReschedule) {
            AdhanAlarmScheduler.scheduleCountdownTicks(appContext, snapshot, nowMillis = now)
        }
    }

    fun buildCurrentNotification(context: Context, nowMillis: Long = NativeClock.now()): Notification? {
        val appContext = context.applicationContext ?: context
        val config = NativePrayerConfigStore.load(appContext) ?: return null
        if (!config.hasLocation || !config.showOngoingNotification) return null
        val manager = appContext.getSystemService(Context.NOTIFICATION_SERVICE) as? NotificationManager
            ?: return null
        val snapshot = OfflinePrayerCalculator.computeTimelineSnapshot(config, nowMillis) ?: return null

        val isUrdu = config.language == "ur"
        val nextName = OfflinePrayerFormatter.prayerName(snapshot.nextPrayerKey, config.language, snapshot.nextPrayerMillis)
        val nextTimeStr = OfflinePrayerFormatter.formatTime(snapshot.nextPrayerMillis, config.is24Hour)
        val prevName = OfflinePrayerFormatter.prayerName(snapshot.prevPrayerKey, config.language, snapshot.prevPrayerMillis)
        val prevCompactStr = OfflinePrayerFormatter.formatCompactStripTime(snapshot.prevPrayerMillis, config.is24Hour)
        val remainingMs = (snapshot.nextPrayerMillis - nowMillis).coerceAtLeast(0L)
        val isUrgent = remainingMs <= URGENT_THRESHOLD_MS
        val isMutedOnce = config.isPrayerMutedOnce(snapshot.nextPrayerKey, snapshot.nextPrayerMillis)
        val locLabel = config.locationLabel().ifEmpty {
            if (isUrdu) "مقامی وقت" else "Local Schedule"
        }

        val openAppIntent = (appContext.packageManager.getLaunchIntentForPackage(appContext.packageName)
            ?: Intent(appContext, MainActivity::class.java)).apply {
            addFlags(Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_SINGLE_TOP)
            putExtra(AdhanAlertActivity.EXTRA_TARGET_ROUTE, "/prayer-times/solace")
        }
        val contentPendingIntent = PendingIntent.getActivity(
            appContext,
            NOTIFICATION_ID,
            openAppIntent,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
        )
        val muteIntent = Intent(appContext, AdhanAlarmReceiver::class.java).apply {
            action = AdhanAlarmReceiver.ACTION_TOGGLE_MUTE_NEXT
            putExtra(AdhanAlarmReceiver.EXTRA_PRAYER_KEY, snapshot.nextPrayerKey)
            putExtra(AdhanAlarmReceiver.EXTRA_TRIGGER_AT, snapshot.nextPrayerMillis)
        }
        val mutePendingIntent = PendingIntent.getBroadcast(
            appContext,
            NOTIFICATION_ID + 2,
            muteIntent,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
        )
        val muteActionTitle = if (isMutedOnce) {
            if (isUrdu) "اذان بحال کریں" else "Restore $nextName"
        } else {
            if (isUrdu) "اگلی اذان خاموش" else "Skip Next Adhan"
        }

        val canPromote = Build.VERSION.SDK_INT >= 36 &&
            try {
                manager.canPostPromotedNotifications()
            } catch (_: Exception) {
                false
            }

        return if (canPromote) {
            buildPromotedLiveUpdate(
                context = appContext,
                manager = manager,
                config = config,
                snapshot = snapshot,
                now = nowMillis,
                nextName = nextName,
                nextTimeStr = nextTimeStr,
                prevName = prevName,
                remainingMs = remainingMs,
                isUrgent = isUrgent,
                isMutedOnce = isMutedOnce,
                locLabel = locLabel,
                contentPendingIntent = contentPendingIntent,
                muteActionTitle = muteActionTitle,
                mutePendingIntent = mutePendingIntent,
            )
        } else {
            buildCustomDashboardNotification(
                context = appContext,
                manager = manager,
                config = config,
                snapshot = snapshot,
                now = nowMillis,
                nextName = nextName,
                nextTimeStr = nextTimeStr,
                prevName = prevName,
                prevCompactStr = prevCompactStr,
                remainingMs = remainingMs,
                isUrgent = isUrgent,
                isMutedOnce = isMutedOnce,
                locLabel = locLabel,
                contentPendingIntent = contentPendingIntent,
                muteActionTitle = muteActionTitle,
                mutePendingIntent = mutePendingIntent,
            )
        }
    }

    fun cancel(context: Context) {
        val appContext = context.applicationContext ?: context
        PrayerCountdownForegroundService.sync(appContext, enabled = false)
        val manager = appContext.getSystemService(Context.NOTIFICATION_SERVICE) as? NotificationManager
            ?: return
        try {
            manager.cancel(NOTIFICATION_ID)
        } catch (_: Exception) {}
    }

    private fun buildPromotedLiveUpdate(
        context: Context,
        manager: NotificationManager,
        config: NativePrayerConfig,
        snapshot: OfflinePrayerCalculator.PrayerTimelineSnapshot,
        now: Long,
        nextName: String,
        nextTimeStr: String,
        prevName: String,
        remainingMs: Long,
        isUrgent: Boolean,
        isMutedOnce: Boolean,
        locLabel: String,
        contentPendingIntent: PendingIntent,
        muteActionTitle: String,
        mutePendingIntent: PendingIntent,
    ): Notification {
        ensureChannel(
            manager = manager,
            channelId = CHANNEL_PROMOTED_ID,
            name = "Live Prayer Status Chip",
            importance = NotificationManager.IMPORTANCE_DEFAULT,
        )

        val hijriStr = OfflinePrayerFormatter.formatHijriShort(
            OfflinePrayerFormatter.hijriInfoFor(
                now,
                config.hijriCorrectionDays,
            ),
            config.language,
        )
        val isUrdu = config.language == "ur"
        val elapsedPercent = snapshot.progressPercent

        // Map day into 100 units across the 5 daily prayers cleanly
        val passedColor = Color.parseColor("#055C43")
        val activeColor = if (isUrgent) Color.parseColor("#D97706") else Color.parseColor("#10B981")
        val remainingColor = Color.parseColor("#CBD5E1")

        val p = elapsedPercent.coerceIn(1, 99)
        val progressStyle = NotificationCompat.ProgressStyle()
            .setStyledByProgress(false)
            .setProgressSegments(
                listOf(
                    NotificationCompat.ProgressStyle.Segment(p)
                        .setColor(activeColor),
                    NotificationCompat.ProgressStyle.Segment(100 - p)
                        .setColor(remainingColor),
                ),
            )
            .setProgressPoints(
                listOf(
                    NotificationCompat.ProgressStyle.Point(0).setColor(passedColor),
                    NotificationCompat.ProgressStyle.Point(100).setColor(activeColor),
                ),
            )
            .setProgress(elapsedPercent)
            .setProgressTrackerIcon(
                IconCompat.createWithResource(context, R.drawable.ic_stat_muslim_hub),
            )

        val shortDuration = OfflinePrayerFormatter.formatCompactDuration(remainingMs)
        val shortChip = "$nextName · $shortDuration"

        val title = if (isMutedOnce) {
            if (isUrdu) "$nextName · $nextTimeStr (خاموش)" else "$nextName · $nextTimeStr (Muted)"
        } else {
            "$nextName · $nextTimeStr"
        }
        val body = if (isUrdu) {
            "$prevName کے بعد • $elapsedPercent%"
        } else {
            "Since $prevName · $elapsedPercent%"
        }

        val timeoutAfterMs = computeTimeoutAfterMs(remainingMs)

        return NotificationCompat.Builder(context, CHANNEL_PROMOTED_ID)
            .setSmallIcon(R.drawable.ic_stat_muslim_hub)
            .setColor(if (isUrgent) Color.parseColor("#D97706") else Color.parseColor("#055C43"))
            .setContentTitle(title)
            .setContentText(body)
            .setSubText("$hijriStr · $locLabel")
            .setOngoing(true)
            .setOnlyAlertOnce(true)
            .setAutoCancel(false)
            .setSilent(true)
            .setCategory(NotificationCompat.CATEGORY_STATUS)
            .setVisibility(NotificationCompat.VISIBILITY_PUBLIC)
            .setUsesChronometer(remainingMs > 1_000L)
            .setChronometerCountDown(remainingMs > 1_000L)
            .setWhen(snapshot.nextPrayerMillis)
            .setShowWhen(true)
            .setTimeoutAfter(timeoutAfterMs)
            .setShortCriticalText(shortChip)
            .setRequestPromotedOngoing(true)
            .setStyle(progressStyle)
            .setContentIntent(contentPendingIntent)
            .addAction(0, muteActionTitle, mutePendingIntent)
            .build()
    }

    private fun buildCustomDashboardNotification(
        context: Context,
        manager: NotificationManager,
        config: NativePrayerConfig,
        snapshot: OfflinePrayerCalculator.PrayerTimelineSnapshot,
        now: Long,
        nextName: String,
        nextTimeStr: String,
        prevName: String,
        prevCompactStr: String,
        remainingMs: Long,
        isUrgent: Boolean,
        isMutedOnce: Boolean,
        locLabel: String,
        contentPendingIntent: PendingIntent,
        muteActionTitle: String,
        mutePendingIntent: PendingIntent,
    ): Notification {
        ensureChannel(
            manager = manager,
            channelId = CHANNEL_DASHBOARD_ID,
            name = "Live Prayer Countdown",
            importance = NotificationManager.IMPORTANCE_LOW,
        )

        val isUrdu = config.language == "ur"
        val elapsedBase = SystemClock.elapsedRealtime() + remainingMs
        val pct = snapshot.progressPercent
        val hijriStr = OfflinePrayerFormatter.formatHijriShort(
            OfflinePrayerFormatter.hijriInfoFor(now, config.hijriCorrectionDays),
            config.language,
        )

        val accentUrgent = isUrgent || isMutedOnce
        val timerColor = context.getColor(
            if (accentUrgent) R.color.notif_amber else R.color.notif_emerald,
        )
        val horizonBitmap = PrayerArtworkRenderer.renderHorizonArc(
            context = context,
            snapshot = snapshot,
            isUrgent = isUrgent,
        )
        val microBitmap = PrayerArtworkRenderer.renderMicroProgressStrip(
            context = context,
            progressPercent = pct,
            isUrgent = isUrgent,
        )

        // ── Collapsed Card (Restrained & Unboxed on API 24-36) ──────────────────
        val collapsed = RemoteViews(context.packageName, R.layout.notif_prayer_collapsed).apply {
            setTextViewText(R.id.collapsed_title, "$nextName · $nextTimeStr")

            when {
                isMutedOnce -> {
                    setViewVisibility(R.id.collapsed_badge, View.VISIBLE)
                    setTextViewText(R.id.collapsed_badge, if (isUrdu) "خاموش" else "MUTED")
                }
                isUrgent -> {
                    setViewVisibility(R.id.collapsed_badge, View.VISIBLE)
                    setTextViewText(R.id.collapsed_badge, if (isUrdu) "قریب" else "SOON")
                }
                else -> setViewVisibility(R.id.collapsed_badge, View.GONE)
            }

            val cSubtitle = when {
                isMutedOnce -> if (isUrdu) {
                    "اگلی اذان خاموش • $locLabel"
                } else {
                    "Next Adhan skipped · $locLabel"
                }
                isUrgent -> if (isUrdu) {
                    "نماز کا وقت قریب • $hijriStr"
                } else {
                    "Prepare for salah · $locLabel"
                }
                else -> "$locLabel  •  $hijriStr"
            }
            setTextViewText(R.id.collapsed_subtitle, cSubtitle)

            bindCountdownChronometer(
                views = this,
                viewId = R.id.collapsed_chronometer,
                remainingMs = remainingMs,
                elapsedBase = elapsedBase,
                timerColor = timerColor,
            )
            setImageViewBitmap(R.id.collapsed_micro_art, microBitmap)
        }

        // ── Expanded Card (Editorial Celestial Horizon Sanctuary) ───────────────
        val expanded = RemoteViews(context.packageName, R.layout.notif_prayer_expanded).apply {
            setTextViewText(R.id.expanded_location, locLabel)
            setTextViewText(R.id.expanded_hijri, hijriStr)

            setTextViewText(R.id.expanded_prayer_title, "$nextName · $nextTimeStr")
            when {
                isMutedOnce -> {
                    setViewVisibility(R.id.expanded_status_badge, View.VISIBLE)
                    setTextViewText(R.id.expanded_status_badge, if (isUrdu) "خاموش" else "MUTED")
                }
                isUrgent -> {
                    setViewVisibility(R.id.expanded_status_badge, View.VISIBLE)
                    setTextViewText(R.id.expanded_status_badge, if (isUrdu) "قریب" else "SOON")
                }
                else -> setViewVisibility(R.id.expanded_status_badge, View.GONE)
            }

            val windowText = when {
                isMutedOnce -> if (isUrdu) {
                    "اذان خاموش • $prevName $prevCompactStr"
                } else {
                    "Adhan muted · Since $prevName $prevCompactStr"
                }
                else -> if (isUrdu) {
                    "$prevName $prevCompactStr سے جاری • $pct%"
                } else {
                    "Since $prevName $prevCompactStr · $pct%"
                }
            }
            setTextViewText(R.id.expanded_window_info, windowText)

            bindCountdownChronometer(
                views = this,
                viewId = R.id.expanded_chronometer,
                remainingMs = remainingMs,
                elapsedBase = elapsedBase,
                timerColor = timerColor,
            )
            setTextViewText(
                R.id.expanded_timer_caption,
                when {
                    remainingMs <= 0L -> if (isUrdu) "ابھی" else "DUE NOW"
                    else -> if (isUrdu) "باقی" else "REMAINING"
                },
            )

            setImageViewBitmap(R.id.expanded_horizon_art, horizonBitmap)

            bindFivePrayerStrip(
                context = context,
                views = this,
                config = config,
                snapshot = snapshot,
                now = now,
                isUrgent = isUrgent,
            )
        }

        val fallbackTitle = "$nextName · $nextTimeStr"
        val fallbackBody = "$locLabel · $hijriStr"

        val timeoutAfterMs = computeTimeoutAfterMs(remainingMs)

        return NotificationCompat.Builder(context, CHANNEL_DASHBOARD_ID)
            .setSmallIcon(R.drawable.ic_stat_muslim_hub)
            .setColor(Color.parseColor("#055C43"))
            .setContentTitle(fallbackTitle)
            .setContentText(fallbackBody)
            .setOngoing(true)
            .setOnlyAlertOnce(true)
            .setAutoCancel(false)
            .setSilent(true)
            .setPriority(NotificationCompat.PRIORITY_LOW)
            .setCategory(NotificationCompat.CATEGORY_STATUS)
            .setVisibility(NotificationCompat.VISIBILITY_PUBLIC)
            .setTimeoutAfter(timeoutAfterMs)
            .setStyle(NotificationCompat.DecoratedCustomViewStyle())
            .setCustomContentView(collapsed)
            .setCustomBigContentView(expanded)
            .setContentIntent(contentPendingIntent)
            .addAction(0, muteActionTitle, mutePendingIntent)
            .build()
    }

    internal fun bindCountdownChronometer(
        views: RemoteViews,
        viewId: Int,
        remainingMs: Long,
        elapsedBase: Long,
        timerColor: Int,
    ) {
        if (remainingMs > 1_000L) {
            views.setChronometer(viewId, elapsedBase, "%s", true)
            views.setChronometerCountDown(viewId, true)
        } else {
            views.setChronometer(viewId, SystemClock.elapsedRealtime(), "%s", false)
            views.setChronometerCountDown(viewId, false)
            views.setTextViewText(viewId, "00:00")
        }
        views.setTextColor(viewId, timerColor)
    }

    internal fun bindFivePrayerStrip(
        context: Context,
        views: RemoteViews,
        config: NativePrayerConfig,
        snapshot: OfflinePrayerCalculator.PrayerTimelineSnapshot,
        now: Long,
        isUrgent: Boolean,
    ) {
        val afterIsha = now >= snapshot.today.isha
        val stripDay = if (afterIsha) snapshot.tomorrow else snapshot.today
        val isFriday = OfflinePrayerFormatter.isFriday(stripDay.dhuhr)

        val effectiveNextKey = if (snapshot.nextPrayerKey == NativePrayerConfig.KEY_SUNRISE) {
            NativePrayerConfig.KEY_DHUHR
        } else {
            snapshot.nextPrayerKey
        }

        data class StripCell(
            val key: String,
            val colId: Int,
            val lblId: Int,
            val timeId: Int,
            val timeMs: Long,
        )

        val cells = listOf(
            StripCell(NativePrayerConfig.KEY_FAJR, R.id.col_fajr, R.id.lbl_fajr, R.id.time_fajr, stripDay.fajr),
            StripCell(NativePrayerConfig.KEY_DHUHR, R.id.col_dhuhr, R.id.lbl_dhuhr, R.id.time_dhuhr, stripDay.dhuhr),
            StripCell(NativePrayerConfig.KEY_ASR, R.id.col_asr, R.id.lbl_asr, R.id.time_asr, stripDay.asr),
            StripCell(NativePrayerConfig.KEY_MAGHRIB, R.id.col_maghrib, R.id.lbl_maghrib, R.id.time_maghrib, stripDay.maghrib),
            StripCell(NativePrayerConfig.KEY_ISHA, R.id.col_isha, R.id.lbl_isha, R.id.time_isha, stripDay.isha),
        )

        val activeBg = if (isUrgent) R.drawable.notif_pill_amber else R.drawable.notif_pill_emerald
        val activeColor = context.getColor(if (isUrgent) R.color.notif_amber else R.color.notif_emerald)
        val primaryColor = context.getColor(R.color.notif_text_primary)
        val secondaryColor = context.getColor(R.color.notif_text_secondary)
        val mutedColor = context.getColor(R.color.notif_text_muted)

        for (cell in cells) {
            val isNext = effectiveNextKey == cell.key &&
                (snapshot.nextPrayerKey == NativePrayerConfig.KEY_SUNRISE ||
                    kotlin.math.abs(snapshot.nextPrayerMillis - cell.timeMs) < 60_000L)
            val isPassed = cell.timeMs <= now

            val nameStr = OfflinePrayerFormatter.shortStripName(cell.key, config.language, isFriday)
            val timeStr = OfflinePrayerFormatter.formatCompactStripTime(cell.timeMs, config.is24Hour)

            views.setTextViewText(cell.lblId, nameStr)
            views.setTextViewText(cell.timeId, timeStr)

            when {
                isNext -> {
                    views.setInt(cell.colId, "setBackgroundResource", activeBg)
                    views.setTextColor(cell.lblId, activeColor)
                    views.setTextColor(cell.timeId, activeColor)
                }
                isPassed -> {
                    views.setInt(cell.colId, "setBackgroundResource", R.drawable.notif_cell_inactive)
                    views.setTextColor(cell.lblId, mutedColor)
                    views.setTextColor(cell.timeId, mutedColor)
                }
                else -> {
                    views.setInt(cell.colId, "setBackgroundResource", R.drawable.notif_cell_inactive)
                    views.setTextColor(cell.lblId, secondaryColor)
                    views.setTextColor(cell.timeId, primaryColor)
                }
            }
        }
    }

    private fun ensureChannel(
        manager: NotificationManager,
        channelId: String,
        name: String,
        importance: Int,
    ) {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.O) return
        if (manager.getNotificationChannel(channelId) != null) return
        val channel = NotificationChannel(channelId, name, importance).apply {
            description = "Persistent live countdown to upcoming daily prayer times"
            setSound(null, null)
            enableVibration(false)
            setShowBadge(false)
            lockscreenVisibility = Notification.VISIBILITY_PUBLIC
        }
        manager.createNotificationChannel(channel)
    }
}
