package dev.pipper.gush.explore.coin

import androidx.compose.ui.geometry.Offset
import androidx.compose.ui.geometry.Size
import androidx.compose.ui.graphics.Brush
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.Path
import androidx.compose.ui.geometry.Rect
import androidx.compose.ui.graphics.drawscope.clipPath
import androidx.compose.ui.graphics.drawscope.DrawScope
import androidx.compose.ui.graphics.drawscope.withTransform
import kotlin.math.abs
import kotlin.math.cos
import kotlin.math.hypot
import kotlin.math.sin

// The beam, coin and cloud wake use the centre of the podium top as ground.
internal const val PODIUM_Y = 0.68
internal fun sceneTop(height: Double, podium: Boolean): Double =
    if (podium) Choreo.GROUND - 8 - height * PODIUM_Y else -height / 2

private fun DrawScope.tier(y: Float, width: Float, height: Float, upper: Boolean) {
    val left = center.x-width/2
    val ry = width*0.092f
    val face = Rect(left,y-ry,left+width,y+ry)
    val body = Path().apply {
        moveTo(left,y)
        lineTo(left,y+height)
        arcTo(face.translate(Offset(0f,height)),180f,-180f,false)
        lineTo(left+width,y)
        close()
    }
    drawPath(body,Color(0xFFCA0056))
    clipPath(body) {
        fun shine(x: Float, band: Float, color: Color) {
            val a = left+x*width
            val b = a+band*width
            val bottom = y+height+ry
            val slant = (bottom-y)*0.35f
            drawPath(Path().apply {
                moveTo(a,y); lineTo(b,y)
                lineTo(b-slant,bottom); lineTo(a-slant,bottom)
                close()
            },color)
        }
        val gleam = Color(0xFFFF4388)
        shine(0.28f,0.015f,gleam)
        shine(0.31f,0.116f,gleam)
        shine(0.448f,0.018f,gleam)
        shine(0.59f,0.045f,gleam)
        shine(0.666f,0.245f,gleam)
    }
    drawOval(Color(0xFFFF9BC2),face.topLeft+Offset(0f,2f),face.size)
    drawOval(Color(0xFFFF4287),face.topLeft,face.size)
    if (upper) {
        drawOval(Color(0xFFFF96BB),face.topLeft+Offset(width*0.109f,ry*0.29f),Size(width*0.782f,ry*1.37f))
    }
}

internal fun DrawScope.drawPodium(t: Double, shake: Offset = Offset.Zero) {
    val y = (size.height * PODIUM_Y).toFloat()
    val w = size.width
    val top = Offset(center.x,y)
    // Split the extra height between the two tiers to keep the base in place.
    val step = minOf(w*0.135f,size.height*0.09f) + size.height*0.015f
    val base = y+step
    drawRect(Brush.verticalGradient(
        0f to Color.White, 0.4f to Color(0xFFE1F4FF), 1f to Color(0xFF83CAFA),
    ))
    withTransform({ translate(shake.x, shake.y) }) {
    val shadow = Offset(center.x,base+step+w*0.018f)
    withTransform({ scale(1f,0.23f,shadow) }) {
        val radius = w*0.47f
        drawCircle(Brush.radialGradient(
            0f to Color(0x554764AD), 0.73f to Color(0x454764AD), 1f to Color(0x004764AD),
            center = shadow, radius = radius,
        ),radius,shadow)
    }
    tier(base,w*0.81f,step,false)
    drawOval(Color(0xFF890044),Offset(w*0.18f,base-w*0.079f),Size(w*0.64f,w*0.124f))
    tier(y,w*0.60f,step-w*0.022f,true)
    if (t >= CMTime.POUR_END) {
        val pose = cloverCoinPose(t, size.height.toDouble() / size.minDimension)
        if (pose.rise < 320.0) {
            val unit = size.minDimension / BEAM_DESIGN.toFloat()
            val hNorm = (pose.rise / 221.0).coerceIn(0.0, 1.45)
            val hEase = (pose.rise / 221.0).coerceIn(0.0, 1.0).let { 1.0 - (1.0 - it) * (1.0 - it) }
            // Closer to the podium -> larger surface area; higher in the air -> smaller, fainter umbra.
            val areaScale = lerp(1.0, 0.36, hEase) * (1.0 - 0.35 * remap(pose.rise, 221.0, 320.0))
            val heightFade = lerp(1.0, 0.30, hEase) * (1.0 - remap(pose.rise, 221.0, 320.0))
            // 3D projection of the spinning, tilting coin onto the podium plane.
            val projHalfW = pose.scale * (
                hypot(pose.face * 100.0 * cos(pose.roll), 100.0 * sin(pose.roll)) +
                    0.5 * pose.depth * abs(cos(pose.roll))
                )
            val flatness = abs(sin(pose.angle))
            val depthBase = lerp(6.8, 17.5, flatness) * pose.scale
            val spinDensity = lerp(0.80, 1.0, 0.55 * pose.face + 0.45 * flatness)
            val penAlpha = (heightFade * spinDensity).toFloat()
            if (penAlpha > 0.005f) {
                val penCenter = top + Offset((9f * hNorm * unit).toFloat(), (1.2f + 1.4f * hNorm).toFloat() * unit)
                val rx = (projHalfW * 1.02 * areaScale * unit).toFloat().coerceAtLeast(1f)
                val ry = (depthBase * areaScale * unit).toFloat().coerceAtLeast(1f)
                val penTone = Color(0xFF4D0024)
                withTransform({ scale(1f, ry / rx, penCenter) }) {
                    drawCircle(
                        Brush.radialGradient(
                            0f to penTone.copy(alpha = 0.36f * penAlpha),
                            0.55f to penTone.copy(alpha = 0.17f * penAlpha),
                            1f to Color.Transparent,
                            center = penCenter, radius = rx,
                        ),
                        rx, penCenter,
                    )
                }
            }
            val contact = ((1.0 - easeOutCubic((pose.rise / 85.0).coerceIn(0.0, 1.0))) * spinDensity).toFloat()
            if (contact > 0.005f) {
                val contactCenter = top + Offset((2f * hNorm * unit).toFloat(), 0.8f * unit)
                val crx = (projHalfW * 0.78 * areaScale * unit).toFloat().coerceAtLeast(1f)
                val cry = (depthBase * 0.58 * areaScale * unit).toFloat().coerceAtLeast(1f)
                val coreTone = Color(0xFF290012)
                withTransform({ scale(1f, cry / crx, contactCenter) }) {
                    drawCircle(
                        Brush.radialGradient(
                            0f to coreTone.copy(alpha = 0.38f * contact),
                            0.58f to coreTone.copy(alpha = 0.15f * contact),
                            1f to Color.Transparent,
                            center = contactCenter, radius = crx,
                        ),
                        crx, contactCenter,
                    )
                }
            }
        }
    }
    }
}

