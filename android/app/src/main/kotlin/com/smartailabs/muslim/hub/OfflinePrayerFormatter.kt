package com.smartailabs.muslim.hub

import android.icu.util.IslamicCalendar
import android.os.Build
import java.text.SimpleDateFormat
import java.util.Calendar
import java.util.Date
import java.util.Locale
import java.util.TimeZone

/**
 * Localized formatting helpers (English & Urdu) for prayer notifications,
 * countdown dashboard cards, lock-screen alerts, and Hijri milestones.
 */
object OfflinePrayerFormatter {

    data class HijriInfo(
        val year: Int,
        val month1Based: Int, // 1..12
        val day: Int,
        val isRamadan: Boolean,
        val isEidWindow: Boolean,
    )

    private val HIJRI_MONTHS_EN = arrayOf(
        "Muharram",
        "Safar",
        "Rabi' I",
        "Rabi' II",
        "Jumada I",
        "Jumada II",
        "Rajab",
        "Sha'ban",
        "Ramadan",
        "Shawwal",
        "Dhu al-Qi'dah",
        "Dhu al-Hijjah",
    )

    private val HIJRI_MONTHS_UR = arrayOf(
        "محرم",
        "صفر",
        "ربیع الاول",
        "ربیع الثانی",
        "جمادی الاول",
        "جمادی الثانی",
        "رجب",
        "شعبان",
        "رمضان",
        "شوال",
        "ذوالقعدہ",
        "ذوالحجہ",
    )

    fun hijriInfoFor(
        epochMillis: Long,
        correctionDays: Int,
        timeZone: TimeZone = TimeZone.getDefault(),
    ): HijriInfo {
        val adjustedMs = epochMillis + correctionDays * 86_400_000L
        return try {
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.N) {
                val ic = IslamicCalendar().apply {
                    calculationType = IslamicCalendar.CalculationType.ISLAMIC_UMALQURA
                    timeInMillis = adjustedMs
                }
                val y = ic.get(IslamicCalendar.YEAR)
                val m = ic.get(IslamicCalendar.MONTH) + 1 // 1-based
                val d = ic.get(IslamicCalendar.DAY_OF_MONTH)
                val isRamadan = m == 9
                val isEid = (m == 9 && (d == 29 || d == 30)) || (m == 10 && d == 1)
                HijriInfo(y, m, d, isRamadan, isEid)
            } else {
                fallbackHijri(adjustedMs, timeZone)
            }
        } catch (_: Exception) {
            fallbackHijri(adjustedMs, timeZone)
        }
    }

    private fun fallbackHijri(adjustedMs: Long, timeZone: TimeZone): HijriInfo {
        val cal = Calendar.getInstance(timeZone).apply { timeInMillis = adjustedMs }
        val gYear = cal.get(Calendar.YEAR)
        val gMonth = cal.get(Calendar.MONTH) + 1
        val gDay = cal.get(Calendar.DAY_OF_MONTH)

        var m = gMonth
        var y = gYear
        if (m < 3) {
            y -= 1
            m += 12
        }
        val a = y / 100
        val b = 2 - a + (a / 4)
        val jd = kotlin.math.floor(365.25 * (y + 4716)).toLong() +
            kotlin.math.floor(30.6001 * (m + 1)).toLong() + gDay + b - 1524
        val l = jd - 1948440L + 10632L
        val n = (l - 1L) / 10631L
        val l2 = l - 10631L * n + 354L
        val j = ((10985L - l2) / 5316L) * ((50L * l2) / 17719L) +
            (l2 / 5670L) * ((43L * l2) / 15238L)
        val l3 = l2 - ((30L - j) / 15L) * ((17719L * j) / 50L) -
            (j / 16L) * ((15238L * j) / 43L) + 29L
        val hMonth = ((24L * l3) / 709L).toInt().coerceIn(1, 12)
        val hDay = (l3 - (709L * hMonth) / 24L).toInt().coerceIn(1, 30)
        val hYear = (30L * n + j - 30L).toInt()
        val isRamadan = hMonth == 9
        val isEid = (hMonth == 9 && (hDay == 29 || hDay == 30)) || (hMonth == 10 && hDay == 1)
        return HijriInfo(hYear, hMonth, hDay, isRamadan, isEid)
    }

    fun formatHijriShort(info: HijriInfo, language: String): String {
        val idx = (info.month1Based - 1).coerceIn(0, 11)
        return if (language == "ur") {
            "${info.day} ${HIJRI_MONTHS_UR[idx]} ${info.year}"
        } else {
            "${info.day} ${HIJRI_MONTHS_EN[idx]} ${info.year}"
        }
    }

    fun formatHijriCompact(info: HijriInfo, language: String): String {
        val idx = (info.month1Based - 1).coerceIn(0, 11)
        return if (language == "ur") {
            "${info.day} ${HIJRI_MONTHS_UR[idx]}"
        } else {
            "${info.day} ${HIJRI_MONTHS_EN[idx]}"
        }
    }

    fun formatTime(epochMillis: Long, is24Hour: Boolean): String {
        val pattern = if (is24Hour) "HH:mm" else "h:mm a"
        val fmt = SimpleDateFormat(pattern, Locale.ENGLISH)
        return fmt.format(Date(epochMillis))
    }

    fun formatCompactStripTime(epochMillis: Long, is24Hour: Boolean): String {
        return if (is24Hour) {
            SimpleDateFormat("HH:mm", Locale.ENGLISH).format(Date(epochMillis))
        } else {
            val raw = SimpleDateFormat("h:mm a", Locale.ENGLISH).format(Date(epochMillis))
            raw.replace(" AM", "a").replace(" PM", "p")
        }
    }

    fun formatCompactDuration(millis: Long): String {
        val totalMin = (millis.coerceAtLeast(0L) / 60_000L).toInt()
        val h = totalMin / 60
        val m = totalMin % 60
        return when {
            h > 0 && m > 0 -> "${h}h ${m}m"
            h > 0 -> "${h}h"
            else -> "${m}m"
        }
    }

    fun isFriday(epochMillis: Long, timeZone: TimeZone = TimeZone.getDefault()): Boolean {
        val cal = Calendar.getInstance(timeZone).apply { timeInMillis = epochMillis }
        return cal.get(Calendar.DAY_OF_WEEK) == Calendar.FRIDAY
    }

    fun prayerName(key: String, language: String, epochMillis: Long): String {
        val friday = isFriday(epochMillis)
        return if (language == "ur") {
            when (key) {
                NativePrayerConfig.KEY_SUHOOR -> "سحری"
                NativePrayerConfig.KEY_FAJR -> "فجر"
                NativePrayerConfig.KEY_SUNRISE -> "طلوعِ آفتاب"
                NativePrayerConfig.KEY_DHUHR -> if (friday) "جمعہ" else "ظہر"
                NativePrayerConfig.KEY_ASR -> "عصر"
                NativePrayerConfig.KEY_IFTAR -> "افطار"
                NativePrayerConfig.KEY_MAGHRIB -> "مغرب"
                NativePrayerConfig.KEY_ISHA -> "عشاء"
                NativePrayerConfig.KEY_EID -> "عید"
                else -> "نماز"
            }
        } else {
            when (key) {
                NativePrayerConfig.KEY_SUHOOR -> "Suhoor"
                NativePrayerConfig.KEY_FAJR -> "Fajr"
                NativePrayerConfig.KEY_SUNRISE -> "Sunrise"
                NativePrayerConfig.KEY_DHUHR -> if (friday) "Jumu'ah" else "Dhuhr"
                NativePrayerConfig.KEY_ASR -> "Asr"
                NativePrayerConfig.KEY_IFTAR -> "Iftar"
                NativePrayerConfig.KEY_MAGHRIB -> "Maghrib"
                NativePrayerConfig.KEY_ISHA -> "Isha"
                NativePrayerConfig.KEY_EID -> "Eid Prayer"
                else -> "Prayer"
            }
        }
    }

    fun shortStripName(key: String, language: String, isFriday: Boolean): String {
        return if (language == "ur") {
            when (key) {
                NativePrayerConfig.KEY_FAJR -> "فجر"
                NativePrayerConfig.KEY_DHUHR -> if (isFriday) "جمعہ" else "ظہر"
                NativePrayerConfig.KEY_ASR -> "عصر"
                NativePrayerConfig.KEY_MAGHRIB -> "مغرب"
                NativePrayerConfig.KEY_ISHA -> "عشاء"
                else -> ""
            }
        } else {
            when (key) {
                NativePrayerConfig.KEY_FAJR -> "Fajr"
                NativePrayerConfig.KEY_DHUHR -> if (isFriday) "Jumma" else "Dhuhr"
                NativePrayerConfig.KEY_ASR -> "Asr"
                NativePrayerConfig.KEY_MAGHRIB -> "Maghrib"
                NativePrayerConfig.KEY_ISHA -> "Isha"
                else -> ""
            }
        }
    }

    fun arabicCallPhrase(key: String): String = when (key) {
        NativePrayerConfig.KEY_FAJR -> "الصَّلَاةُ خَيْرٌ مِنَ النَّوْمِ"
        NativePrayerConfig.KEY_DHUHR, NativePrayerConfig.KEY_ASR -> "حَيَّ عَلَى الصَّلَاةِ"
        NativePrayerConfig.KEY_MAGHRIB, NativePrayerConfig.KEY_ISHA -> "حَيَّ عَلَى الْفَلَاحِ"
        else -> "اللّٰهُ أَكْبَرُ"
    }

    fun alertTitle(
        key: String,
        prayerEpochMillis: Long,
        language: String,
        is24Hour: Boolean,
        offsetMinutes: Int,
        mergedRamadanTag: Boolean = false,
    ): String {
        val timeStr = formatTime(prayerEpochMillis, is24Hour)
        val baseName = when {
            key == NativePrayerConfig.KEY_FAJR && mergedRamadanTag ->
                if (language == "ur") "فجر • سحری ختم" else "Fajr · Suhoor Ends"
            key == NativePrayerConfig.KEY_MAGHRIB && mergedRamadanTag ->
                if (language == "ur") "مغرب • افطار" else "Maghrib · Iftar"
            key == NativePrayerConfig.KEY_DHUHR && isFriday(prayerEpochMillis) ->
                if (language == "ur") "جمعہ مبارک" else "Jumma Mubarak"
            else -> prayerName(key, language, prayerEpochMillis)
        }
        return if (offsetMinutes > 0) {
            if (language == "ur") {
                "$baseName ($offsetMinutes منٹ باقی • $timeStr)"
            } else {
                "$baseName in ${offsetMinutes}m · $timeStr"
            }
        } else {
            "$baseName • $timeStr"
        }
    }

    fun alertBody(
        key: String,
        language: String,
        mergedRamadanTag: Boolean = false,
    ): String {
        if (mergedRamadanTag && key == NativePrayerConfig.KEY_FAJR) {
            return if (language == "ur") {
                "سحری کا وقت ختم ہو گیا ہے، نمازِ فجر ادا فرمائیں۔"
            } else {
                "Suhoor time has ended — As-Salatu khayrum minan-nawm."
            }
        }
        if (mergedRamadanTag && key == NativePrayerConfig.KEY_MAGHRIB) {
            return if (language == "ur") {
                "افطار اور نمازِ مغرب کا مبارک وقت ہو گیا ہے۔"
            } else {
                "Iftar & Maghrib time has arrived — May Allah accept your fast."
            }
        }
        return if (language == "ur") {
            when (key) {
                NativePrayerConfig.KEY_FAJR -> "الصلاة خير من النوم — نماز نیند سے بہتر ہے۔"
                NativePrayerConfig.KEY_SUNRISE -> "سورج طلوع ہو چکا ہے، اشراق کا وقت داخل ہو رہا ہے۔"
                NativePrayerConfig.KEY_DHUHR -> "حی علی الصلاۃ — ظہر / جمعہ کا وقت ہو گیا ہے۔"
                NativePrayerConfig.KEY_ASR -> "حی علی الصلاۃ — عصر کی نماز کا وقت ہو گیا ہے۔"
                NativePrayerConfig.KEY_MAGHRIB -> "حی علی الصلاۃ — مغرب کی نماز کا وقت ہو گیا ہے۔"
                NativePrayerConfig.KEY_ISHA -> "حی علی الفلاح — عشاء کی نماز کا وقت ہو گیا ہے۔"
                NativePrayerConfig.KEY_SUHOOR -> "سحری کا وقت ختم ہونے کے قریب ہے، روزہ کی نیت فرمائیں۔"
                NativePrayerConfig.KEY_IFTAR -> "افطار کا مبارک وقت ہو گیا ہے، دعا اور افطار فرمائیں۔"
                NativePrayerConfig.KEY_EID -> "عید مبارک! عید کی نماز کی تیاری فرمائیں۔"
                else -> "وقت پر باجماعت نماز ادا فرمائیں۔"
            }
        } else {
            when (key) {
                NativePrayerConfig.KEY_FAJR -> "As-Salatu khayrum minan-nawm — Time for Fajr prayer."
                NativePrayerConfig.KEY_SUNRISE -> "The sun has risen. Duha / Ishraq window is opening."
                NativePrayerConfig.KEY_DHUHR -> "Hayya 'alas-Salah — Time for Dhuhr / Jumu'ah prayer."
                NativePrayerConfig.KEY_ASR -> "Hayya 'alas-Salah — Time for Asr prayer."
                NativePrayerConfig.KEY_MAGHRIB -> "Hayya 'alas-Salah — Time for Maghrib prayer."
                NativePrayerConfig.KEY_ISHA -> "Hayya 'alal-Falah — Time for Isha prayer."
                NativePrayerConfig.KEY_SUHOOR -> "Suhoor time is ending soon. Prepare for fasting."
                NativePrayerConfig.KEY_IFTAR -> "It is time for Iftar. May Allah accept your fast."
                NativePrayerConfig.KEY_EID -> "Eid Mubarak! Time to prepare for Eid prayer."
                else -> "Come to prayer — Come to success."
            }
        }
    }
}

