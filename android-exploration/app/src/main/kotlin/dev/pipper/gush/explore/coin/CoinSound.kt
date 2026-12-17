package dev.pipper.gush.explore.coin

import android.content.Context
import android.media.AudioAttributes
import android.media.SoundPool
import dev.pipper.gush.explore.R

/**
 * The coin moment's sound track (see FEEDBACK.md for what goes where; the
 * sounds themselves are synthesised by tools/make_sfx.py).
 *
 * One-shots fire as playback crosses their moment and always play at normal
 * speed, so a clink never turns into a groan at 0.25×. The two continuous
 * sounds (the pour, the churn) are loops whose volume and pitch follow the
 * timeline every frame, so they stretch with slow motion and stop when
 * playback stops.
 */
class CoinSound(context: Context) {
    private val pool = SoundPool.Builder()
        .setMaxStreams(12)
        .setAudioAttributes(
            AudioAttributes.Builder()
                .setUsage(AudioAttributes.USAGE_GAME)
                .setContentType(AudioAttributes.CONTENT_TYPE_SONIFICATION)
                .build(),
        )
        .build()

    // the pour sounds like what the beam is made of: liquid hiss for water, a smooth energy swell for space
    private val pourWater = pool.load(context, R.raw.sfx_pour_loop, 1)
    private val pourSpace = pool.load(context, R.raw.sfx_pour_space_loop, 1)
    // the space pour sits in a big reverb; when it stops, the space keeps ringing
    private val pourSpaceTail = pool.load(context, R.raw.sfx_pour_space_tail, 1)
    private val churn = pool.load(context, R.raw.sfx_churn_loop, 1)
    private val stoneImpact = pool.load(context, R.raw.sfx_plaza_impact, 1)
    var podium = true
        set(value) {
            if (value != field) stop()
            field = value
        }
    private val impact = pool.load(context, R.raw.sfx_impact, 1)
    private val patter = pool.load(context, R.raw.sfx_patter, 1)
    private val gurgle = pool.load(context, R.raw.sfx_gurgle, 1)
    private val tumble = pool.load(context, R.raw.sfx_tumble, 1)
    private val plip = pool.load(context, R.raw.sfx_plip, 1)
    private val clink = pool.load(context, R.raw.sfx_clink, 1)
    private val sparkle = pool.load(context, R.raw.sfx_sparkle, 1)
    private val lap = pool.load(context, R.raw.sfx_lap, 1)

    private val launch = pool.load(context, R.raw.sfx_launch, 1)
    private val charge = pool.load(context, R.raw.sfx_charge_loop, 1)
    private val podiumBurn = pool.load(context, R.raw.sfx_podium_burn_loop, 1)
    private var chargeStream = 0
    private var pourStream = 0
    private var pourSound = 0
    private var pourVolume = 0f
    private var pourRate = 1f
    private var churnStream = 0
    private val oneShots = ArrayList<Int>()

    var enabled = true
        set(value) {
            field = value
            if (!value) stop()
        }

    private class Cue(val t: Double, val sound: () -> Int, val volume: Double)

    private val cues: List<Cue> = buildList {
        val T = CMTime
        // the sounds right after the pour sit lower, so its reverb tail stays audible underneath
        add(Cue(T.IMPACT, { impact }, 0.75))
        // droplet sprays: tiny patters, louder as the intensity builds
        for (spray in Choreo.sprays) add(Cue(spray.t0, { patter }, lerp(0.18, 0.45, T.intensity(spray.t0))))
        // the pour cuts off; the coin starts spinning down in the tail
        add(Cue(T.POUR_END, { gurgle }, 0.8))
        add(Cue(T.POUR_END + 0.02, { tumble }, 0.7))
        add(Cue(T.DRAIN_END, { plip }, 0.85))
        add(Cue(T.DRAIN_END + 0.05, { lap }, 0.35))
        // the payoff
        add(Cue(T.COIN_LAND, { clink }, 1.0))
        add(Cue(T.COIN_LAND + 0.1, { sparkle }, 0.32)) // quiet, ringing in its reverb behind the clink
        add(Cue(T.COIN_LAND + 0.05, { lap }, 0.3))
    }

    private val podiumCues = listOf(
        Cue(CMTime.IMPACT, { stoneImpact }, 0.92),
        Cue(CMTime.POUR_END + 0.02, { tumble }, 0.7),
        Cue(CMTime.DRAIN_END, { clink }, 0.38),
        Cue(CMTime.COIN_LAND, { clink }, 1.0),
        Cue(CMTime.COIN_LAND + 0.1, { sparkle }, 0.32),
    )

    /** Playback moved forward from `prev` to `t`: fire every cue it crossed. */
    fun onAdvance(prev: Double, t: Double, smoke: Boolean = true) {
        if (!enabled || t <= prev) return
        val release = Flow.ENTRY
        if (smoke && prev < release && t >= release) {
            val id = pool.play(launch, 0.82f, 0.82f, 2, 0, 1f)
            if (id != 0) oneShots += id
        }
        for (cue in if (podium) podiumCues else cues) {
            if (cue.t > prev && cue.t <= t) {
                val v = cue.volume.toFloat()
                val id = pool.play(cue.sound(), v, v, 1, 0, 1f)
                if (id != 0) oneShots += id
            }
        }
        if (oneShots.size > 24) oneShots.subList(0, oneShots.size - 24).clear()
    }

    /**
     * Once per frame: keep the loops in step with the timeline.
     * `advancing` is false while paused, in a beat pause, or scrubbing.
     */
    fun update(t: Double, speed: Double, advancing: Boolean, space: Boolean, out: Double? = null) {
        val T = CMTime
        val live = enabled && advancing
        val energy = out?.let { Flow.charge(it) } ?: 0.0
        val fillGain = if (out == null || out >= Flow.CHARGE) 0.0 else 0.08 * easeInOutQuad(remap(out, 0.25, Flow.CHARGE))
        // Feather a brief breathless dip just before release, matching the 130ms haptic hold.
        val breath = if (out == null) 1.0 else 1.0 - 0.42 * smoothStep(Flow.RELEASE - 0.13, Flow.RELEASE - 0.04, out)
        val fade = if (out == null) 1.0 else easeInOutQuad(remap(out, Flow.RELEASE, Flow.RELEASE + 0.12))
        val chargeGain = easeOutCubic(energy) * (0.22 + 0.55 * energy) * breath
        val gain = (fillGain + chargeGain) * (1 - fade)
        val rate = if (out != null && out < Flow.CHARGE) lerp(0.62, 0.82, remap(out, 0.25, Flow.CHARGE))
        else lerp(0.82, 1.68, energy * (0.45 + 0.55 * energy)) +
            (out?.let { 0.28 * Flow.compression(it) - 0.36 * Flow.launch(it) } ?: 0.0)
        chargeStream = loop(chargeStream, charge, live && gain > 0, gain, rate)
        val visibleStart = if (out != null) Flow.ENTRY else T.POUR_START
        val pouring = live && t >= visibleStart && t < T.IMPACT
        val u = easeInQuad(remap(t, T.POUR_START, T.IMPACT))
        val sound = if (space) pourSpace else pourWater
        if (sound != pourSound && pourStream != 0) {
            pool.stop(pourStream) // the beam changed material mid-pour
            pourStream = 0
        }
        pourSound = sound
        if (pourStream != 0 && !pouring && pourSound == pourSpace) {
            // the pour stopped (it hit the ground, or a beat pause): let the space ring on from where it was
            ring(pourVolume, pourRate)
        }
        pourVolume = lerp(0.12, 0.7, u).toFloat()
        pourRate = (lerp(0.85, 1.35, u) * slow(speed)).toFloat().coerceIn(0.5f, 2f)
        pourStream = loop(pourStream, sound, pouring, pourVolume.toDouble(), pourRate.toDouble())
        // the churn: heavier and higher as the intensity builds, cut dead at the pour's end
        val churning = live && t >= T.IMPACT && t < T.POUR_END
        val i = T.intensity(t)
        churnStream = if (podium) loop(churnStream, podiumBurn, churning, lerp(0.36, 0.68, i), lerp(0.86, 1.24, i))
        else loop(churnStream, churn, churning, lerp(0.3, 0.75, i), lerp(0.9, 1.45, i) * slow(speed))
    }

    /** Slow motion lowers the loops a little, like a slowed recording, without turning them to mud. */
    private fun smoothStep(a: Double, b: Double, x: Double) = easeInOutQuad(remap(x, a, b))

    private fun slow(speed: Double) = lerp(0.8, 1.0, speed).coerceIn(0.5, 2.0)

    private fun loop(stream: Int, sound: Int, on: Boolean, volume: Double, rate: Double): Int {
        if (!on) {
            if (stream != 0) pool.stop(stream)
            return 0
        }
        val v = volume.toFloat()
        val r = rate.toFloat().coerceIn(0.5f, 2f)
        if (stream == 0) return pool.play(sound, v, v, 2, -1, r)
        pool.setVolume(stream, v, v)
        pool.setRate(stream, r)
        return stream
    }

    private fun ring(volume: Float, rate: Float) {
        val id = pool.play(pourSpaceTail, volume, volume, 1, 0, rate)
        if (id != 0) oneShots += id
    }

    /** Paused, scrubbed or replayed: silence at once (no reverb tail). */
    fun stop() {
        if (chargeStream != 0) pool.stop(chargeStream)
        chargeStream = 0
        for (id in oneShots) pool.stop(id)
        oneShots.clear()
        if (pourStream != 0) pool.stop(pourStream)
        if (churnStream != 0) pool.stop(churnStream)
        pourStream = 0
        churnStream = 0
    }

    fun release() {
        pool.release()
    }
}
