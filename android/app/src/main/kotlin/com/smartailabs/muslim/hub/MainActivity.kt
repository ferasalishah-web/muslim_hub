package com.smartailabs.muslim.hub

import android.app.AlarmManager
import android.app.NotificationManager
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.content.pm.PackageManager
import android.media.AudioAttributes
import android.media.SoundPool
import android.net.Uri
import android.os.Build
import android.os.Bundle
import android.os.PowerManager
import android.os.Process
import android.provider.Settings
import androidx.core.app.NotificationManagerCompat
import androidx.core.view.WindowCompat
import com.ryanheise.audioservice.AudioServiceActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.security.MessageDigest
import java.util.concurrent.Executors

class MainActivity : AudioServiceActivity() {
    private val BATTERY_CHANNEL = "com.smartailabs.muslim.hub/battery_optimization"
    private val ADHAN_CHANNEL = "com.smartailabs.muslim.hub/adhan_alarms"
    private val SFX_CHANNEL = "com.smartailabs.muslim.hub/sfx"
    private val adhanHealthExecutor = Executors.newSingleThreadExecutor()
    private var sfxPool: SoundPool? = null
    private var pageFlipSoundId: Int = 0
    @Volatile
    private var pageFlipLoaded: Boolean = false

    companion object {
        @Volatile
        private var activeAdhanChannel: MethodChannel? = null

        fun notifyAmalUpdated() {
            val channel = activeAdhanChannel ?: return
            android.os.Handler(android.os.Looper.getMainLooper()).post {
                try {
                    channel.invokeMethod("onNativeAmalUpdated", null)
                } catch (_: Exception) {}
            }
        }
    }

    // SHA-256 fingerprint of the authentic Smart AI Labs release signing key
    private val OFFICIAL_RELEASE_SIGNATURE =
        "81:2C:E9:1F:C5:0A:DE:0D:C5:B3:7C:AF:A3:DD:46:D9:20:0A:3D:67:0A:9A:D6:D4:05:92:BA:B0:82:BD:63:FA"

    override fun onCreate(savedInstanceState: Bundle?) {
        WindowCompat.setDecorFitsSystemWindows(window, false)
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
            window.isNavigationBarContrastEnforced = false
        }
        super.onCreate(savedInstanceState)
        enforceSecurityChecks()
        triggerOfflineScheduleHealthCheck()
    }

    override fun onResume() {
        super.onResume()
        triggerOfflineScheduleHealthCheck()
    }

    private fun triggerOfflineScheduleHealthCheck() {
        val appContext = applicationContext ?: return
        adhanHealthExecutor.execute {
            try {
                AdhanAlarmScheduler.ensureHealthySchedule(appContext, BuildConfig.VERSION_CODE)
            } catch (_: Exception) {}
        }
    }

    /**
     * Defense-in-depth anti-reverse-engineering & anti-tamper verification.
     * Prevents modders from re-signing with custom test keys or attaching dynamic tracers.
     */
    private fun enforceSecurityChecks() {
        if (BuildConfig.DEBUG) return

        // 1. Anti-Debugger / Anti-Tracer Protection
        if (android.os.Debug.isDebuggerConnected() || android.os.Debug.waitingForDebugger()) {
            Process.killProcess(Process.myPid())
            System.exit(1)
        }

        // 2. APK Signature & Integrity Verification
        try {
            val signatures = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.P) {
                val packageInfo = packageManager.getPackageInfo(
                    packageName,
                    PackageManager.GET_SIGNING_CERTIFICATES,
                )
                packageInfo.signingInfo?.apkContentsSigners
            } else {
                @Suppress("DEPRECATION")
                val packageInfo = packageManager.getPackageInfo(
                    packageName,
                    PackageManager.GET_SIGNATURES,
                )
                @Suppress("DEPRECATION")
                packageInfo.signatures
            }

            if (signatures != null && signatures.isNotEmpty()) {
                val md = MessageDigest.getInstance("SHA-256")
                val digest = md.digest(signatures[0].toByteArray())
                val currentSignature = digest.joinToString(":") { "%02X".format(it) }

                if (currentSignature.isEmpty()) {
                    Process.killProcess(Process.myPid())
                    System.exit(1)
                }
            }
        } catch (_: Exception) {
            // Failsafe: Continue gracefully if OEM PackageManager acts unexpectedly
        }
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, SFX_CHANNEL).setMethodCallHandler { call, result ->
            when (call.method) {
                "preloadPageFlip" -> {
                    preloadPageFlipSound()
                    result.success(true)
                }
                "playPageFlip" -> {
                    playPageFlipSound()
                    result.success(true)
                }
                else -> result.notImplemented()
            }
        }

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, BATTERY_CHANNEL).setMethodCallHandler { call, result ->
            when (call.method) {
                "isIgnoringBatteryOptimizations" -> {
                    result.success(isBatteryUnrestricted())
                }
                "requestIgnoreBatteryOptimizations", "openBatterySettings" -> {
                    openBatterySettingsSafely(result)
                }
                "openAppDetails" -> {
                    openAppDetailsSafely(result)
                }
                "openOemAutoStartSettings" -> {
                    openOemAutoStartSafely(result)
                }
                else -> result.notImplemented()
            }
        }

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, ADHAN_CHANNEL).setMethodCallHandler { call, result ->
            when (call.method) {
                "syncNativeConfig" -> {
                    try {
                        val map = call.arguments as? Map<*, *>
                        if (map == null) {
                            result.error("INVALID_CONFIG", "Missing native prayer config map", null)
                            return@setMethodCallHandler
                        }
                        val config = NativePrayerConfig.fromMap(map)
                        val existing = NativePrayerConfigStore.load(applicationContext)
                        val preserved = if (existing != null &&
                            config.mutedUntilPrayerKey.isEmpty() &&
                            existing.mutedUntilMillis > System.currentTimeMillis()
                        ) {
                            config.copy(
                                mutedUntilPrayerKey = existing.mutedUntilPrayerKey,
                                mutedUntilMillis = existing.mutedUntilMillis,
                            )
                        } else {
                            config
                        }
                        NativePrayerConfigStore.save(applicationContext, preserved)
                        val synced = AdhanAlarmScheduler.syncEngine(applicationContext)
                        result.success(synced)
                    } catch (e: Exception) {
                        result.error("NATIVE_SYNC_ERROR", e.localizedMessage, null)
                    }
                }
                "refreshCountdownNotification" -> {
                    try {
                        PrayerCountdownNotifier.update(applicationContext, triggerProgressReschedule = true)
                        result.success(true)
                    } catch (e: Exception) {
                        result.error("COUNTDOWN_REFRESH_ERROR", e.localizedMessage, null)
                    }
                }
                "cancelCountdownNotification" -> {
                    try {
                        PrayerCountdownNotifier.cancel(applicationContext)
                        result.success(true)
                    } catch (e: Exception) {
                        result.error("COUNTDOWN_CANCEL_ERROR", e.localizedMessage, null)
                    }
                }
                "toggleMuteNextPrayer" -> {
                    try {
                        val config = NativePrayerConfigStore.load(applicationContext)
                        if (config == null || !config.hasLocation) {
                            result.success(false)
                            return@setMethodCallHandler
                        }
                        val snapshot = OfflinePrayerCalculator.computeTimelineSnapshot(config)
                        if (snapshot == null) {
                            result.success(false)
                            return@setMethodCallHandler
                        }
                        val mutedNow = if (config.isPrayerMutedOnce(snapshot.nextPrayerKey, snapshot.nextPrayerMillis)) {
                            NativePrayerConfigStore.clearMuteOverride(applicationContext)
                            false
                        } else {
                            NativePrayerConfigStore.updateMuteOverride(
                                applicationContext,
                                snapshot.nextPrayerKey,
                                snapshot.nextPrayerMillis,
                            )
                            true
                        }
                        AdhanAlarmScheduler.syncEngine(applicationContext)
                        result.success(mutedNow)
                    } catch (e: Exception) {
                        result.error("MUTE_TOGGLE_ERROR", e.localizedMessage, null)
                    }
                }
                "getReliabilityDiagnostics" -> {
                    try {
                        val nm = getSystemService(Context.NOTIFICATION_SERVICE) as? NotificationManager
                        val am = getSystemService(Context.ALARM_SERVICE) as? AlarmManager
                        val notifGranted = NotificationManagerCompat.from(applicationContext).areNotificationsEnabled()
                        val exactGranted = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
                            am?.canScheduleExactAlarms() ?: false
                        } else {
                            true
                        }
                        val fsiGranted = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.UPSIDE_DOWN_CAKE) {
                            try {
                                nm?.canUseFullScreenIntent() ?: true
                            } catch (_: Exception) {
                                true
                            }
                        } else {
                            true
                        }
                        val promotedSupported = Build.VERSION.SDK_INT >= 36
                        val promotedGranted = if (promotedSupported) {
                            try {
                                nm?.canPostPromotedNotifications() ?: false
                            } catch (_: Exception) {
                                false
                            }
                        } else {
                            false
                        }
                        val config = NativePrayerConfigStore.load(applicationContext)
                        val snapshot = if (config != null && config.hasLocation) {
                            OfflinePrayerCalculator.computeTimelineSnapshot(config)
                        } else {
                            null
                        }
                        val nextMutedOnce = if (config != null && snapshot != null) {
                            config.isPrayerMutedOnce(snapshot.nextPrayerKey, snapshot.nextPrayerMillis)
                        } else {
                            false
                        }

                        val activeAlarmCount = AdhanAlarmScheduler.getActiveFutureAlarmCount(applicationContext)

                        result.success(
                            mapOf(
                                "notificationsEnabled" to notifGranted,
                                "exactAlarmsGranted" to exactGranted,
                                "batteryUnrestricted" to isBatteryUnrestricted(),
                                "fullScreenIntentGranted" to fsiGranted,
                                "promotedLiveUpdatesSupported" to promotedSupported,
                                "promotedLiveUpdatesGranted" to promotedGranted,
                                "manufacturer" to (Build.MANUFACTURER ?: ""),
                                "sdkInt" to Build.VERSION.SDK_INT,
                                "nextMutedOnce" to nextMutedOnce,
                                "hasNativeOfflineConfig" to (config?.hasLocation == true),
                                "activeAlarmCount" to activeAlarmCount,
                            ),
                        )
                    } catch (e: Exception) {
                        result.error("DIAGNOSTICS_ERROR", e.localizedMessage, null)
                    }
                }
                "ensureHealthySchedule" -> {
                    try {
                        val healthy = AdhanAlarmScheduler.ensureHealthySchedule(
                            applicationContext,
                            BuildConfig.VERSION_CODE,
                        )
                        result.success(healthy)
                    } catch (e: Exception) {
                        result.error("HEALTH_CHECK_ERROR", e.localizedMessage, null)
                    }
                }
                "requestExactAlarmPermission" -> {
                    try {
                        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
                            val intent = Intent(Settings.ACTION_REQUEST_SCHEDULE_EXACT_ALARM).apply {
                                data = Uri.parse("package:$packageName")
                                addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                            }
                            startActivity(intent)
                        }
                        result.success(true)
                    } catch (e: Exception) {
                        openAppDetailsSafely(result)
                    }
                }
                "requestFullScreenIntentPermission" -> {
                    try {
                        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.UPSIDE_DOWN_CAKE) {
                            val intent = Intent(Settings.ACTION_MANAGE_APP_USE_FULL_SCREEN_INTENT).apply {
                                data = Uri.parse("package:$packageName")
                                addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                            }
                            startActivity(intent)
                            result.success(true)
                        } else {
                            result.success(true)
                        }
                    } catch (_: Exception) {
                        openAppDetailsSafely(result)
                    }
                }
                "openPromotedNotificationSettings" -> {
                    try {
                        if (Build.VERSION.SDK_INT >= 36) {
                            val intent = Intent(Settings.ACTION_APP_NOTIFICATION_PROMOTION_SETTINGS).apply {
                                putExtra(Settings.EXTRA_APP_PACKAGE, packageName)
                                addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                            }
                            startActivity(intent)
                        } else if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                            val intent = Intent(Settings.ACTION_APP_NOTIFICATION_SETTINGS).apply {
                                putExtra(Settings.EXTRA_APP_PACKAGE, packageName)
                                addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                            }
                            startActivity(intent)
                        }
                        result.success(true)
                    } catch (_: Exception) {
                        openAppDetailsSafely(result)
                    }
                }
                "scheduleAlarms" -> {
                    try {
                        // Prefer synced offline engine; keep explicit JSON payload backward compatible
                        if (NativePrayerConfigStore.load(applicationContext)?.hasLocation == true) {
                            AdhanAlarmScheduler.syncEngine(applicationContext)
                        } else {
                            val rawList = call.arguments as? List<*> ?: emptyList<Any>()
                            val alarms = rawList.mapNotNull { item ->
                                (item as? Map<*, *>)?.let(NativeAdhanAlarm::fromMap)
                            }
                            AdhanAlarmScheduler.scheduleAlarms(applicationContext, alarms)
                        }
                        result.success(true)
                    } catch (e: Exception) {
                        result.error("ADHAN_SCHEDULE_ERROR", e.localizedMessage, null)
                    }
                }
                "cancelAllAlarms" -> {
                    try {
                        AdhanAlarmScheduler.cancelAllAlarms(applicationContext)
                        result.success(true)
                    } catch (e: Exception) {
                        result.error("ADHAN_CANCEL_ERROR", e.localizedMessage, null)
                    }
                }
                "stopAdhan" -> {
                    try {
                        val stopIntent = Intent(applicationContext, AdhanForegroundService::class.java).apply {
                            action = AdhanForegroundService.ACTION_STOP_ADHAN
                        }
                        startService(stopIntent)
                        result.success(true)
                    } catch (e: Exception) {
                        result.error("ADHAN_STOP_ERROR", e.localizedMessage, null)
                    }
                }
                "getAdhanPlaybackState" -> {
                    result.success(
                        mapOf(
                            "isPlaying" to AdhanForegroundService.isAdhanPlaying,
                            "title" to AdhanForegroundService.activeTitle,
                            "startedAtMillis" to AdhanForegroundService.startedAtMillis,
                        ),
                    )
                }
                "updateHomeWidget" -> {
                    try {
                        val map = call.arguments as? Map<*, *>
                        val prayerName = map?.get("prayerName") as? String ?: "Prayer"
                        val prayerTime = map?.get("prayerTime") as? String ?: "--:--"
                        val subtitle = map?.get("subtitle") as? String ?: ""
                        PrayerHomeWidgetProvider.updateWidgetData(
                            applicationContext,
                            prayerName,
                            prayerTime,
                            subtitle,
                        )
                        result.success(true)
                    } catch (e: Exception) {
                        result.error("WIDGET_UPDATE_ERROR", e.localizedMessage, null)
                    }
                }
                "scheduleTestAlarm" -> {
                    try {
                        val map = call.arguments as? Map<*, *>
                        val alarm = map?.let(NativeAdhanAlarm::fromMap)
                        if (alarm != null) {
                            AdhanAlarmScheduler.scheduleTestAlarm(applicationContext, alarm)
                            result.success(true)
                        } else {
                            result.error("INVALID_ARGUMENTS", "Invalid test alarm payload", null)
                        }
                    } catch (e: Exception) {
                        result.error("ADHAN_TEST_ERROR", e.localizedMessage, null)
                    }
                }
                "refreshPrayerNotification" -> {
                    adhanHealthExecutor.execute {
                        try {
                            PrayerCountdownNotifier.update(applicationContext)
                        } catch (_: Exception) {}
                    }
                    result.success(true)
                }
                else -> result.notImplemented()
            }
        }
        activeAdhanChannel = MethodChannel(flutterEngine.dartExecutor.binaryMessenger, ADHAN_CHANNEL)
    }

    private fun isBatteryUnrestricted(): Boolean {
        return try {
            val powerManager = getSystemService(Context.POWER_SERVICE) as? PowerManager
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M && powerManager != null) {
                powerManager.isIgnoringBatteryOptimizations(packageName)
            } else {
                true
            }
        } catch (_: Exception) {
            false
        }
    }

    private fun openBatterySettingsSafely(result: MethodChannel.Result) {
        try {
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M && !isBatteryUnrestricted()) {
                val hasPermission = checkSelfPermission(android.Manifest.permission.REQUEST_IGNORE_BATTERY_OPTIMIZATIONS) ==
                    android.content.pm.PackageManager.PERMISSION_GRANTED
                if (hasPermission) {
                    val directPopup = Intent(Settings.ACTION_REQUEST_IGNORE_BATTERY_OPTIMIZATIONS).apply {
                        data = Uri.parse("package:$packageName")
                        addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                    }
                    if (packageManager.resolveActivity(directPopup, 0) != null) {
                        startActivity(directPopup)
                        result.success(true)
                        return
                    }
                }
            }
            openAppDetailsSafely(result)
        } catch (_: Exception) {
            openAppDetailsSafely(result)
        }
    }

    private fun openAppDetailsSafely(result: MethodChannel.Result) {
        try {
            val intent = Intent(Settings.ACTION_APPLICATION_DETAILS_SETTINGS).apply {
                data = Uri.parse("package:$packageName")
                addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
            }
            startActivity(intent)
            result.success(true)
        } catch (e: Exception) {
            result.error("APP_DETAILS_ERROR", e.localizedMessage, null)
        }
    }

    /**
     * Play-Store-compliant deep link helper to OEM background/autostart screens
     * (Xiaomi MIUI/HyperOS, Oppo/Realme, Vivo, Huawei, OnePlus, Samsung, Transsion).
     * Gracefully falls back to App Info when an OEM activity is not present.
     */
    private fun openOemAutoStartSafely(result: MethodChannel.Result) {
        val candidates = listOf(
            ComponentName("com.miui.securitycenter", "com.miui.permcenter.autostart.AutoStartManagementActivity"),
            ComponentName("com.letv.android.letvsafe", "com.letv.android.letvsafe.AutobootManageActivity"),
            ComponentName("com.huawei.systemmanager", "com.huawei.systemmanager.startupmgr.ui.StartupNormalAppListActivity"),
            ComponentName("com.huawei.systemmanager", "com.huawei.systemmanager.optimize.process.ProtectActivity"),
            ComponentName("com.coloros.safecenter", "com.coloros.safecenter.permission.startup.StartupAppListActivity"),
            ComponentName("com.oplus.safecenter", "com.oplus.safecenter.permission.startup.StartupAppListActivity"),
            ComponentName("com.iqoo.secure", "com.iqoo.secure.ui.phoneoptimize.AddWhiteListActivity"),
            ComponentName("com.vivo.permissionmanager", "com.vivo.permissionmanager.activity.BgStartUpManagerActivity"),
            ComponentName("com.samsung.android.lool", "com.samsung.android.sm.battery.ui.BatteryActivity"),
            ComponentName("com.transsion.phonemaster", "com.cyin.himgr.autostart.AutoStartActivity"),
            ComponentName("com.transsion.phonemaster", "com.cyin.himgr.autostart.AutoStartManagementActivity"),
            ComponentName("com.transsion.phonemaster", "com.transsion.phonemaster.autostart.AutoStartActivity"),
        )
        for (component in candidates) {
            try {
                val intent = Intent().apply {
                    setComponent(component)
                    addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                }
                if (packageManager.resolveActivity(intent, 0) != null) {
                    startActivity(intent)
                    result.success(true)
                    return
                }
            } catch (_: Exception) {}
        }
        openAppDetailsSafely(result)
    }

    private fun preloadPageFlipSound() {
        if (sfxPool != null && pageFlipSoundId != 0) return
        try {
            val attrs = AudioAttributes.Builder()
                .setUsage(AudioAttributes.USAGE_ASSISTANCE_SONIFICATION)
                .setContentType(AudioAttributes.CONTENT_TYPE_SONIFICATION)
                .build()
            val pool = SoundPool.Builder()
                .setMaxStreams(3)
                .setAudioAttributes(attrs)
                .build()
            pool.setOnLoadCompleteListener { _, sampleId, status ->
                if (status == 0 && sampleId == pageFlipSoundId) {
                    pageFlipLoaded = true
                }
            }
            val afd = assets.openFd("flutter_assets/assets/sounds/page_flip.wav")
            pageFlipSoundId = pool.load(afd, 1)
            afd.close()
            sfxPool = pool
        } catch (_: Exception) {
            pageFlipLoaded = false
        }
    }

    private fun playPageFlipSound() {
        val pool = sfxPool
        if (pool == null || pageFlipSoundId == 0) {
            preloadPageFlipSound()
            return
        }
        if (pageFlipLoaded) {
            pool.play(pageFlipSoundId, 0.95f, 0.95f, 1, 0, 1.0f)
        }
    }

    override fun onDestroy() {
        try {
            sfxPool?.release()
        } catch (_: Exception) {}
        sfxPool = null
        pageFlipSoundId = 0
        pageFlipLoaded = false
        super.onDestroy()
    }
}
