package com.smartailabs.muslim.hub

import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertNotNull
import org.junit.Assert.assertTrue
import org.junit.Test
import java.text.SimpleDateFormat
import java.util.Calendar
import java.util.Locale
import java.util.TimeZone

class OfflinePrayerCalculatorTest {

    private data class VectorCase(
        val label: String,
        val lat: Double,
        val lng: Double,
        val year: Int,
        val month: Int,
        val day: Int,
        val method: String,
        val madhab: String,
        val highLat: String,
        val tzId: String,
        val expectedFajr: String,
        val expectedSunrise: String,
        val expectedDhuhr: String,
        val expectedAsr: String,
        val expectedMaghrib: String,
        val expectedIsha: String,
    )

    @Test
    fun matchesDartAdhanLibraryMinuteByMinuteGlobally() {
        val cases = listOf(
            VectorCase(
                label = "Karachi 2026-06-21",
                lat = 24.8607,
                lng = 67.0011,
                year = 2026,
                month = 6,
                day = 21,
                method = "karachi",
                madhab = "hanafi",
                highLat = "angleBased",
                tzId = "GMT+05:00",
                expectedFajr = "04:14:00",
                expectedSunrise = "05:43:00",
                expectedDhuhr = "12:35:00",
                expectedAsr = "17:17:00",
                expectedMaghrib = "19:24:00",
                expectedIsha = "20:53:00",
            ),
            VectorCase(
                label = "Makkah 2026-12-21",
                lat = 21.4225,
                lng = 39.8262,
                year = 2026,
                month = 12,
                day = 21,
                method = "umm_al_qura",
                madhab = "others",
                highLat = "middleOfTheNight",
                tzId = "GMT+03:00",
                expectedFajr = "05:32:00",
                expectedSunrise = "06:54:00",
                expectedDhuhr = "12:19:00",
                expectedAsr = "15:23:00",
                expectedMaghrib = "17:44:00",
                expectedIsha = "19:14:00",
            ),
            VectorCase(
                label = "London 2026-06-21",
                lat = 51.5074,
                lng = -0.1278,
                year = 2026,
                month = 6,
                day = 21,
                method = "muslim_world_league",
                madhab = "others",
                highLat = "oneSeventh",
                tzId = "GMT+01:00",
                expectedFajr = "03:40:00",
                expectedSunrise = "04:43:00",
                expectedDhuhr = "13:03:00",
                expectedAsr = "17:25:00",
                expectedMaghrib = "21:22:00",
                expectedIsha = "22:25:00",
            ),
            VectorCase(
                label = "Tehran 2026-03-20 Jafari",
                lat = 35.6892,
                lng = 51.3890,
                year = 2026,
                month = 3,
                day = 20,
                method = "jafari",
                madhab = "others",
                highLat = "angleBased",
                tzId = "GMT+03:30",
                expectedFajr = "04:53:00",
                expectedSunrise = "06:08:00",
                expectedDhuhr = "12:12:00",
                expectedAsr = "15:39:00",
                expectedMaghrib = "18:32:00",
                expectedIsha = "19:21:00",
            ),
            VectorCase(
                label = "NYC 2026-06-21 EDT",
                lat = 40.7128,
                lng = -74.0060,
                year = 2026,
                month = 6,
                day = 21,
                method = "north_america",
                madhab = "others",
                highLat = "angleBased",
                tzId = "GMT-04:00",
                expectedFajr = "03:45:00",
                expectedSunrise = "05:25:00",
                expectedDhuhr = "12:59:00",
                expectedAsr = "16:58:00",
                expectedMaghrib = "20:31:00",
                expectedIsha = "22:11:00",
            ),
            VectorCase(
                label = "Sydney 2026-01-15 AEDT",
                lat = -33.8688,
                lng = 151.2093,
                year = 2026,
                month = 1,
                day = 15,
                method = "singapore",
                madhab = "others",
                highLat = "angleBased",
                tzId = "GMT+11:00",
                expectedFajr = "04:06:00",
                expectedSunrise = "05:59:00",
                expectedDhuhr = "13:05:00",
                expectedAsr = "16:49:00",
                expectedMaghrib = "20:09:00",
                expectedIsha = "21:49:00",
            ),
        )

        for (c in cases) {
            val tz = TimeZone.getTimeZone(c.tzId)
            val fmt = SimpleDateFormat("HH:mm:ss", Locale.US).apply { timeZone = tz }
            val times = OfflinePrayerCalculator.calculateForDate(
                latitude = c.lat,
                longitude = c.lng,
                year = c.year,
                month = c.month,
                day = c.day,
                calcMethod = c.method,
                madhab = c.madhab,
                highLatRule = c.highLat,
                timeZone = tz,
            )

            assertEquals("${c.label} Fajr", c.expectedFajr, fmt.format(times.fajr))
            assertEquals("${c.label} Sunrise", c.expectedSunrise, fmt.format(times.sunrise))
            assertEquals("${c.label} Dhuhr", c.expectedDhuhr, fmt.format(times.dhuhr))
            assertEquals("${c.label} Asr", c.expectedAsr, fmt.format(times.asr))
            assertEquals("${c.label} Maghrib", c.expectedMaghrib, fmt.format(times.maghrib))
            assertEquals("${c.label} Isha", c.expectedIsha, fmt.format(times.isha))
        }
    }

    @Test
    fun all13CalculationMethodsAndMoonSightingProduceValidIntervals() {
        val methods = listOf(
            "muslim_world_league",
            "egyptian",
            "karachi",
            "umm_al_qura",
            "dubai",
            "moon_sighting_committee",
            "north_america",
            "kuwait",
            "qatar",
            "singapore",
            "turkey",
            "tehran",
            "jafari",
        )
        val tz = TimeZone.getTimeZone("GMT+05:00")
        for (method in methods) {
            val times = OfflinePrayerCalculator.calculateForDate(
                latitude = 24.8607,
                longitude = 67.0011,
                year = 2026,
                month = 3,
                day = 15,
                calcMethod = method,
                madhab = "hanafi",
                highLatRule = "angleBased",
                timeZone = tz,
            )
            assertTrue(
                "Method $method failed ordering",
                times.fajr < times.sunrise &&
                    times.dhuhr < times.asr &&
                    times.asr < times.maghrib &&
                    times.maghrib < times.isha,
            )
        }
    }

    @Test
    fun exactAdhanAlwaysFiresOnTimeEvenWithPrePrayerReminderEnabled() {
        val tz = TimeZone.getTimeZone("GMT+05:00")
        val cal = Calendar.getInstance(tz).apply {
            set(2026, Calendar.JUNE, 21, 11, 0, 0)
            set(Calendar.MILLISECOND, 0)
        }
        val nowMs = cal.timeInMillis

        val config = NativePrayerConfig(
            hasLocation = true,
            latitude = 24.8607,
            longitude = 67.0011,
            city = "Karachi",
            country = "Pakistan",
            calcMethod = "karachi",
            madhab = "hanafi",
            highLatRule = "angleBased",
            notificationTimingMinutes = 10,
            hijriCorrectionDays = 0,
            language = "en",
            is24Hour = false,
            showOngoingNotification = true,
            rules = mapOf(
                NativePrayerConfig.KEY_FAJR to PrayerAlertRule(true, "adhan", "alarm"),
                NativePrayerConfig.KEY_SUNRISE to PrayerAlertRule(true, "default", "notification"),
                NativePrayerConfig.KEY_DHUHR to PrayerAlertRule(true, "adhan", "alarm"),
                NativePrayerConfig.KEY_ASR to PrayerAlertRule(true, "adhan", "alarm"),
                NativePrayerConfig.KEY_MAGHRIB to PrayerAlertRule(true, "adhan", "alarm"),
                NativePrayerConfig.KEY_ISHA to PrayerAlertRule(true, "adhan", "alarm"),
            ),
            mutedUntilPrayerKey = "",
            mutedUntilMillis = 0L,
        )

        val snapshot = OfflinePrayerCalculator.computeTimelineSnapshot(config, nowMs, tz)
        assertNotNull(snapshot)
        assertEquals(NativePrayerConfig.KEY_DHUHR, snapshot!!.nextPrayerKey)

        val alarms = AdhanAlarmScheduler.generateRollingAlarms(config, nowMs, tz)
        // Must have BOTH a 10-minute early prep reminder AND exact Dhuhr Adhan at 12:35:00
        val exactDhuhr = alarms.firstOrNull {
            it.prayerKey == NativePrayerConfig.KEY_DHUHR && it.triggerAtMillis == snapshot.nextPrayerMillis
        }
        val prepDhuhr = alarms.firstOrNull {
            it.prayerKey == NativePrayerConfig.KEY_DHUHR && it.triggerAtMillis == snapshot.nextPrayerMillis - 10 * 60_000L
        }
        assertNotNull("Exact Adhan at 12:35:00 must always exist", exactDhuhr)
        assertEquals("adhan", exactDhuhr!!.soundMode)
        assertNotNull("10m pre-prayer prep reminder should also exist", prepDhuhr)
        assertEquals("default", prepDhuhr!!.soundMode)

        // Verify unique trigger timestamps
        val distinctTimes = alarms.map { it.triggerAtMillis }.distinct()
        assertEquals(alarms.size, distinctTimes.size)
        assertTrue(alarms.all { it.triggerAtMillis > nowMs })
        assertTrue(alarms.all { it.triggerAtMillis <= nowMs + 48 * 3600_000L })

        // Verify one-time Mute override silences only next exact Dhuhr
        val mutedConfig = config.copy(
            mutedUntilPrayerKey = NativePrayerConfig.KEY_DHUHR,
            mutedUntilMillis = snapshot.nextPrayerMillis,
        )
        val mutedAlarms = AdhanAlarmScheduler.generateRollingAlarms(mutedConfig, nowMs, tz)
        val mutedDhuhr = mutedAlarms.first {
            it.prayerKey == NativePrayerConfig.KEY_DHUHR && it.triggerAtMillis == snapshot.nextPrayerMillis
        }
        assertEquals("silent", mutedDhuhr.soundMode)
        val asrToday = mutedAlarms.first {
            it.prayerKey == NativePrayerConfig.KEY_ASR && it.soundMode == "adhan"
        }
        assertFalse(mutedDhuhr.soundMode == asrToday.soundMode)
    }
}
