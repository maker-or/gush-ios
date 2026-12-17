package dev.pipper.gush.explore.coin

import androidx.compose.ui.geometry.Offset
import androidx.compose.ui.geometry.Rect
import androidx.compose.ui.graphics.Brush
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.Path
import androidx.compose.ui.graphics.drawscope.DrawScope
import androidx.compose.ui.graphics.drawscope.Stroke
import androidx.compose.ui.graphics.drawscope.clipPath
import androidx.compose.ui.graphics.drawscope.rotate
import androidx.compose.ui.graphics.drawscope.translate
import androidx.compose.ui.graphics.drawscope.withTransform
import kotlin.math.PI
import kotlin.math.abs
import kotlin.math.cos
import kotlin.math.hypot
import kotlin.math.sin

private val forest = Color(0xFF074C33)
private val lime = Color(0xFFB8FF10)
private val ice = Color(0xFFF5FFD6)
private val leaf = Path().apply {
    moveTo(0f,0f)
    cubicTo(-10f,-6f,-32f,-24f,-25f,-42f)
    cubicTo(-20f,-56f,-5f,-55f,0f,-44f)
    cubicTo(7f,-55f,21f,-55f,25f,-42f)
    cubicTo(32f,-24f,10f,-6f,0f,0f)
}

/** Orthographic projection of a short cylinder. The face foreshortens as
 * the edge opens, with the centre following the lowest point of the rim. */
internal fun DrawScope.drawCloverCoin(t: Double) {
    val hit = CMTime.DRAIN_END
    val land = CMTime.COIN_LAND
    val flip = easeOutCubic(remap(t,hit,land))
    val rebound = remap(t,land,land+0.36)
    val wobble = sin(PI*2.5*rebound)*(1-rebound)
    val angle = if (t < hit) 1.47+(t-hit)*15 else lerp(1.47,4*PI+0.73,flip)+0.18*wobble
    val roll = lerp(PI/2,0.67,easeInQuad(remap(t,hit,land)))+0.09*wobble
    val scale = lerp(0.68,1.08,easeOutCubic(remap(t,hit,CMTime.COIN_PEAK))).toFloat()
    val face = abs(cos(angle)).toFloat().coerceAtLeast(0.003f)
    val depth = (32*abs(sin(angle))).toFloat()
    val direction = if (sin(2*angle) >= 0) 1f else -1f
    val extent = (100*hypot(face*sin(roll),cos(roll))+depth/2*sin(roll))*scale
    val rise = when {
        t < hit -> (1-easeInQuad(remap(t,CMTime.POUR_END,hit)))*(size.height/size.minDimension*380+370)
        t < CMTime.COIN_PEAK -> 221*easeOutCubic(remap(t,hit,CMTime.COIN_PEAK))
        else -> 221*(1-easeInQuad(remap(t,CMTime.COIN_PEAK,land)))
    }
    val y = (Choreo.GROUND-8-extent-rise).toFloat()
    withTransform({
        translate(0f,y)
        rotate((roll*180/PI).toFloat(),Offset.Zero)
        scale(scale,scale,Offset.Zero)
    }) {
        val front = -direction*depth/2
        val radius = face*100
        // The side wall joins two elliptical rims along their common tangents.
        val side = Path().apply {
            addOval(Rect(front-radius,-100f,front+radius,100f))
            addOval(Rect(-front-radius,-100f,-front+radius,100f))
            addRect(Rect(-depth/2,-100f,depth/2,100f))
        }
        drawPath(side,Brush.verticalGradient(listOf(forest,Color(0xFF47B900),Color(0xFF087735),forest),-100f,100f))
        clipPath(side) {
            for (i in 0..14) {
                val a = PI*(i/14.0-0.5)
                val x = direction*radius*cos(a).toFloat()
                val v = 100*sin(a).toFloat()
                drawLine(forest,Offset(x+front,v),Offset(x-front,v),2.4f)
            }
        }
        withTransform({
            translate(front,0f)
            scale(face,1f,Offset.Zero)
        }) {
            val center = Offset.Zero
            drawCircle(forest,100f,center)
            drawCircle(Brush.horizontalGradient(listOf(ice,lime,Color(0xFF18CD19),forest),-100f,107f),97f,center)
            drawCircle(Brush.horizontalGradient(listOf(lime,Color(0xFF45ED05),Color(0xFF00A637)),-90f,95f),92f,center)
            drawCircle(Color(0xFF087128),81f,center)
            drawCircle(Brush.radialGradient(listOf(Color(0xFFBDFF00),Color(0xFF62EF00),Color(0xFF06AF36)),
                Offset(-42f,-28f),135f),77f,center)
            rotate(-49f,center) {
                // The stem and four lobes sit above a dark, offset bevel.
                val stem = Path().apply {
                    moveTo(0f,0f); cubicTo(-9f,27f,-27f,49f,-14f,65f)
                    quadraticTo(-5f,71f,1f,60f); cubicTo(-16f,47f,1f,22f,0f,0f)
                }
                drawPath(stem,forest,style=Stroke(4f))
                drawPath(stem,lime)
                for (i in 0..3) rotate(45f+90f*i,center) {
                    translate(0f,4f) { drawPath(leaf,Color(0xFF288E13)) }
                    drawPath(leaf,Brush.verticalGradient(listOf(Color(0xFFE6FF49),lime),-54f,0f))
                    drawPath(leaf,Color(0xFF54AD0C),style=Stroke(1.8f))
                    drawCircle(ice.copy(alpha=0.88f),3.4f,Offset(-15f,-44f))
                }
            }
            val sheen = (-152+306*remap(t,land+0.04,land+0.48)).toFloat()
            clipPath(Path().apply { addOval(Rect(center,96f)) }) {
                rotate(13f,center) {
                    for ((x,width) in listOf(-42f to 10f,-24f to 3f,sheen to 18f)) {
                        drawLine(Color.White.copy(alpha=0.44f),Offset(x,-110f),Offset(x,110f),width)
                    }
                }
            }
        }
    }
    val shine = easeOutBack(remap(t,land+0.08,land+0.37)).toFloat()
    if (shine <= 0) return
    for ((x,v,r) in listOf(Triple(-111f,-66f,17f),Triple(-83f,-93f,9f),Triple(102f,54f,13f))) {
        translate(x,y+v) {
            val h = r*shine
            val star = Path().apply {
                moveTo(0f,-h); quadraticTo(2f,-2f,h*0.75f,0f)
                quadraticTo(2f,2f,0f,h); quadraticTo(-2f,2f,-h*0.75f,0f)
                quadraticTo(-2f,-2f,0f,-h)
            }
            drawPath(star,Color.White)
        }
    }
}
