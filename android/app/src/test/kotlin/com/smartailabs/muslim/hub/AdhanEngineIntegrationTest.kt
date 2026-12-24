package com.smartailabs.muslim.hub

import android.app.AlarmManager
import android.app.Application
import android.app.NotificationManager
import android.content.Context
import android.content.Intent
import androidx.test.core.app.ApplicationProvider
import androidx.work.Configuration
import androidx.work.ListenableWorker
import androidx.work.WorkInfo
import androidx.work.WorkManager
import androidx.work.testing.SynchronousExecutor
import androidx.work.testing.TestWorkerBuilder
import androidx.work.testing.WorkManagerTestInitHelper
import org.junit.After
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertNotNull
import org.junit.Assert.assertNull
import org.junit.Assert.assertTrue
import org.junit.Before
import org.junit.Test
import org.junit.runner.RunWith
import org.robolectric.RobolectricTestRunner
import org.robolectric.Shadows
import org.robolectric.annotation.Config
import org.robolectric.shadows.ShadowAlarmManager
import java.util.Calendar
import java.util.TimeZone
import java.util.concurrent.Executors

/**
 * End-to-end Android Framework integration tests (Robolectric + ShadowAlarmManager +
 * ShadowNotificationManager + WorkManagerTestInitHelper) verifying offline Adhan reliability,
 * zero-negative countdown rollovers, OEM permission fallbacks, and update/reboot recovery.
 */
@Suppress("DEPRECATION")
@RunWith(RobolectricTestRunner::class)
@Config(sdk = [34])
class AdhanEngineIntegrationTest {

    private lateinit var context: Context
    private lateinit var alarmManager: AlarmManager
    private lateinit var notificationManager: NotificationManager
    private lateinit var defaultTz: TimeZone

    @Before
    fun setUp() {
        defaultTz = TimeZone.getDefault()
        TimeZone.setDefault(TimeZone.getTimeZone("GMT+05:00"))

        context = ApplicationProvider.getApplicationContext()
        alarmManager = context.getSystemService(Context.ALARM_SERVICE) as AlarmManager
        notificationManager = context.getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager

        val workConfig = Configuration.Builder()
            .setExecutor(SynchronousExecutor())
            .setMinimumLoggingLevel(android.util.Log.DEBUG)
            .build()
        WorkManagerTestInitHelper.initializeTestWorkManager(context, workConfig)

        ShadowAlarmManager.setCanScheduleExactAlarms(true)
        Shadows.shadowOf(notificationManager).setNotificationsEnabled(true)

        AdhanAlarmReceiver.inlineExecutionForTest = true
        AdhanSystemBootReceiver.inlineExecutionForTest = true
    }

    @After
    fun tearDown() {
        Shadows.shadowOf(android.os.Looper.getMainLooper()).idle()
        NativeClock.reset()
        AdhanAlarmReceiver.inlineExecutionForTest = false
        AdhanSystemBootReceiver.inlineExecutionForTest = false
        AdhanAlarmScheduler.cancelAllAlarms(context)
        PrayerCountdownNotifier.cancel(context)
        WorkManagerTestInitHelper.closeWorkDatabase()
        TimeZone.setDefault(defaultTz)
    }

    private fun peshawarOfflineConfig(
        ongoingNotification: Boolean = true,
    ): NativePrayerConfig {
        val rules = mapOf(
            NativePrayerConfig.KEY_FAJR to PrayerAlertRule(true, "adhan", "alarm"),
            NativePrayerConfig.KEY_SUNRISE to PrayerAlertRule(false, "default", "notification"),
            NativePrayerConfig.KEY_DHUHR to PrayerAlertRule(true, "adhan", "alarm"),
            NativePrayerConfig.KEY_ASR to PrayerAlertRule(true, "adhan", "alarm"),
            NativePrayerConfig.KEY_MAGHRIB to PrayerAlertRule(true, "adhan", "alarm"),
            NativePrayerConfig.KEY_ISHA to PrayerAlertRule(true, "adhan", "alarm"),
            NativePrayerConfig.KEY_SUHOOR to PrayerAlertRule(false, "default", "notification"),
            NativePrayerConfig.KEY_IFTAR to PrayerAlertRule(false, "default", "notification"),
            NativePrayerConfig.KEY_EID to PrayerAlertRule(false, "default", "notification"),
        )
        return NativePrayerConfig(
            hasLocation = true,
            latitude = 34.0151,
            longitude = 71.5249,
            city = "Peshawar",
            country = "Pakistan",
            calcMethod = "karachi",
            madhab = "hanafi",
            highLatRule = "angleBased",
            notificationTimingMinutes = 0,
            hijriCorrectionDays = 0,
            language = "en",
            is24Hour = false,
            showOngoingNotification = ongoingNotification,
            rules = rules,
            mutedUntilPrayerKey = "",
            mutedUntilMillis = 0L,
        )
    }

    private fun epochForPeshawar(year: Int, month: Int, day: Int, hour: Int, minute: Int): Long {
        return Calendar.getInstance(TimeZone.getTimeZone("GMT+05:00")).apply {
            set(year, month - 1, day, hour, minute, 0)
            set(Calendar.MILLISECOND, 0)
        }.timeInMillis
    }

    @Test
    fun offlineTwentyFourHourLifecycleRollsForwardWithoutNegativeCountdown() {
        val config = peshawarOfflineConfig()
        NativePrayerConfigStore.save(context, config)

        // Start offline at 10:56 AM (right where user's screenshot #1 stalled previously)
        val morningNow = epochForPeshawar(2026, 11, 30, 10, 56)
        NativeClock.provider = { morningNow }
        assertTrue(AdhanAlarmScheduler.syncEngine(context, nowMillis = morningNow, appVersionCode = 2))

        val shadowAlarm = Shadows.shadowOf(alarmManager)
        val shadowNotif = Shadows.shadowOf(notificationManager)

        // 1. Verify AlarmClock slots (`⏰` icon) exist for future 48h prayers & rollover slot is registered
        val alarmClocks = shadowAlarm.scheduledAlarms.filter { it.showIntent != null }
        assertTrue("Expected >= 8 rolling AlarmClock alarms over 48h offline, got ${alarmClocks.size}", alarmClocks.size >= 8)
        assertTrue(AdhanAlarmScheduler.getActiveFutureAlarmCount(context, morningNow) >= 8)

        // 2. Verify initial Dhuhr notification carries a bounded OS timeoutAfter (cannot linger at -1:39:41)
        val dhuhrNotif = shadowNotif.getNotification(PrayerCountdownNotifier.NOTIFICATION_ID)
        assertNotNull(dhuhrNotif)
        val dhuhrSnap = OfflinePrayerCalculator.computeTimelineSnapshot(config, morningNow)!!
        assertEquals(NativePrayerConfig.KEY_DHUHR, dhuhrSnap.nextPrayerKey)
        assertTrue(
            "Notification must auto-expire shortly past zero to never show negative timer",
            dhuhrNotif!!.timeoutAfter in (dhuhrSnap.nextPrayerMillis - morningNow)..(dhuhrSnap.nextPrayerMillis - morningNow + 10_000L),
        )

        // 3. Simulate minor early wake jitter (-200ms before Dhuhr) on ACTION_ROLLOVER_COUNTDOWN
        val earlyDhuhrWake = dhuhrSnap.nextPrayerMillis - 200L
        NativeClock.provider = { earlyDhuhrWake }
        val rolloverIntent = Intent(context, AdhanAlarmReceiver::class.java).apply {
            action = AdhanAlarmReceiver.ACTION_ROLLOVER_COUNTDOWN
            putExtra(AdhanAlarmReceiver.EXTRA_TRIGGER_AT, dhuhrSnap.nextPrayerMillis)
        }
        AdhanAlarmReceiver().onReceive(context, rolloverIntent)

        // Verify notification rolled cleanly to Asr instead of re-arming Dhuhr
        val asrNotif = shadowNotif.getNotification(PrayerCountdownNotifier.NOTIFICATION_ID)
        assertNotNull(asrNotif)
        val asrTitle = asrNotif!!.extras.getString("android.title") ?: ""
        assertTrue("Expected Asr after Dhuhr rollover (even on -200ms jitter), got '$asrTitle'", asrTitle.startsWith("Asr"))
        assertTrue(asrNotif.timeoutAfter > 60_000L)
        assertFalse(asrNotif.timeoutAfter == dhuhrNotif.timeoutAfter)

        // 4. Advance through Asr -> Maghrib -> Isha -> Tomorrow Fajr cleanly offline
        val asrSnap = OfflinePrayerCalculator.computeTimelineSnapshot(config, dhuhrSnap.nextPrayerMillis + 2_000L)!!
        assertEquals(NativePrayerConfig.KEY_ASR, asrSnap.nextPrayerKey)
        NativeClock.provider = { asrSnap.nextPrayerMillis }

        // Simulate Asr firing -> Maghrib
        AdhanAlarmReceiver().onReceive(
            context,
            Intent(context, AdhanAlarmReceiver::class.java).apply {
                action = AdhanAlarmReceiver.ACTION_FIRE_ADHAN
                putExtra(AdhanAlarmReceiver.EXTRA_ID, 4)
                putExtra(AdhanAlarmReceiver.EXTRA_TRIGGER_AT, asrSnap.nextPrayerMillis)
                putExtra(AdhanAlarmReceiver.EXTRA_TITLE, "Asr")
                putExtra(AdhanAlarmReceiver.EXTRA_SOUND_MODE, "silent")
                putExtra(AdhanAlarmReceiver.EXTRA_PRAYER_KEY, NativePrayerConfig.KEY_ASR)
            },
        )
        val maghribTitle = shadowNotif.getNotification(PrayerCountdownNotifier.NOTIFICATION_ID)!!
            .extras.getString("android.title") ?: ""
        assertTrue("Expected Maghrib after Asr fire, got '$maghribTitle'", maghribTitle.startsWith("Maghrib"))

        // 5. Verify WorkManager watchdog + boundary fallback are enqueued
        val workInfos = WorkManager.getInstance(context)
            .getWorkInfosForUniqueWork("muslim_hub_native_adhan_health_v2")
            .get()
        assertFalse(workInfos.isEmpty())
        assertTrue(
            workInfos.any { it.state == WorkInfo.State.ENQUEUED || it.state == WorkInfo.State.RUNNING },
        )

        // Sanity: validate earlyDhuhrWake stayed before Dhuhr while rollover advanced
        assertTrue(earlyDhuhrWake < dhuhrSnap.nextPrayerMillis)
    }

    @Test
    fun exactPermissionDeniedFallsBackCleanlyAndUpgradesOnGrantBroadcast() {
        val config = peshawarOfflineConfig()
        NativePrayerConfigStore.save(context, config)
        val now = epochForPeshawar(2026, 11, 30, 11, 0)
        NativeClock.provider = { now }

        // Simulate fresh Android 14+ install with SCHEDULE_EXACT_ALARM denied
        ShadowAlarmManager.setCanScheduleExactAlarms(false)
        assertTrue(AdhanAlarmScheduler.syncEngine(context, nowMillis = now, appVersionCode = 2))

        val shadowAlarm = Shadows.shadowOf(alarmManager)
        val fallbackAlarms = shadowAlarm.scheduledAlarms
        assertTrue("Fallback alarms must still register when exact permission is denied", fallbackAlarms.size >= 8)
        assertTrue("No AlarmClock showIntent should be used while exact is denied", fallbackAlarms.none { it.showIntent != null })

        // Now user grants "Alarms & reminders" -> OS sends ACTION_SCHEDULE_EXACT_ALARM_PERMISSION_STATE_CHANGED
        ShadowAlarmManager.setCanScheduleExactAlarms(true)
        AdhanSystemBootReceiver().onReceive(
            context,
            Intent(AlarmManager.ACTION_SCHEDULE_EXACT_ALARM_PERMISSION_STATE_CHANGED),
        )

        val upgradedAlarmClocks = shadowAlarm.scheduledAlarms.filter { it.showIntent != null }
        assertTrue(
            "Granting exact alarms must immediately upgrade slots to setAlarmClock (⏰)",
            upgradedAlarmClocks.size >= 5,
        )
    }

    @Test
    fun appUpdateRebootAndTimezoneChangeRestoreWipedAlarmsOffline() {
        val config = peshawarOfflineConfig()
        NativePrayerConfigStore.save(context, config)
        val now = epochForPeshawar(2026, 11, 30, 11, 15)
        NativeClock.provider = { now }
        assertTrue(AdhanAlarmScheduler.syncEngine(context, nowMillis = now, appVersionCode = 2))

        val shadowAlarm = Shadows.shadowOf(alarmManager)
        assertTrue(AdhanAlarmScheduler.getActiveFutureAlarmCount(context, now) > 0)

        // 1. Verify AdhanSystemBootReceiver is exported & resolves system broadcasts cleanly in PackageManager
        val pm = context.packageManager
        for (action in listOf(
            Intent.ACTION_MY_PACKAGE_REPLACED,
            Intent.ACTION_BOOT_COMPLETED,
            Intent.ACTION_TIMEZONE_CHANGED,
            AlarmManager.ACTION_SCHEDULE_EXACT_ALARM_PERMISSION_STATE_CHANGED,
        )) {
            val resolved = pm.queryBroadcastReceivers(Intent(action).setPackage(context.packageName), 0)
            assertTrue(
                "Manifest must expose AdhanSystemBootReceiver for $action",
                resolved.any { it.activityInfo.name.endsWith("AdhanSystemBootReceiver") && it.activityInfo.exported },
            )
        }

        // 2. Simulate Play Store update wiping all scheduled AlarmManager slots + PendingIntents
        shadowAlarm.scheduledAlarms.toList().forEach { scheduled ->
            scheduled.operation?.let { op ->
                alarmManager.cancel(op)
                op.cancel()
            }
        }
        assertEquals(0, shadowAlarm.scheduledAlarms.size)
        assertEquals(0, AdhanAlarmScheduler.getActiveFutureAlarmCount(context, now))

        // Dispatch MY_PACKAGE_REPLACED -> must restore alarms & countdown notification offline
        AdhanSystemBootReceiver().onReceive(context, Intent(Intent.ACTION_MY_PACKAGE_REPLACED))
        assertTrue(shadowAlarm.scheduledAlarms.size >= 8)
        assertNotNull(Shadows.shadowOf(notificationManager).getNotification(PrayerCountdownNotifier.NOTIFICATION_ID))

        // 3. Simulate MainActivity self-heal detecting version code bump after silent wipe
        shadowAlarm.scheduledAlarms.toList().forEach { scheduled ->
            scheduled.operation?.let { op ->
                alarmManager.cancel(op)
                op.cancel()
            }
        }
        assertTrue(AdhanAlarmScheduler.ensureHealthySchedule(context, appVersionCode = 3, nowMillis = now))
        assertTrue(AdhanAlarmScheduler.getActiveFutureAlarmCount(context, now) >= 8)
    }

    @Test
    fun staleNotificationAndHomeWidgetRolloverWorkEvenWhenOngoingNotifDisabled() {
        val config = peshawarOfflineConfig(ongoingNotification = false)
        NativePrayerConfigStore.save(context, config)
        val now = epochForPeshawar(2026, 11, 30, 11, 30)
        NativeClock.provider = { now }

        assertTrue(AdhanAlarmScheduler.syncEngine(context, nowMillis = now, appVersionCode = 2))

        // Even with status-bar notification disabled, rollover slot stays armed for Home Widget sync
        val shadowAlarm = Shadows.shadowOf(alarmManager)
        val rolloverScheduled = shadowAlarm.scheduledAlarms.any {
            Shadows.shadowOf(it.operation).savedIntent.action == AdhanAlarmReceiver.ACTION_ROLLOVER_COUNTDOWN
        }
        assertTrue("Home widget rollover must stay scheduled when ongoing notification is OFF", rolloverScheduled)

        // Timeout helper guarantees strict positive bounded lifetime even at 0ms or negative boundary
        assertEquals(4_000L, PrayerCountdownNotifier.computeTimeoutAfterMs(0L))
        assertEquals(4_000L, PrayerCountdownNotifier.computeTimeoutAfterMs(-10_000L))
        assertEquals(4_000L, PrayerCountdownNotifier.computeTimeoutAfterMs(-50_000L))
    }

    @Test
    fun fifteenDaysZeroAppOpenAutoUpdatesNotificationAndFiresEveryExactAdhanOffline() {
        val config = peshawarOfflineConfig()
        NativePrayerConfigStore.save(context, config)

        // Day 0 initial sync at 00:05 PKT on Nov 30, 2026 — user NEVER opens app through Day 15 (Dec 15 morning)
        val startMs = epochForPeshawar(2026, 11, 30, 0, 5)
        val endMs = startMs + 15L * 24 * 60 * 60 * 1000L + 8L * 60 * 60_000L
        NativeClock.provider = { startMs }
        assertTrue(AdhanAlarmScheduler.syncEngine(context, nowMillis = startMs, appVersionCode = 2))

        val day0Times = OfflinePrayerCalculator.calculateForDate(
            config.latitude,
            config.longitude,
            2026,
            11,
            30,
            config.calcMethod,
            config.madhab,
            config.highLatRule,
            TimeZone.getTimeZone("GMT+05:00"),
        )
        val day15Times = OfflinePrayerCalculator.calculateForDate(
            config.latitude,
            config.longitude,
            2026,
            12,
            15,
            config.calcMethod,
            config.madhab,
            config.highLatRule,
            TimeZone.getTimeZone("GMT+05:00"),
        )
        // Verify winter seasonal drift in Peshawar over 15 days so our test genuinely proves dynamic recalculation
        assertFalse(day0Times.fajr == day15Times.fajr)
        assertFalse(day0Times.dhuhr == day15Times.dhuhr)

        val shadowAlarm = Shadows.shadowOf(alarmManager)
        val shadowNotif = Shadows.shadowOf(notificationManager)
        val shadowApp = Shadows.shadowOf(context as Application)

        val firedPrayers = mutableListOf<Pair<String, Long>>()
        var rolloverEvents = 0
        var virtualNow = startMs

        // Drain every real OS-scheduled Adhan & Rollover wakeup over 15 days (360 hours) with ZERO MainActivity launch
        while (true) {
            val nextEvent = shadowAlarm.scheduledAlarms
                .asSequence()
                .filter { alarm ->
                    val act = Shadows.shadowOf(alarm.operation).savedIntent.action
                    (act == AdhanAlarmReceiver.ACTION_FIRE_ADHAN ||
                        act == AdhanAlarmReceiver.ACTION_ROLLOVER_COUNTDOWN) &&
                        alarm.triggerAtTime in (virtualNow + 1)..endMs
                }
                .minByOrNull { it.triggerAtTime }
                ?: break

            val savedIntent = Shadows.shadowOf(nextEvent.operation).savedIntent
            virtualNow = nextEvent.triggerAtTime
            NativeClock.provider = { virtualNow }

            shadowApp.clearStartedServices()
            AdhanAlarmReceiver().onReceive(context, savedIntent)

            if (savedIntent.action == AdhanAlarmReceiver.ACTION_FIRE_ADHAN) {
                val prayerKey = savedIntent.getStringExtra(AdhanAlarmReceiver.EXTRA_PRAYER_KEY) ?: ""
                val triggerAt = savedIntent.getLongExtra(AdhanAlarmReceiver.EXTRA_TRIGGER_AT, 0L)
                firedPrayers.add(prayerKey to triggerAt)

                // Verify AdhanForegroundService actually launched for every obligatory prayer at exact solar time
                val startedServices = generateSequence { shadowApp.nextStartedService }.toList()
                val adhanService = startedServices.firstOrNull {
                    it.component?.className == AdhanForegroundService::class.java.name &&
                        it.action == AdhanForegroundService.ACTION_START_ADHAN
                }
                assertNotNull("AdhanForegroundService must start offline at $prayerKey ($triggerAt)", adhanService)
                assertEquals(prayerKey, adhanService!!.getStringExtra(AdhanAlarmReceiver.EXTRA_PRAYER_KEY))

                // Verify fired timestamp matches that exact date's astronomical calculation (zero stale times!)
                val cal = Calendar.getInstance(TimeZone.getTimeZone("GMT+05:00")).apply { timeInMillis = triggerAt }
                val expectedDay = OfflinePrayerCalculator.calculateForDate(
                    config.latitude,
                    config.longitude,
                    cal.get(Calendar.YEAR),
                    cal.get(Calendar.MONTH) + 1,
                    cal.get(Calendar.DAY_OF_MONTH),
                    config.calcMethod,
                    config.madhab,
                    config.highLatRule,
                    TimeZone.getTimeZone("GMT+05:00"),
                )
                val expectedPrayerMs = when (prayerKey) {
                    NativePrayerConfig.KEY_FAJR -> expectedDay.fajr
                    NativePrayerConfig.KEY_DHUHR -> expectedDay.dhuhr
                    NativePrayerConfig.KEY_ASR -> expectedDay.asr
                    NativePrayerConfig.KEY_MAGHRIB -> expectedDay.maghrib
                    NativePrayerConfig.KEY_ISHA -> expectedDay.isha
                    else -> triggerAt
                }
                assertEquals(
                    "Prayer $prayerKey on Day ${cal.get(Calendar.DAY_OF_MONTH)} drifted from exact astronomical time",
                    expectedPrayerMs,
                    triggerAt,
                )
            } else {
                rolloverEvents++
            }

            // Notification must always update past current boundary with positive timeout & future AlarmClock slots
            val notif = shadowNotif.getNotification(PrayerCountdownNotifier.NOTIFICATION_ID)
            assertNotNull("Countdown notification missing at $virtualNow", notif)
            assertTrue("Notification timeoutAfter must stay strictly positive over 15 days", notif!!.timeoutAfter > 0L)
            val remainingSlots = shadowAlarm.scheduledAlarms.count { it.showIntent != null }
            assertTrue("48h rolling AlarmClock queue must never run dry (had $remainingSlots slots)", remainingSlots >= 6)
        }

        // 15 full days + Day 15 (Dec 15) Fajr -> >= 76 exact Adhan alarms fired offline without ever opening app
        assertTrue("Expected >= 76 Adhan alarms across 15+ unattended days, got ${firedPrayers.size}", firedPrayers.size >= 76)
        assertTrue("Expected Sunrise & rollover transitions across 15 days (got $rolloverEvents)", rolloverEvents >= 15)

        // Confirm Day 15 (Dec 15) Fajr actually fired at Day 15's shifted solar minute (not frozen Day 0 time!)
        val day15Fajr = firedPrayers.last { it.first == NativePrayerConfig.KEY_FAJR }.second
        assertEquals(day15Times.fajr, day15Fajr)
        assertFalse(day0Times.fajr + 15L * 24 * 60 * 60 * 1000L == day15Fajr)
    }

    @Test
    fun lifetimeMultiSeasonYearAndDstBoundariesNeverRunDryWithoutOpeningApp() {
        val workerExecutor = Executors.newSingleThreadExecutor()

        data class HorizonCheck(
            val label: String,
            val city: String,
            val lat: Double,
            val lng: Double,
            val method: String,
            val madhab: String,
            val highLat: String,
            val tzId: String,
            val year: Int,
            val month: Int,
            val day: Int,
            val hour: Int,
        )

        val checkpoints = listOf(
            HorizonCheck("NewYearEve_2026_Peshawar", "Peshawar", 34.0151, 71.5249, "karachi", "hanafi", "angleBased", "GMT+05:00", 2026, 12, 31, 23),
            HorizonCheck("UK_DST_Spring_2027_London", "London", 51.5074, -0.1278, "muslim_world_league", "others", "oneSeventh", "Europe/London", 2027, 3, 28, 0),
            HorizonCheck("Solstice_2027_London", "London", 51.5074, -0.1278, "muslim_world_league", "others", "oneSeventh", "Europe/London", 2027, 6, 21, 11),
            HorizonCheck("LeapDay_2028_Karachi", "Karachi", 24.8607, 67.0011, "karachi", "hanafi", "angleBased", "GMT+05:00", 2028, 2, 29, 10),
            HorizonCheck("FutureYear_2030_Makkah", "Makkah", 21.4225, 39.8262, "umm_al_qura", "others", "middleOfTheNight", "GMT+03:00", 2030, 6, 15, 16),
        )

        for (cp in checkpoints) {
            val tz = TimeZone.getTimeZone(cp.tzId)
            TimeZone.setDefault(tz)

            val config = peshawarOfflineConfig().copy(
                latitude = cp.lat,
                longitude = cp.lng,
                city = cp.city,
                country = "",
                calcMethod = cp.method,
                madhab = cp.madhab,
                highLatRule = cp.highLat,
            )
            NativePrayerConfigStore.save(context, config)

            val checkpointMs = Calendar.getInstance(tz).apply {
                set(cp.year, cp.month - 1, cp.day, cp.hour, 0, 0)
                set(Calendar.MILLISECOND, 0)
            }.timeInMillis
            NativeClock.provider = { checkpointMs }

            // Invoke background AdhanHealthWorker WITHOUT ever opening MainActivity
            val worker = TestWorkerBuilder<AdhanHealthWorker>(
                context = context,
                executor = workerExecutor,
            ).build()
            assertEquals("${cp.label} worker failed", ListenableWorker.Result.success(), worker.doWork())

            val shadowAlarm = Shadows.shadowOf(alarmManager)
            val clockAlarms = shadowAlarm.scheduledAlarms.filter { it.showIntent != null }
            assertTrue(
                "${cp.label}: background worker must sustain >= 8 rolling AlarmClock slots",
                clockAlarms.size >= 8,
            )

            // Verify notification immediately updated to the exact astronomical next prayer of that future year/DST
            val expectedSnap = OfflinePrayerCalculator.computeTimelineSnapshot(config, checkpointMs, tz)!!
            val expectedName = OfflinePrayerFormatter.prayerName(
                expectedSnap.nextPrayerKey,
                config.language,
                expectedSnap.nextPrayerMillis,
            )
            val notif = Shadows.shadowOf(notificationManager).getNotification(PrayerCountdownNotifier.NOTIFICATION_ID)!!
            val title = notif.extras.getString("android.title") ?: ""
            assertTrue(
                "${cp.label}: notification '$title' must match next prayer '$expectedName'",
                title.startsWith(expectedName),
            )
            assertTrue("${cp.label}: timeoutAfter must stay positive", notif.timeoutAfter > 0L)
        }
    }

    @Test
    fun idempotentDispatchPreventsDoubleAdhanAndPastDueAlarmSelfHeals() {
        val tz = TimeZone.getTimeZone("Asia/Karachi")
        TimeZone.setDefault(tz)
        val cal = Calendar.getInstance(tz).apply {
            set(2026, Calendar.DECEMBER, 5, 18, 0, 0)
            set(Calendar.MILLISECOND, 0)
        }
        val eveningNow = cal.timeInMillis
        NativeClock.provider = { eveningNow }

        val config = peshawarOfflineConfig()
        NativePrayerConfigStore.save(context, config)
        assertTrue(AdhanAlarmScheduler.syncEngine(context, eveningNow, appVersionCode = 20))

        val ishaSnap = OfflinePrayerCalculator.computeTimelineSnapshot(config, eveningNow, tz)!!
        assertEquals(NativePrayerConfig.KEY_ISHA, ishaSnap.nextPrayerKey)

        // Move virtual clock 2 minutes past Isha (simulating OEM AlarmManager throttle)
        val pastIshaNow = ishaSnap.nextPrayerMillis + 2 * 60_000L
        NativeClock.provider = { pastIshaNow }

        val due = AdhanAlarmScheduler.findDueStoredAlarm(context, nowMillis = pastIshaNow)
        assertNotNull("Past-due Isha alarm must be discoverable by ForegroundService guard", due)
        assertEquals(NativePrayerConfig.KEY_ISHA, due!!.prayerKey)

        // Dual triggers (ForegroundService + delayed AlarmManager) must claim & fire only ONCE
        val firstClaim = AdhanAlarmReceiver.dispatchAdhanIfNotAlreadyFired(
            context = context,
            id = due.id,
            triggerAt = due.triggerAtMillis,
            title = due.title,
            body = due.body,
            soundMode = due.soundMode,
            volumeType = due.volumeType,
            prayerKey = due.prayerKey,
        )
        val secondClaim = AdhanAlarmReceiver.dispatchAdhanIfNotAlreadyFired(
            context = context,
            id = due.id,
            triggerAt = due.triggerAtMillis,
            title = due.title,
            body = due.body,
            soundMode = due.soundMode,
            volumeType = due.volumeType,
            prayerKey = due.prayerKey,
        )
        assertTrue("First trigger must claim and dispatch Adhan", firstClaim)
        assertFalse("Second trigger for same prayer+timestamp must be deduplicated", secondClaim)

        // ensureHealthySchedule must detect past-due stored alarm and self-heal forward to Fajr
        assertTrue(AdhanAlarmScheduler.ensureHealthySchedule(context, appVersionCode = 20, nowMillis = pastIshaNow))
        assertNull(
            "After self-healing, no past-due alarms should remain",
            AdhanAlarmScheduler.findDueStoredAlarm(context, nowMillis = pastIshaNow),
        )
    }
}
