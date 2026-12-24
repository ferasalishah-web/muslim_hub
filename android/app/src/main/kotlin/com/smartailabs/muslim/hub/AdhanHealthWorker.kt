package com.smartailabs.muslim.hub

import android.content.Context
import androidx.work.Data
import androidx.work.ExistingPeriodicWorkPolicy
import androidx.work.ExistingWorkPolicy
import androidx.work.OneTimeWorkRequestBuilder
import androidx.work.PeriodicWorkRequestBuilder
import androidx.work.WorkManager
import androidx.work.Worker
import androidx.work.WorkerParameters
import java.util.concurrent.TimeUnit

/**
 * Pure native Android WorkManager watchdog running without launching a Dart isolate.
 * Verifies periodically every 2 hours (and as a boundary/boot/upgrade fallback) that
 * rolling AlarmManager slots, the live countdown notification, and Home Widget stay synced offline.
 */
class AdhanHealthWorker(
    appContext: Context,
    params: WorkerParameters,
) : Worker(appContext, params) {

    override fun doWork(): Result {
        return try {
            val targetBoundary = inputData.getLong(KEY_BOUNDARY_TARGET_MILLIS, 0L)
            val now = NativeClock.now()
            val effectiveNow = if (targetBoundary > 0L) {
                maxOf(now, targetBoundary + 1_500L)
            } else {
                now
            }
            AdhanAlarmScheduler.syncEngine(applicationContext, effectiveNow)
            Result.success()
        } catch (_: Exception) {
            Result.retry()
        }
    }

    companion object {
        private const val UNIQUE_WORK_NAME = "muslim_hub_native_adhan_health_v2"
        private const val UNIQUE_ROLLOVER_WORK_NAME = "muslim_hub_native_rollover_fallback_v1"
        private const val UNIQUE_RECOVERY_WORK_NAME = "muslim_hub_native_immediate_recovery_v1"
        private const val KEY_BOUNDARY_TARGET_MILLIS = "boundary_target_millis"

        @Volatile
        private var periodicEnsuredInProcess: Boolean = false

        @Volatile
        private var lastScheduledBoundaryMillis: Long = 0L

        fun ensureScheduled(context: Context) {
            if (periodicEnsuredInProcess) return
            try {
                val request = PeriodicWorkRequestBuilder<AdhanHealthWorker>(
                    2,
                    TimeUnit.HOURS,
                ).build()
                WorkManager.getInstance(context.applicationContext).enqueueUniquePeriodicWork(
                    UNIQUE_WORK_NAME,
                    ExistingPeriodicWorkPolicy.KEEP,
                    request,
                )
                periodicEnsuredInProcess = true
            } catch (_: Exception) {
                // Non-fatal in unit-test or restricted environments
            }
        }

        /**
         * OS JobScheduler-backed safety net scheduled right past each prayer boundary so if an OEM
         * throttles AlarmManager's exact broadcast receiver, notification & widget still advance cleanly.
         */
        fun scheduleBoundaryFallback(
            context: Context,
            delayMillis: Long,
            targetBoundaryMillis: Long,
        ) {
            if (targetBoundaryMillis > 0L && targetBoundaryMillis == lastScheduledBoundaryMillis) {
                return
            }
            try {
                val safeDelay = delayMillis.coerceAtLeast(2_000L)
                val input = Data.Builder()
                    .putLong(KEY_BOUNDARY_TARGET_MILLIS, targetBoundaryMillis)
                    .build()
                val request = OneTimeWorkRequestBuilder<AdhanHealthWorker>()
                    .setInitialDelay(safeDelay, TimeUnit.MILLISECONDS)
                    .setInputData(input)
                    .build()
                WorkManager.getInstance(context.applicationContext).enqueueUniqueWork(
                    UNIQUE_ROLLOVER_WORK_NAME,
                    ExistingWorkPolicy.REPLACE,
                    request,
                )
                lastScheduledBoundaryMillis = targetBoundaryMillis
            } catch (_: Exception) {}
        }

        fun enqueueImmediateRecovery(context: Context) {
            try {
                // Plain WorkManager job avoids Android 7–11 expedited SystemForegroundService crashes
                // while acting as an OS-managed safety net alongside SystemBootReceiver's goAsync() work.
                val request = OneTimeWorkRequestBuilder<AdhanHealthWorker>().build()
                WorkManager.getInstance(context.applicationContext).enqueueUniqueWork(
                    UNIQUE_RECOVERY_WORK_NAME,
                    ExistingWorkPolicy.REPLACE,
                    request,
                )
            } catch (_: Exception) {}
        }
    }
}

