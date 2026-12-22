"""Daylight. A 120 BPM score with tuned percussion, plucked chords and sticker sounds."""
import wave

import numpy as np

RATE = 48000
BEATS = 60
TAU = np.pi * 2


def write_score(path):
    rng = np.random.default_rng(42)
    mix = np.zeros((BEATS * RATE // 2, 2))
    t = np.arange(2 * RATE) / RATE

    def play(beat, wavelet, gain=1, pan=0):
        start = round(beat * RATE / 2)
        frames = mix[start:start + len(wavelet)]
        frames += wavelet[:len(frames), None] * gain * np.array([1 - pan, 1 + pan])

    def bell(beat, midi, volume, release=6, pan=0):
        f = 440 * 2**((midi-69)/12)
        phase = TAU*f*t
        note = np.sin(phase + .85*np.sin(phase*2)*np.exp(-20*t))
        note += .32*np.sin(phase*2.007)*np.exp(-9*t) + .14*np.sin(phase*4.02)*np.exp(-20*t)
        note *= np.minimum(1, t*320)*np.exp(-release*t)
        play(beat, note, volume, pan)
        play(beat+.74, note, volume*.13, -pan)

    kick = np.sin(TAU*(59*t + 2.7*(1-np.exp(-t*50)))) * np.exp(-13*t)
    noise = rng.normal(size=len(t))
    shaker = np.diff(noise, prepend=0)*np.exp(-65*t)
    snap = (noise + np.sin(TAU*760*t)) * np.exp(-36*t)
    chords = [(41,57,60,64,67), (43,59,62,65,69), (40,55,59,62,67), (45,60,64,67,71)]
    for beat in range(BEATS):
        if 24 <= beat < 28 or beat >= 58:
            continue
        bass, *chord = chords[(beat//4) % 4]
        if beat in (28, 29, 30, 31):
            bell(beat, chord[beat % 4]+12, .18, 3)
            continue
        if beat % 4 in (0, 3):
            for j, note in enumerate(chord):
                bell(beat + .04*j, note, .105, 2.6, .18*(j-1.5))
        if beat % 4 in (0, 1, 3):
            bell(beat+(.52 if beat%4 == 1 else 0), chord[beat%4]+12, .20, 5, .25)
        if beat < 8 or 32 <= beat < 36:
            continue
        if beat % 2 == 0:
            play(beat, kick, .54)
            bell(beat+.07, bass-5 if beat%4 else bass, .29, 4)
        else:
            play(beat, snap, .105)
            play(beat+.024, snap, .05, .35)
        play(beat+.54, shaker, .055, -.3)
        if beat >= 36:
            bell(beat+.76, chord[(beat+1)%4]+12, .095, 12, -.45)
    # Falling paper, a pause, then the adhesive pop on each landing.
    for beat in [5, 6, 7, 21, 22, 23, 35.65, 51]:
        play(beat, noise*np.exp(-((t-.075)/.046)**2), .032)
    for beat in [1, 9, 12, 16, 26, 36, 38, 42, 46, 49, 50, 53, 54, 55, 56]:
        play(beat, np.sin(TAU*(960*t-16*(1-np.exp(-42*t))))*np.exp(-25*t), .24)
    for j, note in enumerate([60, 64, 67, 72, 76, 79, 84]):
        bell(36 + .105*j, note, .17, 4, .15*j-.45)
        if j < 5:
            bell(58 + .07*j, note, .14, 3)
    mix[-12000:] *= np.linspace(1, 0, 12000)[:, None]
    with wave.open(str(path), 'wb') as out:
        out.setparams((2, 2, RATE, 0, 'NONE', ''))
        out.writeframes((np.tanh(mix*1.45)*24500).astype('<i2').tobytes())
