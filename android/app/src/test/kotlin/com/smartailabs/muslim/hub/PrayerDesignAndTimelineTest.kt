package com.smartailabs.muslim.hub

import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertTrue
import org.junit.Test

/**
 * Verifies the procedural Celestial Horizon math, RTL mirroring, boundary clamping,
 * and concise copy formatters powering the redesigned Notification & Home Widget.
 */
class PrayerDesignAndTimelineTest {

    @Test
    fun solarArcGeometryCoversEveryPrayerWindowContinuously() {
        val fajrPreDawn = PrayerArtworkRenderer.computeSolarArcGeometry(
            prevPrayerKey = NativePrayerConfig.KEY_ISHA,
            nextPrayerKey = NativePrayerConfig.KEY_FAJR,
            progressPercent = 82,
            isRtl = false,
        )
        assertEquals(0, fajrPreDawn.nextStripIndex)
        assertEquals(PrayerArtworkRenderer.CelestialBody.PRE_DAWN_CRESCENT, fajrPreDawn.body)
        assertTrue(fajrPreDawn.orbProgressX in 0.02f..0.10f)

        val dawnRise = PrayerArtworkRenderer.computeSolarArcGeometry(
            prevPrayerKey = NativePrayerConfig.KEY_FAJR,
            nextPrayerKey = NativePrayerConfig.KEY_SUNRISE,
            progressPercent = 50,
            isRtl = false,
        )
        assertEquals(1, dawnRise.nextStripIndex)
        assertEquals(PrayerArtworkRenderer.CelestialBody.DAWN_GLOW, dawnRise.body)
        assertTrue(dawnRise.orbProgressX > 0.10f && dawnRise.orbProgressX < 0.195f)

        val dhuhrAscent = PrayerArtworkRenderer.computeSolarArcGeometry(
            prevPrayerKey = NativePrayerConfig.KEY_SUNRISE,
            nextPrayerKey = NativePrayerConfig.KEY_DHUHR,
            progressPercent = 50,
            isRtl = false,
        )
        assertEquals(1, dhuhrAscent.nextStripIndex)
        assertEquals(PrayerArtworkRenderer.CelestialBody.DAY_SUN, dhuhrAscent.body)
        assertTrue(dhuhrAscent.orbProgressX in 0.195f..0.30f)

        val asrMid = PrayerArtworkRenderer.computeSolarArcGeometry(
            prevPrayerKey = NativePrayerConfig.KEY_DHUHR,
            nextPrayerKey = NativePrayerConfig.KEY_ASR,
            progressPercent = 56,
            isRtl = false,
        )
        assertEquals(2, asrMid.nextStripIndex)
        assertEquals(PrayerArtworkRenderer.CelestialBody.DAY_SUN, asrMid.body)
        assertEquals(0.412f, asrMid.orbProgressX, 0.002f)

        val maghribSunset = PrayerArtworkRenderer.computeSolarArcGeometry(
            prevPrayerKey = NativePrayerConfig.KEY_ASR,
            nextPrayerKey = NativePrayerConfig.KEY_MAGHRIB,
            progressPercent = 85,
            isRtl = false,
        )
        assertEquals(3, maghribSunset.nextStripIndex)
        assertEquals(PrayerArtworkRenderer.CelestialBody.SUNSET_EMBER, maghribSunset.body)
        assertTrue(maghribSunset.orbProgressX in 0.50f..0.70f)

        val ishaTwilight = PrayerArtworkRenderer.computeSolarArcGeometry(
            prevPrayerKey = NativePrayerConfig.KEY_MAGHRIB,
            nextPrayerKey = NativePrayerConfig.KEY_ISHA,
            progressPercent = 40,
            isRtl = false,
        )
        assertEquals(4, ishaTwilight.nextStripIndex)
        assertEquals(PrayerArtworkRenderer.CelestialBody.NIGHT_CRESCENT, ishaTwilight.body)
        assertTrue(ishaTwilight.orbProgressX in 0.70f..0.90f)
    }

    @Test
    fun rtlMirroringReflectsColumnCentersAndOrbWithoutDrift() {
        val ltr = PrayerArtworkRenderer.computeSolarArcGeometry(
            prevPrayerKey = NativePrayerConfig.KEY_DHUHR,
            nextPrayerKey = NativePrayerConfig.KEY_ASR,
            progressPercent = 64,
            isRtl = false,
        )
        val rtl = PrayerArtworkRenderer.computeSolarArcGeometry(
            prevPrayerKey = NativePrayerConfig.KEY_DHUHR,
            nextPrayerKey = NativePrayerConfig.KEY_ASR,
            progressPercent = 64,
            isRtl = true,
        )

        assertEquals(1.0f, ltr.orbProgressX + rtl.orbProgressX, 0.0005f)
        assertEquals(ltr.orbNormY, rtl.orbNormY, 0.0005f)
        for (i in 0 until 5) {
            assertEquals(1.0f, ltr.columnNormX[i] + rtl.columnNormX[i], 0.0005f)
        }
        assertEquals(0.90f, rtl.columnNormX[0], 0.0005f)
        assertEquals(0.10f, rtl.columnNormX[4], 0.0005f)
    }

    @Test
    fun logicalHorizonCrestsAtMiddayAndStaysInsideSafeVerticalMargins() {
        val fajrY = PrayerArtworkRenderer.sampleLogicalHorizonY(0.10f)
        val dhuhrY = PrayerArtworkRenderer.sampleLogicalHorizonY(0.30f)
        val maghribY = PrayerArtworkRenderer.sampleLogicalHorizonY(0.70f)
        val ishaY = PrayerArtworkRenderer.sampleLogicalHorizonY(0.90f)

        // Smaller Y = higher on Canvas sky. Dhuhr zenith must rise cleanly above Fajr & Isha.
        assertTrue(dhuhrY < fajrY)
        assertTrue(dhuhrY < maghribY)
        assertTrue(dhuhrY < ishaY)

        // Ensure curve stays cleanly padded from 0.0 top and 1.0 bottom so orbs never clip.
        for (step in 0..100) {
            val y = PrayerArtworkRenderer.sampleLogicalHorizonY(step / 100f)
            assertTrue("Expected safe margin at $step%: y=$y", y in 0.15f..0.85f)
        }
    }

    @Test
    fun stripLabelsAndCompactDurationsStayClipFree() {
        assertEquals("Fajr", OfflinePrayerFormatter.shortStripName(NativePrayerConfig.KEY_FAJR, "en", false))
        assertEquals("Jumma", OfflinePrayerFormatter.shortStripName(NativePrayerConfig.KEY_DHUHR, "en", true))
        assertEquals("جمعہ", OfflinePrayerFormatter.shortStripName(NativePrayerConfig.KEY_DHUHR, "ur", true))

        assertEquals("1h 12m", OfflinePrayerFormatter.formatCompactDuration(72 * 60_000L))
        assertEquals("2h", OfflinePrayerFormatter.formatCompactDuration(120 * 60_000L))
        assertEquals("14m", OfflinePrayerFormatter.formatCompactDuration(14 * 60_000L))

        val arabicAsr = OfflinePrayerFormatter.arabicCallPhrase(NativePrayerConfig.KEY_ASR)
        assertFalse(arabicAsr.isBlank())
    }

    @Test
    fun compactHijriAndShortLocationPreventCollapsedTruncation() {
        val info = OfflinePrayerFormatter.HijriInfo(
            year = 1448,
            month1Based = 7,
            day = 11,
            isRamadan = false,
            isEidWindow = false,
        )
        assertEquals("11 Rajab", OfflinePrayerFormatter.formatHijriCompact(info, "en"))
        assertEquals("11 رجب", OfflinePrayerFormatter.formatHijriCompact(info, "ur"))

        val cfg = NativePrayerConfig(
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
            showOngoingNotification = true,
            rules = emptyMap(),
            mutedUntilPrayerKey = "",
            mutedUntilMillis = 0L,
        )
        assertEquals("Peshawar, Pakistan", cfg.locationLabel())
        assertEquals("Peshawar", cfg.shortLocationLabel())
    }
}

