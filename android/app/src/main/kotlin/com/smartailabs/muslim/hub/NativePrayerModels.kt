package com.smartailabs.muslim.hub

import android.content.Context
import android.os.Build
import org.json.JSONObject

data class PrayerAlertRule(
    val enabled: Boolean,
    val soundMode: String, // "adhan" | "default" | "silent"
    val volumeType: String, // "alarm" | "notification"
) {
    fun toJson(): JSONObject = JSONObject().apply {
        put("enabled", enabled)
        put("soundMode", soundMode)
        put("volumeType", volumeType)
    }

    companion object {
        fun fromJson(obj: JSONObject?, defaultSound: String, defaultVol: String): PrayerAlertRule {
            if (obj == null) return PrayerAlertRule(true, defaultSound, defaultVol)
            return PrayerAlertRule(
                enabled = obj.optBoolean("enabled", true),
                soundMode = obj.optString("soundMode", defaultSound),
                volumeType = obj.optString("volumeType", defaultVol),
            )
        }

        fun fromMap(map: Map<*, *>?, defaultSound: String, defaultVol: String): PrayerAlertRule {
            if (map == null) return PrayerAlertRule(true, defaultSound, defaultVol)
            return PrayerAlertRule(
                enabled = map["enabled"] as? Boolean ?: true,
                soundMode = map["soundMode"] as? String ?: defaultSound,
                volumeType = map["volumeType"] as? String ?: defaultVol,
            )
        }
    }
}

data class NativePrayerConfig(
    val hasLocation: Boolean,
    val latitude: Double,
    val longitude: Double,
    val city: String,
    val country: String,
    val calcMethod: String,
    val madhab: String,
    val highLatRule: String,
    val notificationTimingMinutes: Int,
    val hijriCorrectionDays: Int,
    val language: String, // "en" | "ur"
    val is24Hour: Boolean,
    val showOngoingNotification: Boolean,
    val rules: Map<String, PrayerAlertRule>,
    val mutedUntilPrayerKey: String,
    val mutedUntilMillis: Long,
    val fajrOffset: Int = 0,
    val sunriseOffset: Int = 0,
    val dhuhrOffset: Int = 0,
    val asrOffset: Int = 0,
    val maghribOffset: Int = 0,
    val ishaOffset: Int = 0,
) {
    fun ruleFor(key: String): PrayerAlertRule {
        val defSound = when (key) {
            KEY_FAJR, KEY_DHUHR, KEY_ASR, KEY_MAGHRIB, KEY_ISHA -> "adhan"
            else -> "default"
        }
        val defVol = when (key) {
            KEY_FAJR, KEY_DHUHR, KEY_ASR, KEY_MAGHRIB, KEY_ISHA -> "alarm"
            else -> "notification"
        }
        return rules[key] ?: PrayerAlertRule(true, defSound, defVol)
    }

    fun locationLabel(): String {
        val cleanCity = city.trim()
        val cleanCountry = country.trim()
        return when {
            cleanCity.isNotEmpty() && cleanCountry.isNotEmpty() -> "$cleanCity, $cleanCountry"
            cleanCity.isNotEmpty() -> cleanCity
            cleanCountry.isNotEmpty() -> cleanCountry
            else -> ""
        }
    }

    fun shortLocationLabel(): String {
        val cleanCity = city.trim()
        val cleanCountry = country.trim()
        return when {
            cleanCity.isNotEmpty() -> cleanCity
            cleanCountry.isNotEmpty() -> cleanCountry
            else -> ""
        }
    }

    fun isPrayerMutedOnce(key: String, triggerMillis: Long): Boolean {
        if (mutedUntilPrayerKey.isEmpty() || mutedUntilMillis <= 0L) return false
        return mutedUntilPrayerKey == key && kotlin.math.abs(mutedUntilMillis - triggerMillis) < 15 * 60_000L
    }

    fun toJson(): JSONObject = JSONObject().apply {
        put("hasLocation", hasLocation)
        put("latitude", latitude)
        put("longitude", longitude)
        put("city", city)
        put("country", country)
        put("calcMethod", calcMethod)
        put("madhab", madhab)
        put("highLatRule", highLatRule)
        put("notificationTimingMinutes", notificationTimingMinutes)
        put("hijriCorrectionDays", hijriCorrectionDays)
        put("language", language)
        put("is24Hour", is24Hour)
        put("showOngoingNotification", showOngoingNotification)
        put("mutedUntilPrayerKey", mutedUntilPrayerKey)
        put("mutedUntilMillis", mutedUntilMillis)
        put("fajrOffset", fajrOffset)
        put("sunriseOffset", sunriseOffset)
        put("dhuhrOffset", dhuhrOffset)
        put("asrOffset", asrOffset)
        put("maghribOffset", maghribOffset)
        put("ishaOffset", ishaOffset)
        val rulesObj = JSONObject()
        for ((k, v) in rules) {
            rulesObj.put(k, v.toJson())
        }
        put("rules", rulesObj)
    }

    companion object {
        const val KEY_SUHOOR = "suhoor"
        const val KEY_FAJR = "fajr"
        const val KEY_SUNRISE = "sunrise"
        const val KEY_DHUHR = "dhuhr"
        const val KEY_ASR = "asr"
        const val KEY_IFTAR = "iftar"
        const val KEY_MAGHRIB = "maghrib"
        const val KEY_ISHA = "isha"
        const val KEY_EID = "eid"

        val ALL_KEYS = listOf(
            KEY_SUHOOR,
            KEY_FAJR,
            KEY_SUNRISE,
            KEY_DHUHR,
            KEY_ASR,
            KEY_IFTAR,
            KEY_MAGHRIB,
            KEY_ISHA,
            KEY_EID,
        )

        fun fromMap(map: Map<*, *>): NativePrayerConfig {
            val rulesMap = mutableMapOf<String, PrayerAlertRule>()
            val rawRules = map["rules"] as? Map<*, *>
            for (k in ALL_KEYS) {
                val defSound = if (k in setOf(KEY_FAJR, KEY_DHUHR, KEY_ASR, KEY_MAGHRIB, KEY_ISHA)) "adhan" else "default"
                val defVol = if (defSound == "adhan") "alarm" else "notification"
                val entry = rawRules?.get(k) as? Map<*, *>
                rulesMap[k] = PrayerAlertRule.fromMap(entry, defSound, defVol)
            }
            val lat = (map["latitude"] as? Number)?.toDouble() ?: Double.NaN
            val lng = (map["longitude"] as? Number)?.toDouble() ?: Double.NaN
            val validLoc = (map["hasLocation"] as? Boolean ?: false) && !lat.isNaN() && !lng.isNaN()
            return NativePrayerConfig(
                hasLocation = validLoc,
                latitude = if (validLoc) lat else 0.0,
                longitude = if (validLoc) lng else 0.0,
                city = map["city"] as? String ?: "",
                country = map["country"] as? String ?: "",
                calcMethod = map["calcMethod"] as? String ?: "karachi",
                madhab = map["madhab"] as? String ?: "hanafi",
                highLatRule = map["highLatRule"] as? String ?: "angleBased",
                notificationTimingMinutes = (map["notificationTimingMinutes"] as? Number)?.toInt() ?: 0,
                hijriCorrectionDays = (map["hijriCorrectionDays"] as? Number)?.toInt() ?: 0,
                language = map["language"] as? String ?: "en",
                is24Hour = map["is24Hour"] as? Boolean ?: false,
                showOngoingNotification = map["showOngoingNotification"] as? Boolean ?: true,
                rules = rulesMap,
                mutedUntilPrayerKey = map["mutedUntilPrayerKey"] as? String ?: "",
                mutedUntilMillis = (map["mutedUntilMillis"] as? Number)?.toLong() ?: 0L,
                fajrOffset = (map["fajrOffset"] as? Number)?.toInt() ?: 0,
                sunriseOffset = (map["sunriseOffset"] as? Number)?.toInt() ?: 0,
                dhuhrOffset = (map["dhuhrOffset"] as? Number)?.toInt() ?: 0,
                asrOffset = (map["asrOffset"] as? Number)?.toInt() ?: 0,
                maghribOffset = (map["maghribOffset"] as? Number)?.toInt() ?: 0,
                ishaOffset = (map["ishaOffset"] as? Number)?.toInt() ?: 0,
            )
        }

        fun fromJson(obj: JSONObject): NativePrayerConfig {
            val rulesMap = mutableMapOf<String, PrayerAlertRule>()
            val rulesObj = obj.optJSONObject("rules")
            for (k in ALL_KEYS) {
                val defSound = if (k in setOf(KEY_FAJR, KEY_DHUHR, KEY_ASR, KEY_MAGHRIB, KEY_ISHA)) "adhan" else "default"
                val defVol = if (defSound == "adhan") "alarm" else "notification"
                rulesMap[k] = PrayerAlertRule.fromJson(rulesObj?.optJSONObject(k), defSound, defVol)
            }
            return NativePrayerConfig(
                hasLocation = obj.optBoolean("hasLocation", false),
                latitude = obj.optDouble("latitude", 0.0),
                longitude = obj.optDouble("longitude", 0.0),
                city = obj.optString("city", ""),
                country = obj.optString("country", ""),
                calcMethod = obj.optString("calcMethod", "karachi"),
                madhab = obj.optString("madhab", "hanafi"),
                highLatRule = obj.optString("highLatRule", "angleBased"),
                notificationTimingMinutes = obj.optInt("notificationTimingMinutes", 0),
                hijriCorrectionDays = obj.optInt("hijriCorrectionDays", 0),
                language = obj.optString("language", "en"),
                is24Hour = obj.optBoolean("is24Hour", false),
                showOngoingNotification = obj.optBoolean("showOngoingNotification", true),
                rules = rulesMap,
                mutedUntilPrayerKey = obj.optString("mutedUntilPrayerKey", ""),
                mutedUntilMillis = obj.optLong("mutedUntilMillis", 0L),
                fajrOffset = obj.optInt("fajrOffset", 0),
                sunriseOffset = obj.optInt("sunriseOffset", 0),
                dhuhrOffset = obj.optInt("dhuhrOffset", 0),
                asrOffset = obj.optInt("asrOffset", 0),
                maghribOffset = obj.optInt("maghribOffset", 0),
                ishaOffset = obj.optInt("ishaOffset", 0),
            )
        }
    }
}

/**
 * Dual-writes configuration into standard SharedPreferences AND Android Direct-Boot
 * DeviceProtectedStorage so alarms can be rescheduled immediately upon power-on
 * even before the device is unlocked with PIN/pattern.
 */
object NativePrayerConfigStore {
    private const val PREFS_NAME = "muslim_hub_native_prayer_engine"
    private const val KEY_CONFIG_JSON = "config_json_v1"

    fun save(context: Context, config: NativePrayerConfig) {
        val raw = config.toJson().toString()
        try {
            context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
                .edit()
                .putString(KEY_CONFIG_JSON, raw)
                .apply()
        } catch (_: Exception) {}

        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.N) {
            try {
                val dpContext = context.createDeviceProtectedStorageContext()
                dpContext.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
                    .edit()
                    .putString(KEY_CONFIG_JSON, raw)
                    .apply()
            } catch (_: Exception) {}
        }
    }

    fun load(context: Context): NativePrayerConfig? {
        val raw = readRaw(context) ?: return null
        return try {
            NativePrayerConfig.fromJson(JSONObject(raw))
        } catch (_: Exception) {
            null
        }
    }

    fun updateMuteOverride(context: Context, key: String, triggerMillis: Long) {
        val current = load(context) ?: return
        save(
            context,
            current.copy(
                mutedUntilPrayerKey = key,
                mutedUntilMillis = triggerMillis,
            ),
        )
    }

    fun clearMuteOverride(context: Context) {
        val current = load(context) ?: return
        if (current.mutedUntilPrayerKey.isEmpty() && current.mutedUntilMillis == 0L) return
        save(
            context,
            current.copy(
                mutedUntilPrayerKey = "",
                mutedUntilMillis = 0L,
            ),
        )
    }

    private fun readRaw(context: Context): String? {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.N) {
            try {
                val dpContext = context.createDeviceProtectedStorageContext()
                val dpRaw = dpContext.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
                    .getString(KEY_CONFIG_JSON, null)
                if (!dpRaw.isNullOrEmpty()) return dpRaw
            } catch (_: Exception) {}
        }
        return try {
            context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
                .getString(KEY_CONFIG_JSON, null)
        } catch (_: Exception) {
            null
        }
    }
}

/**
 * Injectable wall-clock provider for deterministic multi-day / lifetime integration simulations
 * while delegating zero-overhead directly to [System.currentTimeMillis] in production.
 */
internal object NativeClock {
    @Volatile
    var provider: () -> Long = { System.currentTimeMillis() }

    fun now(): Long = provider()

    fun reset() {
        provider = { System.currentTimeMillis() }
    }
}

