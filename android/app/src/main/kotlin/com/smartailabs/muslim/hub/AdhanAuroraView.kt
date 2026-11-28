package com.smartailabs.muslim.hub

import android.animation.ValueAnimator
import android.content.Context
import android.graphics.Canvas
import android.graphics.Color
import android.graphics.LinearGradient
import android.graphics.Paint
import android.graphics.RadialGradient
import android.graphics.Shader
import android.util.AttributeSet
import android.view.View
import android.view.animation.LinearInterpolator
import kotlin.math.cos
import kotlin.math.min
import kotlin.math.sin

/**
 * Ambient bespoke Canvas sanctuary backdrop for [AdhanAlertActivity].
 * Draws deep celestial sky gradients tuned to the specific prayer's atmospheric hour,
 * subtle concentric orbital arcs, and gentle low-power meditative luminance breathing.
 */
class AdhanAuroraView @JvmOverloads constructor(
    context: Context,
    attrs: AttributeSet? = null,
    defStyleAttr: Int = 0,
) : View(context, attrs, defStyleAttr) {

    private var prayerKey: String = NativePrayerConfig.KEY_DHUHR
    private var pulsePhase: Float = 0f
    private var animator: ValueAnimator? = null

    private val bgPaint = Paint(Paint.DITHER_FLAG)
    private val auraPaint = Paint(Paint.ANTI_ALIAS_FLAG)
    private val ringPaint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
        style = Paint.Style.STROKE
        strokeWidth = 1.4f
    }
    private val dotPaint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
        style = Paint.Style.FILL
    }

    fun setPrayerKey(key: String) {
        if (prayerKey != key) {
            prayerKey = key
            invalidate()
        }
    }

    override fun onAttachedToWindow() {
        super.onAttachedToWindow()
        startPulse()
    }

    override fun onDetachedFromWindow() {
        animator?.cancel()
        animator = null
        super.onDetachedFromWindow()
    }

    private fun startPulse() {
        animator?.cancel()
        animator = ValueAnimator.ofFloat(0f, (Math.PI * 2.0).toFloat()).apply {
            duration = 6500L
            repeatCount = ValueAnimator.INFINITE
            interpolator = LinearInterpolator()
            addUpdateListener { anim ->
                pulsePhase = anim.animatedValue as Float
                invalidate()
            }
            start()
        }
    }

    override fun onDraw(canvas: Canvas) {
        super.onDraw(canvas)
        val w = width.toFloat()
        val h = height.toFloat()
        if (w <= 0f || h <= 0f) return

        val (topBg, midBg, bottomBg, glowCore, ringTint) = themeForPrayer(prayerKey)

        // 1. Atmospheric multi-stop sanctuary gradient
        bgPaint.shader = LinearGradient(
            0f,
            0f,
            0f,
            h,
            intArrayOf(topBg, midBg, bottomBg),
            floatArrayOf(0f, 0.45f, 1f),
            Shader.TileMode.CLAMP,
        )
        canvas.drawRect(0f, 0f, w, h, bgPaint)

        val breath = (sin(pulsePhase.toDouble()).toFloat() + 1f) * 0.5f // 0..1
        val cx = w * 0.5f
        val cy = h * 0.34f
        val baseRadius = min(w, h) * 0.46f

        // 2. Ethereal breathing celestial corona
        val auraRadius = baseRadius * (1.02f + breath * 0.14f)
        auraPaint.shader = RadialGradient(
            cx,
            cy,
            auraRadius,
            glowCore,
            Color.TRANSPARENT,
            Shader.TileMode.CLAMP,
        )
        canvas.drawCircle(cx, cy, auraRadius, auraPaint)

        // 3. Concentric geometric orbital rings (Islamic astronomical aesthetic)
        val ringScales = floatArrayOf(0.52f, 0.76f, 1.04f, 1.38f)
        val ringAlphas = intArrayOf(34, 24, 16, 10)
        for (i in ringScales.indices) {
            ringPaint.color = ringTint
            ringPaint.alpha = (ringAlphas[i] + (breath * 10f).toInt()).coerceIn(0, 255)
            val r = baseRadius * ringScales[i]
            canvas.drawCircle(cx, cy, r, ringPaint)
        }

        // 4. Slow orbiting jewel dot along the second astronomical ring
        val orbitR = baseRadius * 0.76f
        val angle = pulsePhase - (Math.PI * 0.35).toFloat()
        val ox = cx + cos(angle.toDouble()).toFloat() * orbitR
        val oy = cy + sin(angle.toDouble()).toFloat() * orbitR
        dotPaint.color = ringTint
        dotPaint.alpha = 180
        canvas.drawCircle(ox, oy, 4.2f, dotPaint)
    }

    private data class SanctuaryPalette(
        val top: Int,
        val mid: Int,
        val bottom: Int,
        val glow: Int,
        val ring: Int,
    )

    private fun themeForPrayer(key: String): SanctuaryPalette = when (key) {
        NativePrayerConfig.KEY_FAJR, NativePrayerConfig.KEY_SUHOOR -> SanctuaryPalette(
            top = Color.parseColor("#FF060E12"),
            mid = Color.parseColor("#FF0C1F1C"),
            bottom = Color.parseColor("#FF060B0A"),
            glow = Color.parseColor("#38E2C98C"),
            ring = Color.parseColor("#FFE2C98C"),
        )
        NativePrayerConfig.KEY_MAGHRIB, NativePrayerConfig.KEY_IFTAR -> SanctuaryPalette(
            top = Color.parseColor("#FF120B09"),
            mid = Color.parseColor("#FF1D130E"),
            bottom = Color.parseColor("#FF080A09"),
            glow = Color.parseColor("#44F59E0B"),
            ring = Color.parseColor("#FFFBBF24"),
        )
        else -> SanctuaryPalette(
            top = Color.parseColor("#FF050B09"),
            mid = Color.parseColor("#FF0A1B16"),
            bottom = Color.parseColor("#FF040807"),
            glow = Color.parseColor("#3A34D399"),
            ring = Color.parseColor("#FF34D399"),
        )
    }
}

