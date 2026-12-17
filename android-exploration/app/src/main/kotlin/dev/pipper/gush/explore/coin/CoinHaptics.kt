package dev.pipper.gush.explore.coin

import android.content.Context
import android.os.Build
import android.os.VibrationEffect
import android.os.Vibrator
import android.os.VibratorManager
import kotlin.math.max

/**
 * The coin moment's haptic track (see FEEDBACK.md for what goes where).
 *
 * Built only from the phone's predefined clicks, because this phone's motor
 * has no amplitude control: a long waveform plays as one flat buzz. A "rumble"
 * is therefore a stream of ticks that comes faster as the intensity builds.
 *
 * Every event sits at a point on the timeline and fires as playback crosses
 * it, so the track stretches with speed, stops when paused, and scrubbing
 * stays silent.
 */
class CoinHaptics(context: Context) {
    private val vibrator: Vibrator? =
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
            context.getSystemService(VibratorManager::class.java)?.defaultVibrator
        } else {
            @Suppress("DEPRECATION")
            context.getSystemService(Vibrator::class.java)
        }

    var enabled = true
        set(value) {
            field = value
            if (!value) stop()
        }

    /**
     * Weakest to strongest. This motor has one strength, so power comes from
     * which click it plays and, at the top, from how long it stays on.
     */
    private enum class Kind(val effect: Int) {
        // the platform's texture tick (VibrationEffect.EFFECT_TEXTURE_TICK is hidden; it's the same id
        // as the public HapticFeedbackConstants.TEXTURE_TICK). This phone lists it as supported.
        Texture(21),
        Tick(VibrationEffect.EFFECT_TICK),
        Click(VibrationEffect.EFFECT_CLICK),
        Heavy(VibrationEffect.EFFECT_HEAVY_CLICK),
        Pulse(-1), // raw full-power buzz for `ms`: stronger than any click
    }

    private class Event(val t: Double, val kind: Kind, val ms: Long = 0) {
        val power get() = kind.ordinal * 1000 + ms
    }

    /** How hard the pour presses at intensity `i`: it climbs past the first impact toward the cut-off. */
    private fun pressure(t: Double, i: Double): Event = when {
        i < 0.25 -> Event(t, Kind.Texture)
        i < 0.5 -> Event(t, Kind.Tick)
        i < 0.7 -> Event(t, Kind.Click)
        i < 0.85 -> Event(t, Kind.Heavy)
        else -> Event(t, Kind.Pulse, lerp(25.0, 40.0, remap(i, 0.85, 1.0)).toLong())
    }

    private val track: List<Event> = buildList {
        val T = CMTime
        // impact: a heavy hit; the pour will outgrow it
        add(Event(T.IMPACT, Kind.Heavy))
        // keeps pouring: pressure building, harder and closer together as the intensity rises
        // (starts a beat after the hit so it doesn't swallow it)
        var t = T.IMPACT + 0.06
        while (t < T.POUR_END) {
            val e = pressure(t, T.intensity(t))
            add(e)
            // a pulse needs room to stop before the next one, or it smears into one buzz
            t += max(lerp(0.075, 0.045, T.intensity(t)), e.ms / 1000.0 + 0.025)
        }
        // each sonic boom kicks one level above the pressure around it
        for (b in Choreo.booms) {
            if (b.t0 <= T.IMPACT || b.t0 >= T.POUR_END) continue
            val i = T.intensity(b.t0)
            add(if (i < 0.7) Event(b.t0, Kind.Heavy) else Event(b.t0, Kind.Pulse, 50))
        }
        // pour cut-off: nothing; the pressure stopping dead is the signal
        // the coin hits the puddle: a smaller echo of the impact
        add(Event(T.DRAIN_END, Kind.Click))
        // the coin lands: firm click, then one small tap as the squash rebounds
        add(Event(T.COIN_LAND, Kind.Heavy))
        add(Event(T.COIN_LAND + 0.6 * 0.35, Kind.Tick))
    }.sortedBy { it.t }

    // Keep the early pulses close enough to feel connected even on a longer charge.
    // Once suction locks in at COMPRESS, pause a beat, then let heavier internal throbs
    // condense off-screen before a brief peak-pressure hold and the release blast.
    private val charging = buildList {
        add(Event(0.45, Kind.Texture))
        add(Event(0.98, Kind.Texture))
        add(Event(1.48, Kind.Tick))
        add(Event(1.95, Kind.Tick))
        var at = Flow.CHARGE + 0.08
        while (at < Flow.COMPRESS - 0.055) {
            val u = Flow.charge(at)
            add(pressure(at, u * 0.66))
            at += lerp(0.245, 0.062, u)
        }
        add(Event(Flow.COMPRESS, Kind.Heavy))
        var build = Flow.COMPRESS + 0.16
        val peak = Flow.RELEASE - 0.13
        while (build < peak) {
            val v = remap(build, Flow.COMPRESS + 0.16, peak)
            val e = when {
                v < 0.18 -> Event(build, Kind.Click)
                v < 0.38 -> Event(build, Kind.Heavy)
                else -> Event(build, Kind.Pulse, lerp(20.0, 48.0, remap(v, 0.38, 1.0)).toLong())
            }
            add(e)
            build += max(lerp(0.18, 0.115, v), e.ms / 1000.0 + 0.055)
        }
        // A strong release kick breaks away from the buildup hold, then decays down
        // the shaft, leaving the last part quiet before the heavy landing.
        val release = Flow.RELEASE
        add(Event(release, Kind.Pulse, 54))
        add(Event(release + Flow.FLIGHT * 0.17, Kind.Click))
        add(Event(release + Flow.FLIGHT * 0.34, Kind.Tick))
        add(Event(release + Flow.FLIGHT * 0.51, Kind.Tick))
        add(Event(release + Flow.FLIGHT * 0.70, Kind.Texture))
    }

    fun charge(prev: Double, now: Double) = play(charging, prev, now)

    /** Call after the timeline moved forward from `prev` to `t` during normal playback. */
    fun onAdvance(prev: Double, t: Double) = play(track, prev, t)

    private fun play(events: List<Event>, prev: Double, t: Double) {
        if (!enabled || vibrator?.hasVibrator() != true || t <= prev) return
        val strongest = events.filter { it.t > prev && it.t <= t }.maxByOrNull { it.power } ?: return
        val effect = if (strongest.kind == Kind.Pulse) {
            VibrationEffect.createOneShot(strongest.ms, VibrationEffect.DEFAULT_AMPLITUDE)
        } else {
            runCatching { VibrationEffect.createPredefined(strongest.kind.effect) }
                .getOrElse { VibrationEffect.createPredefined(VibrationEffect.EFFECT_TICK) }
        }
        vibrator.vibrate(effect)
    }

    /** Paused, scrubbed or replayed: let go at once. */
    fun stop() {
        vibrator?.cancel()
    }
}
