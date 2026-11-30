package com.smartailabs.muslim.hub

import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.os.Bundle
import android.os.SystemClock
import android.view.View
import android.widget.RemoteViews

/**
 * Living Celestial Home Screen Widget for Muslim Hub.
 * Computes schedules strictly offline via [OfflinePrayerCalculator], adapts responsively
 * between sleek compact bars (4x1 / 3x1) and full solar-horizon sanctuary cards (4x2),
 * and ticks live to the second on the home launcher using an OS-native Chronometer.
 */
class PrayerHomeWidgetProvider : AppWidgetProvider() {

    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray,
    ) {
        refreshIds(context, appWidgetManager, appWidgetIds)
    }

    override fun onAppWidgetOptionsChanged(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetId: Int,
        newOptions: Bundle?,
    ) {
        super.onAppWidgetOptionsChanged(context, appWidgetManager, appWidgetId, newOptions)
        refreshIds(context, appWidgetManager, intArrayOf(appWidgetId))
    }

    companion object {
        private const val PREFS_NAME = "muslim_hub_prayer_widget"
        private const val KEY_PRAYER_NAME = "prayer_name"
        private const val KEY_PRAYER_TIME = "prayer_time"
        private const val KEY_SUBTITLE = "subtitle"
        private const val COMPACT_HEIGHT_THRESHOLD_DP = 100
        private const val URGENT_THRESHOLD_MS = 15 * 60_000L

        fun updateWidgetData(
            context: Context,
            prayerName: String,
            prayerTime: String,
            subtitle: String,
        ) {
            val prefs = context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
            prefs.edit()
                .putString(KEY_PRAYER_NAME, prayerName)
                .putString(KEY_PRAYER_TIME, prayerTime)
                .putString(KEY_SUBTITLE, subtitle)
                .apply()

            val manager = AppWidgetManager.getInstance(context)
            val ids = manager.getAppWidgetIds(
                ComponentName(context, PrayerHomeWidgetProvider::class.java),
            )
            if (ids.isEmpty()) return
            refreshIds(context, manager, ids)
        }

        internal fun updateFromSnapshot(
            context: Context,
            config: NativePrayerConfig,
            snapshot: OfflinePrayerCalculator.PrayerTimelineSnapshot,
            now: Long = System.currentTimeMillis(),
        ) {
            val prayerName = OfflinePrayerFormatter.prayerName(
                snapshot.nextPrayerKey,
                config.language,
                snapshot.nextPrayerMillis,
            )
            val prayerTime = OfflinePrayerFormatter.formatTime(
                snapshot.nextPrayerMillis,
                config.is24Hour,
            )
            val locLabel = config.locationLabel().ifEmpty {
                if (config.language == "ur") "مقامی وقت" else "Local Schedule"
            }

            context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE).edit()
                .putString(KEY_PRAYER_NAME, prayerName)
                .putString(KEY_PRAYER_TIME, prayerTime)
                .putString(KEY_SUBTITLE, locLabel)
                .apply()

            val manager = AppWidgetManager.getInstance(context)
            val ids = manager.getAppWidgetIds(
                ComponentName(context, PrayerHomeWidgetProvider::class.java),
            )
            if (ids.isEmpty()) return
            for (id in ids) {
                bindSnapshotWidget(
                    context = context,
                    appWidgetManager = manager,
                    appWidgetId = id,
                    config = config,
                    snapshot = snapshot,
                    now = now,
                    nextName = prayerName,
                    nextTime = prayerTime,
                    locLabel = locLabel,
                )
            }
        }

        private fun refreshIds(
            context: Context,
            appWidgetManager: AppWidgetManager,
            appWidgetIds: IntArray,
        ) {
            if (appWidgetIds.isEmpty()) return
            val now = System.currentTimeMillis()
            val config = NativePrayerConfigStore.load(context)
            val snapshot = if (config != null && config.hasLocation) {
                OfflinePrayerCalculator.computeTimelineSnapshot(config, now)
            } else {
                null
            }

            if (config != null && snapshot != null) {
                val prayerName = OfflinePrayerFormatter.prayerName(
                    snapshot.nextPrayerKey,
                    config.language,
                    snapshot.nextPrayerMillis,
                )
                val prayerTime = OfflinePrayerFormatter.formatTime(
                    snapshot.nextPrayerMillis,
                    config.is24Hour,
                )
                val locLabel = config.locationLabel().ifEmpty {
                    if (config.language == "ur") "مقامی وقت" else "Local Schedule"
                }
                context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE).edit()
                    .putString(KEY_PRAYER_NAME, prayerName)
                    .putString(KEY_PRAYER_TIME, prayerTime)
                    .putString(KEY_SUBTITLE, locLabel)
                    .apply()

                for (appWidgetId in appWidgetIds) {
                    bindSnapshotWidget(
                        context = context,
                        appWidgetManager = appWidgetManager,
                        appWidgetId = appWidgetId,
                        config = config,
                        snapshot = snapshot,
                        now = now,
                        nextName = prayerName,
                        nextTime = prayerTime,
                        locLabel = locLabel,
                    )
                }
                AdhanAlarmScheduler.scheduleCountdownTicks(context, snapshot, nowMillis = now)
            } else {
                for (appWidgetId in appWidgetIds) {
                    bindFallbackWidget(context, appWidgetManager, appWidgetId)
                }
            }
        }

        private fun bindSnapshotWidget(
            context: Context,
            appWidgetManager: AppWidgetManager,
            appWidgetId: Int,
            config: NativePrayerConfig,
            snapshot: OfflinePrayerCalculator.PrayerTimelineSnapshot,
            now: Long,
            nextName: String,
            nextTime: String,
            locLabel: String,
        ) {
            val options = appWidgetManager.getAppWidgetOptions(appWidgetId)
            val minHeightDp = options.getInt(AppWidgetManager.OPTION_APPWIDGET_MIN_HEIGHT, 120)
            val isCompact = minHeightDp < COMPACT_HEIGHT_THRESHOLD_DP

            val isUrdu = config.language == "ur"
            val remainingMs = (snapshot.nextPrayerMillis - now).coerceAtLeast(0L)
            val isUrgent = remainingMs <= URGENT_THRESHOLD_MS
            val pct = snapshot.progressPercent
            val elapsedBase = SystemClock.elapsedRealtime() + remainingMs

            val hijriStr = OfflinePrayerFormatter.formatHijriShort(
                OfflinePrayerFormatter.hijriInfoFor(now, config.hijriCorrectionDays),
                config.language,
            )
            val prevName = OfflinePrayerFormatter.prayerName(
                snapshot.prevPrayerKey,
                config.language,
                snapshot.prevPrayerMillis,
            )
            val prevCompact = OfflinePrayerFormatter.formatCompactStripTime(
                snapshot.prevPrayerMillis,
                config.is24Hour,
            )
            val accentColor = context.getColor(
                if (isUrgent) R.color.notif_amber else R.color.notif_emerald,
            )

            val views = RemoteViews(context.packageName, R.layout.prayer_home_widget).apply {
                setTextViewText(R.id.widget_prayer_name, nextName)
                setTextViewText(R.id.widget_prayer_time, "·  $nextTime")
                setTextColor(R.id.widget_prayer_time, accentColor)

                setViewVisibility(R.id.widget_timer_col, View.VISIBLE)
                PrayerCountdownNotifier.bindCountdownChronometer(
                    views = this,
                    viewId = R.id.widget_chronometer,
                    remainingMs = remainingMs,
                    elapsedBase = elapsedBase,
                    timerColor = accentColor,
                )
                setTextViewText(
                    R.id.widget_timer_caption,
                    when {
                        remainingMs <= 0L -> if (isUrdu) "ابھی" else "DUE NOW"
                        else -> if (isUrdu) "باقی" else "REMAINING"
                    },
                )

                if (isCompact) {
                    setViewVisibility(R.id.widget_header_row, View.GONE)
                    setViewVisibility(R.id.widget_horizon_art, View.GONE)
                    setViewVisibility(R.id.widget_prayer_strip, View.GONE)
                    setViewVisibility(R.id.widget_compact_art, View.VISIBLE)
                    setTextViewText(R.id.widget_prayer_subtitle, "$locLabel · $hijriStr")

                    val microBitmap = PrayerArtworkRenderer.renderMicroProgressStrip(
                        context = context,
                        progressPercent = pct,
                        isUrgent = isUrgent,
                    )
                    setImageViewBitmap(R.id.widget_compact_art, microBitmap)
                } else {
                    setViewVisibility(R.id.widget_header_row, View.VISIBLE)
                    setViewVisibility(R.id.widget_horizon_art, View.VISIBLE)
                    setViewVisibility(R.id.widget_prayer_strip, View.VISIBLE)
                    setViewVisibility(R.id.widget_compact_art, View.GONE)

                    setTextViewText(R.id.widget_location, locLabel)
                    setTextViewText(R.id.widget_hijri, hijriStr)

                    val subtitle = if (isUrdu) {
                        "$prevName $prevCompact سے جاری • $pct%"
                    } else {
                        "Since $prevName $prevCompact · $pct%"
                    }
                    setTextViewText(R.id.widget_prayer_subtitle, subtitle)

                    val horizonBitmap = PrayerArtworkRenderer.renderHorizonArc(
                        context = context,
                        snapshot = snapshot,
                        isUrgent = isUrgent,
                    )
                    setImageViewBitmap(R.id.widget_horizon_art, horizonBitmap)

                    PrayerCountdownNotifier.bindFivePrayerStrip(
                        context = context,
                        views = this,
                        config = config,
                        snapshot = snapshot,
                        now = now,
                        isUrgent = isUrgent,
                    )
                }

                setOnClickPendingIntent(R.id.widget_root, buildLaunchPendingIntent(context))
            }

            appWidgetManager.updateAppWidget(appWidgetId, views)
        }

        private fun bindFallbackWidget(
            context: Context,
            appWidgetManager: AppWidgetManager,
            appWidgetId: Int,
        ) {
            val prefs = context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
            val prayerName = prefs.getString(KEY_PRAYER_NAME, null) ?: "Fajr"
            val prayerTime = prefs.getString(KEY_PRAYER_TIME, null) ?: "--:--"
            val subtitle = prefs.getString(KEY_SUBTITLE, null)
                ?: "Open Muslim Hub to sync prayer schedule"

            val views = RemoteViews(context.packageName, R.layout.prayer_home_widget).apply {
                setViewVisibility(R.id.widget_header_row, View.GONE)
                setViewVisibility(R.id.widget_timer_col, View.GONE)
                setViewVisibility(R.id.widget_horizon_art, View.GONE)
                setViewVisibility(R.id.widget_prayer_strip, View.GONE)
                setViewVisibility(R.id.widget_compact_art, View.GONE)
                setTextViewText(R.id.widget_prayer_name, prayerName)
                setTextViewText(R.id.widget_prayer_time, prayerTime)
                setTextViewText(R.id.widget_prayer_subtitle, subtitle)
                setOnClickPendingIntent(R.id.widget_root, buildLaunchPendingIntent(context))
            }

            appWidgetManager.updateAppWidget(appWidgetId, views)
        }

        private fun buildLaunchPendingIntent(context: Context): PendingIntent {
            val launchIntent = (context.packageManager.getLaunchIntentForPackage(context.packageName)
                ?: Intent(context, MainActivity::class.java)).apply {
                addFlags(Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_SINGLE_TOP)
                putExtra(AdhanAlertActivity.EXTRA_TARGET_ROUTE, "/prayer-times/solace")
            }
            return PendingIntent.getActivity(
                context,
                8800,
                launchIntent,
                PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
            )
        }
    }
}
