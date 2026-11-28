package com.smartailabs.muslim.hub

import android.content.Context
import android.content.res.Configuration
import android.graphics.Bitmap
import android.graphics.Canvas
import android.graphics.Color
import android.graphics.DashPathEffect
import android.graphics.LinearGradient
import android.graphics.Paint
import android.graphics.Path
import android.graphics.PorterDuff
import android.graphics.PorterDuffXfermode
import android.graphics.RadialGradient
import android.graphics.RectF
import android.graphics.Shader
import android.view.View
import kotlin.math.PI
import kotlin.math.cos
import kotlin.math.sin

/**
 * Pure procedural Android Canvas renderer generating crisp, anti-aliased celestial horizon
 * artwork for RemoteViews (expanded/collapsed notifications & launcher home widgets).
 *
 * All math is decoupled in [computeSolarArcGeometry] so coordinate continuity, RTL mirroring,
 * and day/night phase transitions are unit-testable without an Android UI runtime.
 */
object PrayerArtworkRenderer {

    enum class CelestialBody {
        PRE_DAWN_CRESCENT,
        DAWN_GLOW,
        DAY_SUN,
        SUNSET_EMBER,
        NIGHT_CRESCENT,
    }

    data class Palette(
        val isDark: Boolean,
        val activeStart: Int,
        val activeEnd: Int,
        val mistTop: Int,
        val mistBottom: Int,
        val futureTrack: Int,
        val horizonLine: Int,
        val passedNode: Int,
        val futureNodeFill: Int,
        val futureNodeStroke: Int,
        val targetRing: Int,
        val orbGlow: Int,
        val orbCore: Int,
        val starColor: Int,
        val trackBg: Int,
    )

    data class ArcPoint(val x: Float, val y: Float)

    data class SolarArcGeometry(
        val nextStripIndex: Int,
        val orbProgressX: Float,
        val orbNormY: Float,
        val activeStartX: Float,
        val activeEndX: Float,
        val body: CelestialBody,
        val columnNormX: FloatArray,
        val columnNormY: FloatArray,
        val sunriseNormX: Float,
        val sunriseNormY: Float,
    )

    // Logical left-to-right column centers matching 5 equal layout_weight="1" cells.
    private val LOGICAL_COL_X = floatArrayOf(0.10f, 0.30f, 0.50f, 0.70f, 0.90f)
    private val LOGICAL_COL_Y = floatArrayOf(0.71f, 0.19f, 0.34f, 0.68f, 0.79f)
    private const val LOGICAL_SUNRISE_X = 0.195f
    private const val LOGICAL_SUNRISE_Y = 0.45f

    fun isDarkMode(context: Context): Boolean {
        val mask = context.resources.configuration.uiMode and Configuration.UI_MODE_NIGHT_MASK
        return mask == Configuration.UI_MODE_NIGHT_YES
    }

    fun isSystemRtl(context: Context): Boolean {
        return context.resources.configuration.layoutDirection == View.LAYOUT_DIRECTION_RTL
    }

    fun paletteFor(isDark: Boolean, isUrgent: Boolean): Palette {
        return if (isDark) {
            if (isUrgent) {
                Palette(
                    isDark = true,
                    activeStart = Color.parseColor("#E2C98C"),
                    activeEnd = Color.parseColor("#FBBF24"),
                    mistTop = Color.parseColor("#3AFBBF24"),
                    mistBottom = Color.parseColor("#00FBBF24"),
                    futureTrack = Color.parseColor("#33FFFFFF"),
                    horizonLine = Color.parseColor("#24FFFFFF"),
                    passedNode = Color.parseColor("#D4B46A"),
                    futureNodeFill = Color.parseColor("#FF0F1B18"),
                    futureNodeStroke = Color.parseColor("#54FFFFFF"),
                    targetRing = Color.parseColor("#FFFBBF24"),
                    orbGlow = Color.parseColor("#75FBBF24"),
                    orbCore = Color.parseColor("#FFFFF3C4"),
                    starColor = Color.parseColor("#44FFFFFF"),
                    trackBg = Color.parseColor("#26FFFFFF"),
                )
            } else {
                Palette(
                    isDark = true,
                    activeStart = Color.parseColor("#10B981"),
                    activeEnd = Color.parseColor("#6EE7B7"),
                    mistTop = Color.parseColor("#2E34D399"),
                    mistBottom = Color.parseColor("#0034D399"),
                    futureTrack = Color.parseColor("#2BFFFFFF"),
                    horizonLine = Color.parseColor("#1FFFFFFF"),
                    passedNode = Color.parseColor("#34D399"),
                    futureNodeFill = Color.parseColor("#FF0F1B18"),
                    futureNodeStroke = Color.parseColor("#4CFFFFFF"),
                    targetRing = Color.parseColor("#FF34D399"),
                    orbGlow = Color.parseColor("#6634D399"),
                    orbCore = Color.parseColor("#FFD1FAE5"),
                    starColor = Color.parseColor("#3AFFFFFF"),
                    trackBg = Color.parseColor("#22FFFFFF"),
                )
            }
        } else {
            if (isUrgent) {
                Palette(
                    isDark = false,
                    activeStart = Color.parseColor("#D97706"),
                    activeEnd = Color.parseColor("#F59E0B"),
                    mistTop = Color.parseColor("#30F59E0B"),
                    mistBottom = Color.parseColor("#00F59E0B"),
                    futureTrack = Color.parseColor("#240A1F1A"),
                    horizonLine = Color.parseColor("#1C0A1F1A"),
                    passedNode = Color.parseColor("#D97706"),
                    futureNodeFill = Color.parseColor("#FFF6FAF8"),
                    futureNodeStroke = Color.parseColor("#440A1F1A"),
                    targetRing = Color.parseColor("#FFB45309"),
                    orbGlow = Color.parseColor("#5CF59E0B"),
                    orbCore = Color.parseColor("#FFB45309"),
                    starColor = Color.parseColor("#380A1F1A"),
                    trackBg = Color.parseColor("#1E0A1F1A"),
                )
            } else {
                Palette(
                    isDark = false,
                    activeStart = Color.parseColor("#055C43"),
                    activeEnd = Color.parseColor("#10B981"),
                    mistTop = Color.parseColor("#26055C43"),
                    mistBottom = Color.parseColor("#00055C43"),
                    futureTrack = Color.parseColor("#20055C43"),
                    horizonLine = Color.parseColor("#1A055C43"),
                    passedNode = Color.parseColor("#055C43"),
                    futureNodeFill = Color.parseColor("#FFF6FAF8"),
                    futureNodeStroke = Color.parseColor("#40055C43"),
                    targetRing = Color.parseColor("#FF055C43"),
                    orbGlow = Color.parseColor("#5210B981"),
                    orbCore = Color.parseColor("#FF055C43"),
                    starColor = Color.parseColor("#34055C43"),
                    trackBg = Color.parseColor("#1A055C43"),
                )
            }
        }
    }

    /**
     * Pure geometric solver mapping any prayer interval to normalized coordinates in [0..1].
     * Column anchor X values line up with the 5 prayer cells beneath the strip.
     */
    fun computeSolarArcGeometry(
        prevPrayerKey: String,
        nextPrayerKey: String,
        progressPercent: Int,
        isRtl: Boolean = false,
    ): SolarArcGeometry {
        val pct = progressPercent.coerceIn(0, 100) / 100f

        val (rawStartX, rawEndX, body, nextIndex) = when (nextPrayerKey) {
            NativePrayerConfig.KEY_FAJR -> {
                val b = if (pct < 0.55f) CelestialBody.NIGHT_CRESCENT else CelestialBody.PRE_DAWN_CRESCENT
                Quad(0.02f, LOGICAL_COL_X[0], b, 0)
            }
            NativePrayerConfig.KEY_SUNRISE -> {
                Quad(LOGICAL_COL_X[0], LOGICAL_SUNRISE_X, CelestialBody.DAWN_GLOW, 1)
            }
            NativePrayerConfig.KEY_DHUHR -> {
                val startX = if (prevPrayerKey == NativePrayerConfig.KEY_SUNRISE) {
                    LOGICAL_SUNRISE_X
                } else {
                    LOGICAL_COL_X[0]
                }
                Quad(startX, LOGICAL_COL_X[1], CelestialBody.DAY_SUN, 1)
            }
            NativePrayerConfig.KEY_ASR -> {
                Quad(LOGICAL_COL_X[1], LOGICAL_COL_X[2], CelestialBody.DAY_SUN, 2)
            }
            NativePrayerConfig.KEY_MAGHRIB -> {
                val b = if (pct >= 0.72f) CelestialBody.SUNSET_EMBER else CelestialBody.DAY_SUN
                Quad(LOGICAL_COL_X[2], LOGICAL_COL_X[3], b, 3)
            }
            NativePrayerConfig.KEY_ISHA -> {
                Quad(LOGICAL_COL_X[3], LOGICAL_COL_X[4], CelestialBody.NIGHT_CRESCENT, 4)
            }
            else -> {
                Quad(0.02f, LOGICAL_COL_X[0], CelestialBody.DAY_SUN, 0)
            }
        }

        val rawOrbX = (rawStartX + (rawEndX - rawStartX) * pct).coerceIn(0.02f, 0.98f)
        val rawOrbY = sampleLogicalHorizonY(rawOrbX)

        val flip: (Float) -> Float = { x -> if (isRtl) 1f - x else x }
        val colX = FloatArray(5) { idx -> flip(LOGICAL_COL_X[idx]) }
        val colY = FloatArray(5) { idx -> LOGICAL_COL_Y[idx] }

        return SolarArcGeometry(
            nextStripIndex = nextIndex,
            orbProgressX = flip(rawOrbX),
            orbNormY = rawOrbY,
            activeStartX = flip(rawStartX),
            activeEndX = flip(rawEndX),
            body = body,
            columnNormX = colX,
            columnNormY = colY,
            sunriseNormX = flip(LOGICAL_SUNRISE_X),
            sunriseNormY = LOGICAL_SUNRISE_Y,
        )
    }

    private data class Quad(
        val startX: Float,
        val endX: Float,
        val body: CelestialBody,
        val nextIndex: Int,
    )

    private val SPLINE_POINTS = arrayOf(
        ArcPoint(0.00f, 0.80f),
        ArcPoint(0.02f, 0.78f),
        ArcPoint(0.10f, LOGICAL_COL_Y[0]),
        ArcPoint(LOGICAL_SUNRISE_X, LOGICAL_SUNRISE_Y),
        ArcPoint(0.30f, LOGICAL_COL_Y[1]),
        ArcPoint(0.50f, LOGICAL_COL_Y[2]),
        ArcPoint(0.70f, LOGICAL_COL_Y[3]),
        ArcPoint(0.90f, LOGICAL_COL_Y[4]),
        ArcPoint(0.98f, 0.80f),
        ArcPoint(1.00f, 0.81f),
    )

    /**
     * Smooth piecewise cosine-eased interpolation across the astronomical day knots,
     * guaranteed monotonic in X and C1-smooth across nodes.
     */
    fun sampleLogicalHorizonY(normX: Float): Float {
        val x = normX.coerceIn(0f, 1f)
        for (i in 0 until SPLINE_POINTS.size - 1) {
            val a = SPLINE_POINTS[i]
            val b = SPLINE_POINTS[i + 1]
            if (x <= b.x || i == SPLINE_POINTS.size - 2) {
                val span = (b.x - a.x).coerceAtLeast(0.0001f)
                val t = ((x - a.x) / span).coerceIn(0f, 1f)
                // Smoothstep / cosine ease so crests (Dhuhr) & dawn/sunset curves stay architectural
                val smoothT = (1f - cos(t * PI.toFloat())) * 0.5f
                return a.y + (b.y - a.y) * smoothT
            }
        }
        return 0.75f
    }

    /**
     * Renders the wide Celestial Solar Horizon curve for the Expanded Notification & 4x2 Widget.
     * Keep dimensions compact (~780x84px) so RemoteViews Binder payload stays light (~250 KB).
     */
    fun renderHorizonArc(
        context: Context,
        snapshot: OfflinePrayerCalculator.PrayerTimelineSnapshot,
        isUrgent: Boolean,
        widthPx: Int = 800,
        heightPx: Int = 104,
    ): Bitmap {
        val isDark = isDarkMode(context)
        val isRtl = isSystemRtl(context)
        val palette = paletteFor(isDark = isDark, isUrgent = isUrgent)
        val geom = computeSolarArcGeometry(
            prevPrayerKey = snapshot.prevPrayerKey,
            nextPrayerKey = snapshot.nextPrayerKey,
            progressPercent = snapshot.progressPercent,
            isRtl = isRtl,
        )

        val bitmap = Bitmap.createBitmap(widthPx, heightPx, Bitmap.Config.ARGB_8888)
        val canvas = Canvas(bitmap)
        val w = widthPx.toFloat()
        val h = heightPx.toFloat()

        // 1. Subtle whispered horizon line (separating daylight sky above from dusk/night below)
        val horizonY = h * 0.69f
        val horizonPaint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
            style = Paint.Style.STROKE
            strokeWidth = 1.6f
            shader = LinearGradient(
                0f,
                horizonY,
                w,
                horizonY,
                intArrayOf(Color.TRANSPARENT, palette.horizonLine, palette.horizonLine, Color.TRANSPARENT),
                floatArrayOf(0f, 0.14f, 0.86f, 1f),
                Shader.TileMode.CLAMP,
            )
        }
        canvas.drawLine(w * 0.02f, horizonY, w * 0.98f, horizonY, horizonPaint)

        // 2. Ambient tiny stars if night crescent phase
        if (geom.body == CelestialBody.NIGHT_CRESCENT || geom.body == CelestialBody.PRE_DAWN_CRESCENT) {
            val starPaint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
                color = palette.starColor
                style = Paint.Style.FILL
            }
            val stars = arrayOf(
                0.24f to 0.18f,
                0.42f to 0.14f,
                0.61f to 0.22f,
                0.78f to 0.16f,
                0.86f to 0.34f,
            )
            for ((sx, sy) in stars) {
                val rx = if (isRtl) 1f - sx else sx
                canvas.drawCircle(rx * w, sy * h, 1.5f, starPaint)
            }
        }

        // Build full path points in LTR/RTL screen coordinates
        val steps = 160
        val startXNorm = 0.03f
        val endXNorm = 0.97f

        fun normYAtScreenX(screenNormX: Float): Float {
            val logicalX = if (isRtl) 1f - screenNormX else screenNormX
            return sampleLogicalHorizonY(logicalX)
        }

        val fullPath = Path()
        for (i in 0..steps) {
            val sx = startXNorm + (endXNorm - startXNorm) * (i / steps.toFloat())
            val py = normYAtScreenY(h, normYAtScreenX(sx))
            if (i == 0) fullPath.moveTo(sx * w, py) else fullPath.lineTo(sx * w, py)
        }

        // 3. Quiet gossamer track for full day curve
        val futurePaint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
            style = Paint.Style.STROKE
            strokeWidth = 2.6f
            strokeCap = Paint.Cap.ROUND
            color = palette.futureTrack
        }
        canvas.drawPath(fullPath, futurePaint)

        // 4. Atmospheric soft glow fill under the passed solar segment + active trail stroke
        val orbScreenX = geom.orbProgressX * w
        val orbScreenY = geom.orbNormY * h
        val originScreenX = if (isRtl) endXNorm * w else startXNorm * w

        val passedPath = Path()
        val fillPath = Path()
        val progressSpan = if (isRtl) (endXNorm - geom.orbProgressX) else (geom.orbProgressX - startXNorm)
        val passedSteps = 96
        if (progressSpan > 0.005f) {
            for (i in 0..passedSteps) {
                val frac = i / passedSteps.toFloat()
                val sx = if (isRtl) {
                    endXNorm - progressSpan * frac
                } else {
                    startXNorm + progressSpan * frac
                }
                val px = sx * w
                val py = normYAtScreenY(h, normYAtScreenX(sx))
                if (i == 0) {
                    passedPath.moveTo(px, py)
                    fillPath.moveTo(px, horizonY.coerceAtLeast(py))
                    fillPath.lineTo(px, py)
                } else {
                    passedPath.lineTo(px, py)
                    fillPath.lineTo(px, py)
                }
            }
            fillPath.lineTo(orbScreenX, h * 0.88f)
            fillPath.lineTo(originScreenX, h * 0.88f)
            fillPath.close()

            val mistPaint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
                style = Paint.Style.FILL
                shader = LinearGradient(
                    0f,
                    h * 0.22f,
                    0f,
                    h * 0.90f,
                    palette.mistTop,
                    palette.mistBottom,
                    Shader.TileMode.CLAMP,
                )
            }
            canvas.drawPath(fillPath, mistPaint)

            val activePaint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
                style = Paint.Style.STROKE
                strokeWidth = 4.2f
                strokeCap = Paint.Cap.ROUND
                shader = LinearGradient(
                    originScreenX,
                    0f,
                    orbScreenX,
                    0f,
                    palette.activeStart,
                    palette.activeEnd,
                    Shader.TileMode.CLAMP,
                )
            }
            canvas.drawPath(passedPath, activePaint)
        }

        // 5. Delicate dashed guide connecting current orb directly to the next prayer target
        val guideSpan = if (isRtl) (geom.orbProgressX - geom.columnNormX[geom.nextStripIndex]) else (geom.columnNormX[geom.nextStripIndex] - geom.orbProgressX)
        if (guideSpan > 0.015f) {
            val guidePath = Path()
            val gSteps = 28
            for (i in 0..gSteps) {
                val frac = i / gSteps.toFloat()
                val sx = geom.orbProgressX + (geom.columnNormX[geom.nextStripIndex] - geom.orbProgressX) * frac
                val px = sx * w
                val py = normYAtScreenY(h, normYAtScreenX(sx))
                if (i == 0) guidePath.moveTo(px, py) else guidePath.lineTo(px, py)
            }
            val guidePaint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
                style = Paint.Style.STROKE
                strokeWidth = 3.0f
                strokeCap = Paint.Cap.ROUND
                color = palette.activeEnd
                alpha = 140
                pathEffect = DashPathEffect(floatArrayOf(6f, 8f), 0f)
            }
            canvas.drawPath(guidePath, guidePaint)
        }

        // 6. Anchor nodes for the 5 prayers aligned pixel-for-pixel with the 5 text columns below
        val fillPaint = Paint(Paint.ANTI_ALIAS_FLAG).apply { style = Paint.Style.FILL }
        val strokePaint = Paint(Paint.ANTI_ALIAS_FLAG).apply { style = Paint.Style.STROKE }

        for (i in 0 until 5) {
            val cx = geom.columnNormX[i] * w
            val cy = geom.columnNormY[i] * h
            val isNext = i == geom.nextStripIndex
            val isPassed = if (geom.nextStripIndex == 0) false else i < geom.nextStripIndex

            when {
                isNext -> {
                    // Luminous target beacon ring
                    fillPaint.color = palette.orbGlow
                    fillPaint.alpha = 55
                    canvas.drawCircle(cx, cy, 10.5f, fillPaint)
                    fillPaint.alpha = 255
                    fillPaint.color = palette.futureNodeFill
                    canvas.drawCircle(cx, cy, 5.2f, fillPaint)
                    strokePaint.color = palette.targetRing
                    strokePaint.strokeWidth = 2.6f
                    canvas.drawCircle(cx, cy, 5.2f, strokePaint)
                }
                isPassed -> {
                    fillPaint.color = palette.passedNode
                    canvas.drawCircle(cx, cy, 3.8f, fillPaint)
                }
                else -> {
                    fillPaint.color = palette.futureNodeFill
                    canvas.drawCircle(cx, cy, 3.8f, fillPaint)
                    strokePaint.color = palette.futureNodeStroke
                    strokePaint.strokeWidth = 1.9f
                    canvas.drawCircle(cx, cy, 3.8f, strokePaint)
                }
            }
        }

        // Quiet sunrise diamond tick on morning horizon
        val srX = geom.sunriseNormX * w
        val srY = geom.sunriseNormY * h
        fillPaint.color = if (geom.nextStripIndex > 1 || snapshot.nextPrayerKey == NativePrayerConfig.KEY_DHUHR) {
            palette.passedNode
        } else {
            palette.futureNodeStroke
        }
        canvas.drawCircle(srX, srY, 2.3f, fillPaint)

        // 7. Living Celestial Orb (Glowing Sun or Radiant Crescent Moon)
        drawCelestialOrb(
            canvas = canvas,
            cx = orbScreenX,
            cy = orbScreenY,
            body = geom.body,
            palette = palette,
        )

        return bitmap
    }

    /**
     * Renders an understated, razor-sharp 4.5dp hairline timeline strip for the Collapsed Notification,
     * replacing Android's chunky stock ProgressBar.
     */
    fun renderMicroProgressStrip(
        context: Context,
        progressPercent: Int,
        isUrgent: Boolean,
        widthPx: Int = 720,
        heightPx: Int = 18,
    ): Bitmap {
        val isDark = isDarkMode(context)
        val isRtl = isSystemRtl(context)
        val palette = paletteFor(isDark = isDark, isUrgent = isUrgent)
        val frac = progressPercent.coerceIn(0, 100) / 100f

        val bitmap = Bitmap.createBitmap(widthPx, heightPx, Bitmap.Config.ARGB_8888)
        val canvas = Canvas(bitmap)
        val w = widthPx.toFloat()
        val h = heightPx.toFloat()
        val cy = h * 0.5f
        val pad = 10f
        val trackH = 5.0f
        val left = pad
        val right = w - pad
        val span = (right - left).coerceAtLeast(1f)

        val bgPaint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
            color = palette.trackBg
            style = Paint.Style.FILL
        }
        canvas.drawRoundRect(
            RectF(left, cy - trackH * 0.5f, right, cy + trackH * 0.5f),
            trackH * 0.5f,
            trackH * 0.5f,
            bgPaint,
        )

        val dotX = if (isRtl) right - span * frac else left + span * frac
        val activeRect = if (isRtl) {
            RectF(dotX, cy - trackH * 0.5f, right, cy + trackH * 0.5f)
        } else {
            RectF(left, cy - trackH * 0.5f, dotX, cy + trackH * 0.5f)
        }
        val activePaint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
            style = Paint.Style.FILL
            shader = LinearGradient(
                activeRect.left,
                cy,
                activeRect.right,
                cy,
                palette.activeStart,
                palette.activeEnd,
                Shader.TileMode.CLAMP,
            )
        }
        if (activeRect.width() > 2f) {
            canvas.drawRoundRect(activeRect, trackH * 0.5f, trackH * 0.5f, activePaint)
        }

        // Luminous position jewel
        val haloPaint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
            shader = RadialGradient(
                dotX,
                cy,
                8.5f,
                palette.orbGlow,
                Color.TRANSPARENT,
                Shader.TileMode.CLAMP,
            )
        }
        canvas.drawCircle(dotX, cy, 8.5f, haloPaint)

        val corePaint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
            color = palette.orbCore
            style = Paint.Style.FILL
        }
        canvas.drawCircle(dotX, cy, 4.2f, corePaint)

        return bitmap
    }

    private fun drawCelestialOrb(
        canvas: Canvas,
        cx: Float,
        cy: Float,
        body: CelestialBody,
        palette: Palette,
    ) {
        val haloRadius = 19f
        val haloPaint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
            shader = RadialGradient(
                cx,
                cy,
                haloRadius,
                palette.orbGlow,
                Color.TRANSPARENT,
                Shader.TileMode.CLAMP,
            )
        }
        canvas.drawCircle(cx, cy, haloRadius, haloPaint)

        val corePaint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
            color = palette.orbCore
            style = Paint.Style.FILL
        }

        if (body == CelestialBody.NIGHT_CRESCENT || body == CelestialBody.PRE_DAWN_CRESCENT) {
            // Render sharp glowing Crescent Moon via offscreen layer cutout
            val layerRect = RectF(cx - 10f, cy - 10f, cx + 10f, cy + 10f)
            val saveCount = canvas.saveLayer(layerRect, null)
            canvas.drawCircle(cx, cy, 6.8f, corePaint)
            val cutPaint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
                xfermode = PorterDuffXfermode(PorterDuff.Mode.CLEAR)
            }
            canvas.drawCircle(cx + 3.1f, cy - 2.2f, 5.4f, cutPaint)
            canvas.restoreToCount(saveCount)
        } else {
            // Crisp sun corona ring + warm luminous disk
            val ringPaint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
                color = palette.activeEnd
                style = Paint.Style.STROKE
                strokeWidth = 2.0f
                alpha = 185
            }
            canvas.drawCircle(cx, cy, 8.4f, ringPaint)
            canvas.drawCircle(cx, cy, 5.4f, corePaint)

            // Four ultra-fine cardinal solar sparkles (at low alpha for artisanal shimmer)
            val rayPaint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
                color = palette.orbCore
                strokeWidth = 1.3f
                strokeCap = Paint.Cap.ROUND
                alpha = 175
            }
            for (angleDeg in intArrayOf(0, 90, 180, 270)) {
                val rad = angleDeg * (PI / 180.0)
                val r1 = 10.6f
                val r2 = 13.0f
                canvas.drawLine(
                    cx + (cos(rad) * r1).toFloat(),
                    cy + (sin(rad) * r1).toFloat(),
                    cx + (cos(rad) * r2).toFloat(),
                    cy + (sin(rad) * r2).toFloat(),
                    rayPaint,
                )
            }
        }
    }

    private fun normYAtScreenY(h: Float, normY: Float): Float = (normY * h).coerceIn(10f, h - 10f)
}
