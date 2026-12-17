package dev.pipper.gush.explore.coin

import android.view.HapticFeedbackConstants
import androidx.compose.foundation.Canvas
import androidx.compose.foundation.background
import androidx.compose.foundation.clickable
import androidx.compose.foundation.interaction.MutableInteractionSource
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.navigationBarsPadding
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.layout.statusBarsPadding
import androidx.compose.foundation.layout.widthIn
import androidx.compose.foundation.layout.WindowInsets
import androidx.compose.foundation.layout.navigationBars
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.DisposableEffect
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableDoubleStateOf
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.setValue
import androidx.compose.runtime.withFrameNanos
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.geometry.Offset
import androidx.compose.ui.geometry.Size
import androidx.compose.ui.graphics.Brush
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.Path
import androidx.compose.ui.graphics.StrokeCap
import androidx.compose.ui.graphics.StrokeJoin
import androidx.compose.ui.graphics.TransformOrigin
import androidx.compose.ui.graphics.drawscope.DrawScope
import androidx.compose.ui.graphics.drawscope.Fill
import androidx.compose.ui.graphics.drawscope.Stroke
import androidx.compose.ui.graphics.graphicsLayer
import androidx.compose.ui.graphics.nativeCanvas
import androidx.compose.ui.graphics.drawscope.translate
import androidx.compose.ui.graphics.drawscope.clipRect
import androidx.compose.ui.layout.positionInRoot
import androidx.compose.ui.layout.onGloballyPositioned
import kotlin.math.sign
import androidx.compose.ui.graphics.drawscope.rotate
import androidx.compose.ui.text.withStyle
import androidx.compose.ui.text.buildAnnotatedString
import androidx.compose.ui.text.SpanStyle
import androidx.compose.ui.graphics.drawscope.clipPath
import androidx.compose.ui.graphics.drawscope.scale
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.platform.LocalDensity
import androidx.compose.ui.platform.LocalView
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.style.TextAlign
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import kotlin.math.PI
import kotlin.math.abs
import kotlin.math.cos
import kotlin.math.min
import kotlin.math.sin

/**
 * The whole tick flow, as it runs in the iOS app. Three states:
 *  1. Talking: the recording screen. The shape in the middle listens: it swells and ripples with
 *     your voice (the phone's mic, measured live; nothing is kept).
 *  2. Sealing: you press the tick and the chest's front closes over the screen, seen so close
 *     that it's just wood: the lid's boards come down from the top, the body's rise from the
 *     bottom, and they shut together across the middle on the gold band. The lock pops in from
 *     outside the phone, from us, onto the wood. Then the view slowly pulls back to show the whole
 *     chest, exactly as Home draws it. The ring sweeps round it and the clock rolls up, lands
 *     on a small-lettered 2h : 00m, sticks there a couple of seconds, then a sharp tick and
 *     the ring starts going down as the countdown runs. The words: your thoughts are sealed
 *     & safe, yours alone to open. Then Continue.
 *  3. Reward: Continue clears the screen and the pour falls in; the moment ends on the coin.
 *     Tap anywhere once it has settled to talk again.
 */
internal object Flow {
    const val CHEST_Y = 0.47f // the chest's centre, down the screen, once it's pulled back
    const val SEAM = 0.4575f // the middle of the gold band, down the chest
    const val CLOSE = 0.05 // the two halves start moving in…

    // the beats (SealFeedback's sounds and haptics follow them)
    var closeLen = 0.45 // how long the halves take to shut
    var lockGap = 0.2 // the pause before the lock comes
    var lockLen = 0.22 // how long the lock takes to land
    var lockFrom = 1.3 // how big the lock starts, against its size on the chest
    var hold = 0.3 // the pause on the close-up before pulling back
    var zoomLen = 1.3 // how long the pull back takes
    const val LOCK_SIZE = 0.75 // the lock on the chest here, against Home's
    var closeW = 2.8 // how wide the chest is, against the screen, while it's closing
    fun reset() { closeLen = 0.45; lockGap = 0.2; lockLen = 0.22; lockFrom = 1.3; hold = 0.3; zoomLen = 1.3; closeW = 2.8 }

    val SHUT get() = CLOSE + closeLen // …and shut together
    val LOCK get() = SHUT + lockGap // the lock pops in from us…
    val LOCKED get() = LOCK + lockLen // …and lands on the wood
    val ZOOM get() = LOCKED + hold // the view slowly pulls back
    val ZOOMED get() = ZOOM + zoomLen
    val RING_IN get() = ZOOMED + 0.05 // the ring sweeps on, the clock rolling up with it
    val RING_DONE get() = RING_IN + 0.9
    const val TWO_HOUR_HOLD = 2.0 // how long "2h : 00m" sticks there, ring full, before the countdown resumes
    val DRAIN_START get() = RING_DONE + TWO_HOUR_HOLD // the tick+haptic lands here; the ring starts going down and the timer starts ticking
    val WORDS get() = ZOOMED - 0.2 // the headline
    val BODY get() = RING_DONE // the line under the clock
    val BUTTON get() = RING_DONE + 0.25 // and Continue
    const val GLINT_EVERY = 3.2 // a light runs over the gold now and then
    const val RING_POP = 210.0 / 124.0 // the dial here, against Home's

    const val COVERED = 2.45 // remove the seal only under solid cloud
    const val CHARGE = COVERED + 0.12
    const val COMPRESS = CHARGE + 4.0
    const val RELEASE = COMPRESS + 1.25
    const val LAUNCHED = RELEASE + 0.12
    // The beam spends about a second accelerating above the viewport.
    const val COIN = RELEASE - 0.96
    // Speed up only the visible flight. Both screens use the same clock, including
    // its inverse so lab scrubbing and audio remain aligned across the speed change.
    const val FLIGHT = 0.50
    const val ENTRY = (RELEASE - COIN) * CMTime.PACE
    fun coinTime(out: Double) = when {
        out < RELEASE -> (out - COIN) * CMTime.PACE
        out < RELEASE + FLIGHT -> lerp(ENTRY, CMTime.IMPACT, (out - RELEASE) / FLIGHT)
        else -> CMTime.IMPACT + (out - RELEASE - FLIGHT) * CMTime.PACE
    }
    fun elapsed(t: Double) = when {
        t < ENTRY -> COIN + t / CMTime.PACE
        t < CMTime.IMPACT -> RELEASE + FLIGHT * remap(t, ENTRY, CMTime.IMPACT)
        else -> RELEASE + FLIGHT + (t - CMTime.IMPACT) / CMTime.PACE
    }
    fun charge(out: Double) = remap(out, CHARGE, COMPRESS)
    fun compression(out: Double) = easeInOutQuad(remap(out, COMPRESS, RELEASE))
    fun launch(out: Double) = easeOutCubic(remap(out, RELEASE, LAUNCHED))
    const val WAIT_SECONDS = 2 * 60 * 60 // the sticker unlocks after two hours

    // today's commitment, for the words after the coin (made up here: in the app it's the day's real count)
    const val TALKS_DONE = 1
    const val TALKS_A_DAY = 2

}

private enum class Stage { Talking, Timing, Reward }

private val RingTop = Color(0xFFD65C12)
private val RingBottom = Color(0xFFFFAD00)
private val ChestGold = Color(0xFFFFC900)
private val ChestGoldDeep = Color(0xFFDB9E00)
private val ChestWood = Color(0xFFB05729)
private val ChestWoodLight = Color(0xFFD47036)
private val ChestInk = Color(0xFF4D2108)
private val TickGreen = Color(0xFF0A6129)
private val TickGlass = Color(0xFF4DDB80)
private val Muted = Color(0xFF8C8580)

@Composable
fun TickFlowScreen(go: (Screen) -> Unit) {
    val context = LocalContext.current
    val view = LocalView.current
    val gas = remember { gasWake() }
    val sound = remember { CoinSound(context) }
    val haptics = remember { CoinHaptics(context) }
    val seal = remember { SealFeedback(context) }
    val mic = remember { VoiceLevel() }
    var micAllowed by remember {
        mutableStateOf(androidx.core.content.ContextCompat.checkSelfPermission(context, android.Manifest.permission.RECORD_AUDIO) ==
            android.content.pm.PackageManager.PERMISSION_GRANTED)
    }
    val askMic = androidx.activity.compose.rememberLauncherForActivityResult(
        androidx.activity.result.contract.ActivityResultContracts.RequestPermission(),
    ) { micAllowed = it }
    DisposableEffect(Unit) { onDispose { sound.release(); haptics.stop(); seal.stop(); seal.release(); mic.stop() } }

    var stage by remember { mutableStateOf(Stage.Talking) }
    var talkTime by remember { mutableDoubleStateOf(0.0) } // recording clock
    var ambient by remember { mutableDoubleStateOf(0.0) }
    var level by remember { mutableDoubleStateOf(0.0) } // your voice, 0–1
    var since by remember { mutableDoubleStateOf(0.0) } // seconds since the tick (the countdown runs from here)
    var out by remember { mutableDoubleStateOf(0.0) } // seconds since Continue
    var coinT by remember { mutableDoubleStateOf(0.0) } // the coin moment's own timeline

    LaunchedEffect(Unit) { if (!micAllowed) askMic.launch(android.Manifest.permission.RECORD_AUDIO) }
    LaunchedEffect(micAllowed, stage) { if (micAllowed && stage == Stage.Talking) mic.start() else mic.stop() }

    fun restart() {
        haptics.stop(); sound.stop(); seal.stop()
        stage = Stage.Talking; talkTime = 0.0; since = 0.0; out = 0.0; coinT = 0.0
    }

    LaunchedEffect(Unit) {
        var last = -1L
        while (true) {
            withFrameNanos { now ->
                val dt = if (last < 0) 0.0 else min(0.05, (now - last) / 1e9)
                last = now
                ambient += dt
                if (stage == Stage.Talking || since < Flow.SHUT) {
                    // it keeps listening until the lid is down
                    if (stage == Stage.Talking) talkTime += dt
                    level = if (micAllowed) mic.level else voice(talkTime + since)
                }
                if (stage != Stage.Talking) {
                    // the seal's sounds and feel play on until Continue
                    if (stage == Stage.Timing) seal.onAdvance(since, since + dt)
                    since += dt
                }
                if (stage == Stage.Reward) {
                    haptics.charge(out, out + dt)
                    out += dt
                    var advancing = false
                    if (out >= Flow.COIN && coinT < CMTime.TOTAL) {
                        val prev = coinT
                        val next = min(CMTime.TOTAL, Flow.coinTime(out))
                        haptics.onAdvance(prev, next)
                        sound.onAdvance(prev, next)
                        coinT = next
                        advancing = true
                    }
                    sound.update(coinT, CMTime.PACE, advancing || out < Flow.COIN, true, out)
                }
            }
        }
    }

    val density = LocalDensity.current
    val showSeal = stage == Stage.Timing || (stage == Stage.Reward && out < Flow.COVERED)
    Box(
        Modifier
            .fillMaxSize()
            .background(Paper)
            .clickable(interactionSource = remember { MutableInteractionSource() }, indication = null) {
                if (stage == Stage.Reward && coinT >= CMTime.COIN_LAND + 0.45) restart()
            },
    ) {
        // 1. the recording screen (swallowed, piece by piece, once you press the tick)
        if (stage == Stage.Talking || since < Flow.SHUT) Column(
            Modifier.fillMaxSize().statusBarsPadding().navigationBarsPadding(),
            horizontalAlignment = Alignment.CenterHorizontally,
        ) {
            Text(
                "%d:%02d".format(talkTime.toInt() / 60, talkTime.toInt() % 60),
                color = Ink.copy(alpha = 0.62f), fontSize = 20.sp, fontWeight = FontWeight.SemiBold,
                modifier = Modifier.padding(top = 18.dp),
            )
            Spacer(Modifier.height(28.dp))
            Text(
                "What made today\nfeel like today?",
                color = Ink, fontSize = 32.sp, fontWeight = FontWeight.Bold, lineHeight = 36.sp,
                textAlign = TextAlign.Center,
                modifier = Modifier.padding(horizontal = 32.dp),
            )
            Box(Modifier.weight(1f).fillMaxWidth(), contentAlignment = Alignment.Center) {
                VoiceDrawing(level, talkTime, ambient)
            }
            Row(
                Modifier.widthIn(max = 320.dp).fillMaxWidth().padding(horizontal = 20.dp).padding(bottom = 8.dp),
                horizontalArrangement = Arrangement.SpaceBetween,
                verticalAlignment = Alignment.CenterVertically,
            ) {
                RoundButton(58, Paper) { drawCross(it) }
                RoundButton(66, TickGlass.copy(alpha = 0.45f), onClick = {
                    if (stage == Stage.Talking) {
                        view.performHapticFeedback(HapticFeedbackConstants.VIRTUAL_KEY)
                        stage = Stage.Timing
                    }
                }) { drawTick(it) }
                RoundButton(58, Paper) { drawPause(it) }
            }
        }

        // the chest: its front closing over the screen, close up, then the view pulling back to all of it
        if (showSeal) Canvas(Modifier.fillMaxSize()) { drawSeal(since, ambient) }

        // 2. the words, once it has locked itself
        if (showSeal) SealWords(since, continueEnabled = stage == Stage.Timing) {
            view.performHapticFeedback(HapticFeedbackConstants.VIRTUAL_KEY)
            stage = Stage.Reward
        }

        val menuAlpha = if (stage == Stage.Reward && out >= Flow.COVERED) {
            easeOutCubic(remap(coinT, CMTime.COIN_LAND, CMTime.COIN_LAND + 0.35)).toFloat()
        } else 1f
        if (menuAlpha > 0.01f) {
            ScreenMenu(
                Screen.Flow, go,
                Modifier.align(Alignment.TopStart).statusBarsPadding().padding(10.dp).graphicsLayer { alpha = menuAlpha },
            )
        }

        // 3. The clouds hide the handoff. The beam draws over them in the same frame.
        if (stage == Stage.Reward) {
            Canvas(Modifier.fillMaxSize()) {
                if (out >= Flow.COVERED) drawPodium(coinT, sceneShakeOffset(coinT, ambient, size.minDimension / BEAM_DESIGN))
                if (gas != null) gas(this, out, coinT) else drawCloudWake(out, coinT)
                if (out >= Flow.COVERED) {
                    if (gas == null) drawVapor(coinT, front = false)
                    CoinMomentScene(t = coinT, ambient = ambient, space = true, palette = CoinPalette.Colour, head = BeamHead.Comic, cartoon = gas != null, podium = true)
                        .draw(this, paintPaper = false)
                    if (gas == null) drawVapor(coinT, front = true)
                }
            }
            if (coinT >= CMTime.COIN_LAND) CoinWords(coinT, Flow.TALKS_DONE, Flow.TALKS_A_DAY)
        }
    }
}

/** The slam knocks a puff of confetti out of the seam, in the chest's and Gush's colours. */
private fun DrawScope.drawConfetti(t: Double, at: Offset, pop: Float) {
    if (t <= 0 || t > 0.9) return
    val colours = listOf(RingTop, RingBottom, ChestGold, Color(0xFF8F57FA), Color(0xFFE58AD8))
    for (k in 0 until 16) {
        val side = if (k % 2 == 0) -1 else 1
        val speed = 260 + (k * 37 % 140)
        val ang = (10 + (k * 23 % 55)) * PI / 180
        val vx = side * cos(ang) * speed
        val vy = -sin(ang) * speed
        val x = at.x + (vx * t).dp.toPx() * pop / 1.7f
        val y = at.y + ((vy * t + 520 * t * t)).dp.toPx() * pop / 1.7f
        val a = (1 - remap(t, 0.5, 0.9)).toFloat()
        val w = (5 + k % 3 * 2).dp.toPx()
        rotate((t * 600 * side + k * 40).toFloat(), Offset(x.toFloat() + 0f, y.toFloat())) {
            drawRect(colours[k % colours.size].copy(alpha = a), Offset(x.toFloat() - w / 2, y.toFloat() - w / 4), Size(w, w / 2))
        }
    }
}

/**
 * The sealing, start to finish, at [since] seconds after the tick. This is the one place to
 * replace or rework it. The flow and the seal lab both draw it from here.
 */
internal fun DrawScope.drawSeal(since: Double, ambient: Double) {
    val remaining = Flow.WAIT_SECONDS - since
    val glintAt = (since - Flow.BUTTON).let { if (it < 0) -1.0 else (it % Flow.GLINT_EVERY) / 0.6 }
            val w = size.width.toDouble()
            val h = size.height.toDouble()
            val unit = 124.dp.toPx() * 0.74 * 46 / 62 // the chest's width at pop 1
            // close up: so wide that its boards fill the screen, the seam across the middle
            val bigPop = w * Flow.closeW / unit
            val bigH = bigPop * unit * 43 / 46
            val bigCentre = Offset((w / 2).toFloat(), (h / 2 + (0.5 - Flow.SEAM) * bigH).toFloat())
            val smallPop = Flow.RING_POP // still once it's in place: no breathing
            val smallCentre = Offset((w / 2).toFloat(), (h * Flow.CHEST_Y).toFloat())
            // pulling back: even in scale, so it reads as one steady move away
            val zoom = easeInOutCubic(remap(since, Flow.ZOOM, Flow.ZOOMED))
            val pop = kotlin.math.exp(lerp(kotlin.math.ln(bigPop), kotlin.math.ln(smallPop), zoom))
            val zk = (bigPop - pop) / (bigPop - smallPop) // how far the centre has moved, matched to the scale
            val c = Offset(lerp(bigCentre.x.toDouble(), smallCentre.x.toDouble(), zk).toFloat(),
                lerp(bigCentre.y.toDouble(), smallCentre.y.toDouble(), zk).toFloat())
            // closing: the halves come in from off the edges, speeding up, and shut
            val close = easeInCubic(remap(since, Flow.CLOSE, Flow.SHUT))
            val apart = ((1 - close) * h * 0.75).toFloat()
            val seam = (c.y + (Flow.SEAM - 0.5) * pop * unit * 43 / 46).toFloat()
            // a jolt as they shut, a smaller one as the lock lands
            fun jolt(at: Double, amount: Double): Float {
                val k = remap(since, at, at + 0.28)
                return if (k <= 0 || k >= 1) 0f else (sin(k * 50) * (1 - k) * amount).dp.toPx()
            }
            val shake = jolt(Flow.SHUT, 7.0) + jolt(Flow.LOCKED, 4.0)
            // the lock: from us, big and out past the edges of the phone, down onto the wood
            val lk = remap(since, Flow.LOCK, Flow.LOCKED)
            val lock = when {
                lk <= 0 -> 0.0
                lk < 1 -> lerp(Flow.lockFrom, 1.0, easeInCubic(lk))
                else -> 1 + 0.06 * sin(remap(since, Flow.LOCKED, Flow.LOCKED + 0.25) * PI) * (1 - remap(since, Flow.LOCKED, Flow.LOCKED + 0.25))
            }
            // the clock freezes while "2h : 00m" is shown; after the hold it resumes and the
            // ring starts going down with the real remaining fraction
            val ringEase = easeInOutCubic(remap(since, Flow.RING_IN, Flow.RING_DONE))
            val clockSince = if (since <= Flow.DRAIN_START) since
                else Flow.RING_DONE + (since - Flow.DRAIN_START)
            val clockRemaining = Flow.WAIT_SECONDS - clockSince
            fun dial(withLock: Boolean) = drawDial(
                centre = Offset(c.x, c.y + shake),
                pop = pop.toFloat(),
                sweep = ringEase * left(clockSince),
                textAlpha = easeOutCubic(remap(since, Flow.RING_IN, Flow.RING_IN + 0.2)).toFloat(),
                // after the tick, floor the minutes so it drops straight to 1h : 59m: with no
                // seconds shown, rounding up would sit on 2h : 00m for a minute with no visible change
                time = when {
                    since < Flow.RING_DONE -> clockHM(remaining * ringEase)
                    since < Flow.DRAIN_START -> clockHM(clockRemaining)
                    else -> clockHM(clockRemaining, roundUp = false)
                },
                note = "", noteAlpha = 0f,
                glint = if (glintAt in 0.0..1.0) glintAt.toFloat() else -1f,
                tickPulse = 0f, // no pulse each second: it sits still
                lock = if (withLock) (lock * Flow.LOCK_SIZE).toFloat() else 0f,
                showRing = since >= Flow.RING_IN,
            )
            if (close < 1) {
                // closing: each half drawn apart, clipped to its side of the seam
                translate(top = -apart) { clipRect(bottom = seam) { dial(false) } }
                translate(top = apart) { clipRect(top = seam) { dial(false) } }
            } else dial(true)
}

/** The words over the sealing, and Continue: they come in once the chest has locked itself. */
@Composable
internal fun SealWords(since: Double, continueEnabled: Boolean, onContinue: () -> Unit) {
    val density = LocalDensity.current
    fun appear(at: Double, len: Double = 0.4) = easeOutCubic(remap(since, at, at + len))
    fun rises(at: Double) = Modifier.graphicsLayer {
        val k = appear(at)
        alpha = k.toFloat()
        translationY = with(density) { ((1 - k) * 18).dp.toPx() }
    }
    androidx.compose.foundation.layout.BoxWithConstraints(Modifier.fillMaxSize()) {
        val chestY = maxHeight * Flow.CHEST_Y
        Column(
            // sits just above the ring (its top is 105dp above the chest's centre), not stranded at the screen's top
            Modifier.fillMaxWidth().padding(top = chestY - 205.dp),
            horizontalAlignment = Alignment.CenterHorizontally,
        ) {
            // first: what you said is safe
            Text("Today's thoughts are", color = Ink, fontSize = 28.sp, fontWeight = FontWeight.Bold, modifier = rises(Flow.WORDS))
            Text("sealed & safe", color = RingTop, fontSize = 36.sp, fontWeight = FontWeight.Black, modifier = rises(Flow.WORDS + 0.12))
        }
        Text(
            buildAnnotatedString {
                // then: yours alone, and it'll wait here. No time or sticker here: the timer
                // above already says when, and they already know about the sticker.
                withStyle(SpanStyle(color = Ink, fontWeight = FontWeight.Black)) { append("Only you") }
                withStyle(SpanStyle(color = Muted)) { append(" can open this.\nIt'll be here when you come back.") }
            },
            fontSize = 18.sp, fontWeight = FontWeight.SemiBold, textAlign = TextAlign.Center,
            modifier = Modifier.fillMaxWidth().padding(horizontal = 28.dp)
                .padding(top = chestY + 105.dp * Flow.RING_POP.toFloat() / 1.7f + 62.dp).then(rises(Flow.BODY)),
        )
        Text(
            "Continue",
            color = Paper, fontSize = 18.sp, fontWeight = FontWeight.Bold, textAlign = TextAlign.Center,
            modifier = Modifier.align(Alignment.BottomCenter).navigationBarsPadding()
                .padding(horizontal = 28.dp).padding(bottom = 12.dp)
                .then(rises(Flow.BUTTON))
                .fillMaxWidth()
                .background(Ink, CircleShape)
                .clickable(enabled = continueEnabled && since >= Flow.BUTTON, onClick = onContinue)
                .padding(vertical = 17.dp),
        )
    }
}

/**
 * The words once the coin has landed: a cheer, then how far through today's commitment you are,
 * as words and as a row of coins (the ones you've earned today filled in gold). One left to go
 * says what's still owed; all done says today's complete.
 */
@Composable
private fun CoinWords(coinT: Double, done: Int, of: Int) {
    val density = LocalDensity.current
    fun rises(at: Double) = Modifier.graphicsLayer {
        val k = easeOutCubic(remap(coinT, at, at + 0.2))
        alpha = k.toFloat()
        translationY = with(density) { ((1 - k) * 16).dp.toPx() }
    }
    val start = CMTime.COIN_LAND + 0.12
    val complete = done >= of
    Column(
        Modifier.fillMaxWidth().statusBarsPadding().padding(top = 64.dp, start = 28.dp, end = 28.dp),
        horizontalAlignment = Alignment.CenterHorizontally,
    ) {
        Text(
            if (complete) "Today's done! \uD83C\uDF89" else "Nice one! \uD83C\uDF89",
            color = Ink, fontSize = 36.sp, fontWeight = FontWeight.Black, modifier = rises(start),
        )
        Spacer(Modifier.height(10.dp))
        Text(
            buildAnnotatedString {
                withStyle(SpanStyle(color = Color(0xFF9D004B), fontWeight = FontWeight.Black)) { append("$done of $of") }
                withStyle(SpanStyle(color = Color(0xFF48213F))) { append(" talks done today") }
            },
            fontSize = 22.sp, fontWeight = FontWeight.SemiBold, textAlign = TextAlign.Center, modifier = rises(start + 0.06),
        )
        Spacer(Modifier.height(14.dp))
        // a coin for each talk the day asks for: gold once earned, an empty ring until then
        Row(horizontalArrangement = Arrangement.spacedBy(10.dp), modifier = rises(start + 0.1)) {
            for (i in 0 until of) Canvas(Modifier.size(22.dp)) {
                val r = size.minDimension / 2
                if (i < done) {
                    drawCircle(Color(0xFF087128), r)
                    drawCircle(Color(0xFF93F71B), r * 0.78f)
                } else drawCircle(Color(0xFF48213F).copy(alpha = 0.45f), r - 1.5.dp.toPx(), style = Stroke(2.dp.toPx()))
            }
        }
        Spacer(Modifier.height(14.dp))
        Text(
            buildAnnotatedString {
                if (complete) {
                    withStyle(SpanStyle(color = Color(0xFF48213F))) { append("Every talk today, ") }
                    withStyle(SpanStyle(color = Ink, fontWeight = FontWeight.Black)) { append("kept") }
                    withStyle(SpanStyle(color = Color(0xFF48213F))) { append(" \u2728") }
                } else {
                    val left = of - done
                    withStyle(SpanStyle(color = Ink, fontWeight = FontWeight.Black)) { append(if (left == 1) "One more" else "$left more") }
                    withStyle(SpanStyle(color = Color(0xFF48213F))) { append(" and today is ") }
                    withStyle(SpanStyle(color = Color(0xFF9D004B), fontWeight = FontWeight.Black)) { append("complete") }
                    withStyle(SpanStyle(color = Color(0xFF48213F))) { append(" \u2728") }
                }
            },
            fontSize = 18.sp, fontWeight = FontWeight.SemiBold, textAlign = TextAlign.Center, modifier = rises(start + 0.16),
        )
        Spacer(Modifier.height(10.dp))
        Text(
            "Tap anywhere to talk again",
            color = Color(0xFF48213F).copy(alpha = 0.55f),
            fontSize = 13.sp, fontWeight = FontWeight.Medium,
            modifier = rises(CMTime.COIN_LAND + 0.55),
        )
    }
}

/** A pop with a little overshoot and settle: squash in, stretch past, land. */
private fun popScale(u: Double): Double {
    val k = remap(u, 0.0, 0.8)
    // squash a touch as it leaves the tick, stretch past on arrival, settle
    return 1 + 0.12 * sin(k * PI * 2.2) * (1 - k)
}

private fun left(since: Double) = (Flow.WAIT_SECONDS - since) / Flow.WAIT_SECONDS

private fun easeInOutCubic(t: Double) = if (t < 0.5) 4 * t * t * t else 1 - (-2 * t + 2).let { it * it * it } / 2

/** The time as "2h : 00m" (small h/m, spaced colon), in whole minutes. No seconds.
 *  Rounded up while it sticks at 2h : 00m; rounded down once running, so it reads 1h : 59m at the tick. */
private fun clockHM(remaining: Double, roundUp: Boolean = true): String {
    val minutes = remaining.coerceAtLeast(0.0) / 60
    val totalMinutes = (if (roundUp) kotlin.math.ceil(minutes) else kotlin.math.floor(minutes)).toInt()
    return "%dh : %02dm".format(totalMinutes / 60, totalMinutes % 60)
}

private fun DrawScope.drawDial(
    centre: Offset, pop: Float, sweep: Double, textAlpha: Float, time: String, note: String, noteAlpha: Float,
    glint: Float = -1f, tickPulse: Float = 0f,
    /** 0 shut, 1 swung open */
    lidOpen: Float = 0f,
    /** the lock's scale: 0 not on yet, 1 on */
    lock: Float = 1f,
    lockDrop: Float = 0f,
    /** drawn inside the open chest, behind its front: given the mouth's centre and width */
    inside: (DrawScope.(Offset, Float) -> Unit)? = null,
    /** 0: all of it; 1: what's behind anything going in (ring, open lid, mouth); 2: what's in front */
    layer: Int = 0,
    /** the countdown ring; off while the chest is filling the screen */
    showRing: Boolean = true,
    /** the hasp swinging down from the lid over the lock: 0 up, 1 down (overshoot allowed) */
    haspFlip: Float = 1f,
) {
    val back = layer != 2
    val front = layer != 1
    val ring = 124.dp.toPx() * pop
    if (ring <= 0f) return
    val width = 11.dp.toPx() * pop
    val topLeft = Offset(centre.x - ring / 2, centre.y - ring / 2)
    // open at the bottom: start half the 100° gap past 6 o'clock and run clockwise over the top
    val arc = 260f
    if (back && showRing) drawArc(RingBottom.copy(alpha = 0.18f), 140f, arc, false, topLeft, Size(ring, ring), style = Stroke(width, cap = StrokeCap.Round))
    if (back && sweep > 0) drawArc(
        Brush.verticalGradient(listOf(RingTop, RingBottom), startY = topLeft.y, endY = topLeft.y + ring),
        140f, (arc * sweep).toFloat(), false, topLeft, Size(ring, ring), style = Stroke(width, cap = StrokeCap.Round),
    )
    // the ring's leading end: a soft bead that pulses with each second
    if (back && sweep > 0 && tickPulse > 0f) {
        val ang = Math.toRadians(140.0 + arc * sweep)
        val p = Offset(centre.x + (cos(ang) * ring / 2).toFloat(), centre.y + (sin(ang) * ring / 2).toFloat())
        val k = tickPulse * tickPulse
        drawCircle(Color.White.copy(alpha = 0.55f * k), width * (0.35f + 0.25f * k), p)
    }
    // the chest, as on Home, in two parts: a lid that swings open on a hinge at the back, and the body
    val cw = ring * 0.74f * 46f / 62f
    val ch = cw * 43f / 46f
    val o = Offset(centre.x - cw / 2, centre.y - ch / 2)
    val hinge = 0.37f
    val theta = lidOpen * 165f * (PI / 180).toFloat() // open: swung right back, its inside standing tall
    val mouthDepth = ch * 0.3f * (lidOpen * lidOpen * (3 - 2 * lidOpen)).coerceIn(0f, 1.2f)
    val lidK = abs(cos(theta)) // how tall the lid looks from the front
    val r = 2.dp.toPx() * pop
    // y on the lid, measured up from the hinge, lands this far up from where the hinge is drawn
    val hingeY = o.y + hinge * ch - mouthDepth
    fun path(points: List<Pair<Float, Float>>, onLid: Boolean): Path = Path().apply {
        points.forEachIndexed { i, (x, y) ->
            val px = o.x + x * cw
            val py = if (onLid) hingeY - (hinge - y) * ch * lidK else o.y + y * ch
            if (i == 0) moveTo(px, py) else lineTo(px, py)
        }
        close()
    }
    fun fill(p: Path, color: Color, round: Float) {
        drawPath(p, color, style = Fill)
        drawPath(p, color, style = Stroke(round, join = StrokeJoin.Round))
    }
    val lidFrame = listOf(0.164f to 0f, 0.836f to 0f, 1f to 0.29f, 0.988f to hinge, 0.012f to hinge, 0f to 0.29f)
    val lidBoards = listOf(0.29f to 0f, 0.71f to 0f, 0.875f to 0.366f, 0.125f to 0.366f)
    val inner = theta > PI / 2
    // open: the lid stands behind the mouth with its inside to us, and the mouth is dark
    if (back && inner) {
        fill(path(lidFrame, true), ChestGoldDeep, r * 2)
        fill(path(lidBoards, true), androidx.compose.ui.graphics.lerp(ChestWood, ChestInk, 0.45f), r * 0.6f)
    }
    if (back && mouthDepth > 0.5f) {
        val m = Path().apply {
            moveTo(o.x + 0.02f * cw, o.y + hinge * ch); lineTo(o.x + 0.98f * cw, o.y + hinge * ch)
            lineTo(o.x + 0.93f * cw, hingeY); lineTo(o.x + 0.07f * cw, hingeY); close()
        }
        fill(m, ChestInk, r)
        // a warm light rising out of it
        val open = (mouthDepth / (ch * 0.3f)).coerceIn(0f, 1f)
        val lightTop = hingeY - ch * 0.9f
        drawPath(Path().apply {
            moveTo(o.x + 0.1f * cw, o.y + hinge * ch); lineTo(o.x + 0.9f * cw, o.y + hinge * ch)
            lineTo(o.x + 1.08f * cw, lightTop); lineTo(o.x - 0.08f * cw, lightTop); close()
        }, Brush.verticalGradient(
            0f to ChestGold.copy(alpha = 0f), 0.6f to ChestGold.copy(alpha = 0.25f * open), 1f to Color(0xFFFFF1B8).copy(alpha = 0.6f * open),
            startY = lightTop, endY = o.y + hinge * ch,
        ))
        inside?.invoke(this, Offset(centre.x, o.y + hinge * ch - mouthDepth * 0.5f), cw * 0.8f)
    }
    if (!front) return
    val bodyFrame = path(listOf(0.012f to hinge, 0.988f to hinge, 0.975f to 0.46f, 0.836f to 1f, 0.164f to 1f, 0.025f to 0.46f), false)
    fill(bodyFrame, ChestGold, r * 2)
    fill(path(listOf(0.181f to 0.549f, 0.819f to 0.549f, 0.752f to 0.876f, 0.248f to 0.876f), false), ChestWood, r * 0.6f)
    drawLine(ChestGoldDeep, Offset(o.x + 0.19f * cw, o.y + 0.56f * ch), Offset(o.x + 0.81f * cw, o.y + 0.56f * ch), r * 0.7f)
    // closing (or shut): the lid's front face, foreshortened as it swings
    if (!inner) {
        fill(path(lidFrame, true), ChestGold, r * 2)
        fill(path(lidBoards, true), ChestWood, r * 0.6f)
        if (lidOpen < 0.05f) drawLine(ChestWoodLight, Offset(o.x + 0.3f * cw, o.y + 0.03f * ch), Offset(o.x + 0.7f * cw, o.y + 0.03f * ch), r * 0.7f)
    }
    // now and then a light runs across the gold
    if (glint in 0f..1f && lidOpen < 0.05f) clipPath(bodyFrame.apply { addPath(path(lidFrame, true)) }) {
        val gx = o.x - cw * 0.3f + (cw * 1.6f) * glint
        drawLine(Color.White.copy(alpha = 0.55f), Offset(gx, o.y + ch), Offset(gx + cw * 0.35f, o.y), cw * 0.12f)
    }
    // the lock, straddling lid and band: it drops on once the lid is shut, and clicks
    if (lock > 0f) {
        val lc = Offset(centre.x, o.y + (0.284f + 0.609f) / 2 * ch + lockDrop)
        scale(lock, lock * haspFlip, pivot = lc) {
            val l = 0.342f; val rr = 0.658f; val t = 0.284f; val b = 0.609f; val cx = 0.085f; val cy = 0.088f
            val dy = lockDrop
            val lp = Path().apply {
                listOf(l + cx to t, rr - cx to t, rr to t + cy, rr to b - cy, rr - cx to b, l + cx to b, l to b - cy, l to t + cy)
                    .forEachIndexed { i, (x, y) -> if (i == 0) moveTo(o.x + x * cw, o.y + y * ch + dy) else lineTo(o.x + x * cw, o.y + y * ch + dy) }
                close()
            }
            fill(lp, ChestGold, r)
            drawLine(ChestGoldDeep, Offset(o.x + (l + cx) * cw, o.y + b * ch + dy), Offset(o.x + (rr - cx) * cw, o.y + b * ch + dy), r * 0.8f)
            val kw = cw * 0.08f
            val kx = centre.x
            val ky = o.y + ch * 0.38f + dy
            drawCircle(ChestInk.copy(alpha = 0.85f), kw / 2, Offset(kx, ky + kw / 2))
            drawPath(Path().apply {
                moveTo(kx - kw * 0.18f, ky + kw * 0.7f); lineTo(kx + kw * 0.18f, ky + kw * 0.7f)
                lineTo(kx + kw * 0.42f, ky + ch * 0.15f); lineTo(kx - kw * 0.42f, ky + ch * 0.15f); close()
            }, ChestInk.copy(alpha = 0.85f))
        }
    }
    // the time, in the ring's gap, level with its two ends; letters (the h and m of
    // "2h : 00m") are drawn smaller than the digits, on the same baseline
    if (textAlpha > 0f) {
        val paint = android.graphics.Paint().apply {
            isAntiAlias = true
            textSize = 30.sp.toPx() * pop
            typeface = android.graphics.Typeface.create(android.graphics.Typeface.DEFAULT, 900, false)
            color = android.graphics.Color.argb((textAlpha * 255).toInt(), 0xA8, 0x54, 0x29)
        }
        val small = android.graphics.Paint(paint).apply { textSize = paint.textSize * 0.62f }
        val runs = ArrayList<Pair<String, android.graphics.Paint>>()
        for (ch in time) {
            val p = if (ch.isLetter()) small else paint
            val last = runs.lastOrNull()
            if (last != null && last.second === p) runs[runs.lastIndex] = (last.first + ch) to p
            else runs += (ch.toString() to p)
        }
        var x = centre.x - runs.sumOf { (text, p) -> p.measureText(text).toDouble() }.toFloat() / 2
        val y = centre.y + ring / 2 + paint.textSize * 0.32f
        for ((text, p) in runs) {
            drawContext.canvas.nativeCanvas.drawText(text, x, y, p)
            x += p.measureText(text)
        }
    }
    // and in words, just under it
    if (noteAlpha > 0f) {
        val paint = android.graphics.Paint().apply {
            isAntiAlias = true
            textAlign = android.graphics.Paint.Align.CENTER
            textSize = 15.sp.toPx()
            typeface = android.graphics.Typeface.create(android.graphics.Typeface.DEFAULT, 600, false)
            color = android.graphics.Color.argb((noteAlpha * 0.8f * 255).toInt(), 0xA8, 0x54, 0x29)
        }
        drawContext.canvas.nativeCanvas.drawText(note, centre.x, centre.y + ring / 2 + 40.dp.toPx(), paint)
    }
}

/**
 * The shape in the middle of the recording screen, listening: a boiling ink loop (three rings)
 * that swells and ripples with your voice. A stand-in while the real recording screen is redesigned.
 */
@Composable
internal fun VoiceDrawing(level: Double, talk: Double, ambient: Double) {
    Canvas(Modifier.size(300.dp)) {
        val c = Offset(size.width / 2, size.height / 2)
        val boil = kotlin.math.floor(ambient * 8)
        for (ring in 0 until 3) {
            val base = size.minDimension * (0.3f - ring * 0.06f) * (1 + 0.18f * level.toFloat() * (1 - ring * 0.25f))
            val path = Path()
            val n = 48
            for (i in 0..n) {
                val a = i * 2 * PI / n
                val wob = level * 0.18 * sin(a * 5 + ambient * 7 + ring) + 0.04 * sin(a * 3 - ambient * 4 + ring * 2) +
                    0.012 * sin(boil * 12.9 + i * 7.3 + ring)
                val r = base * (1 + wob)
                val x = c.x + (cos(a) * r).toFloat()
                val y = c.y + (sin(a) * r).toFloat()
                if (i == 0) path.moveTo(x, y) else path.lineTo(x, y)
            }
            drawPath(path, Ink.copy(alpha = 1f - ring * 0.3f), style = Stroke((3.2f - ring * 0.6f).dp.toPx(), join = StrokeJoin.Round))
        }
    }
}

/** A pretend voice: bursts of words with little pauses, 0–1 (as on iOS). */
internal fun voice(t: Double): Double {
    val phrase = (sin(t * 1.3) + 1) / 2
    val syllables = abs(sin(t * 9.1) * sin(t * 5.3 + 1))
    return min(1.0, phrase * (0.25 + syllables * 0.85))
}

@Composable
private fun RoundButton(size: Int, fill: Color, modifier: Modifier = Modifier, onClick: () -> Unit = {}, icon: DrawScope.(Float) -> Unit) {
    Box(
        modifier.size(size.dp).background(fill, CircleShape)
            .background(Color.White.copy(alpha = 0.35f), CircleShape)
            .clickable(onClick = onClick),
    ) {
        Canvas(Modifier.fillMaxSize()) { icon(this.size.minDimension) }
    }
}

private fun DrawScope.drawCross(d: Float) {
    val k = d * 0.16f; val c = center; val w = 2.6.dp.toPx()
    drawLine(Ink, Offset(c.x - k, c.y - k), Offset(c.x + k, c.y + k), w, StrokeCap.Round)
    drawLine(Ink, Offset(c.x + k, c.y - k), Offset(c.x - k, c.y + k), w, StrokeCap.Round)
}

private fun DrawScope.drawTick(d: Float) {
    val c = center; val k = d * 0.17f
    drawPath(Path().apply {
        moveTo(c.x - k, c.y + k * 0.05f); lineTo(c.x - k * 0.3f, c.y + k * 0.7f); lineTo(c.x + k, c.y - k * 0.6f)
    }, TickGreen, style = Stroke(3.4.dp.toPx(), cap = StrokeCap.Round, join = StrokeJoin.Round))
}

private fun DrawScope.drawPause(d: Float) {
    val c = center; val h = d * 0.15f; val g = d * 0.07f
    val w = 3.6.dp.toPx()
    drawLine(Ink, Offset(c.x - g, c.y - h), Offset(c.x - g, c.y + h), w, StrokeCap.Round)
    drawLine(Ink, Offset(c.x + g, c.y - h), Offset(c.x + g, c.y + h), w, StrokeCap.Round)
}
