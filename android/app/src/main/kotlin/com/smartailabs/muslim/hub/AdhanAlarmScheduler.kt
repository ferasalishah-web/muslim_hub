package com.smartailabs.muslim.hub

import android.app.AlarmManager
import android.app.PendingIntent
import android.content.Context
import android.content.Intent
import android.os.Build
import org.json.JSONArray
import org.json.JSONObject
import java.util.Calendar
import java.util.TimeZone

data class NativeAdhanAlarm(
    val id: Int,
    val triggerAtMillis: Long,
    val title: String,
    val body: String,
    val soundMode: String,
    val volumeType: String,
    val prayerKey: String = "",
) {
    fun toJson(): JSONObject = JSONObject().apply {
        put("id", id)
        put("triggerAtMillis", triggerAtMillis)
        put("title", title)
        put("body", body)
        put("soundMode", soundMode)
        put("volumeType", volumeType)
        put("prayerKey", prayerKey)
    }

    companion object {
        fun fromJson(obj: JSONObject): NativeAdhanAlarm? {
            val id = obj.optInt("id", -1)
            val triggerAt = obj.optLong("triggerAtMillis", 0L)
            if (id < 0 || triggerAt <= 0L) return null
            return NativeAdhanAlarm(
                id = id,
                triggerAtMillis = triggerAt,
                title = obj.optString("title", "Prayer Time"),
                body = obj.optString("body", ""),
                soundMode = obj.optString("soundMode", "adhan"),
                volumeType = obj.optString("volumeType", "alarm"),
                prayerKey = obj.optString("prayerKey", ""),
            )
        }

        fun fromMap(map: Map<*, *>): NativeAdhanAlarm? {
            val id = (map["id"] as? Number)?.toInt() ?: return null
            val triggerAt = (map["triggerAtMillis"] as? Number)?.toLong() ?: return null
            if (id < 0 || triggerAt <= 0L) return null
            return NativeAdhanAlarm(
                id = id,
                triggerAtMillis = triggerAt,
                title = map["title"] as? String ?: "Prayer Time",
                body = map["body"] as? String ?: "",
                soundMode = map["soundMode"] as? String ?: "adhan",
                volumeType = map["volumeType"] as? String ?: "alarm",
                prayerKey = map["prayerKey"] as? String ?: "",
            )
        }
    }
}

/**
 * Resilient self-chaining exact Adhan scheduler.
 *
 * Uses a clean 48-hour rolling window (~10-14 concurrent AlarmManager slots) so
 * aggressive OEMs (Samsung/Xiaomi/Oppo/TECNO) never throttle the app and
 * infinite future days are automatically calculated offline from NativePrayerConfig.
 */
object AdhanAlarmScheduler {
    private const val PREFS_NAME = "muslim_hub_native_adhan_alarms"
    private const val KEY_ALARMS_JSON = "alarms_json"
    private const val KEY_LAST_SYNCED_VERSION = "last_synced_version_code"

    private const val REQUEST_CODE_ROLLOVER = 8100
    private const val REQUEST_CODE_PROGRESS = 8101
    private const val ROLLING_WINDOW_MS = 48 * 60 * 60 * 1000L

    /**
     * Master self-healing sync from offline persisted NativePrayerConfig.
     * Can be executed safely from BroadcastReceivers, WorkManager, Direct Boot,
     * or MainActivity with zero Dart/Flutter dependency.
     */
    @Synchronized
    fun syncEngine(
        context: Context,
        nowMillis: Long = NativeClock.now(),
        appVersionCode: Int? = null,
    ): Boolean {
        val appContext = context.applicationContext ?: context
        val config = NativePrayerConfigStore.load(appContext) ?: return false
        if (!config.hasLocation) {
            cancelAllAlarms(appContext)
            PrayerCountdownNotifier.cancel(appContext)
            return false
        }

        val generated = generateRollingAlarms(config, nowMillis = nowMillis)
        scheduleAlarms(appContext, generated, nowMillis = nowMillis)
        AdhanHealthWorker.ensureScheduled(appContext)
        PrayerCountdownNotifier.update(
            appContext,
            triggerProgressReschedule = true,
            nowMillis = nowMillis,
        )
        if (appVersionCode != null) {
            saveSyncedVersionCode(appContext, appVersionCode)
        }
        return true
    }

    /**
     * Checks whether OS updates, OEM task killers, or permission resets wiped live AlarmManager slots.
     * Returns true if alarms were already healthy or successfully repaired offline.
     */
    @Synchronized
    fun ensureHealthySchedule(
        context: Context,
        appVersionCode: Int,
        nowMillis: Long = NativeClock.now(),
    ): Boolean {
        val appContext = context.applicationContext ?: context
        val config = NativePrayerConfigStore.load(appContext) ?: return false
        if (!config.hasLocation) return false

        val anyEnabled = config.rules.values.any { it.enabled }
        val prefs = safeStorageContext(appContext).getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
        val versionChanged = prefs.getInt(KEY_LAST_SYNCED_VERSION, -1) != appVersionCode
        val storedAlarms = loadAlarms(appContext)
        val hasPastDue = storedAlarms.any { it.triggerAtMillis <= nowMillis }
        val activeCount = getActiveFutureAlarmCount(appContext, nowMillis)
        val hasRolloverSlot = hasLiveSystemSlot(
            appContext,
            REQUEST_CODE_ROLLOVER,
            AdhanAlarmReceiver.ACTION_ROLLOVER_COUNTDOWN,
        )

        if (versionChanged || hasPastDue || (anyEnabled && activeCount == 0) || !hasRolloverSlot) {
            return syncEngine(appContext, nowMillis = nowMillis, appVersionCode = appVersionCode)
        }

        // Keep notification & home widget synced to the current minute without disturbing alarms
        PrayerCountdownNotifier.update(
            appContext,
            triggerProgressReschedule = true,
            nowMillis = nowMillis,
        )
        return true
    }

    /**
     * Returns how many stored future alarms genuinely still have an OS PendingIntent registered.
     * Detects silent OS wipes after Play Store updates, reboots, or force-stop freezes.
     */
    fun getActiveFutureAlarmCount(
        context: Context,
        nowMillis: Long = NativeClock.now(),
    ): Int {
        val appContext = context.applicationContext ?: context
        val future = loadAlarms(appContext).filter { it.triggerAtMillis > nowMillis }
        if (future.isEmpty()) return 0
        val firstLive = hasLiveSystemSlot(
            appContext,
            future.first().id,
            AdhanAlarmReceiver.ACTION_FIRE_ADHAN,
        )
        return if (firstLive) future.size else 0
    }

    private fun hasLiveSystemSlot(
        context: Context,
        requestCode: Int,
        action: String,
    ): Boolean {
        val intent = Intent(context, AdhanAlarmReceiver::class.java).apply {
            this.action = action
        }
        return PendingIntent.getBroadcast(
            context,
            requestCode,
            intent,
            PendingIntent.FLAG_NO_CREATE or PendingIntent.FLAG_IMMUTABLE,
        ) != null
    }

    private fun saveSyncedVersionCode(context: Context, versionCode: Int) {
        safeStorageContext(context).getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
            .edit()
            .putInt(KEY_LAST_SYNCED_VERSION, versionCode)
            .apply()
    }

    /**
     * Generates coalesced exact alarms over the next 48 hours from pure astronomical math.
     * Coalesces Ramadan helpers (Suhoor+Fajr, Iftar+Maghrib) so daily Adhan wins sound priority
     * without dual-trigger race conditions killing MediaPlayer.
     */
    fun generateRollingAlarms(
        config: NativePrayerConfig,
        nowMillis: Long = NativeClock.now(),
        timeZone: TimeZone = TimeZone.getDefault(),
    ): List<NativeAdhanAlarm> {
        if (!config.hasLocation) return emptyList()

        val anyEnabled = config.rules.values.any { it.enabled }
        val maxTrigger = nowMillis + ROLLING_WINDOW_MS
        val prepOffsetMs = config.notificationTimingMinutes * 60_000L
        val baseCal = Calendar.getInstance(timeZone).apply { timeInMillis = nowMillis }

        data class RawSlot(
            val slotIndex: Int,
            val key: String,
            val rawTimeMs: Long,
            val triggerAtMs: Long,
            val priority: Int, // Higher wins collision
            val isPrepReminder: Boolean = false,
        )

        val candidates = mutableListOf<RawSlot>()

        for (dayOffset in 0..2) {
            val dayCal = (baseCal.clone() as Calendar).apply { add(Calendar.DAY_OF_MONTH, dayOffset) }
            val year = dayCal.get(Calendar.YEAR)
            val month = dayCal.get(Calendar.MONTH) + 1
            val day = dayCal.get(Calendar.DAY_OF_MONTH)

            val times = OfflinePrayerCalculator.calculateForDate(
                config.latitude,
                config.longitude,
                year,
                month,
                day,
                config.calcMethod,
                config.madhab,
                config.highLatRule,
                timeZone,
                fajrAdjustment = config.fajrOffset,
                sunriseAdjustment = config.sunriseOffset,
                dhuhrAdjustment = config.dhuhrOffset,
                asrAdjustment = config.asrOffset,
                maghribAdjustment = config.maghribOffset,
                ishaAdjustment = config.ishaOffset,
            )
            val hijri = OfflinePrayerFormatter.hijriInfoFor(
                times.fajr,
                config.hijriCorrectionDays,
                timeZone,
            )

            fun maybeAdd(key: String, rawTime: Long, slotOffset: Int, priority: Int) {
                if (!anyEnabled) return
                val rule = config.ruleFor(key)
                if (!rule.enabled) return

                // 1. Exact Prayer Time Alarm (ALWAYS fires at the exact :00 minute shown on phone!)
                if (rawTime > nowMillis && rawTime <= maxTrigger) {
                    candidates.add(
                        RawSlot(
                            slotIndex = dayOffset * 20 + slotOffset,
                            key = key,
                            rawTimeMs = rawTime,
                            triggerAtMs = rawTime,
                            priority = priority,
                            isPrepReminder = false,
                        ),
                    )
                }

                // 2. Optional Pre-Prayer Wudu Prep Reminder (5/10/15 min before prayer)
                if (prepOffsetMs > 0L && priority >= 8) {
                    val prepAt = rawTime - prepOffsetMs
                    if (prepAt > nowMillis && prepAt <= maxTrigger) {
                        candidates.add(
                            RawSlot(
                                slotIndex = dayOffset * 20 + 10 + slotOffset,
                                key = key,
                                rawTimeMs = rawTime,
                                triggerAtMs = prepAt,
                                priority = 2,
                                isPrepReminder = true,
                            ),
                        )
                    }
                }
            }

            if (hijri.isRamadan) {
                maybeAdd(NativePrayerConfig.KEY_SUHOOR, times.fajr, 0, priority = 1)
                maybeAdd(NativePrayerConfig.KEY_IFTAR, times.maghrib, 5, priority = 1)
            }
            maybeAdd(NativePrayerConfig.KEY_FAJR, times.fajr, 1, priority = 10)
            maybeAdd(NativePrayerConfig.KEY_SUNRISE, times.sunrise, 2, priority = 5)
            maybeAdd(NativePrayerConfig.KEY_DHUHR, times.dhuhr, 3, priority = 10)
            maybeAdd(NativePrayerConfig.KEY_ASR, times.asr, 4, priority = 10)
            maybeAdd(NativePrayerConfig.KEY_MAGHRIB, times.maghrib, 6, priority = 10)
            maybeAdd(NativePrayerConfig.KEY_ISHA, times.isha, 7, priority = 10)
            if (hijri.isEidWindow) {
                maybeAdd(NativePrayerConfig.KEY_EID, times.sunrise + 30 * 60_000L, 8, priority = 8)
            }
        }

        // Sort chronologically and coalesce identical/near-identical triggers (<= 5s apart)
        candidates.sortBy { it.triggerAtMs }
        val finalAlarms = mutableListOf<NativeAdhanAlarm>()

        var i = 0
        while (i < candidates.size) {
            val group = mutableListOf(candidates[i])
            var j = i + 1
            while (j < candidates.size && kotlin.math.abs(candidates[j].triggerAtMs - candidates[i].triggerAtMs) <= 5_000L) {
                group.add(candidates[j])
                j++
            }

            val winner = group.maxByOrNull { it.priority } ?: candidates[i]
            val mergedRamadan = group.size > 1 && group.any {
                it.key == NativePrayerConfig.KEY_SUHOOR || it.key == NativePrayerConfig.KEY_IFTAR
            }

            val rule = config.ruleFor(winner.key)
            val isMutedOnce = config.isPrayerMutedOnce(winner.key, winner.rawTimeMs)
            val effectiveSoundMode = when {
                isMutedOnce -> "silent"
                winner.isPrepReminder -> if (rule.soundMode == "silent") "silent" else "default"
                else -> rule.soundMode
            }
            val effectiveVolumeType = if (winner.isPrepReminder) "notification" else rule.volumeType

            val title = OfflinePrayerFormatter.alertTitle(
                key = winner.key,
                prayerEpochMillis = winner.rawTimeMs,
                language = config.language,
                is24Hour = config.is24Hour,
                offsetMinutes = if (winner.isPrepReminder) config.notificationTimingMinutes else 0,
                mergedRamadanTag = mergedRamadan,
            )
            val body = if (winner.isPrepReminder) {
                if (config.language == "ur") {
                    "${config.notificationTimingMinutes} منٹ باقی — وضو اور نماز کی تیاری فرمائیں۔"
                } else {
                    "${config.notificationTimingMinutes}m remaining — Prepare Wudu for prayer."
                }
            } else {
                OfflinePrayerFormatter.alertBody(
                    key = winner.key,
                    language = config.language,
                    mergedRamadanTag = mergedRamadan,
                )
            }

            finalAlarms.add(
                NativeAdhanAlarm(
                    id = winner.slotIndex,
                    triggerAtMillis = winner.triggerAtMs,
                    title = title,
                    body = body,
                    soundMode = effectiveSoundMode,
                    volumeType = effectiveVolumeType,
                    prayerKey = winner.key,
                ),
            )
            i = j
        }

        return finalAlarms
    }

    @Synchronized
    fun scheduleAlarms(
        context: Context,
        alarms: List<NativeAdhanAlarm>,
        nowMillis: Long = NativeClock.now(),
    ) {
        cancelPrayerSlotsOnly(context)

        val futureAlarms = alarms.filter { it.triggerAtMillis > nowMillis }
        saveAlarms(context, futureAlarms)

        for (alarm in futureAlarms) {
            registerSingleAlarm(context, alarm)
        }
    }

    fun scheduleTestAlarm(context: Context, alarm: NativeAdhanAlarm) {
        registerSingleAlarm(context, alarm)
    }

    fun scheduleCountdownTicks(
        context: Context,
        snapshot: OfflinePrayerCalculator.PrayerTimelineSnapshot,
        nowMillis: Long = NativeClock.now(),
    ) {
        val alarmManager = context.getSystemService(Context.ALARM_SERVICE) as? AlarmManager ?: return

        // 1. Exact boundary rollover past nextPrayerMillis so it never collides with ACTION_FIRE_ADHAN
        // at T=0, while ACTION_FIRE_ADHAN immediately rolls the countdown forward.
        val rolloverTrigger = (snapshot.nextPrayerMillis + 1500L).coerceAtLeast(nowMillis + 2000L)
        val rolloverIntent = Intent(context, AdhanAlarmReceiver::class.java).apply {
            action = AdhanAlarmReceiver.ACTION_ROLLOVER_COUNTDOWN
            putExtra(AdhanAlarmReceiver.EXTRA_TRIGGER_AT, snapshot.nextPrayerMillis)
        }
        val rolloverPi = PendingIntent.getBroadcast(
            context,
            REQUEST_CODE_ROLLOVER,
            rolloverIntent,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
        )
        try {
            val canExact = Build.VERSION.SDK_INT < Build.VERSION_CODES.S || alarmManager.canScheduleExactAlarms()
            if (canExact) {
                alarmManager.setExactAndAllowWhileIdle(
                    AlarmManager.RTC_WAKEUP,
                    rolloverTrigger,
                    rolloverPi,
                )
            } else if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
                alarmManager.setAndAllowWhileIdle(
                    AlarmManager.RTC_WAKEUP,
                    rolloverTrigger,
                    rolloverPi,
                )
            } else {
                alarmManager.set(AlarmManager.RTC_WAKEUP, rolloverTrigger, rolloverPi)
            }
        } catch (_: SecurityException) {
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
                alarmManager.setAndAllowWhileIdle(AlarmManager.RTC_WAKEUP, rolloverTrigger, rolloverPi)
            }
        }

        // Redundant OS JobScheduler safety net 8s past the prayer boundary if an OEM throttles receivers
        val rolloverDelayMs = (snapshot.nextPrayerMillis - nowMillis + 8_000L).coerceAtLeast(4_000L)
        AdhanHealthWorker.scheduleBoundaryFallback(
            context = context,
            delayMillis = rolloverDelayMs,
            targetBoundaryMillis = snapshot.nextPrayerMillis,
        )

        // 2. Non-wakeup coalesced window refresh for ProgressBar & Horizon Arc while device is active
        val remaining = (snapshot.nextPrayerMillis - nowMillis).coerceAtLeast(60_000L)
        val stepMs = if (remaining <= 15 * 60_000L) 2 * 60_000L else 10 * 60_000L
        val nextTick = nowMillis + stepMs
        if (nextTick < rolloverTrigger - 30_000L) {
            val tickIntent = Intent(context, AdhanAlarmReceiver::class.java).apply {
                action = AdhanAlarmReceiver.ACTION_REFRESH_PROGRESS
            }
            val tickPi = PendingIntent.getBroadcast(
                context,
                REQUEST_CODE_PROGRESS,
                tickIntent,
                PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
            )
            try {
                alarmManager.setWindow(AlarmManager.RTC, nextTick, 120_000L, tickPi)
            } catch (_: Exception) {}
        }
    }

    @Synchronized
    fun rescheduleStoredAlarms(context: Context) {
        if (syncEngine(context)) return

        // Legacy fallback if NativePrayerConfig wasn't synced yet
        val now = NativeClock.now()
        val stored = loadAlarms(context).filter { it.triggerAtMillis > now }
        saveAlarms(context, stored)
        for (alarm in stored) {
            registerSingleAlarm(context, alarm)
        }
    }

    fun removeAlarm(context: Context, id: Int) {
        val remaining = loadAlarms(context).filterNot { it.id == id }
        saveAlarms(context, remaining)
    }

    /**
     * Returns the most recent stored alarm whose trigger time has arrived or passed within [windowMs],
     * allowing an active Foreground Service to self-dispatch if an OEM throttled AlarmManager.
     */
    fun findDueStoredAlarm(
        context: Context,
        nowMillis: Long = NativeClock.now(),
        windowMs: Long = 15 * 60 * 1000L,
    ): NativeAdhanAlarm? {
        return loadAlarms(context)
            .filter { it.triggerAtMillis <= nowMillis && (nowMillis - it.triggerAtMillis) <= windowMs }
            .maxByOrNull { it.triggerAtMillis }
    }

    fun cancelAllAlarms(context: Context) {
        cancelPrayerSlotsOnly(context)
        val alarmManager = context.getSystemService(Context.ALARM_SERVICE) as? AlarmManager ?: return
        cancelSpecificPendingIntent(
            context,
            alarmManager,
            REQUEST_CODE_ROLLOVER,
            AdhanAlarmReceiver.ACTION_ROLLOVER_COUNTDOWN,
        )
        cancelSpecificPendingIntent(
            context,
            alarmManager,
            REQUEST_CODE_PROGRESS,
            AdhanAlarmReceiver.ACTION_REFRESH_PROGRESS,
        )
    }

    private fun cancelPrayerSlotsOnly(context: Context) {
        val alarmManager = context.getSystemService(Context.ALARM_SERVICE) as? AlarmManager
        val stored = loadAlarms(context)
        if (alarmManager != null) {
            for (alarm in stored) {
                cancelPendingIntent(context, alarmManager, alarm.id)
            }
            for (id in 0 until 280) {
                cancelPendingIntent(context, alarmManager, id)
            }
        }
        saveAlarms(context, emptyList())
    }

    private fun registerSingleAlarm(context: Context, alarm: NativeAdhanAlarm) {
        val alarmManager = context.getSystemService(Context.ALARM_SERVICE) as? AlarmManager ?: return

        val fireIntent = Intent(context, AdhanAlarmReceiver::class.java).apply {
            action = AdhanAlarmReceiver.ACTION_FIRE_ADHAN
            putExtra(AdhanAlarmReceiver.EXTRA_ID, alarm.id)
            putExtra(AdhanAlarmReceiver.EXTRA_TRIGGER_AT, alarm.triggerAtMillis)
            putExtra(AdhanAlarmReceiver.EXTRA_TITLE, alarm.title)
            putExtra(AdhanAlarmReceiver.EXTRA_BODY, alarm.body)
            putExtra(AdhanAlarmReceiver.EXTRA_SOUND_MODE, alarm.soundMode)
            putExtra(AdhanAlarmReceiver.EXTRA_VOLUME_TYPE, alarm.volumeType)
            putExtra(AdhanAlarmReceiver.EXTRA_PRAYER_KEY, alarm.prayerKey)
        }

        val pendingIntent = PendingIntent.getBroadcast(
            context,
            alarm.id,
            fireIntent,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
        )

        val launchIntent = (context.packageManager.getLaunchIntentForPackage(context.packageName)
            ?: Intent(context, MainActivity::class.java)).apply {
            putExtra(AdhanAlertActivity.EXTRA_TARGET_ROUTE, "/prayer-times/solace")
        }
        val showIntent = PendingIntent.getActivity(
            context,
            alarm.id,
            launchIntent,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
        )

        try {
            val canExact = Build.VERSION.SDK_INT < Build.VERSION_CODES.S || alarmManager.canScheduleExactAlarms()
            if (canExact) {
                val info = AlarmManager.AlarmClockInfo(alarm.triggerAtMillis, showIntent)
                alarmManager.setAlarmClock(info, pendingIntent)
            } else if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
                alarmManager.setAndAllowWhileIdle(
                    AlarmManager.RTC_WAKEUP,
                    alarm.triggerAtMillis,
                    pendingIntent,
                )
            } else {
                alarmManager.setExact(
                    AlarmManager.RTC_WAKEUP,
                    alarm.triggerAtMillis,
                    pendingIntent,
                )
            }
        } catch (_: SecurityException) {
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
                alarmManager.setAndAllowWhileIdle(
                    AlarmManager.RTC_WAKEUP,
                    alarm.triggerAtMillis,
                    pendingIntent,
                )
            }
        }
    }

    private fun cancelPendingIntent(
        context: Context,
        alarmManager: AlarmManager,
        id: Int,
    ) {
        cancelSpecificPendingIntent(context, alarmManager, id, AdhanAlarmReceiver.ACTION_FIRE_ADHAN)
    }

    private fun cancelSpecificPendingIntent(
        context: Context,
        alarmManager: AlarmManager,
        id: Int,
        action: String,
    ) {
        val intent = Intent(context, AdhanAlarmReceiver::class.java).apply {
            this.action = action
        }
        val existing = PendingIntent.getBroadcast(
            context,
            id,
            intent,
            PendingIntent.FLAG_NO_CREATE or PendingIntent.FLAG_IMMUTABLE,
        )
        if (existing != null) {
            alarmManager.cancel(existing)
            existing.cancel()
        }
    }

    private fun loadAlarms(context: Context): List<NativeAdhanAlarm> {
        val prefs = safeStorageContext(context).getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
        val raw = prefs.getString(KEY_ALARMS_JSON, null) ?: return emptyList()
        return try {
            val array = JSONArray(raw)
            buildList {
                for (i in 0 until array.length()) {
                    val obj = array.optJSONObject(i) ?: continue
                    NativeAdhanAlarm.fromJson(obj)?.let(::add)
                }
            }
        } catch (_: Exception) {
            emptyList()
        }
    }

    private fun saveAlarms(context: Context, alarms: List<NativeAdhanAlarm>) {
        val array = JSONArray()
        for (alarm in alarms) {
            array.put(alarm.toJson())
        }
        safeStorageContext(context).getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
            .edit()
            .putString(KEY_ALARMS_JSON, array.toString())
            .apply()
    }

    private fun safeStorageContext(context: Context): Context {
        return if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.N) {
            try {
                context.createDeviceProtectedStorageContext()
            } catch (_: Exception) {
                context
            }
        } else {
            context
        }
    }
}
