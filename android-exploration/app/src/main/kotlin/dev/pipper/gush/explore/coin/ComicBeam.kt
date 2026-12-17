package dev.pipper.gush.explore.coin

import androidx.compose.ui.geometry.Offset
import androidx.compose.ui.geometry.Size
import androidx.compose.ui.graphics.Brush
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.Path
import androidx.compose.ui.graphics.drawscope.DrawScope
import androidx.compose.ui.graphics.drawscope.Stroke
import androidx.compose.ui.graphics.drawscope.clipRect
import androidx.compose.ui.graphics.drawscope.withTransform
import kotlin.math.PI
import kotlin.math.cos
import kotlin.math.min
import kotlin.math.sin

private val bands = listOf(
    Color(0xFF068CE1), Color(0xFF1FBBFA), Color(0xFF61D2FF),
    Color(0xFFA3E4FF), Color(0xFFE7F9FF),
)

/** Draw the two ends in the same local coordinates. The tip is at +1 on Y,
 * with the fins pointing back along the column. All motion follows coin time. */
private fun DrawScope.cap(xRadius: Float, yRadius: Float, y: Float, tail: Boolean,
                          layer: Int, t: Double, paint: Color) {
    withTransform({
        translate(0f,y)
        scale(xRadius, if (tail) -yRadius else yRadius, Offset.Zero)
    }) {
        val neck = (0.5f - layer*0.046f) * (if (tail) 1f else 1f / (1f + 0.14f * easeOutCubic(remap(t,CMTime.IMPACT,CMTime.IMPACT+0.075)).toFloat()))
        val r = 1f-layer*0.064f
        val shape = Path().apply {
            moveTo(-neck,-1.64f)
            cubicTo(-neck,-1.16f,-r,-0.76f,-r,0f)
            cubicTo(-r,0.57f*r,-0.54f*r,r,0f,r)
            cubicTo(0.54f*r,r,r,0.57f*r,r,0f)
            cubicTo(r,-0.76f,neck,-1.16f,neck,-1.64f)
            close()
        }
        drawPath(shape,paint)
        for (side in -1..1 step 2) {
            val s = side.toFloat()
            val flick = (0.13*sin(t*33+side+layer*0.6)).toFloat()
            val fins = Path().apply {
                moveTo(s*r*0.96f,0.22f)
                quadraticTo(s*r*1.09f,-0.4f,s*r*0.87f,-0.94f+flick)
                lineTo(s*r*0.89f,-0.56f)
                quadraticTo(s*r*0.82f,-0.8f,s*(neck+0.07f),-1.47f-flick)
                lineTo(s*(neck+0.12f),-1.01f)
                lineTo(s*neck,-1.28f)
                lineTo(s*neck,-0.1f)
                close()
            }
            if (layer < 4) drawPath(fins,paint)
        }
        if (layer == 4) {
            // Small flame cuts curl inward from the bright leading crescent.
            val teeth = Path()
            for (i in 0..26) {
                val a = 0.23 + i*(PI-0.46)/26
                val length = (0.09+0.13*hash(i.toDouble(),17.0)+0.04*sin(t*45+i)).toFloat()
                val x = cos(a).toFloat()
                val v = sin(a).toFloat()
                teeth.moveTo(x*(r+0.014f)-v*0.047f,v*(r+0.014f)+x*0.047f)
                teeth.lineTo(x*(r-length)+0.028f,v*(r-length))
                teeth.lineTo(x*(r+0.014f)+v*0.047f,v*(r+0.014f)-x*0.047f)
                teeth.close()
            }
            drawPath(teeth,Color(0xFF9EDFFF))
        }
    }
}

/** Tapered comet-plume tail when the beam cuts off and drains from the sky. */
private fun DrawScope.tailCap(radius: Float, tailLen: Float, back: Float,
                              layer: Int, t: Double, paint: Color) {
    val neck = radius * (0.5f - layer * 0.046f)
    if (neck <= 0.5f || tailLen <= 1f) return
    val tipY = -tailLen * (1f - layer * 0.11f)
    withTransform({ translate(0f, back) }) {
        val plume = Path().apply {
            moveTo(-neck, 2f)
            lineTo(-neck, 0f)
            cubicTo(-neck * 0.86f, tipY * 0.28f, -neck * 0.22f, tipY * 0.68f, 0f, tipY)
            cubicTo(neck * 0.22f, tipY * 0.68f, neck * 0.86f, tipY * 0.28f, neck, 0f)
            lineTo(neck, 2f)
            close()
        }
        drawPath(plume, paint)
        if (layer < 4) {
            for (side in -1..1 step 2) {
                val sx = side.toFloat()
                val flick = (0.08 * sin(t * 44 + side * 1.7 + layer * 0.9)).toFloat()
                val wisp = Path().apply {
                    moveTo(sx * neck * 0.98f, 1f)
                    quadraticTo(sx * neck * 1.08f, tipY * 0.22f, sx * neck * (0.72f + flick * 0.3f), tipY * (0.58f + flick))
                    lineTo(sx * neck * 0.52f, tipY * 0.38f)
                    quadraticTo(sx * neck * 0.44f, tipY * 0.66f, sx * neck * 0.14f, tipY * (0.94f - flick * 0.5f))
                    lineTo(sx * neck * 0.12f, tipY * 0.46f)
                    close()
                }
                drawPath(wisp, paint)
            }
        }
        if (layer == 1 || layer == 3) {
            val drift = ((t * 5.0 + layer) % 1.0).toFloat()
            for (side in -1..1 step 2) {
                val sx = side.toFloat() * neck * (0.34f - 0.12f * layer / 3f)
                val sy = tipY * (0.92f + 0.38f * drift)
                val h = tailLen * 0.16f * (1f - drift)
                if (h > 2f) {
                    val spark = Path().apply {
                        moveTo(sx, sy - h)
                        lineTo(sx + neck * 0.055f, sy)
                        lineTo(sx, sy + h * 0.5f)
                        lineTo(sx - neck * 0.055f, sy)
                        close()
                    }
                    drawPath(spark, paint)
                }
            }
        }
    }
}

internal fun DrawScope.drawComicBeam(t: Double, flow: Double, top: Double, head: Double) {
    val time = CMTime
    val press = easeOutCubic(remap(t,time.IMPACT,time.IMPACT+0.075)).toFloat()
    val tip = (head + 4).toFloat()
    val start = top.toFloat()
    val length = tip-start
    if (length < 1) return
    val baseDrain = maxOf(0.76f, min(1f, length / 320f))
    val tailShrink = easeInQuad(remap(t, time.DRAIN_END - 0.06, time.DRAIN_END)).toFloat()
    val drain = baseDrain * (1f - tailShrink)
    val pulse = (1.0+0.018*sin(t*36)+0.011*sin(t*57)).toFloat()
    val radius = (109f+time.intensity(t).toFloat()*16f)*pulse*drain
    val bottom = tip-radius*(1f-press*0.96f)
    val tailLen = min(radius * 2.15f, length * 0.58f)
    val back = (start + tailLen).coerceAtMost(bottom)
    val endRadius = radius*(1+0.14f*press)
    val depth = radius*(1-0.25f*press)
    for ((layer,paint) in bands.withIndex()) {
        val half = radius*(0.5f-layer*0.046f)
        if (bottom > back) drawRect(paint,Offset(-half,back),Size(2*half,bottom-back))
        cap(endRadius,depth,bottom,false,layer,t,paint)
        tailCap(radius,tailLen,back,layer,t,paint)
    }
    if (bottom-back > 2.6f*radius) {
        clipRect(-radius,back+radius,radius,bottom-1.6f*radius) {
            val streak = Brush.verticalGradient(listOf(Color(0x006FCFFF),Color(0x6683D7FF)),0f,128f)
            for (i in 0..6) {
                val y = start + ((i*285+flow*1680)%1995).toFloat()
                val x = (sin(i*2.7)*radius*0.11).toFloat()
                withTransform({ translate(x,y) }) {
                    drawPath(Path().apply {
                        moveTo(-15f,0f); lineTo(14f,0f)
                        quadraticTo(19f,188f,1f,108f)
                        quadraticTo(-18f,169f,-15f,0f)
                    },streak)
                }
            }
        }
    }
}

/** A short flat starburst where the rounded leading edge meets the podium. */
internal fun DrawScope.drawComicContact(t: Double) {
    val u = remap(t,CMTime.IMPACT,CMTime.IMPACT+0.23)
    if (u <= 0 || u >= 1) return
    val p = Offset(0f,Choreo.GROUND.toFloat()-8f)
    val size = (100+110*easeOutCubic(u)).toFloat()
    val alpha = (1-u*u).toFloat()
    for (i in 0..10) {
        val a = (i+0.5)*PI/11
        val x = cos(a).toFloat()
        val y = -sin(a).toFloat()
        val from = p+Offset(x,y)*size*0.62f
        val to = p+Offset(x,y)*size*(0.87f+0.18f*sin(i*7f))
        val d = Offset(y,-x)*(9f*alpha)
        drawPath(Path().apply {
            moveTo(from.x+d.x,from.y+d.y)
            lineTo(to.x,to.y)
            lineTo(from.x-d.x,from.y-d.y)
            close()
        },Color.White.copy(alpha=alpha))
    }
    drawOval(Color.White.copy(alpha=alpha),p-Offset(size,size*0.11f),
        Size(size*2,size*0.22f),style=Stroke(5f*alpha))
}
