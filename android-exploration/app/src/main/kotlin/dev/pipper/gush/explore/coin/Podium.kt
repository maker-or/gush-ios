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
import kotlin.math.PI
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

internal fun DrawScope.drawPodium(t: Double) {
    val y = (size.height * PODIUM_Y).toFloat()
    val w = size.width
    val top = Offset(center.x,y)
    // Split the extra height between the two tiers to keep the base in place.
    val step = minOf(w*0.135f,size.height*0.09f) + size.height*0.015f
    val base = y+step
    drawRect(Brush.verticalGradient(
        0f to Color.White, 0.4f to Color(0xFFE1F4FF), 1f to Color(0xFF83CAFA),
    ))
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
    if (t >= CMTime.DRAIN_END) {
        val lift = sin(PI * remap(t, CMTime.DRAIN_END, CMTime.COIN_LAND)).toFloat()
        val unit = size.minDimension / BEAM_DESIGN.toFloat()
        drawOval(Color.Black.copy(alpha = 0.22f - lift * 0.16f),
            top - Offset(77f * unit, 6f * unit), Size(154f * unit, 13f * unit))
    }
}

internal fun DrawScope.drawStrike(t: Double) {
    if (t < CMTime.IMPACT || t >= CMTime.POUR_END + 0.13) return
    val strength = (1 - remap(t, CMTime.POUR_END, CMTime.POUR_END + 0.13)).toFloat()
    val p = Offset(0f, Choreo.GROUND.toFloat() - 8f)
    val radius = 135f + 87f * (1 - remap(t, CMTime.IMPACT, CMTime.IMPACT + 0.16)).toFloat()
    withTransform({ scale(1f,0.17f,p) }) {
        drawCircle(Brush.radialGradient(listOf(Color.White,Color(0xFF9FF9FF),Color(0x003AD8FF)),p,radius),
            radius,p,alpha = strength)
    }
    drawCircle(Brush.radialGradient(listOf(Color.White,Color(0x8888F6FF),Color(0x0088F6FF)),p,88f),
        88f,p,alpha = strength)
}
