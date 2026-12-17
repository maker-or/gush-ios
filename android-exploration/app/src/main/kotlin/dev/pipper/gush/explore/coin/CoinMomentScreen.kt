package dev.pipper.gush.explore.coin

import androidx.compose.foundation.Canvas
import androidx.compose.foundation.background
import androidx.compose.foundation.border
import androidx.compose.foundation.clickable
import androidx.compose.foundation.interaction.MutableInteractionSource
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.FlowRow
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.navigationBarsPadding
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.statusBarsPadding
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material3.Slider
import androidx.compose.material3.SliderDefaults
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
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.platform.LocalView
import android.view.HapticFeedbackConstants
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import kotlin.math.min

/** Playback for the exploration screen: speed, beat pauses, scrubbing, replay on a loop. */
class CoinMomentModel(private val haptics: CoinHaptics, private val sound: CoinSound) {
    // Negative time plays the lead-in without shifting any coin cues.
    var podium by mutableStateOf(true)
        private set
    fun togglePodium() {
        podium = !podium
        sound.podium = podium
    }
    var clouds by mutableStateOf(true)
    var smoke by mutableStateOf(true)
        private set
    val start get() = if (smoke) -Flow.COIN * CMTime.PACE else 0.0
    var t by mutableDoubleStateOf(start)
    val elapsed get() = if (smoke) Flow.elapsed(t) else t / CMTime.PACE
    val filling get() = smoke && elapsed < Flow.COVERED
    val boundaries get() = if (smoke) smokeBeats else CMTime.BEAT_ENDS
    private val smokeBeats = listOf(Flow.COVERED, Flow.CHARGE, Flow.COMPRESS, Flow.RELEASE).map { (it - Flow.COIN) * CMTime.PACE } + CMTime.BEAT_ENDS

    fun toggleSmoke() {
        smoke = !smoke
        replay()
    }

    var ambient by mutableDoubleStateOf(0.0)
    var playing by mutableStateOf(true)
    var speed by mutableDoubleStateOf(1.0) // relative to CMTime.PACE
    var beats by mutableStateOf(false) // plays straight through
    var space by mutableStateOf(true)
    var palette by mutableStateOf(CoinPalette.Colour)
    var head by mutableStateOf(BeamHead.Comic)

    fun cycleHead() {
        val all = BeamHead.entries
        head = all[(all.indexOf(head) + 1) % all.size]
        replay()
    }

    fun cyclePalette() {
        val all = CoinPalette.all
        palette = all[(all.indexOf(palette) + 1) % all.size]
    }
    var inBeatPause by mutableStateOf(false)
        private set
    var hapticsOn by mutableStateOf(true)
        private set

    var soundOn by mutableStateOf(true)
        private set

    fun toggleSound() {
        soundOn = !soundOn
        sound.enabled = soundOn
    }

    fun toggleHaptics() {
        hapticsOn = !hapticsOn
        haptics.enabled = hapticsOn
    }

    private var hold = 0.0
    private var beatPause = 0.0
    private var pausedAt: Double? = null

    val speedLabel get() = when (speed) { 0.5 -> "0.5×"; 1.0 -> "1×"; else -> "2×" }
    val note get() = if (inBeatPause) "end of beat · next one in a moment" else "%.2fs · %s".format(elapsed, speedLabel)

    fun replay() {
        haptics.stop()
        sound.stop()
        t = start; hold = 0.0; beatPause = 0.0; pausedAt = null; inBeatPause = false; playing = true
    }

    fun togglePlay() {
        if (!playing && t >= CMTime.TOTAL) replay() else playing = !playing
        if (!playing) { haptics.stop(); sound.stop() }
    }

    fun scrub(to: Double) {
        haptics.stop()
        sound.stop()
        t = to.coerceIn(start, CMTime.TOTAL); hold = 0.0; beatPause = 0.0; pausedAt = null; inBeatPause = false
    }

    /** Timeline seconds per real second. */
    private val rate get() = speed * CMTime.PACE

    fun cycleSpeed() {
        speed = when (speed) { 0.5 -> 1.0; 1.0 -> 2.0; else -> 0.5 }
    }

    fun toggleBeats() {
        beats = !beats; beatPause = 0.0; inBeatPause = false
    }

    /** Advance by `dt` real seconds, once per frame. */
    fun tick(dt: Double) {
        ambient += dt
        val advancing = step(dt)
        sound.update(t, rate, advancing, space, if (smoke) elapsed else null)
    }

    /** True when the timeline actually moved forward this frame (not paused, holding or in a beat pause). */
    private fun step(dt: Double): Boolean {
        if (!playing) return false
        if (hold > 0) {
            hold -= dt * rate
            if (hold <= 0) replay()
            return false
        }
        if (beatPause > 0) {
            beatPause -= dt
            if (beatPause <= 0) inBeatPause = false
            return false
        }
        val prev = t
        var next = if (smoke) Flow.coinTime(elapsed + dt * speed) else t + dt * rate
        if (beats) {
            val end = boundaries.firstOrNull { it != pausedAt && prev < it && next >= it }
            if (end != null) {
                // stop just short of the boundary so the caption names the beat that just finished
                next = end - 0.0005
                pausedAt = end
                beatPause = CMTime.BEAT_PAUSE
                inBeatPause = true
            }
        }
        if (smoke) haptics.charge(elapsed, Flow.elapsed(next))
        haptics.onAdvance(prev, next)
        sound.onAdvance(prev, next, smoke)
        if (next >= CMTime.TOTAL) {
            next = CMTime.TOTAL
            hold = CMTime.HOLD_AT_END
        }
        t = next
        return true
    }
}

/**
 * Exploration screen for the coin moment. Tap the drawing to replay.
 * Plays straight through at the moment's own pace (CMTime.PACE); beat pauses are a toggle.
 */
@Composable
fun CoinMomentScreen(go: (Screen) -> Unit = {}) {
    val context = LocalContext.current
    val view = LocalView.current
    val sound = remember { CoinSound(context) }
    val model = remember { CoinMomentModel(CoinHaptics(context), sound) }
    val gas = remember(model.clouds, model.podium) { gasWake(model.clouds, model.podium) }
    DisposableEffect(Unit) { onDispose { sound.release() } }
    // controls: light system ticks only, never sounds
    val tap = { view.performHapticFeedback(HapticFeedbackConstants.VIRTUAL_KEY); Unit }

    LaunchedEffect(Unit) {
        var last = -1L
        while (true) {
            withFrameNanos { now ->
                val dt = if (last < 0) 0.0 else min(0.05, (now - last) / 1e9)
                last = now
                model.tick(dt)
            }
        }
    }

    Box(Modifier.fillMaxSize().background(model.palette.paper)) {
        Canvas(
            Modifier
                .fillMaxSize()
                .clickable(interactionSource = remember { MutableInteractionSource() }, indication = null) { tap(); model.replay() },
        ) {
            if (model.filling) {
                drawSeal(Flow.BUTTON + 0.5 + model.elapsed, model.elapsed)
            }
            if (model.podium && !model.filling) drawPodium(model.t, sceneShakeOffset(model.t, model.ambient, size.minDimension / BEAM_DESIGN))
            if (model.smoke) {
                val coin = model.t.coerceAtLeast(0.0)
                if (gas != null) gas(this, model.elapsed, coin) else drawCloudWake(model.elapsed, coin, model.podium)
            }
            if (!model.filling) {
                val vapor = model.smoke && gas == null
                if (vapor) drawVapor(model.t, front = false, podium = model.podium)
                CoinMomentScene(t = model.t, ambient = model.ambient, space = model.space,
                    palette = model.palette, head = model.head, cartoon = model.clouds && model.smoke && gas != null, podium = model.podium).draw(this, paintPaper = false)
                if (vapor) drawVapor(model.t, front = true, podium = model.podium)
            }
        }

        Column(Modifier.statusBarsPadding().padding(horizontal = 22.dp, vertical = 8.dp)) {
            val beat = when {
                model.filling -> if (model.clouds) "Cloud fill" else "Smoke fill"
                model.smoke && model.elapsed < Flow.CHARGE -> "Drift"
                model.smoke && model.elapsed < Flow.COMPRESS -> "Charge"
                model.smoke && model.elapsed < Flow.RELEASE -> "Compress"
                model.smoke && model.elapsed < Flow.LAUNCHED -> "Release"
                else -> CMTime.beatName(model.t)
            }
            val caption = model.palette.ink
            Text(beat, color = caption, fontSize = 24.sp, fontWeight = FontWeight.SemiBold)
            Text(model.note, color = caption.copy(alpha = 0.55f), fontSize = 13.sp)
        }
        ScreenMenu(Screen.Coin, go, Modifier.align(Alignment.TopEnd).statusBarsPadding().padding(10.dp))

        Column(
            Modifier
                .align(Alignment.BottomCenter)
                .navigationBarsPadding()
                .padding(horizontal = 12.dp, vertical = 8.dp)
                .fillMaxWidth()
                .background(Paper.copy(alpha = 0.92f), RoundedCornerShape(18.dp))
                .border(1.dp, Ink.copy(alpha = 0.15f), RoundedCornerShape(18.dp))
                .padding(12.dp),
            verticalArrangement = Arrangement.spacedBy(10.dp),
        ) {
            Row(verticalAlignment = Alignment.CenterVertically, horizontalArrangement = Arrangement.spacedBy(10.dp)) {
                Pill(if (model.playing) "Pause" else "Play") { tap(); model.togglePlay() }
                Pill("Replay") { tap(); model.replay() }
                Slider(
                    value = model.t.toFloat(),
                    onValueChange = {
                        val prev = model.t
                        val next = it.toDouble()
                        // feel the beats under your thumb
                        if (model.boundaries.any { e -> (prev < e) != (next < e) }) {
                            view.performHapticFeedback(HapticFeedbackConstants.CLOCK_TICK)
                        }
                        model.playing = false
                        model.scrub(next)
                    },
                    valueRange = model.start.toFloat()..CMTime.TOTAL.toFloat(),
                    colors = SliderDefaults.colors(thumbColor = Ink, activeTrackColor = Ink, inactiveTrackColor = Ink.copy(alpha = 0.2f)),
                    modifier = Modifier.weight(1f),
                )
            }
            FlowRow(horizontalArrangement = Arrangement.spacedBy(8.dp), verticalArrangement = Arrangement.spacedBy(8.dp)) {
                Pill(model.speedLabel) { tap(); model.cycleSpeed() }
                Pill("Clouds", on = model.smoke && model.clouds) {
                    tap()
                    if (model.smoke && !model.clouds) model.clouds = true
                    else { model.clouds = true; model.toggleSmoke() }
                }
                Pill("Smoke", on = model.smoke && !model.clouds) {
                    tap()
                    if (model.smoke && model.clouds) model.clouds = false
                    else { model.clouds = false; model.toggleSmoke() }
                }
                Pill(if (model.podium) "Podium" else "Lake", on = model.podium) { tap(); model.togglePodium() }
                Pill("Beats", on = model.beats) { tap(); model.toggleBeats() }
                Pill(if (model.space) "Beam: space" else "Beam: water") { tap(); model.space = !model.space }
                Pill("Look: ${model.palette.name.lowercase()}") { tap(); model.cyclePalette() }
                Pill("Head: ${model.head.label}") { tap(); model.cycleHead() }
                Pill("Haptics", on = model.hapticsOn) { tap(); model.toggleHaptics() }
                Pill("Sound", on = model.soundOn) { tap(); model.toggleSound() }
            }
        }
    }
}

@Composable
private fun Pill(title: String, on: Boolean = false, action: () -> Unit) {
    Text(
        title,
        color = if (on) Paper else Ink,
        fontSize = 13.sp,
        fontWeight = FontWeight.Medium,
        modifier = Modifier
            .background(if (on) Ink else Paper, CircleShape)
            .border(1.2.dp, Ink, CircleShape)
            .clickable(onClick = action)
            .padding(horizontal = 11.dp, vertical = 7.dp),
    )
}
