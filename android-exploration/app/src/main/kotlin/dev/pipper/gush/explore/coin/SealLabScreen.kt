package dev.pipper.gush.explore.coin

import android.view.HapticFeedbackConstants
import androidx.compose.foundation.Canvas
import androidx.compose.foundation.background
import androidx.compose.foundation.border
import androidx.compose.foundation.clickable
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.FlowRow
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.navigationBarsPadding
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.statusBarsPadding
import androidx.compose.foundation.layout.width
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material3.Slider
import androidx.compose.material3.SliderDefaults
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableDoubleStateOf
import androidx.compose.runtime.mutableIntStateOf
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.setValue
import androidx.compose.runtime.withFrameNanos
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.platform.LocalView
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.style.TextAlign
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import kotlin.math.min

/**
 * The seal lab: the sealing on its own, to replay and tune. It plays from the tick (the recording
 * screen behind, closed over by the chest) through the lock and the pull back to the countdown and
 * the words, then holds and plays again. Its beats are set in Flow,
 * in TickFlowScreen.kt. The animation itself is drawSeal(), in
 * TickFlowScreen.kt: replace that and both pick it up.
 */
@Composable
fun SealLabScreen(go: (Screen) -> Unit) {
    val view = LocalView.current
    var t by remember { mutableDoubleStateOf(0.0) } // seconds since the tick
    var ambient by remember { mutableDoubleStateOf(0.0) }
    var playing by remember { mutableStateOf(true) }
    var speed by remember { mutableDoubleStateOf(1.0) }
    val context = androidx.compose.ui.platform.LocalContext.current
    val feedback = remember { SealFeedback(context) }
    androidx.compose.runtime.DisposableEffect(Unit) { onDispose { feedback.stop(); feedback.release() } }
    var hapticsOn by remember { mutableStateOf(true) }
    var soundOn by remember { mutableStateOf(true) }
    var hold by remember { mutableDoubleStateOf(0.0) }
    val lead = 0.6 // the recording screen on its own for a moment before the tick
    fun end() = Flow.DRAIN_START + 2.5 // long enough to see the tick, the countdown resume and the ring start down
    fun replay() { feedback.stop(); t = -lead; hold = 0.0; playing = true }
    LaunchedEffect(Unit) { replay() }

    LaunchedEffect(Unit) {
        var last = -1L
        while (true) {
            withFrameNanos { now ->
                val dt = if (last < 0) 0.0 else min(0.05, (now - last) / 1e9)
                last = now
                ambient += dt
                if (!playing) return@withFrameNanos
                if (hold > 0) {
                    hold -= dt
                    if (hold <= 0) replay()
                    return@withFrameNanos
                }
                val prev = t
                t += dt * speed
                feedback.haptics = hapticsOn
                feedback.sound = soundOn
                feedback.onAdvance(prev, t)
                if (t >= end()) { t = end(); hold = 1.6 }
            }
        }
    }

    Box(Modifier.fillMaxSize().background(Paper)) {
        val since = t.coerceAtLeast(0.0)
        // the recording screen, behind, until the chest has shut over it
        if (since < Flow.SHUT) RecordingStill(ambient)
        if (t >= 0) Canvas(Modifier.fillMaxSize()) { drawSeal(since, ambient) }
        if (t >= 0) SealWords(since, continueEnabled = false) {}

        ScreenMenu(Screen.Seal, go, Modifier.align(Alignment.TopStart).statusBarsPadding().padding(10.dp))
        Text(
            "%.2fs".format(t), color = Ink.copy(alpha = 0.45f), fontSize = 13.sp,
            modifier = Modifier.align(Alignment.TopEnd).statusBarsPadding().padding(14.dp),
        )

        Column(
            Modifier
                .align(Alignment.BottomCenter)
                .navigationBarsPadding()
                .padding(horizontal = 10.dp, vertical = 6.dp)
                .fillMaxWidth()
                .background(Paper.copy(alpha = 0.94f), RoundedCornerShape(18.dp))
                .border(1.dp, Ink.copy(alpha = 0.15f), RoundedCornerShape(18.dp))
                .padding(10.dp),
            verticalArrangement = Arrangement.spacedBy(6.dp),
        ) {
            val tap = { view.performHapticFeedback(HapticFeedbackConstants.VIRTUAL_KEY); Unit }
            Row(verticalAlignment = Alignment.CenterVertically, horizontalArrangement = Arrangement.spacedBy(8.dp)) {
                LabPill(if (playing) "Pause" else "Play") { tap(); playing = !playing; if (!playing) feedback.stop(); if (playing && t >= end()) replay() }
                LabPill("Replay") { tap(); replay() }
                Slider(
                    value = t.toFloat(),
                    onValueChange = { playing = false; hold = 0.0; feedback.stop(); t = it.toDouble() },
                    valueRange = (-lead).toFloat()..end().toFloat(),
                    colors = SliderDefaults.colors(thumbColor = Ink, activeTrackColor = Ink, inactiveTrackColor = Ink.copy(alpha = 0.2f)),
                    modifier = Modifier.weight(1f),
                )
            }
            FlowRow(horizontalArrangement = Arrangement.spacedBy(8.dp), verticalArrangement = Arrangement.spacedBy(8.dp)) {
                LabPill(when (speed) { 0.25 -> "0.25×"; 0.5 -> "0.5×"; else -> "1×" }) {
                    tap(); speed = when (speed) { 1.0 -> 0.5; 0.5 -> 0.25; else -> 1.0 }
                }
                LabPill("Sound", on = soundOn) { tap(); soundOn = !soundOn }
                LabPill("Haptics", on = hapticsOn) { tap(); hapticsOn = !hapticsOn }
            }
        }
    }
}

/** The recording screen as it looks the moment you press the tick, for the seal to close over. */
@Composable
private fun RecordingStill(ambient: Double) {
    Column(Modifier.fillMaxSize().statusBarsPadding().navigationBarsPadding(), horizontalAlignment = Alignment.CenterHorizontally) {
        Text("0:42", color = Ink.copy(alpha = 0.62f), fontSize = 20.sp, fontWeight = FontWeight.SemiBold, modifier = Modifier.padding(top = 18.dp))
        Spacer(Modifier.height(28.dp))
        Text(
            "What made today\nfeel like today?",
            color = Ink, fontSize = 32.sp, fontWeight = FontWeight.Bold, lineHeight = 36.sp, textAlign = TextAlign.Center,
            modifier = Modifier.padding(horizontal = 32.dp),
        )
        Box(Modifier.weight(1f).fillMaxWidth(), contentAlignment = Alignment.Center) {
            VoiceDrawing(voice(ambient), ambient, ambient)
        }
    }
}

@Composable
private fun LabPill(title: String, on: Boolean = false, action: () -> Unit) {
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
