package com.smartailabs.muslim.hub

import android.content.Context
import androidx.work.ExistingPeriodicWorkPolicy
import androidx.work.PeriodicWorkRequestBuilder
import androidx.work.WorkManager
import androidx.work.Worker
import androidx.work.WorkerParameters
import java.util.concurrent.TimeUnit

/**
 * Pure native Android WorkManager watchdog running without launching a Dart isolate.
 * Verifies every 6 hours that rolling AlarmManager schedules and the live countdown
 * notification remain intact offline across OS updates and OEM memory sweeps.
 */
class AdhanHealthWorker(
    appContext: Context,
    params: WorkerParameters,
) : Worker(appContext, params) {

    override fun doWork(): Result {
        return try {
            AdhanAlarmScheduler.syncEngine(applicationContext)
            PrayerCountdownNotifier.update(applicationContext, triggerProgressReschedule = true)
            Result.success()
        } catch (_: Exception) {
            Result.retry()
        }
    }

    companion object {
        private const val UNIQUE_WORK_NAME = "muslim_hub_native_adhan_health_v1"

        fun ensureScheduled(context: Context) {
            try {
                val request = PeriodicWorkRequestBuilder<AdhanHealthWorker>(
                    6,
                    TimeUnit.HOURS,
                ).build()
                WorkManager.getInstance(context.applicationContext).enqueueUniquePeriodicWork(
                    UNIQUE_WORK_NAME,
                    ExistingPeriodicWorkPolicy.KEEP,
                    request,
                )
            } catch (_: Exception) {
                // Non-fatal in test/restricted environments
            }
        }
    }
}

