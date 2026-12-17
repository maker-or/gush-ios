package dev.pipper.gush.explore.coin

import android.content.Context
import android.media.AudioAttributes
import android.media.SoundPool
import android.os.Build
import android.os.VibrationEffect
import android.os.Vibrator
import android.os.VibratorManager
import dev.pipper.gush.explore.R

/**
 * The seal's sound and haptic track. Every event sits at a moment of the sealing and fires as
 * playback crosses it, so it follows the beats in Flow, stops when paused and stays silent when
 * scrubbed. The sounds are synthesised by tools/make_sfx.py.
 *
 *  - The halves rush in silently, nothing to feel.
 *  - They shut like two metal plates slapped together: a bright, short slap; one sharp heavy click.
 *  - The lock lands: a metal clack and the latch catching; the same sharp heavy click as the shut.
 *  - The view pulls back and the chest settles in its place: a warm low chord swells in, slides into
 *    tune and lands with a soft round thum as the chest stops. Faint ticks roll under the thumb with
 *    the move, closest while it's fastest, and one soft click as it comes to rest.
 *  - The clock winds up to two hours: a ratchet, its clicks speeding up and slowing with the
 *    ring, each one a faint texture tick, rising in pitch.
 *  - It lands on 2h : 00m, sticks there a couple of seconds, then one sharp final ratchet
 *    tick, louder and higher than the winding clicks, with one click: the ring starts going
 *    down and the countdown starts running (whole minutes in the "2h : 00m" format, no seconds).
 */
class SealFeedback(context: Context) {
    private val pool = SoundPool.Builder()
        .setMaxStreams(10)
        .setAudioAttributes(
            AudioAttributes.Builder()
                .setUsage(AudioAttributes.USAGE_GAME)
                .setContentType(AudioAttributes.CONTENT_TYPE_SONIFICATION)
                .build(),
        )
        .build()
    private val slam = pool.load(context, R.raw.sfx_seal_slam, 1)
    private val lock = pool.load(context, R.raw.sfx_seal_lock, 1)
    private val settle = pool.load(context, R.raw.sfx_seal_settle, 1)
    private val wind = pool.load(context, R.raw.sfx_seal_wind, 1)

    private val vibrator: Vibrator? =
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
            context.getSystemService(VibratorManager::class.java)?.defaultVibrator
        } else {
            @Suppress("DEPRECATION")
            context.getSystemService(Vibrator::class.java)
        }

    var sound = true
        set(value) { field = value; if (!value) stopSound() }
    var haptics = true
        set(value) { field = value; if (!value) vibrator?.cancel() }

    /** Weakest to strongest; in one frame only the strongest plays. */
    private enum class Feel(val effect: Int) {
        Texture(21), // the platform's texture tick (HapticFeedbackConstants.TEXTURE_TICK's id)
        Tick(VibrationEffect.EFFECT_TICK),
        Click(VibrationEffect.EFFECT_CLICK),
        Heavy(VibrationEffect.EFFECT_HEAVY_CLICK),
    }

    private class Cue(val t: Double, val sound: Int = 0, val volume: Double = 1.0, val rate: Double = 1.0, val feel: Feel? = null)

    /** Built fresh each time, so it follows the beats as they're set in Flow. */
    private fun cues(): List<Cue> = buildList {
        val F = Flow
        // the shut: one sharp hit, like two metal plates slapped together
        add(Cue(F.SHUT, slam, 1.0, feel = Feel.Heavy))
        // the lock: the same one sharp hit as the shut
        add(Cue(F.LOCKED, lock, 0.9, feel = Feel.Heavy))
        // made for a 1.3 s pull back: its pitch lands true and it thums as the chest comes to rest
        add(Cue(F.ZOOM, settle, 1.0, rate = 1.3 / F.zoomLen))
        // under the thumb: faint ticks rolling with the move, closest together while it's fastest,
        // spreading out as it slows, then one soft click as it comes to rest
        val rolls = 12
        for (i in 1 until rolls) add(Cue(F.ZOOM + F.zoomLen * inverseEaseInOutCubic(i / rolls.toDouble()), feel = Feel.Texture))
        add(Cue(F.ZOOMED, feel = Feel.Click))
        // the clock winding: one click for each step of the time rolling up, so they follow its easing
        val steps = 22
        for (i in 1 until steps) {
            val at = F.RING_IN + (F.RING_DONE - F.RING_IN) * inverseEaseInOutCubic(i / steps.toDouble())
            add(Cue(at, wind, lerp(0.45, 0.8, i / steps.toDouble()), lerp(0.9, 1.35, i / steps.toDouble()), Feel.Texture))
        }
        // after the stick: one sharp tick as the timer starts, then the ring starts going down
        add(Cue(F.DRAIN_START, wind, 1.0, rate = 1.35, feel = Feel.Click))
    }

    private val playing = ArrayList<Int>()

    /** Playback moved forward from [prev] to [t] (seconds since the tick): fire what it crossed. */
    fun onAdvance(prev: Double, t: Double) {
        if (t <= prev) return
        var strongest: Feel? = null
        for (cue in cues()) {
            if (cue.t <= prev || cue.t > t) continue
            if (sound && cue.sound != 0) {
                val v = cue.volume.toFloat()
                val id = pool.play(cue.sound, v, v, 1, 0, cue.rate.toFloat())
                if (id != 0) playing += id
            }
            val f = cue.feel
            if (f != null && (strongest == null || f > strongest)) strongest = f
        }
        if (playing.size > 20) playing.subList(0, playing.size - 20).clear()
        if (haptics && strongest != null && vibrator?.hasVibrator() == true) {
            val effect = runCatching { VibrationEffect.createPredefined(strongest.effect) }
                .getOrElse { VibrationEffect.createPredefined(VibrationEffect.EFFECT_TICK) }
            vibrator.vibrate(effect)
        }
    }

    private fun stopSound() {
        for (id in playing) pool.stop(id)
        playing.clear()
    }

    /** Replayed, scrubbed or left: silence at once. */
    fun stop() {
        stopSound()
        vibrator?.cancel()
    }

    fun release() {
        pool.release()
    }
}

/** Where easeInOutCubic reaches [y]: so a click can land on each step of an eased count. */
private fun inverseEaseInOutCubic(y: Double): Double =
    if (y < 0.5) Math.cbrt(y / 4) else 1 - Math.cbrt((1 - y) / 4)
