package com.smartailabs.muslim.hub

import android.app.Activity
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.content.IntentFilter
import android.graphics.Typeface
import android.os.Build
import android.os.Bundle
import android.view.WindowManager
import android.widget.Button
import android.widget.TextView
import java.lang.ref.WeakReference

/**
 * Lightweight native full-screen Adhan wake overlay shown when the screen is
 * locked during an Adhan alarm. Renders instantly without waiting for the Flutter
 * engine to cold-boot, letting the user stop audio directly from the lock screen.
 */
class AdhanAlertActivity : Activity() {

    private var closeReceiverRegistered = false
    private val closeReceiver = object : BroadcastReceiver() {
        override fun onReceive(context: Context?, intent: Intent?) {
            finishAndRemoveTaskSafely()
        }
    }

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        activeInstance = WeakReference(this)

        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O_MR1) {
            setShowWhenLocked(true)
            setTurnScreenOn(true)
            window.addFlags(WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON)
        } else {
            @Suppress("DEPRECATION")
            window.addFlags(
                WindowManager.LayoutParams.FLAG_SHOW_WHEN_LOCKED or
                    WindowManager.LayoutParams.FLAG_TURN_SCREEN_ON or
                    WindowManager.LayoutParams.FLAG_DISMISS_KEYGUARD or
                    WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON,
            )
        }

        setContentView(R.layout.activity_adhan_alert)
        bindIntent(intent)

        val filter = IntentFilter(ACTION_CLOSE_ALERT)
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
            registerReceiver(closeReceiver, filter, RECEIVER_NOT_EXPORTED)
        } else {
            @Suppress("DEPRECATION")
            registerReceiver(closeReceiver, filter)
        }
        closeReceiverRegistered = true
    }

    override fun onNewIntent(intent: Intent?) {
        super.onNewIntent(intent)
        if (intent != null) {
            setIntent(intent)
            bindIntent(intent)
        }
    }

    private fun bindIntent(intent: Intent) {
        val prayerKey = intent.getStringExtra(AdhanAlarmReceiver.EXTRA_PRAYER_KEY) ?: ""
        val title = intent.getStringExtra(AdhanAlarmReceiver.EXTRA_TITLE) ?: "Prayer Time"
        val body = intent.getStringExtra(AdhanAlarmReceiver.EXTRA_BODY) ?: ""
        val config = NativePrayerConfigStore.load(applicationContext)
        val isUrdu = config?.language == "ur"

        val auroraView = findViewById<AdhanAuroraView?>(R.id.alert_aurora_view)
        val titleView = findViewById<TextView>(R.id.alert_title)
        val bodyView = findViewById<TextView>(R.id.alert_body)
        val arabicView = findViewById<TextView>(R.id.alert_arabic_call)
        val metaView = findViewById<TextView>(R.id.alert_meta)
        val pillView = findViewById<TextView>(R.id.alert_app_pill)
        val stopButton = findViewById<Button>(R.id.alert_stop_button)
        val openButton = findViewById<Button>(R.id.alert_open_button)

        auroraView?.setPrayerKey(prayerKey)
        arabicView.typeface = loadAssetTypeface("flutter_assets/assets/fonts/Kitab-Regular.ttf", Typeface.SERIF)
        val urbanistBold = loadAssetTypeface("flutter_assets/assets/fonts/Urbanist-Bold.ttf", Typeface.SANS_SERIF)
        val urbanistRegular = loadAssetTypeface("flutter_assets/assets/fonts/Urbanist-Regular.ttf", Typeface.SANS_SERIF)
        titleView.typeface = urbanistBold
        stopButton.typeface = urbanistBold
        bodyView.typeface = urbanistRegular
        metaView.typeface = urbanistRegular
        openButton.typeface = urbanistBold

        titleView.text = title
        bodyView.text = body
        arabicView.text = OfflinePrayerFormatter.arabicCallPhrase(prayerKey)

        val location = config?.locationLabel().orEmpty()
        val hijri = OfflinePrayerFormatter.formatHijriShort(
            OfflinePrayerFormatter.hijriInfoFor(
                System.currentTimeMillis(),
                config?.hijriCorrectionDays ?: 0,
            ),
            config?.language ?: "en",
        )
        metaView.text = listOf(location, hijri).filter { it.isNotEmpty() }.joinToString("  •  ")

        pillView.text = if (isUrdu) "مسلم ہب • اذان" else "MUSLIM HUB · ADHAN"
        stopButton.text = if (isUrdu) "اذان بند کریں" else "Stop Adhan"
        openButton.text = if (isUrdu) "مسلم ہب کھولیں" else "Open Muslim Hub"

        stopButton.setOnClickListener {
            val stopIntent = Intent(applicationContext, AdhanForegroundService::class.java).apply {
                action = AdhanForegroundService.ACTION_STOP_ADHAN
            }
            try {
                startService(stopIntent)
            } catch (_: Exception) {}
            finishAndRemoveTaskSafely()
        }

        openButton.setOnClickListener {
            val launchIntent = (packageManager.getLaunchIntentForPackage(packageName)
                ?: Intent(applicationContext, MainActivity::class.java)).apply {
                addFlags(Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_SINGLE_TOP)
                putExtra(EXTRA_TARGET_ROUTE, "/prayer-times/solace")
            }
            startActivity(launchIntent)
            finishAndRemoveTaskSafely()
        }
    }

    override fun onDestroy() {
        if (closeReceiverRegistered) {
            try {
                unregisterReceiver(closeReceiver)
            } catch (_: Exception) {}
            closeReceiverRegistered = false
        }
        if (activeInstance?.get() === this) {
            activeInstance = null
        }
        super.onDestroy()
    }

    private fun loadAssetTypeface(assetPath: String, fallback: Typeface): Typeface {
        return try {
            Typeface.createFromAsset(assets, assetPath)
        } catch (_: Exception) {
            fallback
        }
    }

    private fun finishAndRemoveTaskSafely() {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.LOLLIPOP) {
            finishAndRemoveTask()
        } else {
            finish()
        }
    }

    companion object {
        const val ACTION_CLOSE_ALERT = "com.smartailabs.muslim.hub.ACTION_CLOSE_ADHAN_ALERT"
        const val EXTRA_TARGET_ROUTE = "targetRoute"

        @Volatile
        private var activeInstance: WeakReference<AdhanAlertActivity>? = null

        fun dismissIfOpen(context: Context) {
            try {
                activeInstance?.get()?.finishAndRemoveTaskSafely()
            } catch (_: Exception) {}
            try {
                val intent = Intent(ACTION_CLOSE_ALERT).apply {
                    setPackage(context.packageName)
                }
                context.sendBroadcast(intent)
            } catch (_: Exception) {}
        }
    }
}

