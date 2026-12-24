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

    fun paletteFor(
        isDark: Boolean,
        isUrgent: Boolean,
        themeId: String = "emeraldSanctuary",
    ): Palette {
        if (isUrgent) {
            return if (isDark) {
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
            }
        }

        return when (themeId) {
            "royalGold" -> if (isDark) {
                Palette(
                    isDark = true,
                    activeStart = Color.parseColor("#C59B27"),
                    activeEnd = Color.parseColor("#FDE68A"),
                    mistTop = Color.parseColor("#38E5B842"),
                    mistBottom = Color.parseColor("#00E5B842"),
                    futureTrack = Color.parseColor("#2EFFF8DC"),
                    horizonLine = Color.parseColor("#24E5B842"),
                    passedNode = Color.parseColor("#E5B842"),
                    futureNodeFill = Color.parseColor("#FF14110B"),
                    futureNodeStroke = Color.parseColor("#52FDE68A"),
                    targetRing = Color.parseColor("#FFF5C84C"),
                    orbGlow = Color.parseColor("#78E5B842"),
                    orbCore = Color.parseColor("#FFFFF7D6"),
                    starColor = Color.parseColor("#4CFDE68A"),
                    trackBg = Color.parseColor("#24E5B842"),
                )
            } else {
                Palette(
                    isDark = false,
                    activeStart = Color.parseColor("#9A6B14"),
                    activeEnd = Color.parseColor("#D49B2A"),
                    mistTop = Color.parseColor("#2A9A6B14"),
                    mistBottom = Color.parseColor("#009A6B14"),
                    futureTrack = Color.parseColor("#22422E09"),
                    horizonLine = Color.parseColor("#1A9A6B14"),
                    passedNode = Color.parseColor("#9A6B14"),
                    futureNodeFill = Color.parseColor("#FFFFFCF5"),
                    futureNodeStroke = Color.parseColor("#429A6B14"),
                    targetRing = Color.parseColor("#FF9A6B14"),
                    orbGlow = Color.parseColor("#58D49B2A"),
                    orbCore = Color.parseColor("#FF85580C"),
                    starColor = Color.parseColor("#389A6B14"),
                    trackBg = Color.parseColor("#1E9A6B14"),
                )
            }

            "madinahMidnight" -> if (isDark) {
                Palette(
                    isDark = true,
                    activeStart = Color.parseColor("#3B82F6"),
                    activeEnd = Color.parseColor("#93C5FD"),
                    mistTop = Color.parseColor("#3860A5FA"),
                    mistBottom = Color.parseColor("#0060A5FA"),
                    futureTrack = Color.parseColor("#2CE0F2FE"),
                    horizonLine = Color.parseColor("#2460A5FA"),
                    passedNode = Color.parseColor("#60A5FA"),
                    futureNodeFill = Color.parseColor("#FF0B1324"),
                    futureNodeStroke = Color.parseColor("#50BFDBFE"),
                    targetRing = Color.parseColor("#FF60A5FA"),
                    orbGlow = Color.parseColor("#7660A5FA"),
                    orbCore = Color.parseColor("#FFE0F2FE"),
                    starColor = Color.parseColor("#54DBEAFE"),
                    trackBg = Color.parseColor("#2460A5FA"),
                )
            } else {
                Palette(
                    isDark = false,
                    activeStart = Color.parseColor("#1D4ED8"),
                    activeEnd = Color.parseColor("#3B82F6"),
                    mistTop = Color.parseColor("#261D4ED8"),
                    mistBottom = Color.parseColor("#001D4ED8"),
                    futureTrack = Color.parseColor("#201E3A8A"),
                    horizonLine = Color.parseColor("#1A1D4ED8"),
                    passedNode = Color.parseColor("#1D4ED8"),
                    futureNodeFill = Color.parseColor("#FFF8FAFC"),
                    futureNodeStroke = Color.parseColor("#421D4ED8"),
                    targetRing = Color.parseColor("#FF1D4ED8"),
                    orbGlow = Color.parseColor("#543B82F6"),
                    orbCore = Color.parseColor("#FF1E40AF"),
                    starColor = Color.parseColor("#361D4ED8"),
                    trackBg = Color.parseColor("#1C1D4ED8"),
                )
            }

            "fajrRose" -> if (isDark) {
                Palette(
                    isDark = true,
                    activeStart = Color.parseColor("#F43F5E"),
                    activeEnd = Color.parseColor("#FDA4AF"),
                    mistTop = Color.parseColor("#36FB7185"),
                    mistBottom = Color.parseColor("#00FB7185"),
                    futureTrack = Color.parseColor("#2CFFE4E6"),
                    horizonLine = Color.parseColor("#24FB7185"),
                    passedNode = Color.parseColor("#FB7185"),
                    futureNodeFill = Color.parseColor("#FF1B1018"),
                    futureNodeStroke = Color.parseColor("#50FECDD3"),
                    targetRing = Color.parseColor("#FFFB7185"),
                    orbGlow = Color.parseColor("#76FB7185"),
                    orbCore = Color.parseColor("#FFFFE4E6"),
                    starColor = Color.parseColor("#4CFECDD3"),
                    trackBg = Color.parseColor("#24FB7185"),
                )
            } else {
                Palette(
                    isDark = false,
                    activeStart = Color.parseColor("#BE123C"),
                    activeEnd = Color.parseColor("#F43F5E"),
                    mistTop = Color.parseColor("#26BE123C"),
                    mistBottom = Color.parseColor("#00BE123C"),
                    futureTrack = Color.parseColor("#20881337"),
                    horizonLine = Color.parseColor("#1ABE123C"),
                    passedNode = Color.parseColor("#BE123C"),
                    futureNodeFill = Color.parseColor("#FFFFF9FA"),
                    futureNodeStroke = Color.parseColor("#42BE123C"),
                    targetRing = Color.parseColor("#FFBE123C"),
                    orbGlow = Color.parseColor("#54F43F5E"),
                    orbCore = Color.parseColor("#FF9F1239"),
                    starColor = Color.parseColor("#34BE123C"),
                    trackBg = Color.parseColor("#1CBE123C"),
                )
            }

            "minimalistPearl" -> if (isDark) {
                Palette(
                    isDark = true,
                    activeStart = Color.parseColor("#94A3B8"),
                    activeEnd = Color.parseColor("#F8FAFC"),
                    mistTop = Color.parseColor("#2EE2E8F0"),
                    mistBottom = Color.parseColor("#00E2E8F0"),
                    futureTrack = Color.parseColor("#28FFFFFF"),
                    horizonLine = Color.parseColor("#1FFFFFFF"),
                    passedNode = Color.parseColor("#CBD5E1"),
                    futureNodeFill = Color.parseColor("#FF111318"),
                    futureNodeStroke = Color.parseColor("#4AFFFFFF"),
                    targetRing = Color.parseColor("#FFF8FAFC"),
                    orbGlow = Color.parseColor("#66E2E8F0"),
                    orbCore = Color.parseColor("#FFFFFFFF"),
                    starColor = Color.parseColor("#44FFFFFF"),
                    trackBg = Color.parseColor("#22FFFFFF"),
                )
            } else {
                Palette(
                    isDark = false,
                    activeStart = Color.parseColor("#334155"),
                    activeEnd = Color.parseColor("#64748B"),
                    mistTop = Color.parseColor("#22334155"),
                    mistBottom = Color.parseColor("#00334155"),
                    futureTrack = Color.parseColor("#1E0F172A"),
                    horizonLine = Color.parseColor("#180F172A"),
                    passedNode = Color.parseColor("#334155"),
                    futureNodeFill = Color.parseColor("#FFFFFFFF"),
                    futureNodeStroke = Color.parseColor("#3E334155"),
                    targetRing = Color.parseColor("#FF0F172A"),
                    orbGlow = Color.parseColor("#4E64748B"),
                    orbCore = Color.parseColor("#FF0F172A"),
                    starColor = Color.parseColor("#320F172A"),
                    trackBg = Color.parseColor("#1A0F172A"),
                )
            }

            else -> if (isDark) {
                Palette(
                    isDark = true,
                    activeStart = Color.parseColor("#C59B27"),
                    activeEnd = Color.parseColor("#E7CE8E"),
                    mistTop = Color.parseColor("#2EE7CE8E"),
                    mistBottom = Color.parseColor("#00E7CE8E"),
                    futureTrack = Color.parseColor("#2BFFFFFF"),
                    horizonLine = Color.parseColor("#1FFFFFFF"),
                    passedNode = Color.parseColor("#E7CE8E"),
                    futureNodeFill = Color.parseColor("#FF161513"),
                    futureNodeStroke = Color.parseColor("#4CFFFFFF"),
                    targetRing = Color.parseColor("#FFE7CE8E"),
                    orbGlow = Color.parseColor("#66E7CE8E"),
                    orbCore = Color.parseColor("#FFFFF6DF"),
                    starColor = Color.parseColor("#3AFFFFFF"),
                    trackBg = Color.parseColor("#22FFFFFF"),
                )
            } else {
                Palette(
                    isDark = false,
                    activeStart = Color.parseColor("#9A762A"),
                    activeEnd = Color.parseColor("#C59B27"),
                    mistTop = Color.parseColor("#269A762A"),
                    mistBottom = Color.parseColor("#009A762A"),
                    futureTrack = Color.parseColor("#209A762A"),
                    horizonLine = Color.parseColor("#1A9A762A"),
                    passedNode = Color.parseColor("#9A762A"),
                    futureNodeFill = Color.parseColor("#FFF7F5F0"),
                    futureNodeStroke = Color.parseColor("#409A762A"),
                    targetRing = Color.parseColor("#FF9A762A"),
                    orbGlow = Color.parseColor("#52C59B27"),
                    orbCore = Color.parseColor("#FF9A762A"),
                    starColor = Color.parseColor("#349A762A"),
                    trackBg = Color.parseColor("#1A9A762A"),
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
        themeId: String = "emeraldSanctuary",
    ): Bitmap {
        val isDark = isDarkMode(context)
        val isRtl = isSystemRtl(context)
        val palette = paletteFor(isDark = isDark, isUrgent = isUrgent, themeId = themeId)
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

            val glowPassPaint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
                style = Paint.Style.STROKE
                strokeWidth = 8.5f
                strokeCap = Paint.Cap.ROUND
                color = palette.activeEnd
                alpha = 68
            }
            canvas.drawPath(passedPath, glowPassPaint)

            val activePaint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
                style = Paint.Style.STROKE
                strokeWidth = 4.5f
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
        themeId: String = "emeraldSanctuary",
    ): Bitmap {
        val isDark = isDarkMode(context)
        val isRtl = isSystemRtl(context)
        val palette = paletteFor(isDark = isDark, isUrgent = isUrgent, themeId = themeId)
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

    private data class BackdropColors(
        val gradStart: Int,
        val gradMid: Int,
        val gradEnd: Int,
        val aura: Int,
        val filigree: Int,
        val borderTop: Int,
        val borderBottom: Int,
    )

    private fun backdropColorsFor(
        isDark: Boolean,
        isUrgent: Boolean,
        themeId: String,
    ): BackdropColors {
        if (isUrgent) {
            return if (isDark) {
                BackdropColors(
                    gradStart = Color.parseColor("#FF2A1C0A"),
                    gradMid = Color.parseColor("#FF191107"),
                    gradEnd = Color.parseColor("#FF100B05"),
                    aura = Color.parseColor("#44F59E0B"),
                    filigree = Color.parseColor("#18FBBF24"),
                    borderTop = Color.parseColor("#48FBBF24"),
                    borderBottom = Color.parseColor("#14FBBF24"),
                )
            } else {
                BackdropColors(
                    gradStart = Color.parseColor("#FFFFF7E6"),
                    gradMid = Color.parseColor("#FFFFFBF2"),
                    gradEnd = Color.parseColor("#FFFFFFFF"),
                    aura = Color.parseColor("#2CF59E0B"),
                    filigree = Color.parseColor("#16B45309"),
                    borderTop = Color.parseColor("#3CB45309"),
                    borderBottom = Color.parseColor("#18B45309"),
                )
            }
        }
        return when (themeId) {
            "royalGold" -> if (isDark) {
                BackdropColors(
                    gradStart = Color.parseColor("#FF251D0C"),
                    gradMid = Color.parseColor("#FF161108"),
                    gradEnd = Color.parseColor("#FF0D0A05"),
                    aura = Color.parseColor("#42E5B842"),
                    filigree = Color.parseColor("#1BFDE68A"),
                    borderTop = Color.parseColor("#4AF5C84C"),
                    borderBottom = Color.parseColor("#16D4AF37"),
                )
            } else {
                BackdropColors(
                    gradStart = Color.parseColor("#FFFFF9E8"),
                    gradMid = Color.parseColor("#FFFFFCF4"),
                    gradEnd = Color.parseColor("#FFFFFFFF"),
                    aura = Color.parseColor("#2AD49B2A"),
                    filigree = Color.parseColor("#159A6B14"),
                    borderTop = Color.parseColor("#3C9A6B14"),
                    borderBottom = Color.parseColor("#189A6B14"),
                )
            }
            "madinahMidnight" -> if (isDark) {
                BackdropColors(
                    gradStart = Color.parseColor("#FF0E1D3B"),
                    gradMid = Color.parseColor("#FF091327"),
                    gradEnd = Color.parseColor("#FF060C18"),
                    aura = Color.parseColor("#443B82F6"),
                    filigree = Color.parseColor("#1A93C5FD"),
                    borderTop = Color.parseColor("#4660A5FA"),
                    borderBottom = Color.parseColor("#163B82F6"),
                )
            } else {
                BackdropColors(
                    gradStart = Color.parseColor("#FFEEF5FF"),
                    gradMid = Color.parseColor("#FFF6F9FF"),
                    gradEnd = Color.parseColor("#FFFFFFFF"),
                    aura = Color.parseColor("#263B82F6"),
                    filigree = Color.parseColor("#141D4ED8"),
                    borderTop = Color.parseColor("#381D4ED8"),
                    borderBottom = Color.parseColor("#161D4ED8"),
                )
            }
            "fajrRose" -> if (isDark) {
                BackdropColors(
                    gradStart = Color.parseColor("#FF2B1120"),
                    gradMid = Color.parseColor("#FF1A0B14"),
                    gradEnd = Color.parseColor("#FF10070D"),
                    aura = Color.parseColor("#44F43F5E"),
                    filigree = Color.parseColor("#1AFDA4AF"),
                    borderTop = Color.parseColor("#48FB7185"),
                    borderBottom = Color.parseColor("#16F43F5E"),
                )
            } else {
                BackdropColors(
                    gradStart = Color.parseColor("#FFFFF1F4"),
                    gradMid = Color.parseColor("#FFFFF7F9"),
                    gradEnd = Color.parseColor("#FFFFFFFF"),
                    aura = Color.parseColor("#26F43F5E"),
                    filigree = Color.parseColor("#14BE123C"),
                    borderTop = Color.parseColor("#38BE123C"),
                    borderBottom = Color.parseColor("#16BE123C"),
                )
            }
            "minimalistPearl" -> if (isDark) {
                BackdropColors(
                    gradStart = Color.parseColor("#FF1D2028"),
                    gradMid = Color.parseColor("#FF14171D"),
                    gradEnd = Color.parseColor("#FF0E1014"),
                    aura = Color.parseColor("#2EE2E8F0"),
                    filigree = Color.parseColor("#14FFFFFF"),
                    borderTop = Color.parseColor("#36FFFFFF"),
                    borderBottom = Color.parseColor("#12FFFFFF"),
                )
            } else {
                BackdropColors(
                    gradStart = Color.parseColor("#FFF4F6FA"),
                    gradMid = Color.parseColor("#FFFAFBFD"),
                    gradEnd = Color.parseColor("#FFFFFFFF"),
                    aura = Color.parseColor("#1E64748B"),
                    filigree = Color.parseColor("#120F172A"),
                    borderTop = Color.parseColor("#2A0F172A"),
                    borderBottom = Color.parseColor("#120F172A"),
                )
            }
            else -> if (isDark) {
                BackdropColors(
                    gradStart = Color.parseColor("#FF0E251D"),
                    gradMid = Color.parseColor("#FF091813"),
                    gradEnd = Color.parseColor("#FF06100D"),
                    aura = Color.parseColor("#4210B981"),
                    filigree = Color.parseColor("#1A6EE7B7"),
                    borderTop = Color.parseColor("#4634D399"),
                    borderBottom = Color.parseColor("#1610B981"),
                )
            } else {
                BackdropColors(
                    gradStart = Color.parseColor("#FFECF8F3"),
                    gradMid = Color.parseColor("#FFF5FBF8"),
                    gradEnd = Color.parseColor("#FFFFFFFF"),
                    aura = Color.parseColor("#2610B981"),
                    filigree = Color.parseColor("#14055C43"),
                    borderTop = Color.parseColor("#38055C43"),
                    borderBottom = Color.parseColor("#16055C43"),
                )
            }
        }
    }

    /**
     * Renders a bespoke architectural card surface with multi-stop luxury gradient,
     * ambient celestial aura, delicate Islamic 8-point star (Rub el Hizb) filigree,
     * and anodized hairline rim highlight for the Expanded Notification.
     */
    fun renderNotificationBackdrop(
        context: Context,
        themeId: String = "emeraldSanctuary",
        isUrgent: Boolean = false,
        widthPx: Int = 880,
        heightPx: Int = 360,
    ): Bitmap {
        val isDark = isDarkMode(context)
        val isRtl = isSystemRtl(context)
        val colors = backdropColorsFor(isDark = isDark, isUrgent = isUrgent, themeId = themeId)

        val bitmap = Bitmap.createBitmap(widthPx, heightPx, Bitmap.Config.ARGB_8888)
        val canvas = Canvas(bitmap)
        val w = widthPx.toFloat()
        val h = heightPx.toFloat()
        val radius = 28f
        val rect = RectF(1f, 1f, w - 1f, h - 1f)

        val clipPath = Path().apply {
            addRoundRect(rect, radius, radius, Path.Direction.CW)
        }
        val save = canvas.save()
        canvas.clipPath(clipPath)

        // 1. Multi-stop diagonal architectural gradient
        val bgPaint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
            shader = LinearGradient(
                0f,
                0f,
                w,
                h,
                intArrayOf(colors.gradStart, colors.gradMid, colors.gradEnd),
                floatArrayOf(0f, 0.52f, 1f),
                Shader.TileMode.CLAMP,
            )
        }
        canvas.drawRect(rect, bgPaint)

        // 2. Ambient celestial radial glow near countdown side
        val auraX = if (isRtl) w * 0.18f else w * 0.82f
        val auraY = h * 0.28f
        val auraPaint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
            shader = RadialGradient(
                auraX,
                auraY,
                w * 0.42f,
                colors.aura,
                Color.TRANSPARENT,
                Shader.TileMode.CLAMP,
            )
        }
        canvas.drawCircle(auraX, auraY, w * 0.42f, auraPaint)

        // 3. Delicate Islamic 8-point star (Rub el Hizb) architectural filigree
        val starCx = if (isRtl) w * 0.14f else w * 0.86f
        val starCy = h * 0.24f
        drawIslamicFiligree(canvas, starCx, starCy, 118f, colors.filigree)

        // 4. Subtle starlight micro-dots in top sky band
        val dustPaint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
            color = colors.filigree
            style = Paint.Style.FILL
        }
        val dust = arrayOf(
            0.34f to 0.13f,
            0.48f to 0.09f,
            0.59f to 0.17f,
            0.71f to 0.11f,
            0.22f to 0.20f,
        )
        for ((dx, dy) in dust) {
            val rx = if (isRtl) 1f - dx else dx
            canvas.drawCircle(rx * w, dy * h, 1.8f, dustPaint)
        }

        canvas.restoreToCount(save)

        // 5. Crisp anodized rim highlight border
        val borderPaint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
            style = Paint.Style.STROKE
            strokeWidth = 2.0f
            shader = LinearGradient(
                0f,
                0f,
                0f,
                h,
                colors.borderTop,
                colors.borderBottom,
                Shader.TileMode.CLAMP,
            )
        }
        canvas.drawRoundRect(rect, radius, radius, borderPaint)

        return bitmap
    }

    /**
     * Renders a compact themed glass card backdrop for the Collapsed Notification.
     */
    fun renderCollapsedBackdrop(
        context: Context,
        themeId: String = "emeraldSanctuary",
        isUrgent: Boolean = false,
        widthPx: Int = 880,
        heightPx: Int = 132,
    ): Bitmap {
        val isDark = isDarkMode(context)
        val isRtl = isSystemRtl(context)
        val colors = backdropColorsFor(isDark = isDark, isUrgent = isUrgent, themeId = themeId)

        val bitmap = Bitmap.createBitmap(widthPx, heightPx, Bitmap.Config.ARGB_8888)
        val canvas = Canvas(bitmap)
        val w = widthPx.toFloat()
        val h = heightPx.toFloat()
        val radius = 22f
        val rect = RectF(1f, 1f, w - 1f, h - 1f)

        val clipPath = Path().apply {
            addRoundRect(rect, radius, radius, Path.Direction.CW)
        }
        val save = canvas.save()
        canvas.clipPath(clipPath)

        val bgPaint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
            shader = LinearGradient(
                0f,
                0f,
                w,
                h,
                intArrayOf(colors.gradStart, colors.gradMid, colors.gradEnd),
                floatArrayOf(0f, 0.55f, 1f),
                Shader.TileMode.CLAMP,
            )
        }
        canvas.drawRect(rect, bgPaint)

        val auraX = if (isRtl) w * 0.16f else w * 0.84f
        val auraPaint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
            shader = RadialGradient(
                auraX,
                h * 0.5f,
                w * 0.30f,
                colors.aura,
                Color.TRANSPARENT,
                Shader.TileMode.CLAMP,
            )
        }
        canvas.drawCircle(auraX, h * 0.5f, w * 0.30f, auraPaint)
        canvas.restoreToCount(save)

        val borderPaint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
            style = Paint.Style.STROKE
            strokeWidth = 1.8f
            shader = LinearGradient(
                0f,
                0f,
                0f,
                h,
                colors.borderTop,
                colors.borderBottom,
                Shader.TileMode.CLAMP,
            )
        }
        canvas.drawRoundRect(rect, radius, radius, borderPaint)

        return bitmap
    }

    private fun drawIslamicFiligree(
        canvas: Canvas,
        cx: Float,
        cy: Float,
        radius: Float,
        color: Int,
    ) {
        val strokePaint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
            this.color = color
            style = Paint.Style.STROKE
            strokeWidth = 1.6f
        }
        val half = radius * 0.7071f
        val sq = RectF(cx - half, cy - half, cx + half, cy + half)
        canvas.drawRect(sq, strokePaint)

        val save = canvas.save()
        canvas.rotate(45f, cx, cy)
        canvas.drawRect(sq, strokePaint)
        canvas.restoreToCount(save)

        canvas.drawCircle(cx, cy, radius * 0.96f, strokePaint)
        canvas.drawCircle(cx, cy, radius * 0.48f, strokePaint)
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
