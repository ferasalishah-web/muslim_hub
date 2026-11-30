package com.smartailabs.muslim.hub

import android.app.AlarmManager
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import java.util.concurrent.Executors

/**
 * Exported Direct-Boot-aware system broadcast receiver dedicated strictly to
 * OS-protected lifecycle, update, reboot, time/timezone, and exact-alarm grant events.
 *
 * Kept separate from [AdhanAlarmReceiver] (`exported="false"`) so third-party apps
 * can never spoof internal Adhan firing intents while Android 12–16 reliably delivers
 * `MY_PACKAGE_REPLACED`, `BOOT_COMPLETED`, and `TIMEZONE_CHANGED`.
 */
class AdhanSystemBootReceiver : BroadcastReceiver() {

    override fun onReceive(context: Context, intent: Intent) {
        val action = intent.action ?: return
        if (action !in ALLOWED_SYSTEM_ACTIONS) return

        val appContext = context.applicationContext ?: context
        val work = Runnable {
            AdhanAlarmScheduler.rescheduleStoredAlarms(appContext)
            if (action != Intent.ACTION_LOCKED_BOOT_COMPLETED) {
                PrayerCountdownNotifier.update(
                    appContext,
                    triggerProgressReschedule = true,
                )
                AdhanHealthWorker.enqueueImmediateRecovery(appContext)
            }
        }

        if (inlineExecutionForTest) {
            work.run()
            return
        }

        AdhanWakeLockHolder.acquire(appContext, 15_000L)
        val pendingResult = goAsync()
        BOOT_EXECUTOR.execute {
            try {
                work.run()
            } finally {
                AdhanWakeLockHolder.release()
                pendingResult.finish()
            }
        }
    }

    companion object {
        private const val ACTION_QUICKBOOT_POWERON = "android.intent.action.QUICKBOOT_POWERON"
        private const val ACTION_HTC_QUICKBOOT_POWERON = "com.htc.intent.action.QUICKBOOT_POWERON"

        private val BOOT_EXECUTOR = Executors.newSingleThreadExecutor()

        @Volatile
        internal var inlineExecutionForTest: Boolean = false

        private val ALLOWED_SYSTEM_ACTIONS = setOf(
            Intent.ACTION_LOCKED_BOOT_COMPLETED,
            Intent.ACTION_BOOT_COMPLETED,
            Intent.ACTION_MY_PACKAGE_REPLACED,
            Intent.ACTION_TIME_CHANGED,
            Intent.ACTION_TIMEZONE_CHANGED,
            ACTION_QUICKBOOT_POWERON,
            ACTION_HTC_QUICKBOOT_POWERON,
            AlarmManager.ACTION_SCHEDULE_EXACT_ALARM_PERMISSION_STATE_CHANGED,
        )
    }
}
