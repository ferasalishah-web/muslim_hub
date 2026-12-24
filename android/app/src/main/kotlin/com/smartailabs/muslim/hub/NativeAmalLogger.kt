package com.smartailabs.muslim.hub

import android.content.Context
import org.json.JSONObject
import java.util.Calendar

/**
 * Reads and updates today's Flutter `DailyAmalRecord` directly inside
 * `FlutterSharedPreferences` (`flutter.amal_record_v2_YYYY-MM-DD`) so a user
 * can log a completed Farz prayer in 1 tap from the notification shade without
 * launching the Flutter engine.
 */
object NativeAmalLogger {

    private const val FLUTTER_PREFS_NAME = "FlutterSharedPreferences"
    private const val RECORD_PREFIX = "flutter.amal_record_v2_"

    private fun amalPrayerName(prayerKey: String): String? = when (prayerKey) {
        NativePrayerConfig.KEY_FAJR -> "Fajr"
        NativePrayerConfig.KEY_DHUHR -> "Dhuhr"
        NativePrayerConfig.KEY_ASR -> "Asr"
        NativePrayerConfig.KEY_MAGHRIB -> "Maghrib"
        NativePrayerConfig.KEY_ISHA -> "Isha"
        else -> null
    }

    private fun storageKeyFor(nowMillis: Long): String {
        val cal = Calendar.getInstance().apply { timeInMillis = nowMillis }
        val y = cal.get(Calendar.YEAR)
        val m = (cal.get(Calendar.MONTH) + 1).toString().padLeft(2, '0')
        val d = cal.get(Calendar.DAY_OF_MONTH).toString().padLeft(2, '0')
        return "$RECORD_PREFIX$y-$m-$d"
    }

    private fun String.padLeft(length: Int, padChar: Char): String =
        if (this.length >= length) this else padChar.toString().repeat(length - this.length) + this

    fun isPrayerLoggedToday(
        context: Context,
        prayerKey: String,
        nowMillis: Long = NativeClock.now(),
    ): Boolean {
        val amalName = amalPrayerName(prayerKey) ?: return false
        return try {
            val prefs = context.getSharedPreferences(FLUTTER_PREFS_NAME, Context.MODE_PRIVATE)
            val raw = prefs.getString(storageKeyFor(nowMillis), null) ?: return false
            val farz = JSONObject(raw).optJSONObject("farz") ?: return false
            val status = farz.optString(amalName, "none")
            status != "none" && status.isNotEmpty()
        } catch (_: Exception) {
            false
        }
    }

    fun markPrayerLoggedToday(
        context: Context,
        prayerKey: String,
        nowMillis: Long = NativeClock.now(),
    ): Boolean {
        val amalName = amalPrayerName(prayerKey) ?: return false
        return try {
            val prefs = context.getSharedPreferences(FLUTTER_PREFS_NAME, Context.MODE_PRIVATE)
            val key = storageKeyFor(nowMillis)
            val existingRaw = prefs.getString(key, null)
            val root = if (existingRaw != null) JSONObject(existingRaw) else JSONObject()
            val farz = root.optJSONObject("farz") ?: JSONObject()
            farz.put(amalName, "alone")
            root.put("farz", farz)
            prefs.edit().putString(key, root.toString()).apply()
            true
        } catch (_: Exception) {
            false
        }
    }
}

