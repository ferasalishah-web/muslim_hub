package com.smartailabs.muslim.hub

import android.content.Context
import android.os.PowerManager

/**
 * Thread-safe partial WakeLock holder bridging BroadcastReceiver.onReceive()
 * and AdhanForegroundService so sleeping CPUs never drop back into Doze
 * mid-handoff before Adhan playback starts.
 */
object AdhanWakeLockHolder {
    private const val TAG = "MuslimHub::AdhanEngineWakeLock"
    private val lock = Any()
    private var wakeLock: PowerManager.WakeLock? = null

    fun acquire(context: Context, timeoutMs: Long = 20_000L) {
        synchronized(lock) {
            try {
                val appContext = context.applicationContext ?: context
                val pm = appContext.getSystemService(Context.POWER_SERVICE) as? PowerManager ?: return
                val current = wakeLock
                if (current != null && current.isHeld) {
                    current.release()
                }
                wakeLock = pm.newWakeLock(PowerManager.PARTIAL_WAKE_LOCK, TAG).apply {
                    setReferenceCounted(false)
                    acquire(timeoutMs.coerceIn(5_000L, 5 * 60_000L))
                }
            } catch (_: Exception) {
                // Non-fatal on restricted OEM devices
            }
        }
    }

    fun extend(context: Context, timeoutMs: Long = 4 * 60_000L) {
        acquire(context, timeoutMs)
    }

    fun release() {
        synchronized(lock) {
            try {
                if (wakeLock?.isHeld == true) {
                    wakeLock?.release()
                }
            } catch (_: Exception) {
            } finally {
                wakeLock = null
            }
        }
    }
}

