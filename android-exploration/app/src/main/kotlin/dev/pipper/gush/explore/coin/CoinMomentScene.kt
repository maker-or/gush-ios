package dev.pipper.gush.explore.coin

import androidx.compose.ui.graphics.BlendMode
import androidx.compose.ui.graphics.Brush
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.drawscope.clipRect
import androidx.compose.ui.graphics.Path
import androidx.compose.ui.graphics.SolidColor
import androidx.compose.ui.graphics.StrokeCap
import androidx.compose.ui.graphics.StrokeJoin
import androidx.compose.ui.graphics.drawscope.DrawScope
import androidx.compose.ui.graphics.drawscope.Fill
import androidx.compose.ui.graphics.drawscope.Stroke
import androidx.compose.ui.graphics.drawscope.clipPath
import androidx.compose.ui.graphics.drawscope.withTransform
import androidx.compose.ui.graphics.lerp as lerpColor
import kotlin.math.PI
import kotlin.math.abs
import kotlin.math.atan2
import kotlin.math.ceil
import kotlin.math.cos
import kotlin.math.floor
import kotlin.math.hypot
import kotlin.math.max
import kotlin.math.min
import kotlin.math.pow
import kotlin.math.roundToInt
import kotlin.math.sin
import kotlin.math.sqrt

/*
 * The coin moment, line-only. A port of the iOS exploration screen
 * (Gush/Talk/CoinMoment/CoinMomentScene.swift), itself ported from
 * animation-exploration/src/sketch/main.js. Choreography:
 * animation-exploration/CHOREOGRAPHY.md.
 *
 * Pour 0.15–0.9 · Splash (keeps pouring, intensity builds) 0.9–1.5 ·
 * Last drop (the coin rides the tail) 1.5–1.9 · Bounce → land 1.9–2.9 · Settled.
 */

internal const val BEAM_DESIGN = 760.0

internal fun sceneShakeOffset(t: Double, ambient: Double, unit: Double): androidx.compose.ui.geometry.Offset {
    val T = CMTime
    val amp = when {
        t >= T.IMPACT && t < T.IMPACT + 0.16 -> (1 - remap(t, T.IMPACT, T.IMPACT + 0.16)) * 7
        t >= T.IMPACT && t < T.POUR_END -> lerp(1.0, 5.0, T.intensity(t))
        t >= T.DRAIN_END && t < T.DRAIN_END + 0.12 -> (1 - remap(t, T.DRAIN_END, T.DRAIN_END + 0.12)) * 4
        t >= T.COIN_LAND && t < T.COIN_LAND + 0.1 -> (1 - remap(t, T.COIN_LAND, T.COIN_LAND + 0.1)) * 3
        else -> 0.0
    }
    if (amp <= 0.0) return androidx.compose.ui.geometry.Offset.Zero
    return androidx.compose.ui.geometry.Offset(
        (sin(ambient * 90) * amp * unit).toFloat(),
        (cos(ambient * 113) * amp * unit).toFloat(),
    )
}

internal fun beamHeadY(t: Double, frameTop: Double) =
    lerp(min(-500.0, frameTop - 120), Choreo.GROUND - 12, easeInCubic(remap(t, CMTime.POUR_START, CMTime.IMPACT)))

object CMTime {
    const val POUR_START = 0.15
    const val IMPACT = 0.9
    const val POUR_END = 1.5 // keeps pouring onto the splash until here
    const val DRAIN_END = 1.9 // the tail, with the coin, reaches the puddle
    const val COIN_PEAK = 2.22 // top of the bounce
    const val COIN_LAND = 2.52
    const val TOTAL = 3.3
    /** The moment plays at half the timeline's rate: 1× on screen is this pace. */
    const val PACE = 0.5

    const val HOLD_AT_END = 1.2
    val BEAT_ENDS = listOf(IMPACT, POUR_END, DRAIN_END, COIN_LAND + 0.4)
    const val BEAT_PAUSE = 1.1 // real seconds, not scaled by speed

    fun beatName(t: Double): String = when {
        t < IMPACT -> "1 · Pour"
        t < POUR_END -> "2 · Splash"
        t < DRAIN_END -> "3 · Last drop"
        t < COIN_LAND + 0.4 -> "4 · Bounce → land"
        else -> "5 · Settled"
    }

    /** 0 → 1 while the pour keeps hitting: everything builds toward the cut-off. */
    fun intensity(t: Double) = easeInQuad(remap(t, IMPACT, POUR_END))

    /** How fast the contents stream down: slow at the start, faster as it falls and as intensity builds. */
    fun flowRate(t: Double): Double = when {
        t < POUR_START -> 0.2
        t < IMPACT -> lerp(0.2, 1.0, easeInQuad(remap(t, POUR_START, IMPACT)))
        else -> 1 + 0.7 * intensity(t)
    }

    /** Distance the contents have travelled: the integral of flowRate. */
    fun flowDist(t: Double): Double {
        val step = 0.01
        var d = 0.0
        var x = 0.0
        while (x < t) {
            d += flowRate(x) * min(step, t - x)
            x += step
        }
        return d
    }
}

fun clamp01(v: Double) = min(1.0, max(0.0, v))
fun lerp(a: Double, b: Double, t: Double) = a + (b - a) * t
fun remap(v: Double, a: Double, b: Double) = if (b == a) 0.0 else clamp01((v - a) / (b - a))
fun easeInQuad(t: Double) = t * t
fun easeInCubic(t: Double) = t * t * t
fun easeOutCubic(t: Double) = 1 - (1 - t).pow(3)
fun easeInOutQuad(t: Double) = if (t < 0.5) 2 * t * t else 1 - (-2 * t + 2).pow(2) / 2
fun easeOutBack(t: Double, overshoot: Double = 1.70158): Double {
    val c3 = overshoot + 1
    return 1 + c3 * (t - 1).pow(3) + overshoot * (t - 1).pow(2)
}
fun hash(a: Double, b: Double): Double {
    val s = sin(a * 127.1 + b * 311.7) * 43758.5453
    return s - floor(s)
}
private fun mod(v: Double, m: Double): Double {
    val r = v % m
    return if (r < 0) r + m else r
}

val Ink = Color(0xFF1D1B19)
val Paper = Color(0xFFFBF8F2)

/**
 * How the coin moment is painted. The drawing is the sketch in every look: same
 * ink lines, wobble, ticks and dashes. `Colour` only adds colour and depth under
 * those lines, in Home's warm colours (the streak flame's red-orange, orange and
 * peach; the chest ring's gold). `Line` is the sketch with no colour.
 */
data class CoinPalette(
    val name: String,
    val paper: Color,
    val ink: Color,
    val colour: Boolean = false,
) {
    companion object {
        val Colour = CoinPalette(name = "Colour", paper = Paper, ink = Ink, colour = true)
        val Line = CoinPalette(name = "Line", paper = Paper, ink = Ink)
        val all = listOf(Colour, Line)
    }
}

/** How the beam's falling end looks, before it hits. */
enum class BeamHead(val label: String) {
    /** The sketch's soft rounded front. */
    Round("round"),
    /** It swells into a white-hot ball, shedding sparks; the beam is its tail. */
    Comet("comet"),
    /** No hard end: it fades into the page and its light streaks run on past it. */
    Dissolve("dissolve"),
    Comic("comic"),
    /** The end is hidden inside a glowing blue heat shield, like something entering an atmosphere. */
    Shield("shield"),
}

private class Energy(val night: Color, val deep: Color, val royal: Color, val blue: Color, val ice: Color)
private val spaceEnergy = Energy(Color(0xFF04061A), Color(0xFF0A1450), Color(0xFF2338E0), Color(0xFF3F6BFF), Color(0xFF9FC4FF))
private val cloudEnergy = Energy(Color(0xFF143F91), Color(0xFF2466CC), Color(0xFF168BE5), Color(0xFF32D5F6), Color(0xFFA3FBFF))

/** Home's warm colours, for the glossy look. */
private object Warm {
    val flameRed = Color(0xFFFF5A1F)
    val orange = Color(0xFFF7931E)
    val peach = Color(0xFFF6B98A)
    val gold = Color(0xFFFFC900)
    val goldLight = Color(0xFFFFE58A)
    val goldDeep = Color(0xFFE09A00)
    val amber = Color(0xFFC8640A)
    val shade = Color(0xFF7A2A00)
    val cream = Color(0xFFFFF4DC)
}

private class P(val x: Double, val y: Double)

internal class Droplet(val x0: Double, val y0: Double, val vx: Double, val vy: Double, val size: Double, val seed: Double)
internal class Spray(val t0: Double, val list: List<Droplet>)
internal class Boom(val t0: Double, val size: Double, val seed: Double)
internal class Arc(val r: Double, val a0: Double, val len: Double, val w: Double)
internal class Strand(val r: Double, val phase: Double)

/** Fixed data: droplet fans, sprays, booms, ring arcs. */
internal object Choreo {
    const val GROUND = 230.0

    fun droplets(seed: Double, count: Int, ox: Double, oy: Double, a0: Double, a1: Double, s0: Double, s1: Double) =
        List(count) { i ->
            val a = lerp(a0, a1, i / (count - 1.0)) + (hash(i.toDouble(), seed) - 0.5) * 0.3
            val sp = lerp(s0, s1, hash(i + 9.0, seed))
            Droplet(ox + cos(a) * 40, oy, cos(a) * sp, sin(a) * sp, lerp(10.0, 18.0, hash(i + 3.0, seed)), seed + i)
        }

    // upward fan; screen y points down, so -PI/2 is up
    val impactDroplets = droplets(60.0, 10, 0.0, GROUND - 20, -2.85, -0.3, 520.0, 820.0)

    // smaller sprays while the pour keeps hitting: faster, bigger and further as the intensity builds
    val sprays: List<Spray> = buildList {
        var t0 = CMTime.IMPACT + 0.14
        while (t0 < CMTime.POUR_END + 0.05) {
            val i = CMTime.intensity(t0)
            val count = 3 + (5 * i).roundToInt()
            val boost = 1 + 0.5 * i
            add(Spray(t0, droplets(200.0 + size * 13, count, 0.0, GROUND - 20, -2.8, -0.35, 380 * boost, 640 * boost)))
            t0 += lerp(0.14, 0.06, i)
        }
    }

    val coinHitDroplets = droplets(300.0, 7, 0.0, GROUND - 25, -2.6, -0.55, 380.0, 620.0)

    // one big boom on impact, smaller ones thumping out faster as the pour builds, a small one when the coin hits
    val booms: List<Boom> = buildList {
        add(Boom(CMTime.IMPACT, 1.0, 0.0))
        var t0 = CMTime.IMPACT + 0.22
        var k = 1
        while (t0 < CMTime.POUR_END) {
            add(Boom(t0, lerp(0.55, 0.85, CMTime.intensity(t0)), k.toDouble()))
            t0 += lerp(0.22, 0.12, CMTime.intensity(t0))
            k++
        }
        add(Boom(CMTime.DRAIN_END, 0.5, 99.0))
    }

    val ringArcs = listOf(
        Arc(1.0, 0.2, 2.6, 18.0), Arc(1.14, 2.6, 2.2, 13.0), Arc(0.88, 4.4, 2.0, 11.0),
        Arc(1.24, 1.3, 1.7, 9.0), Arc(1.06, 3.7, 2.6, 15.0), Arc(0.95, 5.6, 1.4, 8.0),
    )

    val strands = listOf(Strand(0.5, 0.0), Strand(0.36, PI * 2 / 3), Strand(0.43, PI * 4 / 3))
}

/**
 * One frame of the coin moment, drawn into a Compose DrawScope.
 * `shake = false` keeps the camera still.
 */
class CoinMomentScene(
    private val t: Double,
    private val ambient: Double,
    private val space: Boolean,
    private val shake: Boolean = true,
    private val palette: CoinPalette = CoinPalette.Line,
    private val head: BeamHead = BeamHead.Comet,
    cartoon: Boolean = false,
    private val podium: Boolean = false,
) {
    private val cel = cartoon && palette.colour
    private val energy = if (cel) cloudEnergy else spaceEnergy
    private val paper = palette.paper
    private val design = BEAM_DESIGN // square design space, origin at centre
    private val ground = Choreo.GROUND
    private val columnW = 80.0
    private val coinR = 58.0
    private val tumble = 15.0 // rad/s while the coin falls with the tail
    private val twist = PI * 2 / 380 // one full turn per 380 of pour
    private val orbit = 0.5
    private val jitter = if (cel) 0.55 else 1.7
    private val boilFps = 8.0

    private val flow = CMTime.flowDist(t)
    private val boil = floor(ambient * boilFps)
    private var columnTop = -560.0
    private var visibleTop = -380.0 // the frame's top edge, in design space
    private lateinit var scope: DrawScope

    fun draw(scope: DrawScope, paintPaper: Boolean = true) {
        this.scope = scope
        val w = scope.size.width.toDouble()
        val h = scope.size.height.toDouble()
        val scale = min(w, h) / design
        // a phone is taller than the square design: start the pour just above the real top edge
        val frameTop = sceneTop(h / scale, podium)
        visibleTop = frameTop
        columnTop = min(-560.0, frameTop - 300)
        val shakePx = if (shake) sceneShakeOffset(t, ambient, scale) else androidx.compose.ui.geometry.Offset.Zero
        val ox = w / 2 + shakePx.x
        val oy = -frameTop * scale + shakePx.y

        if (paintPaper) scope.drawRect(paper)
        scope.withTransform({
            translate(ox.toFloat(), oy.toFloat())
            scale(scale.toFloat(), scale.toFloat(), pivot = androidx.compose.ui.geometry.Offset.Zero)
        }) {
            this@CoinMomentScene.scope = this
            if (podium && t >= CMTime.IMPACT && t < CMTime.DRAIN_END) {
                // Podium and beam share the same shake offset, so contact stays locked at GROUND - 8.
                clipRect(-2000f, visibleTop.toFloat() - 40f, 2000f, Choreo.GROUND.toFloat() - 8f) { drawColumn() }
            } else drawColumn()
            if (t < CMTime.DRAIN_END) {
                drawCoin() // inside the beam core while it falls
                if (head == BeamHead.Comic && colour && t >= CMTime.POUR_END) {
                    val pose = cloverCoinPose(t, h / min(w, h), podium)
                    val cy = (Choreo.GROUND - 8 - pose.extent - pose.rise).toFloat()
                    val sheathFade = (1.0 - easeInQuad(remap(t, CMTime.DRAIN_END - 0.06, CMTime.DRAIN_END))).toFloat()
                    val r = 68f * pose.scale
                    if (sheathFade > 0.01f && r > 1f) {
                        val center = androidx.compose.ui.geometry.Offset(0f, cy)
                        drawCircle(
                            Brush.radialGradient(
                                0f to Color(0xFFE7F9FF).copy(alpha = 0.42f * sheathFade),
                                0.55f to Color(0xFF61D2FF).copy(alpha = 0.24f * sheathFade),
                                1f to Color.Transparent,
                                center = center, radius = r,
                            ),
                            r, center,
                        )
                    }
                }
            }
            if (podium) {
                if (head == BeamHead.Comic && colour && space) drawComicContact(t)
            } else {
                drawEnergyRing(front = false)
                drawSplash()
                drawEnergyRing(front = true)
                drawDroplets(Choreo.impactDroplets, CMTime.IMPACT)
                for (spray in Choreo.sprays) drawDroplets(spray.list, spray.t0)
                drawDroplets(Choreo.coinHitDroplets, CMTime.DRAIN_END)
            }
            if (t >= CMTime.DRAIN_END) drawCoin() // after the hit it sits in front of the puddle
        }
    }



    // ---------- hand-drawn line ----------

    private fun jit(i: Int, seed: Double) = (hash(i + seed * 17.3, boil) - 0.5) * 2 * jitter

    /** Ink at partial strength. */
    private fun ink(alpha: Double) = (if (cel) energy.night else palette.ink).copy(alpha = palette.ink.alpha * clamp01(alpha).toFloat())

    private fun sketchPath(points: List<P>, closed: Boolean, seed: Double): Path {
        val n = points.size
        val px = DoubleArray(n) { points[it].x + jit(it * 2, seed) }
        val py = DoubleArray(n) { points[it].y + jit(it * 2 + 1, seed) }
        val path = Path()
        if (closed) {
            path.moveTo(((px[n - 1] + px[0]) / 2).toFloat(), ((py[n - 1] + py[0]) / 2).toFloat())
            for (i in 0 until n) {
                val j = (i + 1) % n
                path.quadraticTo(px[i].toFloat(), py[i].toFloat(), ((px[i] + px[j]) / 2).toFloat(), ((py[i] + py[j]) / 2).toFloat())
            }
            path.close()
        } else {
            path.moveTo(px[0].toFloat(), py[0].toFloat())
            for (i in 1 until n - 1) {
                path.quadraticTo(px[i].toFloat(), py[i].toFloat(), ((px[i] + px[i + 1]) / 2).toFloat(), ((py[i] + py[i + 1]) / 2).toFloat())
            }
            path.lineTo(px[n - 1].toFloat(), py[n - 1].toFloat())
        }
        return path
    }

    /**
     * Hand-drawn line through points: boiling jitter + smoothed corners.
     * `fill` paints paper under it (as in the sketch). With colour on, `paint`
     * replaces that paper and `depth` shades inside the shape, all under the line.
     */
    private fun sketch(
        points: List<P>,
        closed: Boolean = false,
        seed: Double = 0.0,
        width: Double = 3.2,
        fill: Boolean = false,
        alpha: Double = 1.0,
        paint: Brush? = null,
        depth: (DrawScope.() -> Unit)? = null,
    ) {
        if (points.size < 2) return
        val path = sketchPath(points, closed, seed)
        val coloured = colour && paint != null
        if (coloured) scope.drawPath(path, paint!!, style = Fill)
        else if (fill) scope.drawPath(path, paper, style = Fill)
        if (coloured && depth != null) scope.clipPath(path) { depth() }
        scope.drawPath(path, ink(alpha), style = Stroke(width.toFloat(), cap = StrokeCap.Round, join = StrokeJoin.Round))
    }

    /** The same jittered points sketch() draws through, for colour that has to sit under an open line. */
    private fun jittered(points: List<P>, seed: Double) = points.mapIndexed { i, p -> P(p.x + jit(i * 2, seed), p.y + jit(i * 2 + 1, seed)) }

    private fun ellipse(cx: Double, cy: Double, rx: Double, ry: Double, rot: Double = 0.0, count: Int = 14): List<P> {
        val c = cos(rot)
        val s = sin(rot)
        return List(count) { i ->
            val a = i.toDouble() / count * PI * 2
            val x = cos(a) * rx
            val y = sin(a) * ry
            P(cx + x * c - y * s, cy + x * s + y * c)
        }
    }

    // ---------- colour ----------

    private val colour = palette.colour

    private fun Offset(x: Double, y: Double) = androidx.compose.ui.geometry.Offset(x.toFloat(), y.toFloat())
    private fun solid(c: Color) = SolidColor(c)

    /** Round and lit from the top left: a light core falling off to a darker edge. */
    private fun lit(cx: Double, cy: Double, r: Double, light: Color, dark: Color) =
        Brush.radialGradient(listOf(light, dark), center = Offset(cx - r * 0.35, cy - r * 0.35), radius = (r * 1.5).toFloat())

    /** A small soft highlight, for shine. */
    private fun DrawScope.gleam(x: Double, y: Double, rx: Double, ry: Double, alpha: Double) {
        drawOval(Color.White.copy(alpha = clamp01(alpha).toFloat()), topLeft = Offset(x - rx, y - ry),
            size = androidx.compose.ui.geometry.Size((rx * 2).toFloat(), (ry * 2).toFloat()))
    }

    // ---------- the column ----------

    private fun twistAngle(y: Double) = (y - flow * 820) * twist

    private fun ropeEdge(y: Double, side: Double, w: Double): Double {
        if (!space) return waterEdge(y, side, w)
        val a = twistAngle(y)
        var edge = 0.0
        for (s in Choreo.strands) edge = max(edge, side * orbit * w * sin(a + s.phase) + s.r * w)
        // a slow sway along the whole length, so it isn't a perfect spring
        return side * edge + 6 * sin(y * 0.011 + t * 1.3)
    }

    /** Water: one stream with soft swellings travelling down, like a pour from a jug. */
    private fun waterEdge(y: Double, side: Double, w: Double): Double {
        val d = y - flow * 760
        val swell = 0.09 * sin(d * 0.024) + 0.05 * sin(d * 0.061 + 1.3)
        val lean = 5 * sin(y * 0.008 + t * 2)
        return side * w * (0.86 + swell) + lean
    }

    private fun drawColumn() {
        val T = CMTime
        if (t < T.POUR_START || t > T.DRAIN_END) return
        // the head starts slow just above the frame, then accelerates hard; the tail drains after impact
        val headY = beamHeadY(t, visibleTop)
        val topY = lerp(columnTop - 40, ground - 12, easeInQuad(remap(t, T.POUR_END, T.DRAIN_END)))
        if (head == BeamHead.Comic && colour && space) {
            return scope.drawComicBeam(t, flow, topY, headY)
        }
        if (headY - topY < 6) return
        // falling fast stretches it thinner; once it's hitting, it swells as the intensity builds
        val w = if (t < T.IMPACT) columnW * lerp(1.0, 0.82, easeInQuad(remap(t, T.POUR_START, T.IMPACT)))
        else columnW * lerp(0.82, 1.1, T.intensity(t))

        // the falling head (see BeamHead); once it hits, the beam just runs into the splash
        val falling = t < T.IMPACT
        // under the shield the beam keeps the sketch's rounded end
        val shape = if (falling && head != BeamHead.Shield) head else BeamHead.Round
        val frontDepth = when (shape) {
            BeamHead.Round, BeamHead.Shield, BeamHead.Comic -> 18.0
            BeamHead.Comet -> w * 1.05 // the ball's lower half
            BeamHead.Dissolve -> 0.0
        }
        val bottom = when {
            falling -> headY - frontDepth
            podium -> ground + 22
            else -> headY
        }
        // comet: the walls swell into a round head over the last stretch
        fun swell(y: Double) = if (shape == BeamHead.Comet) 1 + 0.42 * sin(PI / 2 * clamp01(1 - (bottom - y) / 110)).pow(2) else 1.0
        val left = ArrayList<P>()
        val right = ArrayList<P>()
        var y = topY
        while (y < bottom) {
            left.add(P(ropeEdge(y, -1.0, w * swell(y)), y))
            right.add(P(ropeEdge(y, 1.0, w * swell(y)), y))
            y += 12
        }
        left.add(P(ropeEdge(bottom, -1.0, w * swell(bottom)), bottom))
        right.add(P(ropeEdge(bottom, 1.0, w * swell(bottom)), bottom))

        val front = if (falling && shape != BeamHead.Dissolve) {
            val xl = left.last().x
            val xr = right.last().x
            if (shape == BeamHead.Comet) List(17) { i ->
                // the round underside of the ball
                val u = i / 16.0
                val v = u * 2 - 1
                P(lerp(xl, xr, u), bottom + frontDepth * sqrt(max(0.0, 1 - v * v)))
            } else List(11) { i ->
                // the sketch's soft rounded front
                val u = i / 10.0
                P(lerp(xl, xr, u), bottom + 22 * sin(PI * u) + 5 * sin(u * 13 + t * 20))
            }
        } else null


        // The charge stretches into the shield. Return to the original material at impact.
        val heat = if (head == BeamHead.Shield && space && falling && colour)
            (1 - easeInQuad(remap(t, T.IMPACT - 0.09, T.IMPACT))).toFloat() else 0f
        val body = if (colour) Path().apply {
            val l = jittered(left, 41.0)
            val r = jittered(right, 40.0)
            moveTo(l[0].x.toFloat(), l[0].y.toFloat())
            for (p in l) lineTo(p.x.toFloat(), p.y.toFloat())
            if (front != null) for (p in jittered(front, 42.0)) lineTo(p.x.toFloat(), p.y.toFloat())
            for (i in r.indices.reversed()) lineTo(r[i].x.toFloat(), r[i].y.toFloat())
            close()
        } else null
        if (body != null) {
            // the material is light: deep night blue with streaks of energy pouring down through it
            scope.drawPath(body, Brush.verticalGradient(
                listOf(energy.night, energy.deep, energy.night),
                startY = (columnTop * 0.6).toFloat(), endY = ground.toFloat(),
            ), alpha = 1f - 0.24f * heat)
            val outer = scope
            outer.clipPath(body) {
                scope = this
                if (cel) {
                    // Wide bands of light and shadow read through the rotating strands.
                    drawRect(Brush.horizontalGradient(
                        0f to energy.deep, 0.13f to energy.deep,
                        0.15f to energy.royal, 0.27f to energy.royal,
                        0.29f to energy.blue, 0.40f to energy.blue,
                        0.42f to energy.ice, 0.48f to Color.White,
                        0.55f to energy.ice, 0.57f to energy.blue,
                        0.72f to energy.blue, 0.74f to energy.royal,
                        0.86f to energy.royal, 0.88f to energy.deep, 1f to energy.night,
                        startX = -w.toFloat(), endX = w.toFloat(),
                    ), topLeft = everywhereAt, size = everywhere)
                } else drawEnergy(w, topY, bottom)
                if (heat > 0f && !cel) {
                    // Leave the twisting seams and plasma ribbons over the hot core.
                    drawRect(Brush.horizontalGradient(
                        0f to energy.blue.copy(alpha = 0f),
                        0.2f to energy.royal.copy(alpha = 0.56f),
                        0.38f to energy.blue,
                        0.47f to energy.ice,
                        0.5f to Color.White,
                        0.53f to energy.ice,
                        0.62f to energy.blue,
                        0.8f to energy.royal.copy(alpha = 0.56f),
                        1f to energy.blue.copy(alpha = 0f),
                        startX = -w.toFloat(), endX = w.toFloat(),
                    ), topLeft = everywhereAt, size = everywhere, alpha = heat * 0.92f)
                    val nose = Offset((left.last().x + right.last().x) / 2, headY - 18)
                    drawCircle(Brush.radialGradient(listOf(Color.White, energy.ice, Color.Transparent),
                        center = nose, radius = w.toFloat()), w.toFloat(), nose, alpha = heat)
                }
                // the comet's head burns white-hot at its heart
                if (shape == BeamHead.Comet && falling) {
                    val cx = (left.last().x + right.last().x) / 2
                    val r = w * 1.3
                    drawOval(Brush.radialGradient(
                        listOf(Color.White, energy.ice.copy(alpha = 0.85f), energy.blue.copy(alpha = 0.45f), Color.Transparent),
                        center = Offset(cx, bottom + frontDepth * 0.1), radius = r.toFloat(),
                    ), topLeft = Offset(cx - r, bottom - r), size = androidx.compose.ui.geometry.Size((r * 2).toFloat(), (r * 2).toFloat()),
                        blendMode = BlendMode.Plus)
                }
            }
            scope = outer
        }

        // contents flowing down inside, clipped to the twisted silhouette
        val clip = Path().apply {
            moveTo(left[0].x.toFloat(), left[0].y.toFloat())
            for (p in left) lineTo(p.x.toFloat(), p.y.toFloat())
            lineTo(right.last().x.toFloat(), (headY + 30).toFloat())
            lineTo(left.last().x.toFloat(), (headY + 30).toFloat())
            for (i in right.indices.reversed()) lineTo(right[i].x.toFloat(), right[i].y.toFloat())
            close()
        }
        val outer = scope
        outer.clipPath(clip) {
            scope = this
            if (space) drawSpaceInside(w, topY, headY) else drawWaterInside(w, topY, headY)
            drawRopeSeams(w, topY, bottom)
        }
        scope = outer

        if (shape == BeamHead.Dissolve && falling) {
            // the end fades away into the page, and the light runs on past it
            val fadeTop = bottom - 150
            scope.clipPath(clip) {
                drawRect(Brush.verticalGradient(
                    0f to paper.copy(alpha = 0f), 1f to paper,
                    startY = fadeTop.toFloat(), endY = (bottom + 2).toFloat(),
                ), topLeft = Offset(-w * 3, fadeTop), size = androidx.compose.ui.geometry.Size((w * 6).toFloat(), (bottom + 40 - fadeTop).toFloat()))
            }
            drawRunningStreaks(w, bottom)
            // walls drawn in pieces, fading out towards the end
            for ((pts, seed) in listOf(left to 41.0, right to 40.0)) {
                var i = 0
                while (i < pts.size - 1) {
                    val piece = pts.subList(i, min(pts.size, i + 5))
                    val a = clamp01((bottom - piece.last().y) / 150)
                    if (piece.size >= 2 && a > 0.02) sketch(piece, seed = seed + i, alpha = a)
                    i += 4
                }
            }
            return
        }

        // side walls: the strands bulge out as they twist past the edge
        sketch(left, seed = 41.0)
        sketch(right, seed = 40.0)
        if (front != null) sketch(front, seed = 42.0)
        if (shape == BeamHead.Comet && falling) drawSparks(w, bottom, (left.last().x + right.last().x) / 2)
        if (head == BeamHead.Shield && falling) drawShield(w, headY, (left.last().x + right.last().x) / 2, max(topY, visibleTop))
    }

    /**
     * The heat shield: a bow of glowing plasma pushed out ahead of the falling end, hiding
     * it. White-hot at the nose, through ice blue to electric blue as it sweeps back up the
     * sides, its trailing edges flickering away like flames. It stretches as it speeds up.
     * In the line look it's drawn in ink like the rest of the sketch.
     */
    private fun drawShield(w: Double, headY: Double, cx: Double, seenTop: Double) {
        val fall = easeInCubic(remap(t, CMTime.POUR_START, CMTime.IMPACT))
        val noseY = headY + 16
        val len = lerp(120.0, 270.0, fall) // how far back up the sides it streams
        val reach = 46.0 // depth over which it opens to full width
        // one layer: a crescent between an outer and an inner bow
        fun layer(width: Double, thick: Double, flick: Double, seed: Int): List<P> {
            val outer = ArrayList<P>()
            val inner = ArrayList<P>()
            val n = 18
            for (i in 0..n) {
                val d = len * (i.toDouble() / n).pow(1.6)
                val open = sqrt(min(d, reach) / reach) * (1 + 0.18 * max(0.0, d - reach) / len)
                // the trailing edges flicker more the further back they are
                val lick = flick * (d / len) * sin(d * 0.07 + ambient * 31 + seed) + flick * 0.5 * (d / len) * sin(d * 0.13 - ambient * 47 + seed * 2)
                val y = noseY - d
                outer.add(P(width * open + lick, y))
                val di = max(0.0, d - thick)
                val openI = sqrt(min(di, reach) / reach) * (1 + 0.18 * max(0.0, di - reach) / len)
                inner.add(P(max(0.0, width * openI * 0.82 - thick * 0.3) + lick * 0.6, y))
            }
            // right side up from the nose, then back down the inside, then the left side
            val pts = ArrayList<P>()
            for (p in outer.reversed()) pts.add(P(cx + p.x, p.y))
            for (p in outer.drop(1)) pts.add(P(cx - p.x, p.y))
            for (p in inner.reversed().dropLast(1)) pts.add(P(cx - p.x, p.y))
            for (p in inner) pts.add(P(cx + p.x, p.y))
            return pts
        }
        fun path(pts: List<P>) = Path().apply {
            moveTo(pts[0].x.toFloat(), pts[0].y.toFloat())
            for (p in pts) lineTo(p.x.toFloat(), p.y.toFloat())
            close()
        }
        if (!colour) {
            // line look: the bow in ink, and a few streaks flying back off it
            sketch(layer(w * 1.45, 18.0, 6.0, 1).let { it.subList(0, 37) }, seed = 610.0, width = 3.0)
            sketch(layer(w * 1.2, 12.0, 4.0, 2).let { it.subList(0, 37) }, seed = 611.0, width = 2.2, alpha = 0.7)
            for (k in 0 until 6) {
                val side = if (k % 2 == 0) -1 else 1
                val x = cx + side * w * lerp(1.0, 1.6, hash(k.toDouble(), 620.0))
                val y0 = noseY - len * lerp(0.35, 0.8, hash(k.toDouble(), 621.0)) - 20 * sin(ambient * 20 + k)
                sketch(listOf(P(x, y0), P(x + side * 6, y0 - lerp(30.0, 70.0, hash(k.toDouble(), 622.0)))), seed = 630.0 + k, width = 2.0, alpha = 0.8)
            }
            return
        }
        // colour: a bell of glowing rays fanning back from the front edge, after a plasma
        // reference. No outline: bright where they start along the front, dissolving behind.
        // colour: ribbons of light wound round the beam along its own twist, so the shield
        // spirals with it. They gather into a rounded nose that hides the end, then wind back
        // up the beam for over a third of what's on screen, burning out as they go. They move
        // with the beam's flow; only a slow shimmer, no flicker.
        val ribbons = 10
        val runLen = max(120.0, (headY - seenTop) * lerp(0.3, 0.4, fall))
        // a soft haze round the nose to tie them together
        scope.drawOval(Brush.radialGradient(
            listOf(energy.blue.copy(alpha = 0.35f), energy.royal.copy(alpha = 0.12f), Color.Transparent),
            center = Offset(cx, noseY - 24), radius = (w * 1.5).toFloat(),
        ), topLeft = Offset(cx - w * 1.6, noseY - w * 1.6), size = androidx.compose.ui.geometry.Size((w * 3.2).toFloat(), (w * 1.9).toFloat()))
        for (pass in 0..1) { // the far side of the twist first, dimmer, then the near side over the beam
            for (k in 0 until ribbons) {
                val phase = k * PI * 2 / ribbons
                val len = runLen * lerp(0.7, 1.0, hash(k.toDouble(), 702.0))
                val shimmer = 0.85 + 0.15 * sin(ambient * 3 + k * 1.3)
                val body = lerp(16.0, 26.0, hash(k.toDouble(), 704.0))
                var prev: P? = null
                var d = 0.0
                while (d <= len) {
                    val y = noseY - d
                    val l = ropeEdge(y, -1.0, w)
                    val r = ropeEdge(y, 1.0, w)
                    val mid = (l + r) / 2
                    val half = (r - l) / 2
                    val open = sqrt(min(d, reach) / reach)
                    val ang = twistAngle(y) + phase
                    val near = cos(ang)
                    val x = lerp(cx, mid, open) + sin(ang) * half * 1.12 * open
                    val p = P(x, y)
                    val q = prev
                    if (q != null && (pass == 1) == (near >= 0)) {
                        // brightest at the nose, burning out up the beam; dimmer round the back
                        val along = 1 - d / len
                        val face = if (near >= 0) lerp(0.55, 1.0, near) else lerp(0.35, 0.15, -near)
                        val a = (along.pow(0.8) * face * shimmer).toFloat()
                        val p0 = Offset(q.x, q.y)
                        val p1 = Offset(p.x, p.y)
                        scope.drawLine(energy.blue.copy(alpha = 0.55f * a), p0, p1, strokeWidth = (body * open.coerceAtLeast(0.4)).toFloat(), cap = StrokeCap.Round)
                        scope.drawLine(energy.ice.copy(alpha = 0.7f * a), p0, p1, strokeWidth = (body * 0.42 * open.coerceAtLeast(0.4)).toFloat(), cap = StrokeCap.Round)
                        scope.drawLine(Color.White.copy(alpha = 0.85f * a * along.toFloat()), p0, p1, strokeWidth = (body * 0.14).toFloat(), cap = StrokeCap.Round)
                    }
                    prev = p
                    d += 8
                }
            }
        }
    }

    /** Dissolve: streaks of the beam's light running on below where it fades out. */
    private fun drawRunningStreaks(w: Double, bottom: Double) {
        for (k in 0 until 9) {
            val h1 = hash(k.toDouble(), 401.0)
            val h2 = hash(k.toDouble(), 402.0)
            val x = lerp(-w * 0.75, w * 0.75, h1) + 5 * sin(t * 9 + k)
            val y0 = bottom - lerp(110.0, 40.0, h2)
            val len = lerp(90.0, 190.0, hash(k.toDouble(), 403.0)) * (0.8 + 0.2 * sin(ambient * 14 + k))
            val width = lerp(2.0, 6.0, h2)
            val p0 = Offset(x, y0)
            val p1 = Offset(x, y0 + len)
            val body = if (colour) energy.blue else palette.ink
            scope.drawLine(Brush.verticalGradient(
                0f to body.copy(alpha = 0.9f), 1f to body.copy(alpha = 0f),
                startY = y0.toFloat(), endY = (y0 + len).toFloat(),
            ), p0, p1, strokeWidth = width.toFloat(), cap = StrokeCap.Round)
            if (colour) scope.drawLine(Brush.verticalGradient(
                0f to energy.ice, 1f to energy.ice.copy(alpha = 0f),
                startY = y0.toFloat(), endY = (y0 + len * 0.7).toFloat(),
            ), p0, Offset(x, y0 + len * 0.7), strokeWidth = (width * 0.4).toFloat(), cap = StrokeCap.Round)
        }
    }

    /** Comet: sparks shed off the ball's shoulders, falling behind it as it plunges. */
    private fun drawSparks(w: Double, bottom: Double, cx: Double) {
        for (k in 0 until 14) {
            val h1 = hash(k.toDouble(), 411.0)
            val h2 = hash(k.toDouble(), 412.0)
            val lag = mod(h1 * 220 + ambient * lerp(260.0, 420.0, h2), 220.0)
            val side = if (k % 2 == 0) -1 else 1
            val x = cx + side * (w * 1.25 + lag * lerp(0.15, 0.45, h2))
            val y = bottom - lag * 1.1
            val fade = 1 - lag / 220
            val r = lerp(2.0, 4.5, h2) * fade
            if (r < 0.4) continue
            val c = if (colour) (if (k % 3 == 0) Color.White else energy.blue) else palette.ink
            scope.drawCircle(c.copy(alpha = (0.9 * fade).toFloat()), r.toFloat(), Offset(x, y))
        }
    }

    // A fill for "everywhere" in design space (the origin is the frame's centre, so a bare
    // drawRect would only cover the lower-right quarter); clips keep it to the shape.
    private val everywhereAt = androidx.compose.ui.geometry.Offset(-3000f, -3000f)
    private val everywhere = androidx.compose.ui.geometry.Size(6000f, 6000f)

    /**
     * The beam's material, after a reference of blue energy: streaks of light pouring
     * down through deep blue, white-hot at their cores fading out to electric blue,
     * flickering, and adding up brighter where they overlap. A soft bright core runs
     * down the middle so the rope reads round. All of it stays inside the beam's
     * shape (the page is light), under the sketch's ink lines.
     */
    private fun drawEnergy(w: Double, topY: Double, bottom: Double) {
        // a soft core: brighter in the middle, falling off to the walls
        scope.drawRect(Brush.horizontalGradient(
            // kept faint: the beam reads as dark night blue, lit by its streaks
            0f to Color.Transparent, 0.3f to energy.royal.copy(alpha = 0.12f), 0.5f to energy.blue.copy(alpha = 0.2f),
            0.7f to energy.royal.copy(alpha = 0.12f), 1f to Color.Transparent,
            startX = (-w * 1.1).toFloat(), endX = (w * 1.1).toFloat(),
        ), topLeft = everywhereAt, size = everywhere, blendMode = BlendMode.Plus)
        val boost = if (t >= CMTime.IMPACT) lerp(1.0, 1.5, CMTime.intensity(t)) else 1.0
        for (k in 0 until 34) {
            val h1 = hash(k.toDouble(), 201.0)
            val h2 = hash(k.toDouble(), 202.0)
            val h3 = hash(k.toDouble(), 203.0)
            val len = lerp(70.0, 280.0, h2 * h2)
            // pouring down faster than the stars, each at its own speed
            val y0 = columnTop - 300 + mod(h1 * 1800 + flow * lerp(1100.0, 1700.0, h3), 1800.0)
            if (y0 + len < topY || y0 > bottom) continue
            val x = lerp(-w * 0.85, w * 0.85, hash(k.toDouble(), 204.0)) + 6 * sin(y0 * 0.01 + k)
            val flicker = 0.55 + 0.45 * sin(ambient * lerp(9.0, 23.0, h3) + k * 1.7)
            val width = lerp(3.0, 13.0, hash(k.toDouble(), 205.0))
            val a = (flicker * boost).coerceAtMost(1.0).toFloat()
            val p0 = androidx.compose.ui.geometry.Offset(x.toFloat(), y0.toFloat())
            val p1 = androidx.compose.ui.geometry.Offset(x.toFloat(), (y0 + len).toFloat())
            // the wide blue body of the streak, then its white-hot core
            scope.drawLine(Brush.verticalGradient(
                0f to Color.Transparent, 0.45f to energy.blue.copy(alpha = 0.8f * a), 1f to Color.Transparent,
                startY = y0.toFloat(), endY = (y0 + len).toFloat(),
            ), p0, p1, strokeWidth = (width * 2.6).toFloat(), cap = StrokeCap.Round, blendMode = BlendMode.Plus)
            scope.drawLine(Brush.verticalGradient(
                0f to Color.Transparent, 0.4f to energy.ice.copy(alpha = 0.9f * a), 0.55f to Color.White.copy(alpha = a),
                1f to Color.Transparent,
                startY = y0.toFloat(), endY = (y0 + len).toFloat(),
            ), p0, p1, strokeWidth = (width * 0.7).toFloat(), cap = StrokeCap.Round, blendMode = BlendMode.Plus)
        }
    }

    /**
     * Light inside the lake: a bright pool where the beam pours in (strongest while it's
     * hitting, dimming as it drains), light running up the crown, and short streaks
     * flickering across the water, drifting outwards.
     */
    private fun DrawScope.lakeLight(rx: Double, top: Double) {
        val T = CMTime
        val pour = if (t < T.DRAIN_END + 0.3) lerp(0.7, 1.0, T.intensity(t)) * (1 - remap(t, T.POUR_END, T.DRAIN_END + 0.3) * 0.6) else 0.4
        // the pool where it pours in
        drawOval(Brush.radialGradient(
            listOf(energy.ice.copy(alpha = (0.85 * pour).toFloat()), energy.blue.copy(alpha = (0.6 * pour).toFloat()), Color.Transparent),
            center = Offset(0.0, ground - 8), radius = (rx * 0.75).toFloat(),
        ), topLeft = Offset(-rx, top), size = androidx.compose.ui.geometry.Size((rx * 2).toFloat(), (ground + 20 - top).toFloat()),
            blendMode = BlendMode.Plus)
        // up the crown
        drawRect(Brush.verticalGradient(
            0f to energy.blue.copy(alpha = (0.55 * pour).toFloat()), 1f to Color.Transparent,
            startY = top.toFloat(), endY = (ground - 6).toFloat(),
        ), topLeft = everywhereAt, size = everywhere, blendMode = BlendMode.Plus)
        // streaks across the water, drifting outwards from the middle
        for (k in 0 until 14) {
            val h1 = hash(k.toDouble(), 301.0)
            val h2 = hash(k.toDouble(), 302.0)
            val side = if (k % 2 == 0) 1 else -1
            val x0 = side * mod(h1 * rx + ambient * lerp(40.0, 110.0, h2), rx * 0.95)
            val y = ground - 2 + lerp(-8.0, 9.0, hash(k.toDouble(), 303.0))
            val len = lerp(24.0, 70.0, h2)
            val a = (0.45 + 0.55 * sin(ambient * lerp(8.0, 19.0, h1) + k)).coerceAtLeast(0.0) * lerp(0.6, 1.0, pour)
            val p0 = Offset(x0 - len / 2, y)
            val p1 = Offset(x0 + len / 2, y)
            drawLine(Brush.horizontalGradient(
                0f to Color.Transparent, 0.5f to energy.ice.copy(alpha = a.toFloat()), 1f to Color.Transparent,
                startX = p0.x, endX = p1.x,
            ), p0, p1, strokeWidth = 4f, cap = StrokeCap.Round, blendMode = BlendMode.Plus)
        }
    }

    /** Water: wavy drip lines and bubbles. */
    private fun drawWaterInside(w: Double, topY: Double, headY: Double) {
        for (k in 0 until 10) {
            val y = columnTop - 60 + mod(k * 150 + flow * 760, 1500.0)
            if (y < topY - 30 || y > headY + 30) continue
            val band = ArrayList<P>()
            var x = -w + 4
            while (x <= w - 4) {
                band.add(P(x, y + 15 * sin(x * 0.09 + k * 2) + 8 * sin(x * 0.23 + k)))
                x += 8
            }
            sketch(band, seed = 10.0 + k, width = 2.8)
        }
        val xs = doubleArrayOf(-36.0, 28.0, -6.0, 44.0)
        for (k in 0 until 4) {
            val y = columnTop + mod(k * 370 + flow * 900, 1500.0)
            val x = xs[k] * (w / columnW)
            sketch(ellipse(x, y, 9.0, 7.0, 0.4, 8), closed = true, seed = 30.0 + k, width = 2.6,
                paint = lit(x, y, 9.0, Color.White, energy.ice))
        }
    }

    /** Space: stars and specks streaming down at three depths (parallax). */
    private fun drawSpaceInside(w: Double, topY: Double, headY: Double) {
        data class Layer(val count: Int, val speed: Double, val star: Boolean, val size: Double)
        val layers = listOf(Layer(12, 500.0, false, 3.5), Layer(7, 820.0, true, 12.0), Layer(4, 1150.0, true, 22.0))
        for ((li, l) in layers.withIndex()) {
            for (k in 0 until l.count) {
                val y = columnTop - 60 + mod(hash(k.toDouble(), li + 1.0) * 1500 + flow * l.speed, 1500.0)
                if (y < topY - 20 || y > headY + 20) continue
                val x = lerp(-w + 10, w - 10, hash(k.toDouble(), li + 7.0))
                val seed = 300.0 + li * 20 + k
                if (!l.star) {
                    sketch(ellipse(x, y, l.size, l.size, 0.0, 6), closed = true, seed = seed, width = 2.2,
                        paint = solid(energy.ice))
                    continue
                }
                // four-point star that twinkles as it falls
                val r = l.size * (0.75 + 0.25 * sin(t * 9 + k * 2.3))
                val pts = List(8) { i ->
                    val a = i / 8.0 * PI * 2 - PI / 2
                    val rr = if (i % 2 == 0) r else r * 0.3
                    P(x + cos(a) * rr, y + sin(a) * rr)
                }
                sketch(pts, closed = true, seed = seed, width = 2.4, paint = lit(x, y, r, Color.White, energy.ice))
            }
        }
        // a few speed streaks so it reads as moving fast
        for (k in 0 until 3) {
            val y = columnTop + mod(k * 520 + flow * 1400, 1500.0)
            if (y < topY || y > headY) continue
            val x = lerp(-w * 0.6, w * 0.6, hash(k.toDouble(), 40.0))
            sketch(listOf(P(x, y), P(x, y + 46)), seed = 360.0 + k, width = 2.0)
        }
    }

    /** Folds where the strands meet, curving across the front. Colour adds the groove's shadow beside each fold. */
    private fun drawRopeSeams(w: Double, topY: Double, bottom: Double) {
        if (!space) return // water has no strands
        for ((k, strand) in Choreo.strands.withIndex()) {
            var run = ArrayList<P>()
            fun flush() {
                if (run.size > 2) {
                    if (colour) {
                        val groove = Path().apply {
                            moveTo((run[0].x + 5).toFloat(), run[0].y.toFloat())
                            for (p in run) lineTo((p.x + 5).toFloat(), p.y.toFloat())
                        }
                        scope.drawPath(groove, if (cel) energy.ice else energy.night.copy(alpha = 0.45f), style = Stroke(if (cel) 13f else 9f, cap = StrokeCap.Round, join = StrokeJoin.Round))
                    }
                    sketch(run, seed = 70.0 + k, width = 2.2, alpha = 0.75)
                }
                run = ArrayList()
            }
            var y = topY
            while (y <= bottom) {
                val a = twistAngle(y) + strand.phase + PI / 3
                // only the seams on the near side of the rope are visible
                if (cos(a) > 0.15) run.add(P(orbit * w * 1.15 * sin(a), y)) else flush()
                y += 10
            }
            flush()
        }
    }

    // ---------- splash ----------

    private fun splashShape(): Pair<Double, Double> {
        val T = CMTime
        // crown bursts wide on impact, then the puddle calms to a smaller rest
        val burst = easeOutCubic(remap(t, T.IMPACT, T.IMPACT + 0.3))
        val calm = easeInOutQuad(remap(t, T.DRAIN_END, T.COIN_LAND + 0.4))
        val i = T.intensity(t)
        val rx = lerp(lerp(70.0, 250.0, burst) + 70 * i, 205.0, calm)
        // spikes shoot up on impact, keep churning while the pour keeps hitting, fall back once it has drained
        val up = easeOutCubic(remap(t, T.IMPACT, T.IMPACT + 0.2))
        val down = 1 - easeInQuad(remap(t, T.POUR_END + 0.1, T.DRAIN_END))
        val churn = (1 + 0.2 * sin(t * (17 + 12 * i)) + 0.12 * sin(t * (29 + 14 * i) + 1)) * lerp(0.65, 1.45, i)
        // the coin's own, smaller splash when it hits
        val coinHit = 85 * sin(PI * remap(t, T.DRAIN_END, T.DRAIN_END + 0.32))
        return rx to (150 * up * down * churn + coinHit)
    }

    private fun drawSplash() {
        if (t < CMTime.IMPACT) return
        val (rx, spikes) = splashShape()
        val pts = ArrayList<P>()
        val n = 30
        for (i in 0..n) {
            val u = i.toDouble() / n * 2 - 1
            val edge = 1 - u * u
            val dance = sin(t * 7) * 0.35 // crown peaks shift while it churns
            val crown = abs(sin(u * PI * 1.7 + 0.5 + dance)).pow(3) * edge
            pts.add(P(u * rx, ground - 8 - 16 * edge - spikes * crown))
        }
        for (i in n - 1 downTo 1) {
            val u = i.toDouble() / n * 2 - 1
            pts.add(P(u * rx, ground + 12 * sqrt(1 - u * u)))
        }
        // colour: the same material as the beam, a lake of night blue lit from within
        val top = pts.minOf { it.y } - 10
        sketch(pts, closed = true, seed = 50.0, fill = true,
            paint = if (cel) Brush.verticalGradient(
                0f to energy.ice, 0.28f to energy.blue, 0.31f to energy.royal,
                0.7f to energy.royal, 0.74f to energy.deep, 1f to energy.night,
                startY = top.toFloat(), endY = (ground + 14).toFloat(),
            ) else Brush.verticalGradient(listOf(energy.deep, energy.night), startY = top.toFloat(), endY = (ground + 14).toFloat()),
            depth = { lakeLight(rx, top) },
        )
    }

    private fun drawDroplets(list: List<Droplet>, t0: Double) {
        val dt = t - t0
        if (dt < 0 || dt > 1.2) return
        val g = 2000.0
        for (d in list) {
            val x = d.x0 + d.vx * dt
            val y = d.y0 + d.vy * dt + 0.5 * g * dt * dt
            if (y > ground + 4 && dt > 0.1) continue // landed back in the puddle
            val vy = d.vy + g * dt
            val rot = atan2(vy, d.vx)
            val stretch = 1 + min(0.8, hypot(d.vx, vy) / 1400)
            val r = d.size * 0.7
            sketch(ellipse(x, y, d.size * stretch, d.size * 0.55, rot, 10), closed = true, seed = d.seed, width = 2.6, fill = true,
                paint = lit(x, y, r, energy.ice, if (d.seed.toInt() % 3 == 0) energy.deep else energy.royal),
                depth = { gleam(x - r * 0.35, y - r * 0.3, r * 0.24, r * 0.18, 0.85) },
            )
        }
    }

    // ---------- the coin ----------

    private fun tailY() = lerp(columnTop - 40, ground - 12, easeInQuad(remap(t, CMTime.POUR_END, CMTime.DRAIN_END)))

    /** tilt: the flip around its horizontal axis; 0 (or any multiple of PI) is face-on. */
    private fun coinPose(): Triple<Double, Double, Double> {
        val T = CMTime
        val hitY = ground - if (podium) 16 else 34
        val restY = ground - 66
        val hitTilt = T.DRAIN_END * tumble
        // riding down inside the last of the pour, tumbling; it stops at the puddle surface
        if (t < T.DRAIN_END) return Triple(min(tailY() + 70, hitY), t * tumble, 0.0)
        // bounce: up and back down, the flips slowing so it lands face-on
        val faceOn = ceil(hitTilt / PI) * PI + PI * 2
        val tilt = lerp(hitTilt, faceOn, easeOutCubic(remap(t, T.DRAIN_END, T.COIN_LAND)))
        val y = if (t < T.COIN_PEAK) lerp(hitY, ground - 260, easeOutCubic(remap(t, T.DRAIN_END, T.COIN_PEAK)))
        else lerp(ground - 260, restY, easeInQuad(remap(t, T.COIN_PEAK, T.COIN_LAND)))
        val land = remap(t, T.COIN_LAND, T.COIN_LAND + 0.35)
        val squash = if (t >= T.COIN_LAND) sin(land * PI * 2.5) * (1 - land) * 0.22 else 0.0
        return Triple(y, tilt, squash)
    }

    private fun drawCoin() {
        if (t < CMTime.POUR_END) return
        if (colour) return scope.drawCloverCoin(t, ambient, podium)
        val (y0, tilt, squash) = coinPose()
        val open = max(0.12, abs(cos(tilt))) // 1 = face-on
        val rx = coinR * (1 + squash * 0.9)
        val ry = coinR * open * (1 - squash)
        val y = y0 + coinR * squash // squash keeps its bottom on the puddle
        // thickness peeks out while it's tilted
        if (open < 0.92) {
            val off = sin(tilt) * 7
            sketch(ellipse(0.0, y + off, rx, ry, 0.0, 16), closed = true, seed = 120.0, width = 3.0, fill = true,
                paint = Brush.verticalGradient(listOf(Warm.goldDeep, Warm.amber), startY = (y + off - ry).toFloat(), endY = (y + off + ry).toFloat()))
        }
        // colour: gold face lit from the top left, with a gleam
        sketch(ellipse(0.0, y, rx, ry, 0.0, 16), closed = true, seed = 121.0, fill = true,
            paint = Brush.radialGradient(listOf(Warm.goldLight, Warm.gold, Warm.goldDeep), center = Offset(-rx * 0.3, y - ry * 0.35), radius = (rx * 1.45).toFloat()),
            depth = { gleam(-rx * 0.4, y - ry * 0.5, rx * 0.26, ry * 0.12, 0.8 * open) },
        )
        if (open > 0.45) {
            val a = clamp01((open - 0.45) * 2.5)
            // colour: the raised centre catches the light the other way round
            sketch(ellipse(0.0, y, rx * 0.66, ry * 0.66), closed = true, seed = 122.0, width = 2.4, alpha = a,
                paint = Brush.radialGradient(
                    listOf(Warm.goldDeep, Warm.gold, Warm.goldLight).map { it.copy(alpha = a.toFloat()) },
                    center = Offset(-rx * 0.3, y - ry * 0.35), radius = (rx * 1.05).toFloat(),
                ))
        }
        // shine ticks once it has landed
        val shine = easeOutBack(remap(t, CMTime.COIN_LAND + 0.1, CMTime.COIN_LAND + 0.4), 2.0)
        if (shine <= 0) return
        for ((i, a) in listOf(-0.9, -0.45, 0.0).withIndex()) {
            val ang = -PI / 4 + a
            val r0 = coinR + 16
            val len = 22 * shine * (if (i == 1) 1.3 else 1.0)
            sketch(listOf(P(cos(ang) * r0, y + sin(ang) * r0), P(cos(ang) * (r0 + len), y + sin(ang) * (r0 + len))), seed = 130.0 + i, width = 3.0)
        }
    }

    // ---------- energy ring ----------

    /** Closed outline of a stroke along `line`, fattest at `bias`, sharp at both ends. */
    private fun taper(line: List<P>, maxW: Double, bias: Double): List<P> {
        val n = line.size
        val l = ArrayList<P>(n)
        val r = ArrayList<P>(n)
        for (i in 0 until n) {
            val a = line[max(0, i - 1)]
            val b = line[min(n - 1, i + 1)]
            val dx = b.x - a.x
            val dy = b.y - a.y
            val len = hypot(dx, dy).takeIf { it > 0 } ?: 1.0
            val u = i / (n - 1.0)
            val k = if (u < bias) u / bias else (1 - u) / (1 - bias)
            val w = maxW * sin(PI / 2 * k).pow(0.8)
            l.add(P(line[i].x - dy / len * w, line[i].y + dx / len * w))
            r.add(P(line[i].x + dy / len * w, line[i].y - dx / len * w))
        }
        return l + r.reversed()
    }

    private fun ringStrength(): Double {
        val T = CMTime
        if (t < T.IMPACT) return 0.0
        val on = easeOutCubic(remap(t, T.IMPACT, T.IMPACT + 0.18))
        val coin = 0.5 * sin(PI * remap(t, T.DRAIN_END, T.DRAIN_END + 0.4))
        val off = 1 - easeInQuad(remap(t, T.POUR_END, T.DRAIN_END + 0.2))
        return max(on * off * lerp(0.75, 1.25, T.intensity(t)), coin)
    }

    /** Tapered arcs circling the impact; back halves hide behind the splash, front halves sit over it. */
    private fun drawEnergyRing(front: Boolean) {
        val s = ringStrength()
        if (s <= 0.02) return
        val (rx, _) = splashShape()
        // spins faster as the intensity builds; decreasing angle = left to right across the front
        val spin = -(t - CMTime.IMPACT) * (5 + 4 * CMTime.intensity(t))
        val ribbons = listOf(energy.royal, energy.blue, energy.ice, energy.blue, energy.royal, energy.ice)
        for ((i, arc) in Choreo.ringArcs.withIndex()) {
            val a0 = arc.a0 + spin * (1 + i * 0.12)
            val isFront = sin(a0 + arc.len / 2) > 0
            if (front != isFront) continue
            val r = rx * arc.r * lerp(0.7, 1.0, s)
            val line = List(17) { k ->
                val a = a0 + arc.len * k / 16
                P(cos(a) * r, ground - 6 + sin(a) * r * 0.22 - 10 * s)
            }
            // colour: ribbons of the beam's energy, the far side sunk towards night blue, lighter along the top edge
            val c = ribbons[i % ribbons.size].let { if (front) it else lerpColor(it, energy.night, 0.35f) }
            val top = line.minOf { it.y } - arc.w * s
            sketch(taper(line, arc.w * s, 0.35), closed = true, seed = 500.0 + i, width = 2.4, fill = true,
                paint = Brush.verticalGradient(listOf(lerpColor(c, Color.White, 0.35f), c), startY = top.toFloat(), endY = (top + arc.w * s * 2).toFloat()))
        }
    }

    private companion object {
        /** deep shadow → steel → sky steel → silver → white */
        val STEEL = intArrayOf(0x16, 0x21, 0x38, 0x34, 0x52, 0x80, 0x7F, 0xA6, 0xD3, 0xDD, 0xEB, 0xF8, 0xFF, 0xFF, 0xFF)
        /** deep red → Gush flame red → light red */
        val RED = intArrayOf(0x7A, 0x12, 0x0A, 0xE8, 0x3A, 0x1F, 0xFF, 0x7A, 0x52)
    }
}
