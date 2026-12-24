package com.smartailabs.muslim.hub

import java.util.Calendar
import java.util.GregorianCalendar
import java.util.TimeZone
import kotlin.math.PI
import kotlin.math.abs
import kotlin.math.acos
import kotlin.math.asin
import kotlin.math.atan
import kotlin.math.atan2
import kotlin.math.cos
import kotlin.math.floor
import kotlin.math.pow
import kotlin.math.roundToLong
import kotlin.math.sin
import kotlin.math.tan

/**
 * Pure Kotlin 1:1 port of the astronomical Jean Meeus prayer calculation engine
 * (matching `batoulapps/adhan` v2.0.0+1 bit-for-bit across all 13 calculation methods,
 * Hanafi/Standard shadow ratios, high-latitude rules, and Moon Sighting twilight).
 *
 * Guarantees infinite offline prayer calculations with zero network calls and zero
 * Dart VM wakeup requirements.
 */
object OfflinePrayerCalculator {

    data class DailyPrayerTimes(
        val year: Int,
        val month: Int,
        val day: Int,
        val fajr: Long,
        val sunrise: Long,
        val dhuhr: Long,
        val asr: Long,
        val maghrib: Long,
        val isha: Long,
    )

    data class PrayerTimelineSnapshot(
        val prevPrayerKey: String,
        val prevPrayerMillis: Long,
        val nextPrayerKey: String,
        val nextPrayerMillis: Long,
        val progressPercent: Int,
        val today: DailyPrayerTimes,
        val tomorrow: DailyPrayerTimes,
    )

    private data class MethodParams(
        val id: String,
        val fajrAngle: Double,
        val ishaAngle: Double? = null,
        val maghribAngle: Double? = null,
        val ishaInterval: Int = 0,
        val sunriseOffset: Int = 0,
        val dhuhrOffset: Int = 0,
        val asrOffset: Int = 0,
        val maghribOffset: Int = 0,
    )

    fun calculateForDate(
        latitude: Double,
        longitude: Double,
        year: Int,
        month: Int, // 1-12
        day: Int, // 1-31
        calcMethod: String,
        madhab: String,
        highLatRule: String,
        timeZone: TimeZone = TimeZone.getDefault(),
        fajrAdjustment: Int = 0,
        sunriseAdjustment: Int = 0,
        dhuhrAdjustment: Int = 0,
        asrAdjustment: Int = 0,
        maghribAdjustment: Int = 0,
        ishaAdjustment: Int = 0,
    ): DailyPrayerTimes {
        val params = parametersFor(calcMethod)
        val shadowLength = if (calcMethod == "jafari" || madhab != "hanafi") 1.0 else 2.0

        val utc = TimeZone.getTimeZone("UTC")
        val utcDate = Calendar.getInstance(utc).apply {
            clear()
            set(year, month - 1, day, 0, 0, 0)
        }
        val yesterdayUtc = (utcDate.clone() as Calendar).apply { add(Calendar.DAY_OF_MONTH, -1) }
        val tomorrowUtc = (utcDate.clone() as Calendar).apply { add(Calendar.DAY_OF_MONTH, 1) }

        val solarToday = SolarTime(utcDate, yesterdayUtc, tomorrowUtc, latitude, longitude)
        val dhuhrMs = fromDoubleHours(utcDate, solarToday.transit)
        val sunriseMs = fromDoubleHours(utcDate, solarToday.sunrise)
        val sunsetMs = fromDoubleHours(utcDate, solarToday.sunset)
        val asrMs = fromDoubleHours(utcDate, solarToday.afternoon(shadowLength))

        val dayAfterTomorrowUtc = (tomorrowUtc.clone() as Calendar).apply { add(Calendar.DAY_OF_MONTH, 1) }
        val solarTomorrow = SolarTime(tomorrowUtc, utcDate, dayAfterTomorrowUtc, latitude, longitude)
        val tomorrowSunriseMs = fromDoubleHours(tomorrowUtc, solarTomorrow.sunrise)

        val nightMs = (tomorrowSunriseMs - sunsetMs).coerceAtLeast(0L)
        val dayOfYear = dayOfYearCount(year, month, day)

        val nightPortions = nightPortions(highLatRule, params.fajrAngle, params.ishaAngle)

        // Fajr
        val fajrHours = solarToday.hourAngle(-params.fajrAngle, afterTransit = false)
        var tempFajr = if (fajrHours.isFinite()) fromDoubleHours(utcDate, fajrHours) else null

        if (params.id == "moon_sighting_committee" && latitude >= 55.0) {
            tempFajr = sunriseMs - (nightMs / 7000L) * 1000L
        }

        val safeFajr = if (params.id == "moon_sighting_committee") {
            seasonAdjustedMorningTwilight(latitude, dayOfYear, year, sunriseMs)
        } else {
            val fractionSec = ((nightPortions.first * nightMs).toLong() / 1000L)
            sunriseMs - fractionSec * 1000L
        }
        if (tempFajr == null || tempFajr < safeFajr) {
            tempFajr = safeFajr
        }

        // Isha
        var tempIsha: Long? = null
        if (params.ishaInterval > 0) {
            tempIsha = sunsetMs + params.ishaInterval * 60_000L
        } else {
            if (params.ishaAngle != null) {
                val ishaHours = solarToday.hourAngle(-params.ishaAngle, afterTransit = true)
                if (ishaHours.isFinite()) {
                    tempIsha = fromDoubleHours(utcDate, ishaHours)
                }
            }
            if (params.id == "moon_sighting_committee" && latitude >= 55.0) {
                val fractionSec = nightMs / 7000L
                tempIsha = sunsetMs + fractionSec * 1000L
            }
            val safeIsha = if (params.id == "moon_sighting_committee") {
                seasonAdjustedEveningTwilight(latitude, dayOfYear, year, sunsetMs)
            } else {
                val fractionSec = ((nightPortions.second * nightMs).toLong() / 1000L)
                sunsetMs + fractionSec * 1000L
            }
            if (tempIsha == null || tempIsha > safeIsha) {
                tempIsha = safeIsha
            }
        }

        // Maghrib
        var tempMaghrib = sunsetMs
        if (params.maghribAngle != null) {
            val angleHours = solarToday.hourAngle(-params.maghribAngle, afterTransit = true)
            if (angleHours.isFinite()) {
                val angleBased = fromDoubleHours(utcDate, angleHours)
                if (angleBased > sunsetMs && angleBased < tempIsha) {
                    tempMaghrib = angleBased
                }
            }
        }

        return DailyPrayerTimes(
            year = year,
            month = month,
            day = day,
            fajr = roundToNearestMinute(tempFajr + fajrAdjustment * 60_000L, timeZone),
            sunrise = roundToNearestMinute(sunriseMs + (params.sunriseOffset + sunriseAdjustment) * 60_000L, timeZone),
            dhuhr = roundToNearestMinute(dhuhrMs + (params.dhuhrOffset + dhuhrAdjustment) * 60_000L, timeZone),
            asr = roundToNearestMinute(asrMs + (params.asrOffset + asrAdjustment) * 60_000L, timeZone),
            maghrib = roundToNearestMinute(tempMaghrib + (params.maghribOffset + maghribAdjustment) * 60_000L, timeZone),
            isha = roundToNearestMinute(tempIsha + ishaAdjustment * 60_000L, timeZone),
        )
    }

    fun computeTimelineSnapshot(
        config: NativePrayerConfig,
        nowMillis: Long = System.currentTimeMillis(),
        timeZone: TimeZone = TimeZone.getDefault(),
    ): PrayerTimelineSnapshot? {
        if (!config.hasLocation) return null

        val cal = Calendar.getInstance(timeZone).apply { timeInMillis = nowMillis }
        val today = calculateForDate(
            config.latitude,
            config.longitude,
            cal.get(Calendar.YEAR),
            cal.get(Calendar.MONTH) + 1,
            cal.get(Calendar.DAY_OF_MONTH),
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

        val yCal = (cal.clone() as Calendar).apply { add(Calendar.DAY_OF_MONTH, -1) }
        val yesterday = calculateForDate(
            config.latitude,
            config.longitude,
            yCal.get(Calendar.YEAR),
            yCal.get(Calendar.MONTH) + 1,
            yCal.get(Calendar.DAY_OF_MONTH),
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

        val tCal = (cal.clone() as Calendar).apply { add(Calendar.DAY_OF_MONTH, 1) }
        val tomorrow = calculateForDate(
            config.latitude,
            config.longitude,
            tCal.get(Calendar.YEAR),
            tCal.get(Calendar.MONTH) + 1,
            tCal.get(Calendar.DAY_OF_MONTH),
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

        // Include the 5 obligatory prayers plus Sunrise so countdown matches HomeScreen/ForegroundPrayerService
        // while keeping interval continuity seamlessly aligned.
        val timeline = listOf(
            NativePrayerConfig.KEY_FAJR to today.fajr,
            NativePrayerConfig.KEY_SUNRISE to today.sunrise,
            NativePrayerConfig.KEY_DHUHR to today.dhuhr,
            NativePrayerConfig.KEY_ASR to today.asr,
            NativePrayerConfig.KEY_MAGHRIB to today.maghrib,
            NativePrayerConfig.KEY_ISHA to today.isha,
        )

        var prevKey = NativePrayerConfig.KEY_ISHA
        var prevMs = yesterday.isha
        var nextKey = NativePrayerConfig.KEY_FAJR
        var nextMs = today.fajr
        var foundFuture = false

        for ((k, ms) in timeline) {
            if (ms <= nowMillis) {
                prevKey = k
                prevMs = ms
            } else {
                nextKey = k
                nextMs = ms
                foundFuture = true
                break
            }
        }

        if (!foundFuture) {
            prevKey = NativePrayerConfig.KEY_ISHA
            prevMs = today.isha
            nextKey = NativePrayerConfig.KEY_FAJR
            nextMs = tomorrow.fajr
        }

        val interval = (nextMs - prevMs).coerceAtLeast(1L)
        val elapsed = (nowMillis - prevMs).coerceIn(0L, interval)
        val progress = ((elapsed.toDouble() / interval.toDouble()) * 100.0).toInt().coerceIn(0, 100)

        return PrayerTimelineSnapshot(
            prevPrayerKey = prevKey,
            prevPrayerMillis = prevMs,
            nextPrayerKey = nextKey,
            nextPrayerMillis = nextMs,
            progressPercent = progress,
            today = today,
            tomorrow = tomorrow,
        )
    }

    private fun parametersFor(method: String): MethodParams = when (method) {
        "muslim_world_league" -> MethodParams(method, 18.0, 17.0, dhuhrOffset = 1)
        "egyptian" -> MethodParams(method, 19.5, 17.5, dhuhrOffset = 1)
        "karachi" -> MethodParams(method, 18.0, 18.0, dhuhrOffset = 1)
        "umm_al_qura" -> MethodParams(method, 18.5, ishaInterval = 90)
        "dubai" -> MethodParams(method, 18.2, 18.2, sunriseOffset = -3, dhuhrOffset = 3, asrOffset = 3, maghribOffset = 3)
        "moon_sighting_committee" -> MethodParams(method, 18.0, 18.0, dhuhrOffset = 5, maghribOffset = 3)
        "north_america" -> MethodParams(method, 15.0, 15.0, dhuhrOffset = 1)
        "kuwait" -> MethodParams(method, 18.0, 17.5)
        "qatar" -> MethodParams(method, 18.0, ishaInterval = 90)
        "singapore" -> MethodParams(method, 20.0, 18.0, dhuhrOffset = 1)
        "turkey" -> MethodParams(method, 18.0, 17.0, sunriseOffset = -7, dhuhrOffset = 5, asrOffset = 4, maghribOffset = 7)
        "tehran" -> MethodParams(method, 17.7, 14.0, maghribAngle = 4.5)
        "jafari" -> MethodParams(method, 16.0, 14.0, maghribAngle = 4.0)
        else -> MethodParams("karachi", 18.0, 18.0, dhuhrOffset = 1)
    }

    private fun nightPortions(rule: String, fajrAngle: Double, ishaAngle: Double?): Pair<Double, Double> {
        return when (rule) {
            "middleOfTheNight" -> 0.5 to 0.5
            "oneSeventh" -> (1.0 / 7.0) to (1.0 / 7.0)
            else -> {
                val f = fajrAngle / 60.0
                val i = (ishaAngle ?: 18.0) / 60.0
                f to i
            }
        }
    }

    private fun roundToNearestMinute(epochMillis: Long, timeZone: TimeZone): Long {
        val cal = Calendar.getInstance(timeZone).apply { timeInMillis = epochMillis }
        val second = cal.get(Calendar.SECOND)
        if (second >= 30) {
            cal.add(Calendar.MINUTE, 1)
        }
        cal.set(Calendar.SECOND, 0)
        cal.set(Calendar.MILLISECOND, 0)
        return cal.timeInMillis
    }

    private fun fromDoubleHours(baseUtcMidnight: Calendar, valueHours: Double): Long {
        if (!valueHours.isFinite()) return baseUtcMidnight.timeInMillis
        val h = floor(valueHours).toInt()
        val m = floor((valueHours - h) * 60.0).toInt()
        val s = floor((valueHours - (h + m / 60.0)) * 3600.0).toInt()
        return (baseUtcMidnight.clone() as Calendar).apply {
            add(Calendar.HOUR_OF_DAY, h)
            add(Calendar.MINUTE, m)
            add(Calendar.SECOND, s)
        }.timeInMillis
    }

    private fun julianDay(calUtc: Calendar): Double {
        val year = calUtc.get(Calendar.YEAR)
        val month = calUtc.get(Calendar.MONTH) + 1
        val day = calUtc.get(Calendar.DAY_OF_MONTH)
        val hours = (calUtc.get(Calendar.HOUR_OF_DAY) + calUtc.get(Calendar.MINUTE)) / 60.0

        val y = if (month > 2) year else year - 1
        val m = if (month > 2) month else month + 12
        val d = day + (hours / 24.0)

        val a = y / 100
        val b = (2 - a + (a / 4.0)).toInt()
        val i0 = (365.25 * (y + 4716)).toInt()
        val i1 = (30.6001 * (m + 1)).toInt()
        return i0 + i1 + d + b - 1524.5
    }

    private fun dayOfYearCount(year: Int, month: Int, day: Int): Int {
        val cal = GregorianCalendar(year, month - 1, day)
        return cal.get(Calendar.DAY_OF_YEAR)
    }

    private fun isLeapYear(year: Int): Boolean =
        year % 4 == 0 && !(year % 100 == 0 && year % 400 != 0)

    private fun daysSinceSolstice(dayOfYear: Int, year: Int, latitude: Double): Int {
        val northernOffset = 10
        val leap = isLeapYear(year)
        val southernOffset = if (leap) 173 else 172
        val daysInYear = if (leap) 366 else 365
        return if (latitude >= 0) {
            val d = dayOfYear + northernOffset
            if (d >= daysInYear) d - daysInYear else d
        } else {
            val d = dayOfYear - southernOffset
            if (d < 0) d + daysInYear else d
        }
    }

    private fun seasonAdjustedMorningTwilight(
        latitude: Double,
        day: Int,
        year: Int,
        sunriseMs: Long,
    ): Long {
        val absLat = abs(latitude)
        val a = 75.0 + ((28.65 / 55.0) * absLat)
        val b = 75.0 + ((19.44 / 55.0) * absLat)
        val c = 75.0 + ((32.74 / 55.0) * absLat)
        val d = 75.0 + ((48.10 / 55.0) * absLat)
        val dyy = daysSinceSolstice(day, year, latitude)
        val adjustment = when {
            dyy < 91 -> a + (b - a) / 91.0 * dyy
            dyy < 137 -> b + (c - b) / 46.0 * (dyy - 91)
            dyy < 183 -> c + (d - c) / 46.0 * (dyy - 137)
            dyy < 229 -> d + (c - d) / 46.0 * (dyy - 183)
            dyy < 275 -> c + (b - c) / 46.0 * (dyy - 229)
            else -> b + (a - b) / 91.0 * (dyy - 275)
        }
        return sunriseMs - (adjustment * 60.0).roundToLong() * 1000L
    }

    private fun seasonAdjustedEveningTwilight(
        latitude: Double,
        day: Int,
        year: Int,
        sunsetMs: Long,
    ): Long {
        val absLat = abs(latitude)
        val a = 75.0 + ((25.60 / 55.0) * absLat)
        val b = 75.0 + ((2.050 / 55.0) * absLat)
        val c = 75.0 - ((9.210 / 55.0) * absLat)
        val d = 75.0 + ((6.140 / 55.0) * absLat)
        val dyy = daysSinceSolstice(day, year, latitude)
        val adjustment = when {
            dyy < 91 -> a + (b - a) / 91.0 * dyy
            dyy < 137 -> b + (c - b) / 46.0 * (dyy - 91)
            dyy < 183 -> c + (d - c) / 46.0 * (dyy - 137)
            dyy < 229 -> d + (c - d) / 46.0 * (dyy - 183)
            dyy < 275 -> c + (b - c) / 46.0 * (dyy - 229)
            else -> b + (a - b) / 91.0 * (dyy - 275)
        }
        return sunsetMs + (adjustment * 60.0).roundToLong() * 1000L
    }

    private class SolarCoordinates(julianDay: Double) {
        val declination: Double
        val rightAscension: Double
        val apparentSiderealTime: Double

        init {
            val t = (julianDay - 2451545.0) / 36525.0
            val l0 = unwindAngle(280.4664567 + 36000.76983 * t + 0.0003032 * t.pow(2))
            val lp = unwindAngle(218.3165 + 481267.8813 * t)
            val m = unwindAngle(357.52911 + 35999.05029 * t - 0.0001537 * t.pow(2))
            val omegaNode = unwindAngle(
                125.04452 - 1934.136261 * t + 0.0020708 * t.pow(2) + (t.pow(3) / 450000.0)
            )

            val mRad = radians(m)
            val center = (1.914602 - 0.004817 * t - 0.000014 * t.pow(2)) * sin(mRad) +
                (0.019993 - 0.000101 * t) * sin(2 * mRad) +
                0.000289 * sin(3 * mRad)
            val omega = 125.04 - 1934.136 * t
            val apparentLon = unwindAngle((l0 + center) - 0.00569 - 0.00478 * sin(radians(omega)))
            val lambda = radians(apparentLon)

            val jd = (t * 36525.0) + 2451545.0
            val theta0 = unwindAngle(
                280.46061837 + 360.98564736629 * (jd - 2451545.0) +
                    0.000387933 * t.pow(2) - (t.pow(3) / 38710000.0)
            )
            val deltaPsi = (-17.2 / 3600.0) * sin(radians(omegaNode)) -
                (1.32 / 3600.0) * sin(2 * radians(l0)) -
                (0.23 / 3600.0) * sin(2 * radians(lp)) +
                (0.21 / 3600.0) * sin(2 * radians(omegaNode))
            val deltaEpsilon = (9.2 / 3600.0) * cos(radians(omegaNode)) +
                (0.57 / 3600.0) * cos(2 * radians(l0)) +
                (0.10 / 3600.0) * cos(2 * radians(lp)) -
                (0.09 / 3600.0) * cos(2 * radians(omegaNode))

            val epsilon0 = 23.439291 - 0.013004167 * t - 0.0000001639 * t.pow(2) +
                0.0000005036 * t.pow(3)
            val epsilonApp = radians(epsilon0 + 0.00256 * cos(radians(125.04 - 1934.136 * t)))

            declination = degrees(asin(sin(epsilonApp) * sin(lambda)))
            rightAscension = unwindAngle(degrees(atan2(cos(epsilonApp) * sin(lambda), cos(lambda))))
            apparentSiderealTime = theta0 + (((deltaPsi * 3600.0) * cos(radians(epsilon0 + deltaEpsilon))) / 3600.0)
        }
    }

    private class SolarTime(
        todayUtc: Calendar,
        yesterdayUtc: Calendar,
        tomorrowUtc: Calendar,
        private val latitude: Double,
        private val longitude: Double,
    ) {
        private val prevSolar = SolarCoordinates(julianDay(yesterdayUtc))
        private val solar = SolarCoordinates(julianDay(todayUtc))
        private val nextSolar = SolarCoordinates(julianDay(tomorrowUtc))
        private val approxTransit: Double

        val transit: Double
        val sunrise: Double
        val sunset: Double

        init {
            val lw = -longitude
            approxTransit = normalizeWithBound((solar.rightAscension + lw - solar.apparentSiderealTime) / 360.0, 1.0)
            transit = correctedTransit()
            val solarAltitude = -50.0 / 60.0
            sunrise = hourAngle(solarAltitude, afterTransit = false)
            sunset = hourAngle(solarAltitude, afterTransit = true)
        }

        private fun correctedTransit(): Double {
            val lw = -longitude
            val theta = unwindAngle(solar.apparentSiderealTime + (360.985647 * approxTransit))
            val alpha = unwindAngle(
                interpolateAngles(solar.rightAscension, prevSolar.rightAscension, nextSolar.rightAscension, approxTransit)
            )
            val h = closestAngle(theta - lw - alpha)
            val deltaM = h / -360.0
            return (approxTransit + deltaM) * 24.0
        }

        fun hourAngle(angle: Double, afterTransit: Boolean): Double {
            val lw = -longitude
            val term1 = sin(radians(angle)) - (sin(radians(latitude)) * sin(radians(solar.declination)))
            val term2 = cos(radians(latitude)) * cos(radians(solar.declination))
            val ratio = term1 / term2
            if (ratio < -1.0 || ratio > 1.0 || ratio.isNaN()) return Double.NaN
            val h0 = degrees(acos(ratio))
            val m = if (afterTransit) approxTransit + (h0 / 360.0) else approxTransit - (h0 / 360.0)
            val theta = unwindAngle(solar.apparentSiderealTime + (360.985647 * m))
            val alpha = unwindAngle(
                interpolateAngles(solar.rightAscension, prevSolar.rightAscension, nextSolar.rightAscension, m)
            )
            val delta = interpolate(solar.declination, prevSolar.declination, nextSolar.declination, m)
            val hAngle = theta - lw - alpha
            val altitude = degrees(
                asin(
                    sin(radians(latitude)) * sin(radians(delta)) +
                        cos(radians(latitude)) * cos(radians(delta)) * cos(radians(hAngle))
                )
            )
            val term3 = altitude - angle
            val term4 = 360.0 * cos(radians(delta)) * cos(radians(latitude)) * sin(radians(hAngle))
            val deltaM = term3 / term4
            return (m + deltaM) * 24.0
        }

        fun afternoon(shadowLength: Double): Double {
            val tangent = abs(latitude - solar.declination)
            val inverse = shadowLength + tan(radians(tangent))
            val angle = degrees(atan(1.0 / inverse))
            return hourAngle(angle, afterTransit = true)
        }
    }

    private fun radians(deg: Double): Double = deg * (PI / 180.0)
    private fun degrees(rad: Double): Double = rad * (180.0 / PI)

    private fun normalizeWithBound(value: Double, max: Double): Double =
        value - (max * floor(value / max))

    private fun unwindAngle(value: Double): Double = normalizeWithBound(value, 360.0)

    private fun closestAngle(angle: Double): Double {
        if (angle >= -180.0 && angle <= 180.0) return angle
        return angle - (360.0 * kotlin.math.round(angle / 360.0))
    }

    private fun interpolate(y2: Double, y1: Double, y3: Double, n: Double): Double {
        val a = y2 - y1
        val b = y3 - y2
        val c = b - a
        return y2 + ((n / 2.0) * (a + b + (n * c)))
    }

    private fun interpolateAngles(y2: Double, y1: Double, y3: Double, n: Double): Double {
        val a = unwindAngle(y2 - y1)
        val b = unwindAngle(y3 - y2)
        val c = b - a
        return y2 + ((n / 2.0) * (a + b + (n * c)))
    }
}

