package dev.pipper.gush.explore.coin

import androidx.compose.ui.geometry.Offset
import androidx.compose.ui.graphics.Brush
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.drawscope.DrawScope
import androidx.compose.ui.graphics.Path
import androidx.compose.ui.graphics.StrokeCap
import androidx.compose.ui.graphics.drawscope.Stroke
import kotlin.math.cos
import kotlin.math.PI
import kotlin.math.ceil
import kotlin.math.max
import kotlin.math.sin
import kotlin.math.sqrt

/** Two banks of overlapping billows. Coordinates here are fractions of the short edge. */
internal fun DrawScope.drawCloudWake(out: Double, t: Double, podium: Boolean = true) {
    if (t >= CMTime.IMPACT + 0.48) return
    val unit = size.minDimension
    val height = size.height / unit.toDouble()
    val halfWidth = size.width / (2.0 * unit)
    val frameTop = sceneTop(height * BEAM_DESIGN, podium)
    val nose = (beamHeadY(t, frameTop) - frameTop) / BEAM_DESIGN
    val impact = (Choreo.GROUND - frameTop) / BEAM_DESIGN

    val charge = Flow.charge(out)
    val onset = easeInOutQuad(remap(out, Flow.CHARGE, Flow.CHARGE + 0.28))
    val activeCharge = 0.26 * onset + 0.74 * charge
    val energy = (0.18 * onset + 0.82 * charge) * (1 - easeInOutQuad(remap(nose, 0.0, 0.53)))
    val pinch = Flow.compression(out)
    val kick = Flow.launch(out)
    val clear = easeInQuad(remap(t, CMTime.IMPACT - 0.08, CMTime.IMPACT + 0.46))
    val suck = (activeCharge * (0.35 + 0.65 * activeCharge) + 0.36 * pinch) * (1 - 0.55 * clear)

    // Dark air inside the opening gives the lit edges contrast until the splash.
    val shade = remap(out, Flow.COVERED, Flow.COVERED + 0.21) * (1 - easeInOutQuad(remap(t, CMTime.IMPACT, CMTime.IMPACT + 0.31)))
    if (shade > 0) drawRect(Color(0xFFF4F6FA), alpha = shade.toFloat())

    // A deeper, cooler layer plugs the gaps between the sunlit foreground curls.
    for (layer in 0..1) {
        val pitch = if (layer == 0) 0.19 else 0.24
        for (i in -1..ceil(height / pitch).toInt() + 1) {
            for (side in -1..1 step 2) {
                val seed = i * 7.0 + side + layer * 103
                val y = (i + 0.25 * hash(seed, 1.0)) * pitch
                val delay = 0.12 * hash(seed, 2.0) + layer * 0.06
                val enter = easeInOutQuad(remap(out * 0.62 / Flow.COVERED, delay, delay + 0.44))
                if (enter == 0.0) continue

                // The nose pushes air ahead of it. Below the lake the splash takes over.
                val pass = remap(nose - y, -0.25, 0.52)
                val blast = remap(t - CMTime.IMPACT, -0.07, 0.32)
                val wake = easeInOutQuad(maxOf(pass, blast))
                val drift = 0.023 * sin(out * 4 + seed)
                val curl = sin(PI * wake)
                val lift = (if (y < impact) -1 else 1) * curl * 0.095
                val shift = (1 - enter) * (halfWidth + 0.39) +
                    wake * (0.46 + 0.09 * hash(seed, 3.0)) + clear * (halfWidth + 0.25)

                val count = ceil(halfWidth / 0.32).toInt()
                for (j in count downTo 0) {
                    val r = if (layer == 0) 0.31 else 0.14 + 0.12 * hash(seed, 5.0 + j)
                    val baseX = 0.135 + j * 0.32 + shift + drift +
                        (if (layer == 0) 0.0 else 0.15 * hash(seed, 8.0 + j))
                    val baseY = y + lift + 0.032 * sin(seed + j + out * 3)
                    val dist = sqrt(baseX * baseX + max(0.0, baseY) * max(0.0, baseY))
                    val pull = suck / (1.0 + 1.15 * dist * dist)
                    val x = baseX * (1.0 - 0.36 * pull)
                    val cy = baseY - 0.24 * pull
                    if (x - 1.32 * r > halfWidth) continue
                    val center = Offset(size.width / 2 + (side * x * unit).toFloat(), (cy * unit).toFloat())
                    val radius = (r * unit).toFloat()
                    val light = center - Offset(side * radius * 0.32f, radius * 0.34f)
                    val brush = Brush.radialGradient(
                        0f to Color(0xFFFFFFFF),
                        0.57f to Color(0xFFF2F4F6),
                        0.83f to Color(0xFFD1D5DC),
                        1f to Color(0x00D1D5DC),
                        center = light, radius = radius * 1.04f,
                    )
                    drawCircle(brush, radius, light)
                }
            }
        }
    }

    // Dark-bluish / dark-whitish vacuum sink during charge & pinch; light erupts only on blast (kick).
    val voidZone = activeCharge * (1.0 - 0.85 * kick)
    if (voidZone > 0.005) {
        val squeeze = pinch * (1 - kick)
        val mouth = Offset(size.width / 2f, 0f)
        val sinkR = (unit * (0.62 - 0.26 * squeeze)).toFloat().coerceAtLeast(1f)
        drawCircle(
            Brush.radialGradient(
                0f to Color(0xFF0A1433).copy(alpha = (0.88 * voidZone).toFloat()),
                0.45f to Color(0xFF1C366B).copy(alpha = (0.62 * voidZone).toFloat()),
                0.78f to Color(0xFF6B84A3).copy(alpha = (0.28 * voidZone).toFloat()),
                1f to Color.Transparent,
                center = mouth, radius = sinkR,
            ),
            radius = sinkR, center = mouth,
        )
    }
    val flash = energy * kick
    if (flash > 0.005) {
        val focus = Offset(size.width / 2f, (max(0.03, nose) * unit).toFloat())
        val flareR = (unit * 0.36).toFloat().coerceAtLeast(1f)
        drawCircle(
            Brush.radialGradient(
                0f to Color.White.copy(alpha = flash.toFloat()),
                0.45f to Color(0xFF32D5F6).copy(alpha = (0.85 * flash).toFloat()),
                1f to Color.Transparent,
                center = focus, radius = flareR,
            ),
            radius = flareR, center = focus,
        )
        val ringR = (unit * (0.06 + 0.50 * kick)).toFloat()
        val ringA = ((1.0 - 0.55 * kick) * flash).toFloat().coerceIn(0f, 1f)
        drawCircle(
            Color(0xFFA3FBFF).copy(alpha = ringA),
            ringR,
            Offset(size.width / 2f, 0f),
            style = Stroke(width = (8f * (1f - 0.5f * kick.toFloat())) * (unit / 400f)),
        )
    }
}

/** Each collar is born as the nose passes its height. Draw its far lip behind the
 * beam and its broken near lip across it so the beam travels through the vapor. */
internal fun DrawScope.drawVapor(t: Double, front: Boolean, podium: Boolean = true) {
    if (t >= CMTime.IMPACT + 0.3) return
    val scale = size.minDimension / BEAM_DESIGN
    val top = sceneTop(size.height / scale, podium)
    val nose = beamHeadY(t, top) + 16
    val release = remap(t, CMTime.IMPACT, CMTime.IMPACT + 0.3)
    val ink = Color(0xFF9AFFFF)
    val line = Stroke(width = (3.1 * scale).toFloat(), cap = StrokeCap.Round)
    val fine = Stroke(width = (1.65 * scale).toFloat(), cap = StrokeCap.Round)
    for (i in 0..ceil((Choreo.GROUND - top) / 202).toInt()) {
        val seed = i.toDouble()
        val y = top + 48 + 202 * i + 48 * hash(seed, 11.0)
        val distance = nose - y
        if (distance < -34) continue
        val age = remap(distance, -34.0, 860.0)
        val alpha = (remap(distance, -34.0, 40.0) * (1 - age * age) * (1 - release)).toFloat()
        if (alpha <= 0f) continue
        val radius = 98 + 295 * easeOutCubic(age) + release * 265
        val cy = y - age * 110 - release * 64
        val phase = seed * 5 + t * 7
        // Project a rolling, scalloped rim into a tilted ellipse around the column.
        fun point(a: Double, offset: Double = 0.0, trail: Double = 0.0): Offset {
            val r = radius + offset + 11 * sin(5 * a + phase) + 5 * cos(13 * a - phase)
            val x = r * cos(a)
            val dy = r * 0.35 * sin(a) + 0.12 * sin(seed * 4) * x +
                14 * sin(4 * a - phase) + 5 * sin(11 * a + phase)
            return Offset((size.width / 2 + x * scale).toFloat(), ((cy + dy - trail - top) * scale).toFloat())
        }
        val start = if (front) 0.0 else PI
        val lip = Path()
        for (j in 0..48) {
            val p = point(start + PI * j / 48)
            if (j == 0) lip.moveTo(p.x, p.y) else lip.lineTo(p.x, p.y)
        }
        drawPath(lip, ink, alpha * (if (front) 0.53f else 0.85f), style = fine)
        for (j in 0..7) {
            val k = seed * 17 + j + (if (front) 8 else 0)
            val a = start + PI * j / 8
            val len = 0.32 + hash(k, 1.0) * 0.19
            val height = (30 + 94 * hash(k, 2.0)) * (0.8 + 0.2 * sin(phase + j))
            // Stretch the vapor back up the shaft, curling the tip into the flow.
            val root = point(a)
            val tip = point(a + len * 0.46, 22.0, height)
            val end = point(a + len)
            val crest = Path().apply {
                moveTo(root.x, root.y)
                fun bend(b: Offset, c: Offset, d: Offset) = cubicTo(b.x, b.y, c.x, c.y, d.x, d.y)
                bend(point(a + 0.18, 12.0, 4.0), point(a - 0.14, 55.0, height), tip)
                bend(point(a + len * 0.13, 30.0, height * 0.85), point(a + len, 23.0, 10.0), end)
            }
            drawPath(crest, Color(0xFF53D3EA), alpha * 0.32f)
            drawPath(crest, ink, alpha * 0.92f, style = line)
            val tail = point(a + 0.04, 51.0, height * 1.24)
            val control = point(a - 0.1, 64.0, height * 0.86)
            val foot = point(a, 15.0, 18.0)
            drawPath(Path().apply {
                moveTo(foot.x, foot.y)
                quadraticTo(control.x, control.y, tail.x, tail.y)
            }, ink, alpha * 0.74f, style = fine)
        }
    }
}
