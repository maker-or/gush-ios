package dev.pipper.gush.explore.coin

import android.annotation.SuppressLint
import android.media.AudioFormat
import android.media.AudioRecord
import android.media.MediaRecorder
import kotlin.math.log10
import kotlin.math.max
import kotlin.math.sqrt

/**
 * How loud you're speaking right now, 0–1, from the microphone. Nothing is kept or sent anywhere:
 * it reads small blocks of sound, measures them and throws them away. Call start() once the mic
 * permission is granted, stop() when the talking is over.
 */
class VoiceLevel {
    @Volatile var level = 0.0
        private set
    @Volatile private var running = false
    private var thread: Thread? = null

    @SuppressLint("MissingPermission") // only started after the permission is granted
    fun start() {
        if (running) return
        running = true
        thread = Thread {
            val rate = 16000
            val size = max(AudioRecord.getMinBufferSize(rate, AudioFormat.CHANNEL_IN_MONO, AudioFormat.ENCODING_PCM_16BIT), 1024)
            val rec = try {
                AudioRecord(MediaRecorder.AudioSource.MIC, rate, AudioFormat.CHANNEL_IN_MONO, AudioFormat.ENCODING_PCM_16BIT, size)
            } catch (e: Exception) { running = false; return@Thread }
            if (rec.state != AudioRecord.STATE_INITIALIZED) { rec.release(); running = false; return@Thread }
            val buf = ShortArray(size / 2)
            rec.startRecording()
            while (running) {
                val n = rec.read(buf, 0, buf.size)
                if (n <= 0) continue
                var sum = 0.0
                for (i in 0 until n) sum += buf[i].toDouble() * buf[i]
                val rms = sqrt(sum / n) / 32768.0
                // speech sits around -45 to -15 dBFS: map that to 0–1
                val db = 20 * log10(max(rms, 1e-6))
                val target = ((db + 50) / 35).coerceIn(0.0, 1.0)
                // quick to rise, slower to fall, so it feels like it's listening
                level += (target - level) * (if (target > level) 0.6 else 0.15)
            }
            rec.stop()
            rec.release()
            level = 0.0
        }.apply { isDaemon = true; start() }
    }

    fun stop() {
        running = false
        thread = null
    }
}
